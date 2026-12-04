# Plan: Asset Loading

The web build downloads its whole `.pck` (162 MB in the last export) before the engine starts,
which is most of the ~9 s first start on a phone. Music is 91.5 MB of it. Inside the game, logic resources reference presentation
assets directly (`AdventureData.music_track`, `BiomeData.stage_scenes`, `BiomeData.visual_data`,
`ActData.music_track`, `Context_Battle._stage_scene` and `_environment_effects`, the four
`ActData` exports on `overworld_menu.gd`), so loading the
content data loads every act's art and music at boot.

This plan shrinks the download, moves presentation assets behind a fixed set of load points,
and splits each act's assets into its own resource pack that the web build downloads on demand.

## Rules this plan establishes

- **Logic references presentation by path.** A logic resource (content pool, act, adventure,
  biome, preset, registry entry) stores a scene, texture or audio stream as an
  `@export_file` path (saved as `uid://`). Presentation resources reference each other directly.
- **Assets load only at load points:**
  1. **Boot:** all logic data and registries, shared UI and icons, and the act bundle of the
     active save (the starting act for a new game).
  2. **Loading a save:** that save's act bundle, if not already loaded. The previous act's
     bundle is released.
  3. **Picking an act on the Overworld:** that act's bundle, if not already loaded, before
     entering it. The previous act's bundle is released.
  4. **Background in a hub:** the adventure bundles of the current act start loading on
     entering the hub. Entering an adventure waits only for whatever is still unfinished.
- **Act bundle:** the act's hub scene, region map scene, music and each adventure's
  `selection_texture`. **Adventure bundle:** the adventure's music, its biome's visual data
  and stage scenes, and each battle variant's stage and environment effects. A battle entered
  outside an adventure requires its own stage and effects.

## Steps

### 1. Shrink the export — done
Assets planned for a later act ship even when no data references them yet. Only assets not
expected in the game are removed.
- Exclude `res://Assets/Audio/Music/Unassigned/*` (36 MB of undecided candidate tracks) from
  every export preset. A track ships once it moves into its act folder.
- Legacy sweep: list the assets outside `Assets/Audio/Music/` that no data, scene or script
  references, grouped by folder with sizes. The user marks which are legacy, and those are
  deleted. The largest group is the drafted icon variants under
  `Icons/Abilities/` (13.4 MB).
- Export the Web preset and record the `.pck` size before and after.

### 2. Path references and `AssetCache` — done
- Convert the fields listed in the introduction to `@export_file` paths and re-point their
  `.tres` values. `ProgressHandler.STARTING_ACT` and `ContentPool.tutorial_adventure` stay
  typed: acts and adventures become cheap once their assets are paths.
- Replace the four `ActData` exports on `overworld_menu.gd` with path exports.
- Add `AssetCache` (owned by `Main_Instance`): `RequestBundle(paths)` starts
  `ResourceLoader.load_threaded_request` per path, `IsBundleReady(paths)`,
  `Get(path)`, `ReleaseBundle(paths)`. `Get` on a path no load point requested loads it
  synchronously.
- Callers that read the converted fields (`main_instance.gd` music selection, the Adventure
  map UI, battle stage selection, adventure selection) read through `AssetCache.Get`.
- `ActData.CollectBundlePaths()` and `AdventureData.CollectBundlePaths()` return each bundle's
  path list.

### 3. Load points in `Main_Instance` — done
- Boot, save load and Overworld act selection call `RequestBundle` for the act bundle, then
  `change_scene` waits on `IsBundleReady` behind a loading screen with progress.
- Hub entry requests the act's adventure bundles in the background. Adventure entry waits on
  them through the same loading screen.
- Replace the `main.gd` debug overlay `preload` with a `load` behind `OS.has_feature("editor")`.

### 4. Guards — done
- GUT test (`test_load_call_guard.gd`): counts `load(` and `ResourceLoader.load` calls per
  file in `Scripts/` against a known list. A new call fails until it is listed; a removed call
  fails until it is unlisted.
- Runtime guard: `AssetCache.Get` reports `push_error` in debug builds for a path no load
  point requested.

### 5. Per-act resource packs on the web — done
- `ActData.pack_folders` lists the act's own presentation folders; the starting act lists
  none and stays in the base pack. The Web preset's `exclude_filter` leaves those folders out
  of the base pack, and `test_act_pack_boundary.gd` checks both that and that nothing outside
  a pack loads its files directly.
- `Tools/build_act_packs.gd` writes an unencrypted `act_<name>_<version>.pck` per packed act
  with `PCKPacker`, plus a `uid://` to path list inside the pack. `Tools/export_web.sh
  <folder>` exports the Web build and the packs together.
- `ActPackLoader`, on the web only: downloads the pack from the page's folder, writes it to
  `user://act_packs/` once complete, mounts it, registers its UIDs and deletes other versions'
  packs. A failed download notifies the player and retries. `AssetLoadPoints` holds an act's requests
  until its pack mounts; the loading screen shows the download progress meanwhile.

### 6. Tests
- `AssetCache`: request/ready/release bookkeeping, and the debug error on an unrequested path.
- Bundle path collection from an act and an adventure.
- Load-point selection: which bundle boot, save load and act selection request, and which
  bundle is released.
- The scan test from step 4.

### 7. Documentation
- `Technical_Design_Document.md`: 3.1 (boot sequence), 5 (scene switching waits on bundles),
  a new section for load points, `AssetCache`, `ActPackLoader` and the per-act export.
- The project `CLAUDE.md` gets a one-line rule pointing at that section; ask before editing it.

### 8. Review the known load calls
Design review with the user, one group at a time, of the calls on the guard test's known list:
save loading of logic data, trait and graft icons loaded at construction, on-demand UI and
character textures (`TextureCache` included), and scene loads. Each group either stays where it
is as a named load point in the rules above, or moves into an existing load point. Each
decision updates the rules and shrinks the known list.

## Watch for
- The Web preset has `variant/thread_support=false`, so threaded loads run on the main
  thread there. The hub background load may cause stutter on the web; measure it.
- Save loading and key lookups read the full logic registries. Logic data stays in the base
  pack and loads at boot.
- A path that resolves only after a pack mounts fails `ResourceLoader.exists` before it.
  `ActFromPath` and the save-load path must not treat that as a removed act.
- The official web template decrypts no custom key, so the base pack exports unencrypted
  despite `encrypt_pck`, and the act packs are built unencrypted to match.
- Pack folders hold presentation only. Logic data (acts, adventures, presets) stays in the base
  pack, since save loading reads it before any pack mounts.
- `Plan_Adventure_Map_Scene_Layers.md` step 3 adds `ambient_particles: PackedScene` to
  `BiomeVisualData`. That is presentation-to-presentation and stays a direct reference.
