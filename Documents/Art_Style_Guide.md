# Art Style Guide

**Style name:** Lit Woodcut
**Tool:** Leonardo.ai (`app.leonardo.ai`) — no negative prompt field available
**Target:** 2D turn-based combat RPG, phone and desktop, characters ~250–350 px tall in play

This guide is the authority on visual style for every asset in the game. Where
`Concept_Document.md` and this guide disagree, this guide wins; the concept
document describes what the game *is*, this one describes what it *looks like*.

**How it is organised.** Part I holds the rules that bind every asset. Part II
applies those rules per asset domain; a domain section states only what differs
from Part I. Part III records what not to retry, how the pipeline is operated,
and what is still undecided.

---

## Contents

**Part I — Foundations**
1. Lit Woodcut — the style and its non-negotiables
2. Values
3. Materials and color
4. Perspective
5. Prompting method
6. Post-processing
7. Acceptance checklists

**Part II — Asset domains**
8. Champions
9. Enemies and bosses
10. Environments
11. Items, gear and reagents
12. Icons
13. UI art
14. Effects and VFX
15. Animation
16. Marketing and out-of-game art

**Part III — Record and process**
17. Do not retry
18. Operational notes
19. Open decisions

---

# Part I — Foundations

*Everything in Part I applies to every asset unless section 1.1 names an
exemption for its class.*

---

## 1. Lit Woodcut — the style and its non-negotiables

**Lit Woodcut is derived from the chiaroscuro woodcut** — the sixteenth-century
print technique (Burgkmair, Ugo da Carpi) of one carved black key block printed
over a few flat tone blocks. It keeps the two things that make that print read: a
carved key line that carries the drawing, and a small number of flat value bands
with no modelling between them. It adds what a game sprite needs and a print does
not: color assigned by material (section 3), and a thick ink contour so a figure
reads at 300 px. The unmodified technique survives in active skill art (12.4).

**The carving is the identity.** Flat fields under an outline, without the carved
line, read as a vector cartoon in every class that has tried it (17).

Every asset obeys these. If an output breaks one, reject it regardless of how
good it otherwise looks.

1. **Very thick uniform black contour outline on the outer silhouette**, and that
   silhouette edge stays clean and uninterrupted. Fussy, nibbled edges turn to
   mush at phone size.
2. **Flat color fields, hard-edged shadows, four value bands.** No gradients, no
   soft shading, no ambient occlusion. Four bands is a **value** rule, not a
   color-count rule — see section 2.
3. **One saturated accent per character**, flat and uniform, covering roughly
   15–20% of the figure.
4. **Hue is a free axis inside every band, including band 1.** Value structure is
   what makes the style cohere; desaturation is not. See section 3.5.
5. **Faces are lit and the eyes are visible.** Champions are people the player is
   meant to care about, and a concealed face reads as a prop. See section 8.4.
6. **The perspective spec** (section 4) is identical across every character,
   background, effect and icon, light direction included. This is what makes
   assets composite without looking assembled from different games.
7. **Engraved structural linework with visible gouge marks and a hand-carved
   edge.** Every prompt asks for it; 5.9 covers the subjects that swallow it.

One further rule is a tool constraint rather than a style rule and is stated in
full in 5.1: **Leonardo has no negative prompt field**, so every exclusion must
be phrased as a positive opposite.

### 1.1 Exemption registry

Every departure from Part I is listed here. A class not in this table takes
Part I whole, and no section grants an exemption this table does not carry.

| Class | Exempt from | Substitute rules in |
|---|---|---|
| Fodder enemies | Non-negotiable 3 | 9.1 |
| Overworld views | Section 4; non-negotiable 2 | 10.4 |
| Selection panels | Section 4; non-negotiable 2; the section 6 quantize step | 10.8 |
| Hub screens | Section 4; non-negotiable 2; 5.6's dark recession; the section 6 quantize step | 10.5 |
| Place screens and their figures | As hub screens, plus non-negotiable 3 and all of section 8 | 10.5.6, 10.5.7 |
| Node and currency icons | The material slots of section 3 | 12.1 |
| Status effect icons | Non-negotiables 1, 2, 3, 6 and 7; sections 12.1–12.2; the material slots of section 3 | 12.5 |
| Active skill art | Non-negotiables 1, 2, 3 and 6; sections 12.1–12.2; the section 6 quantize step | 12.4 |
| Passive icons | The material slots of section 3 | 12.6 |
| Turn bar zone art | Non-negotiables 1, 2 and 3; non-negotiable 7 down to a few carved lines; section 4's light direction; 14.1's outline and key background | 13.3.1 |
| Gear and reagent icons | Non-negotiable 3; section 4's camera, ground line and composition tail; the material slots of section 3 | 11.1, 11.3 |
| Standard gear's soft-color part | Non-negotiable 2's no-gradient rule, on that one part only | 11.7 |
| Effects and VFX | Non-negotiable 3's coverage cap only | 14.1 |
| Turn bar passive overlays | As turn bar zone art | 13.3.2 |
| Surface textures | Non-negotiable 1's outer silhouette; section 4 | 10.7.1 |
| Reward reveal panels | As place screens; their effects also from 14.1's outline and shape-over-glow | 13.5 |

---

## 2. Values

### 2.1 The four bands

Value structure is what makes the style cohere; hue variety is what makes it not
depressing. They are separate axes.

**Four value bands, measured in L\*:**

| Band | L\* | Role |
|---|---|---|
| 1 | 6–12 | Ink black — outline, deep shadow, costume blacks |
| 2 | 28–36 | Dark materials, shadow side of mid materials |
| 3 | 52–62 | The main readable mid tone of most materials |
| 4 | 78–86 | Light materials, lit skin |
| Highlight | 90–94 | Bone white — small shapes only, plus the eyes |

**Rules that follow:**

- **Each material occupies at most two adjacent bands.** That is what keeps eight
  fills reading as a flat woodcut rather than a painting.
- **Band 1 covers roughly half the figure.** Large committed areas of solid black
  are what make the rest read as bright.
- **Bone white is a highlight, not a fill.** Target 5% or less of the figure. If
  bone white is doing area work, the whole asset goes pale.
- **The outline black and the deepest shadow are the same value**, so shadow can
  eat part of a figure and merge it into the outline. Same value — not
  necessarily the same hue. See 2.2.
- **The outline is always ink black `#14121A`**, tinted slightly toward
  blue-violet. A true neutral black reads as photocopy; a tinted one reads as
  printed. The outline is the one part of band 1 that never varies.

### 2.2 Tinted band 1 — the shadow black is a per-subject slot

Band 1 is half the figure, so it is the largest colored area available. **The
shadow fill is tinted per character**, at the same L\* as the outline. The
outline stays `#14121A` so cohesion runs through every contour in the game; the
mass behind it carries hue.

Starting points, all to be measured to L\* 6–12 before use:

| Shadow black | Hex | Reads as |
|---|---|---|
| Blue-violet (default) | `#14121A` | The neutral option, and the outline value |
| Green-black | `#101A15` | Ruin damp, forest, verdigris |
| Aubergine-black | `#191220` | Arcane, corrupt |
| Umber-black | `#1A150F` | Warm, earthen, worked |
| Ash-blue-black | `#101519` | Cold, institutional |

**State the same-value rule in the prompt explicitly.** Given a tinted shadow,
Leonardo renders it lighter than the outline by default, and the result reads as
a mistake rather than a choice. The phrase has to say that the shadow mass and
the contour sit at the same value.

**Tint against the garment main, not with it.** A green-black shadow under a
green mantle reinforces a hue the figure already has. An umber or aubergine black
under that same mantle buys a genuine third hue. The cost is that the shadow
stops reading as the mantle's own shadow and starts reading as its own material
— generate both on any character where it matters.

**The light-dominant exception.** One Role may invert the band 1 rules and be
built on a light garment main, as the Jester is. For such a figure, judge instead
whether black still holds the outline and roughly a third of the figure, carried
by hose, boots and one split sleeve rather than by the torso. This is a
deliberate identity for a single Role; a second light-dominant character would
cost the first one its distinctiveness.

---

## 3. Materials and color

Color is assigned by **what a thing is made of**, not by a global palette limit.
Cohesion comes from the shared slots, which are identical on every character.

### 3.1 How the slots are used outside characters

> **Not yet written.** Environments (10), items (11) and UI (13) each need a
> stated position: which shared slots they inherit, which per-subject slots they
> are allowed, and whether they carry an accent at all. 12.1 answers this for
> icons and is the pattern.

### 3.2 Shared slots

| Slot | Light value | Dark value | Notes |
|---|---|---|---|
| Outline black | — | `#14121A` | Contour only. Never varies. |
| Shadow black | — | per character | Band 1 fill. Same value as the outline, own hue. See 2.2. |
| Bone white | `#EFE6D2` | — | Highlights and eyes only. |
| Metal, pewter | `#6E727A` | `#3F444B` | Non-accent hardware. Buckles, fittings, plain blades. |
| Skin, pale | `#D6BBA0` | `#937059` | The lightest row. |
| Skin, warm mid | `#C08A63` | `#7E5238` | |
| Skin, olive | `#A8875A` | `#6B5335` | Yellow-green cast rather than red. |
| Skin, brown | `#8C5A3A` | `#4F3122` | |
| Skin, deep brown | `#6A4028` | `#3A2318` | Dark row. Read 8.4.1 before using it. |

All five skin rows are shared slots and none is a default. Measure each to L\*
before use and keep the pair inside two adjacent bands like any other material.
The ramp is continuous — a row between two of these is legal, and the table
exists so that a character picks a stated position on it rather than inheriting
whatever the model returns.

### 3.3 Per-subject slots — where the variety lives

| Slot | Rule |
|---|---|
| Garment main | Two values. The largest colored area on the figure. **May be saturated.** |
| Material neutral | One or two values. Opposite temperature to the accent by default; may be saturated under 3.5. |
| Accent | One flat value, no texture, 15–20% coverage, head and chest region. |
| Shadow black | Band 1 fill hue, at the outline's value. |
| Leather | Two values, per character. See 3.4. |

The temperature rule on the material neutral is the default: brass on warm
leather disappears; brass on cold grey reads as metal. Terracotta on umber
disappears; terracotta on slate reads as clay.

**When temperature separation can be dropped.** The rule exists so the accent has
something to push against. If the garment main already sits at an extreme value —
bone white, or near-black — the value contrast does that job on its own and the
material neutral may be the same temperature as the accent. This holds only at
the ends of the ramp; it does not rescue a mid-value garment.

### 3.4 Leather is per subject

Leather varies per character: blackened, tar-dark, oxblood-stained, bark-brown,
bleached grey-tan, or the old warm brown `#4A3527`. Keep it inside two adjacent
bands like any other material.

### 3.5 Saturation — the two levers

**Lever one: saturate the garment main.** Give it real chroma and place it at a
value the accent is not at. Value does the separating instead of chroma, which is
what 3.3 already concedes at the ends of the ramp. Check garment and accent hue
adjacency per character; when they merge, move the garment a full value band,
never shift either hue.

**Lever two: tint band 1** — section 2.2. Half the figure becomes colored and no
value band moves.

Nothing requires the garment main to be desaturated. The temperature rule in 3.3
applies to the material neutral only.

**The garment's hue comes from the character's world first.** Contrast against
the accent decides the garment's *value*; it does not choose its hue. Pick the hue
from the character's faction and area palette (10.6) and from the Role's identity
colors — its accent (8.9) and its skill-art partner tone (12.4.4) — and only then
check it against the accent. The garment main is the largest colored area on the
figure, so a hue picked for contrast alone becomes what the character reads as. A
saturated bottle green chosen to make a red accent pop turned the Warlord into
the green one and imported a color the Iron Ledger does not use (8.7.4).

**Saturating the material neutral as well is a third step, and it is not free.**
It works where garment, neutral and accent sit at three clearly separated values,
but it removes the thing the accent pushes against. It is the first change to
roll back if a figure comes back noisy or if the accent stops reading at 300 px.
Per-character permission, not a default.

**Neither lever is the fix for a figure that reads flat.** That is a *detail*
budget problem — see 8.6.1 before touching non-negotiable 3. The scene-light LUT
(section 6) is not the fix either: it tints everything uniformly, so it moves area
mood without touching the sameness *within* a figure.

### 3.6 Watch for cool-neutral drift

The temperature rule pushes toward a cold material neutral every time, because
most accents in 8.9 are warm. Left unchecked this produces a roster where every
character wears blue-grey.

Cold neutrals available: slate blue-grey, ash grey, pewter blue, blue-violet
charcoal, slate-olive.
Warm and neutral alternatives that still serve: bone buff, sand tan, oxblood,
scarlet vermilion, warm charcoal brown, drab olive.

**Rule of thumb: no more than half the fielded roster on cool neutrals.** When a
new Role's accent is warm and a cold neutral is the obvious pick, take a warm
option if cool is already crowded.

3.5 relieves some of this pressure: with a saturated garment main and a tinted
shadow black carrying hue, the material neutral is no longer the only place
variety can live.

### 3.7 Materials that are already flat

Stained glass, mosaic, enamel, painted tile and heraldry are flat color inside
black lines already, which is what the general block asks for. Used as a whole
body, the two flatnesses stack and the result reads as a coloring-book page;
several jewel-bright hues make it cheerful as well.

Used as an element on a figure — the Warlord's shield (8.7.3) — such a material
holds. As a whole body: **dirty most of it** — soot-blackened, smoked, dulled —
**let its color show only where the dirt breaks**, and put the brightest color
where the threat or the mechanic is (9.6.3).

---

## 4. Perspective — identical everywhere

### 4.1 The spec

- Camera at **character chest height, straight on**. No tilt, ever.
- **Horizon line at a fixed screen fraction.** Pick one (45% from the top is a
  reasonable default), write it down, never move it.
- **Orthographic, no vanishing point.** State it explicitly. Models still cheat,
  but less.
- **One ground plane, 170 px of the 720 px frame.** Not a line. Figures stand at
  different heights within that band, and the band is where all the depth in the
  layout lives (10.3.3).
- **Light from upper left**, in every single asset. Mismatched light reads to
  players as a perspective error even when the geometry is fine.

### 4.2 Composition tail

Appended verbatim to every character prompt:

```
in contact with a single flat ground line, three-quarter view facing right,
eye-level camera at chest height, orthographic, isolated on a plain flat
background of one uniform color, full figure visible with headroom.
```

**The single ground line in the tail is a generation instruction, not a scene
fact.** Every asset is generated standing on one flat line so its bottom edge is
clean; the scene then places that line anywhere in the 170 px band (10.3.3).

The tail constrains the camera and the ground plane only. Squatting, kneeling,
braced, seated and leaning are all compatible with it. "Eye-level camera at chest
height" means the standing chest height the figure would have — it does not move
down when the character does, or the perspective breaks against everything else
in the scene.

### 4.3 Grey-box first

Build the battle scene in Godot with plain rectangles at final resolution. Decide
how tall a character is in pixels, where the ground line sits, how much
background shows above and to the sides. **Then** generate art to fill known
boxes.

---

## 5. Prompting method

The craft rules below are tool behaviour, not style, and they apply to every
prompt written for any asset — character, background, icon or effect.

### 5.1 There is no negative field

**Leonardo has no negative prompt field.** Every exclusion must be phrased as a
positive opposite. Never paste a list of unwanted terms into the prompt — it
reads as a request and you will get it.

When an unwanted element keeps returning, the fix is to change the vocabulary
that is summoning it (5.3), not to add words against it.

### 5.2 Tone comes from word choice

Leonardo builds mood from adjectives more than from anything structural. The same
design reads gritty or neutral depending on vocabulary:

| Avoid | Use |
|---|---|
| shirt straining | shirt pulled tight across the chest |
| fists loosely raised | fists raised ready |

**Frail** is the direction to watch: `wiry`, `hunched`, `head pushed ahead`,
`matted`. The failure is cumulative — two or more of these with nothing pushing
back lands on NPC. One of them against established bulk, a weapon and a wide
stance is a posture, not a status, and `hunched` in particular is useful for
getting weight into an asymmetric silhouette.

**Name the mood, or there is none.** A subject block of structural description
alone returns a neutral, harmless read, however aggressive its pose and parts. An
asset meant to threaten says so near the front of the subject block —
`menacing`, `monstrous`, `predatory`, `dangerous and poised to strike` — and the
same holds for any other mood an asset must carry. Whether the words or the
design did the work on the first case is untested (19.2).

### 5.3 Genre attractors

Leonardo has strong genre basins, and a prompt that puts several of their
keywords together will land in one no matter what else it says. There is no
negative field, so **the only fix is to change the vocabulary wholesale.** Adding
qualifiers reinforces the basin.

| Attractor | Trigger words |
|---|---|
| Dracula | high collar, pale, long open coat, crimson at throat, "bloodmage" |
| Barbarian / nomad | torn strips, bare chest, hard muscle, notched blade, hide |
| Shaman | bone cords, antlers, bound bones at the belt, ritual bowl |
| Modern working man | plain buttoned coat, flat cap, ordinary, unremarkable |
| Modern outdoorsman | travel coat, gaiters, pack roll, tarp, harness, staff as walking pole |
| Generic wizard | robe, hood, staff, tome, wand, "sorcerer" |
| Cartoon | soft floppy cap, wide grin, `wiry`, large head relative to body |
| Roman / legionary | close-cropped grey hair, sleeveless tabard over a linen tunic, laced boots, panel divisions down the front |
| Wuxia sage | long beard, topknot, flowing robe, a large round weapon, an old man |
| Body horror | skin stretched over bone, ribs pressing through, human limbs walking like legs, a blind featureless face, `eerie`, `creeping` |

When an attractor lands, rewrite the costume from a different occupation rather
than negating.

**Find the trigger before cutting a trait.** When an output reads cartoonish,
check the face, the tone words (5.2) and the genre the vocabulary belongs to
before blaming a proportion. A broad trait such as a thin build is rarely the
cause — elongation can also be a horror tool — and removing it trades one design for
another while the trigger stays.

**The two basins on either side of a magic Role are close together.** Fleeing the
generic-wizard basin with surveyor and travel vocabulary lands in the
modern-outdoorsman basin, and the fantasy content is gone either way. Take the
nouns from the Role's own area instead — ruin masonry, ruin ironwork, a shoulder
yoke, a chained slab.

**Historical accuracy is a basin too.** It does not show up as a genre, so it is
easy to fall into without noticing: a Role researched from its real-world
counterpart gets that counterpart's real props, and the result is competent,
legible and mundane. The fix is the same as for any attractor — change the
vocabulary wholesale, replacing real objects with the character's one element
from outside reality (8.1).

### 5.4 Counts, not adjectives

**Use numeric counts for built objects, never adjectives.** "Three or four wrap
bands" is a target the model can hit. "Moderate detail" is not, and it will
revert to maximalism.

**Grown things are described loosely.** A counted spec is a description of a made
object — a buckle has a number of straps because somebody put them there; grass
does not. Counts on foliage remove the model's own sense of how a plant
distributes itself and return every blade placed and nothing growing. Write them
loosely instead: *a broad low spray of coarse jungle grass, wider than it is
tall, splaying out loosely to both sides and sagging at the outer tips*.

The dividing line is **grown versus built, not character versus environment.** A
ruin's ironwork, a crate, a lantern, a wheel or a stair takes counts wherever it
appears; foliage, stone, fungus, water and debris masses do not. Detail *tiers*
still apply to both (8.6.1): loose does not mean undirected, and the element
still states where its heaviest carving goes.

**Name each element individually; a collective reference re-opens the count.** A
counted group stated once and then referred to collectively later in the same
prompt gives the number back — "all three shafts" is read as a licence to decide
how many "all" is. Treat "all the light", "the blades", "the shards" as an
instruction to invent, and repeat the members instead, each anchored to its own
origin.

### 5.5 Detail has to survive the pipeline

Ask for *structural* detail — shapes large enough to survive quantization to four
bands and downscaling to target size. Texture words (grime, stains, grease, fine
hatching) cost prompt budget and return nothing after post-processing.

**The round-trip test.** Downscale to target size, posterize to the ramp, upscale
back with nearest-neighbour. Detail that survives is detail worth keeping. Same
test for a costume, a wall, a sword and an icon.

### 5.6 Depth without gradients

No gradients means no atmospheric haze, so distance is built from **overlapping
flat planes, each one step darker than the one in front, receding into black.**
Five planes is the working number for a full plate. Dark recession rather than
pale is what reads as a place that continues past the lit part. State the
furthest plane as nearly gone rather than merely small — *a distant mossy stone
shape almost completely fading into the black*.

**At element scale the clause is per material class, not universal.** A knee-high
prop has no distance to recede through, and asking for flat fields without saying
where the values go returns one fill per shape and a cutout:

| Class | Depth comes from |
|---|---|
| Foliage, fungus, any mass of parts | Layers of parts overlapping, nearest lightest, each layer behind a full band darker into near-black |
| Stone, wood, any solid mass | The mass breaking into facets at different values, with one side falling away into near-black |

Getting the wrong one is visible instantly: layered grass on a boulder reads as
stripes, and facets on a grass clump read as folded paper.

### 5.7 The prompt describes the figure, not the story

Every clause should describe something the model can draw. Lore and narrative
clauses — what the character does for a living, who employs them, what they are
thinking about — cost prompt budget and return nothing a viewer can see.

**The occupation belongs to the design, not to the prompt.** 8.1 still requires
one, because a job is what supplies the clothes, the tools and the posture. Those
are what go into the prompt; the job title stays in the design notes recorded
with the reference example. The acceptance check in 7.2 — the occupation legible
from the costume alone — is the test that the translation was done.

**Stock phrasing is the same failure in a different form.** A clause that worked
on one character gets carried into the next by habit rather than chosen for it.
Every phrase in the subject block should be there because this character needs
it; only the general block (8.6) and the composition tail (4.2) are repeated word
for word.

### 5.8 One object, one state

**An object described twice is drawn twice.** Where it came from and what happened
to it are two clauses, and the model reads them as two entries in a list rather
than as one event in sequence — an intact bolt in flight and a broken one in the
same frame.

Name the object once, in the state the piece is about. The history goes to other
elements: gouge strokes trailing the path it came in on, and background cut lines
running along that same path, both ending at the break. They carry the direction
without a second object (12.4.3).

This is the mirror of the under-naming failure in 5.4. Count the objects, name
each one once.

### 5.9 Carving that reads

Some subjects swallow the carving, and come back as a plain 2D illustration
whatever the general block says.

- **Dark subjects.** On a dark material the contour and the band 1 shadow vanish
  into the fill, and nothing shows the cut. Ask for the dark areas to be *cut
  through with rows of fine parallel pale gouge lines*, as a block prints where it
  was carved away. Opening with *woodcut print, printed in ink from hand-carved
  woodblocks* held this on the map frame where *bold woodcut illustration*
  did not.

### 5.10 Leave the model room to invent

**Fix the style, the subject, its one or two must-haves and the mood; let the
model fill in the rest.** A prompt that lists every element of an object returns
exactly that list, correct and lifeless. This holds most for objects full of
things or ornament: a crate, a hoard, a crest.

- **Describe richness, not an inventory:** *overflowing with everything an
  adventuring party needs* returned a bedroll, a lantern, arrows and a book that
  nobody asked for.
- **Character and history are welcome here:** *battered by many roads*, *passed
  through a thousand hands* put wear and nicks on the object.
- **For an icon shown small, ask for a handful of big, chunky shapes and large calm
  areas;** *few*, *plain* and *simple* return lifeless art. The focal shape
  contrasts with what lies behind it in brightness or color, not in outline alone:
  a silver crown on silver disappears at 30 px.
- **Add a specific, or a count (5.4), only to fix what a result got wrong.**

The Silver and Supplies icons (11.4) are the working examples.

---

## 6. Post-processing

Uniformity of this pass matters more than any individual generation. Run it even
on assets that already look right.

**The full pass:**

1. Quantize to the fixed value ramp from section 2
2. Mask the accent region and correct its saturation to the 8.9 hex
3. One shared overlay (grain or paper), identical settings every time
4. One LUT per area, identical within that area
5. Downscale to target in-game size, then judge

**Which classes take what:**

| Class | Pass |
|---|---|
| Characters, enemies, environment elements, effects | Full |
| Selection panels (10.8) | Overlay and LUT only — quantize would strip the extra bands and incident chroma |
| Hub screens (10.5) | Overlay only, as selection panels for the same reason; no LUT, since the hub carries its own light. Untested (19.3) |
| Place screens and scene figures (10.5.6) | As hub screens. Untested (19.3) |
| Active skill art (12.4) | Overlay only — quantize would strip the hatching and tone-block range; no LUT, since skill art is UI and not in scene light |
| Passive icons (12.6) | Quantize, accent correction, overlay, downscale to 40 px; no LUT |
| Turn bar zone art (13.3.1) | Key out, then downscale; no quantize, no accent correction, no LUT |
| Gear and reagent icons (11.1, 11.3) | Crop, quantize, overlay, downscale to 100 × 120; no accent correction, no LUT. A standard item's soft-color part (11.7) is masked out of quantize. Quantize untested (19.4) |
| Reward reveal panels and particles (13.5) | Overlay only, as hub screens. Untested |

**The quantize step must snap L\* while preserving hue.** A greyscale-ramp
implementation strips the tinted band 1 (2.2) and the saturated garment (3.5)
straight back out, and the levers appear to have done nothing. If a lever-built
character comes back muted, check the quantize step before blaming the
generation.

**The LUT is the mood dial, and it lives in the engine.** Because every asset
quantizes to a known ramp and the accent is a maskable flat fill, area mood can be
tuned live in Godot rather than baked into generations. Build the scene light as a
layer: a `CanvasModulate` for the global cast, a colored haze quad at low alpha
between bands, and the area LUT. A biome's color is then a value you can iterate
on in seconds instead of forty regenerations.

---

## 7. Acceptance checklists

Run before any asset enters the project. 7.1 applies to everything; the domain
lists are additions to it, not replacements. A class with an exemption in 1.1
skips the 7.1 checks its exemption removes, and its own list states what replaces
them.

### 7.1 Universal

- [ ] Outer silhouette is unbroken and reads at target size when filled pure black
- [ ] Outline thickness matches the rest of the set, and the outline is ink black `#14121A`
- [ ] Four value bands; no gradients anywhere
- [ ] Every material sits in at most two adjacent bands
- [ ] Bone white is under 5% and is not doing area work
- [ ] Ground line, horizon, camera height and light direction match section 4
- [ ] Wear and detail are structural, not textural
- [ ] Detail is tiered rather than uniform, and no region of the asset is left empty
- [ ] Post-processing applied per section 6, with the same settings as everything else
- [ ] Viewed at final in-game size, not full resolution
- [ ] Composited into the actual scene alongside an existing asset before acceptance

### 7.2 Champions

- [ ] Band 1 covers roughly half the figure, and its tint sits at the outline's value
- [ ] Shared slots (skin, pewter, outline black, bone) match the rest of the roster
- [ ] Garment main, accent and shadow black are separated by value, not by desaturation
- [ ] Material neutral is the opposite temperature to the accent, unless 3.5 permission was taken deliberately
- [ ] Exactly one accent, flat and uniform, roughly 15–20% coverage, and it has not bled onto skin, hair or background
- [ ] Face is lit, eyes are visible, head proportion is adult
- [ ] Face clause states an age, a skin row from 3.2, a face-structure cluster and a hair mass, with a region label where one is wanted — none of them repeating the last three approved characters (8.4.6)
- [ ] Expression reads through brow, tilt or mouth line, and was chosen for this character rather than carried over (8.4.4)
- [ ] The subject block describes only what can be seen — no occupation, lore or narrative clauses (5.7)
- [ ] Eyes hand-placed and consistent with the last approved character
- [ ] Three levels of detail present: focal region, garments, limbs — none of them left empty (8.6.1)
- [ ] Skin carries four engraved lines at most, each at contour weight (8.4.1)
- [ ] Counted groups within budget, or over it deliberately with a cut order recorded (8.6.2)
- [ ] Nothing hanging at the belt or hip breaks the outer silhouette (8.5.1)
- [ ] The Role's occupation is legible from the costume alone, with no name attached
- [ ] Where the figure carries an element from outside reality, it reads in the silhouette, and its strangeness is visible in the still image
- [ ] Garment hue belongs to the character's faction and Role colors, not only chosen for contrast with the accent (3.5)
- [ ] No signature prop shares a type with another Role's (vials, books, lanterns and similar)
- [ ] Filled pure black, separates from the approved characters it can be fielded beside — judged by composite, not by silhouette family label (8.3)

### 7.3 Enemies

> **Not yet written.** Which of 7.2 survives at fodder tier, and what a boss adds
> on top.

### 7.4 Environments

Applies to battle stages and their elements. Overworld views (10.4) take the
per-stage list only.

**Per element**

- [ ] Upright billboard in side elevation — nothing in it lies on the ground or carries perspective of its own (10.3.3.1)
- [ ] Reads at sizes it was not drawn at, since scale is applied on placement (10.3.3)
- [ ] Bottom edge is cut flat and straight, with no ground, shadow or base baked in (10.3.8)
- [ ] Depth clause matches the material class, and the element does not read as a flat cutout (5.6)
- [ ] Engraved linework present — flat fields alone return a vector cartoon (10.3.7)
- [ ] No bone white highlight edge (10.3.7)
- [ ] Organic subjects described loosely, built subjects counted (5.4)
- [ ] Small elements generated as a sheet of three, sliceable without overlap; large elements one per image, whole, with nothing cropped by the image edge (10.3.7)
- [ ] An element of two materials takes both depth clauses, and the one meant to dominate is the head noun (5.6, 10.3.7)
- [ ] Silhouette distinct from the other elements in its band, not a rescale of one

**Per band**

- [ ] Floor clutter sits under sprite height and holds its clear radius around every character's feet (10.3.3)
- [ ] Floor mass is low contrast; any saturated shape on the plane is small and does not pull the eye off a champion standing beside it (10.3.9)
- [ ] Midband behind the six character slots stays a band or two off the figures (10.1)
- [ ] Midband mass is muted and its chroma sits in growth, blooms and fungus on it, with hues spread across the band rather than one repeated (10.3.10)
- [ ] Foreground reads as pure band 1 and crosses no character slot (10.3.4)
- [ ] Background carries the variant's sky field from 10.2

**Per stage**

- [ ] Composited against a fielded team of three, at target size, before acceptance
- [ ] Scene light conforms to the variant's row in 10.2
- [ ] Ground line, horizon and light direction match section 4

### 7.5 Items, gear and reagents

See 11.

- [ ] Judged at exactly 100 × 120 px in a mocked inventory row, never at full resolution
- [ ] On the lower-right to upper-left diagonal; only a handle or shaft leaves the frame (11.1)
- [ ] Three levels of detail, every group counted, cut order recorded
- [ ] Four values; no gradients outside a standard item's one soft-color part (11.7); outline ink black `#14121A`; one broad bone white edge
- [ ] No Role accent
- [ ] Silhouette survives being filled black
- [ ] Relics: one strange element visible in the still image, plus an ornate made finish (11.6)
- [ ] Relics: parts integrated into one made object, with no complete object set on another (11.6)
- [ ] Standard gear: plain worked finish, plus a standout part, a silhouette of its own and something hung or tied close against the form (11.7)
- [ ] Standard gear: material and form do not promise a different attribute than the sub-type's implicit (11.7)
- [ ] Still reads as its item type — footwear, weapon, off-hand — at a glance (11.6)
- [ ] Boots shown as a pair, unless the item is not footwear (11.2)
- [ ] Rarity signal — not yet defined for gear (11.5); reagents carry none in the art (11.3)
- [ ] Reagents: an object, not a powder or potion; material and kind of strangeness differ from the reagents beside it (11.3)

### 7.6 Icons

> **Not yet written.** Judged at exact target px, four values and carved (12.1),
> one idea, survives being filled black, color policy correct for the icon class
> (12.3).

#### 7.6.1 Passive icons

Replaces 7.6 for this class; see 12.6.

- [ ] Judged at exactly 40 × 40 px with the round mask applied — never at full resolution, never square
- [ ] The key shape (the gap, the opening, the thing the passive does) reads first; engraved detail reads second as texture on top of it, never instead of it
- [ ] Three levels of detail present: focal point, moderate on the main masses, light on the tool (12.6.3)
- [ ] Every engraved group was stated as a count, and a cut order is recorded with the prompt
- [ ] Four values; no gradients; outline ink black `#14121A`
- [ ] Exactly one accent, flat, on the Role's tool, matching the placement in 8.9
- [ ] Subject sits inside the circle with the four corners empty; nothing important is lost to the mask
- [ ] Silhouette survives being filled black inside the circle
- [ ] Does not repeat the subject of the Role's active skill art for the same mechanic (12.6.2)

### 7.7 UI

> **Not yet written.** Frame weight consistent, no gradient creep from templates,
> legible over both light and dark area LUTs.

### 7.8 Selection panels

- [ ] The way in ends before the frame does — path bends out of sight, or interior goes dark before its back wall
- [ ] Entry side is offset, not centered
- [ ] Nearest masses cropped by both side edges; top of the structure or canopy out of frame
- [ ] Vertical relief present — rise, fall, drop or stair
- [ ] Five depth planes distinguishable, each darker than the one in front
- [ ] Six to eight bands, no shading within a hue
- [ ] Mass low saturation, incident chroma under roughly 10% of area
- [ ] No element reads as a character accent
- [ ] Dark mass low in frame for the label
- [ ] Judged beside its pair panel at half-screen size, never alone

### 7.9 Active skill art

Replaces 7.1 for this class; see 12.4.

- [ ] Reads as a chiaroscuro woodcut: a black key block carrying the line work, two flat tone blocks beneath it, highlights as bare cream paper
- [ ] Detail lives in the carved line (hatching, contour, gouge strokes), not in color modelling or soft shading
- [ ] Exactly two tone-block colors: the caster's accent family and the Role's partner tone (12.4.4)
- [ ] The two tones read as two different colors, one light and one dark, and not as two shades of one hue
- [ ] One subject, caught in the act of the skill, on a diagonal or arc
- [ ] Background held in the darker tone and carried by sparse lines, so the subject stands forward
- [ ] Paper color, key-block line weight and registration offset match the approved set (12.4.6) when viewed side by side
- [ ] Chiaroscuro structure (dark key, mid tone, paper highlight) still reads at the display size, even where individual hatching lines do not

### 7.10 Turn bar zone art

Replaces 7.1 for this class; see 13.3.1.

- [ ] Judged in the actual turn bar section (248 × 80 px), with the tint field, planned opacity and a character marker standing in it — never alone or at full resolution
- [ ] The character marker is the first thing the eye goes to; the zone still reads as its subject second
- [ ] Outlines are darker shades of each fill color, not ink black
- [ ] Soft, muted, low-contrast fills; flat fields with no gradients
- [ ] Palette ties to the placing Role (accent family in the body color)
- [ ] Centerpiece fits the section with rocking or motion headroom; the pivot edge is clean
- [ ] Particle sprites read as the same object at 20–32 px
- [ ] Background keyed out cleanly, with no key color fringing into light edges

### 7.11 Hub screens

See 10.5.

- [ ] Camera inside the biome beneath its ceiling; light shafts have a visible cause
- [ ] Verticality reads as terrain, with masses rising out of the frame
- [ ] Every place found at a glance at screen size, by its enclosure and its own light
- [ ] Places spread across depth and height, not bunched
- [ ] Far planes paler than near ones; the plate is not bleak
- [ ] Warm light and signs of occupation present; places carry one landmark, not contents
- [ ] Each place in its own color; natural masses flat, places carrying the detail

### 7.12 Reward reveal panels

See 13.5.

- [ ] Judged inside its actual cell of the net, at screen size
- [ ] Outer-cell art: the subject survives the two thinnest cells' crops
- [ ] Center art: composed for the center cell's shape
- [ ] Reward panels warm and festive; fillers cool grey with no reward object in them
- [ ] Festive props not repeated from another panel, except within a small/big pair
- [ ] Every object rests on something
- [ ] Silver coins octagonal (11.4)

---
# Part II — Asset domains

*Each section below states only what differs from Part I.*

---

## 8. Champions

### 8.1 Design the character before writing the prompt

Settle who the character is, what their place in the world is and what they do,
before a word of the prompt exists. A prompt cannot be rewritten into a concept.

**A Role is a class, and a character is a person holding it.** Several characters
can field the same Role — the Lancer is held by a knight, a centaur outrider and
a forest hunter. The **Role** owns the kit and the accent registry entry (8.9),
because both are the mechanics made visible, and the element
from outside reality is *for*. The **character** owns the occupation, the
costume, the silhouette and pose (8.3), the materials in its per-subject slots,
the face, the skin row and the hair (8.4.6), and what the element is made of and
shaped like. Where a section below says Role and means the figure in front of
you, read character.

**Every character needs an occupation.** A job comes with clothes, tools and a
posture; a magic system does not. Before writing a prompt, answer: *what does
this person do for a living, and who employs or shuns them?*

**Check the concept for internal conflict.** "Shunned outcast" and "cool playable
champion" pull against each other, because low status is what outcast looks like.
No wording resolves that. Either the status changes (feared instead of shunned)
or the visual reading of it does.

**Flavour text is not a costume brief.** Concealment survives as *style* — a
brand showing at an open collar, dye that will not wash off — not as ordinary
clothing.

**Where the character lives sets their finish.** A city character with standing
in a wealthy faction keeps up appearances as much as function: clean cuts, strong
shapes, ornament and deliberate layers. A wilderness or slum character carries
the wear. Settle this with the occupation, because it decides whether the costume
is maintained at all (8.5).

**An element from outside reality is the strongest thing a character can
carry.** An occupation makes a figure legible; it does not make it fantasy. Left
to itself, every design drifts toward the historically plausible version of its
job, and a roster of accurate period costumes is a roster with nothing in it a
player could not see in a museum. Where a character can carry one thing our
world never made, make it large enough to matter in the silhouette. It is
encouraged on every figure and required on none.

**Outside reality does not mean magic.** Two kinds qualify, and both are equally
valid:

- **Impossible by behaviour** — the thing does what nothing real can do: the
  Diviner's shards hovering as a ball (8.7.3).
- **Unreal by design** — the thing is ordinary in physics but no culture ever
  made it: a shape no smith forged, a material nobody would use for the job, or
  one our world does not have. The Warlord's shield of stained glass in iron
  tracery (8.7.4) is the working example.

Either way, **the strangeness has to be visible in a still image.** A real object
with an invisible property — a door that pulls blades onto itself, a stone that is
warm — shows only the real object; the viewer cannot infer the intent, and the
design reads as mundane. If it cannot be seen at 300 px it is lore, and 5.7 keeps
lore out of the prompt.

- **Derive it from the kit, and the world.** The element is the Role's mechanic
  made physical, built from what the character's area and faction contain. The Plague Doctor's
  Septic Lance and Miasma became one object — an iron-shod pole levelled like a
  lance, carrying a caged giant tree gall that vents solid smoke (8.7.1).
- **Put it on the tool or the focal region.** A weapon is the cheapest place: it
  is already the strongest shape in the pose, and a straight, simple object is the
  least interesting silhouette available. A curve, a barb, an organic or
  impossible material does more than any amount of costume detail.
- **One, not several.** It is a single anchor, held to the counted-group budget
  like everything else. A figure where everything is strange reads as a creature,
  not a person with a job.
- **Harvested, worn or wielded — not grown.** Unless growth is the Role's
  identity, the strange thing is something the character has taken, caged,
  strapped on or carries. That keeps the person legible and keeps Roles out of
  each other's lanes.
- **Choose its vocabulary against the attractors.** Bone, hide and antler nouns
  summon the shaman and barbarian basins (5.3). Insect, plant, ruin-stone and
  impossible-mechanism nouns are less used and have held so far.
- **Make it strange by arrangement or behaviour, not by added parts.** A real
  object made impossible by what it does keeps one shape language: the Diviner's
  crystal ball is six raw jagged shards hovering in the shape of a ball, held
  together by nothing (8.7.3). Bolting a second shape language onto a real object
  reads as a rock with growths on it rather than as a designed prop. One shape
  language, and at most one deliberate break in it.

**Real-world faiths stay out.** The world has none of ours. Temple, ossuary and
reliquary craft is borrowed as craft — gilding, bells, busts, vestments — never as
a faith's symbols: no crosses, angels or haloes in a design, and no faith terms in
a player-facing name. A prompt word such as `saint` describes a look and stays in
the prompt (8.4.6).

### 8.2 Decide the silhouette and the pose before anything else

Two phrases, written before a word of the prompt exists: what shape is this, and
what is the body doing. `strongly asymmetric silhouette, one human hand and one
bloomed limb` is a complete answer. So is `low squat, weight over the heels,
lance braced diagonally across the whole figure`.

State them near the front of the subject block and let the model solve them. Do
not decompose them into a parts list — enumerating chest, then shadow, then
limbs, then pose produces interchangeable figures. The parts that matter will
follow from the shape; the parts that do not should stay flat.

The subject block has no fixed running order. Its only fixed element is the
composition tail in 4.2.

### 8.3 Silhouette discipline

**The test is the composite, not the label.** Any three characters that can be
fielded together must separate when filled pure black. That is the whole
rule. Pose and specific shapes — what the figure holds, where its mass sits, what
breaks the outline — are what pass it.

**Silhouette families are vocabulary, not allocations.** With several characters
per Role and a growing roster, two-word families such as "wide and low" will be
shared by many figures, and that is not a problem in itself. Never reject or
redesign a character because its family is already in the table; composite it
against the figures it could stand beside and judge what you see.

The table records what each approved figure's outline is built from, so a new
design can be checked against it and composited early:

| Family | Roles | Cue |
|---|---|---|
| Wide and low | Bar Brawler | bulk at the waist, short stance |
| Forward slab with a bristle | Warlord (Ledger bailiff) | a tall ornate shield planted in front with the shoulder set into it, weight forward, a bundle of weapon hafts rising close above the far shoulder |
| Tall and angular | Architect, Emissary | gaunt vertical, hard corners |
| Squared column | Bloodmage | heavy square shoulders, long straight coat to the knee |
| Narrow vertical, high shouldered | Cultist | layered robes, raised shoulder line, ankle hem |
| Asymmetric mass | Symbiote, Herald | growth or apparatus on one side |
| Off balance | Jester | leaning back off the vertical, one arm out as counterweight |
| Top-heavy | Alchemist | loaded chest, narrow legs |
| Narrow and vertical | Thief, Diviner | tight outline, no shoulder mass |
| Braced diagonal, low | Lancer | low squat, lance braced diagonally across the figure |
| Planted diagonal | Sorcerer | mid-calf hem over boots, yoke across the back, rod planted forward across the figure |
| Forward wedge | Plague Doctor | weight forward, beak projecting right at head height, a pole levelled forward in parallel with a caged mass at its end, high hair knot as the only vertical at the head |
| Wide column with a disc | Appraiser | heavy square shoulder mass, straight upright stance, a great toothed wheel almost his own height standing behind the figure and breaking the outline above and to both sides |

**Robed Roles are crowded.** Cultist, Diviner and Sorcerer are all robed.
Giving up the ankle hem is the cheapest separation available to any robed
character: the Sorcerer's is cut at mid-calf over visible boots and carries a
hard diagonal from the planted rod; the Diviner's wrap-coat is kilted up into the
sash to the knee on the near side and falls to mid-calf on the far side. She holds
the narrow vertical against the Thief on two further cues — a long veil falling
straight down her back from the crown to the backs of the knees, and one hand
raised open-palmed at shoulder height with the shard ball hovering above it.

**Pose is the cheapest silhouette tool available.** A squatting Lancer, a braced
shield stance, a kneeling reload and a standing column are four unmistakable
black shapes at 300 px; four standing figures are not, however different their
costumes. Give every Role a pose that is doing work. The pose is a *held* combat
stance, not a moment inside an action, and it has to keep the face lit and the
accent visible.

When two figures that can be fielded together come close in pure black, that is
settled by the composite: change a pose, a held object or where the mass sits,
and keep their material neutrals apart. Sharing a family label is not by itself
a finding.

**Three Roles hold a long shaft forward.** Lancer, Sorcerer and Plague Doctor
separate on angle and on what ends the shaft: the Lancer's lance is braced
diagonally from a low squat, the Sorcerer's rod is planted into the ground line,
and the Plague Doctor's pole is levelled horizontal, clear of the ground, and
ends in a round mass rather than a point. Keep all three cues when revising any of
them, and composite them in pure black before a fourth Role takes a shaft weapon.

### 8.4 Faces and proportion

#### 8.4.1 The rules

- **The face is lit.** Shadow falls on the side of the head away from the light
  and beneath the jaw, never across the eyes.
- **Eyes are two bone white almond shapes, each with a solid ink black pupil.**
  Sized to read clearly at 300 px, but **no larger than an adult eye**.
- **Realistic adult head proportion.** State it explicitly in the prompt.
- **The head is the highest-contrast region of the figure.** The lit plane of the
  face sits a full band above everything touching it, band 1 never crosses it, and
  the eyes carry bone white. This is local contrast, not absolute value: a figure
  on the deep brown row satisfies it by keeping the shadow mass off the face and
  letting the coat, the hair and the collar fall to band 1 around it. State the
  surrounding darkness in the prompt when the skin row is dark; left unsaid, the
  model lights the chest instead and the face sinks.
- **A light accent must not touch a darker face.** On the brown and deep brown
  rows, a light accent — pale lilac, ice cyan, parchment — sits above the lit
  plane of the face in value, so an accent trim framing the face out-lights it.
  Keep a dark mass between the two: a veil border at the crown behind a dome of
  black hair, a throat sigil on a blackened collar band.
- **Hair and beard are single flat masses.** No interior detail.
- **Skin is a counted tier, not a flat field and not free.** Face, neck and bare
  limbs carry **no more than four engraved lines in total**, each cut as thick as
  the contour line. Anything thinner than the outline reads as noise at 300 px and
  dies in the quantize step. Scars and brands are band 1 shapes (8.5) and are
  counted separately.
- **Age is carried by structure first, by lines second.** The jaw, the neck, the
  build and the hair mass do most of it. An older face that needs more than four
  lines to read as old has the wrong head shape.

#### 8.4.2 State an age, and vary the noun cluster

Left unstated, Leonardo returns its average man: roughly forty, conventionally
handsome, and identical from character to character.

**Name the age in the prompt.** "A man in his late twenties with a smooth unlined
face" is a target. Nothing is not.

**Watch the noun cluster, not the individual nouns.** Hollow cheeks, shelf brow,
hooked nose and a hard-set jaw are four nouns from one gaunt-severe cluster, and
any two of them land on forty-year-old man regardless of the stated age. Build
each Role's face from a different cluster (8.4.6) and check the last approved
character before writing the next.

**Age is characterisation, not decoration.** A young face makes scarring read as
a story; the same scars on a middle-aged face read as ordinary wear. Pick the age
the Role's motive implies.

#### 8.4.3 Hair length is a silhouette tool

Hair is a single flat mass with no interior detail, so hair length costs nothing
in detail budget and changes the outline of the head. Long hair past the
shoulders gives a wider, softer head shape than anything else available, and on a
roster of cropped and bearded men it is one of the cheapest ways to make a figure
recognisable in pure black.

#### 8.4.4 Expression in flat woodcut

Three things carry expression at four values with no interior modelling.
Everything else is lost.

- **Brow asymmetry** — one eyebrow raised higher than the other
- **Head tilt** — toward or away from what the figure is holding or facing
- **Mouth line** — flat, parted, or set

Chin up reads as interest; chin tucked reads as caution. Curiosity is brow plus
tilt plus a slightly parted mouth. A young face with a raised brow and parted
lips sits close to the cartoon attractor (5.3) — if it goes goofy, cut the parted
lips first and keep the brow and the tilt.

**These are tools, not a default.** Choose the expression from the character, and
check the last three approved characters' expressions the same way as their face
clusters, or the roster ends up with one expression. Recorded so far: Sorcerer,
raised brow, parted lips, chin up; Plague Doctor, brows drawn hard together, chin
tucked; Appraiser, mouth set flat, chin tucked; Diviner, calm level brows, chin
raised slightly; Warlord, level unimpressed brows, chin up with the head tilted
back, one corner of the mouth drawn back.

**When the mouth is covered,** brow and tilt carry everything, and the choice
between them matters more.

#### 8.4.5 Concealed faces are an exception, not a tier

A hidden face is permitted only when concealment **is** the character's identity,
and it costs that Role its most direct expression tool. When in doubt, show the
face.

A hood is not automatically a concealed face. Worn up but pushed back off the
brow, it keeps the silhouette and the accent placement while leaving the whole
face open and lit.

**Partial coverage of the lower face is permitted** when the eyes and the upper
face stay open and lit, because the eyes are what non-negotiable 5 protects. The
Plague Doctor's half-beak (8.7.1) and the Diviner's veil (8.7.3) both hold it.
Each costs the mouth line as an expression tool (8.4.4).

**Semi-transparency in flat bands.** The style has no translucency, and "sheer"
on its own summons a soft blur. Describe the effect in woodcut terms instead: the
veil's upper edge as one hard straight line across the bridge of the nose beneath
the eyes, and the nose, lips and jaw showing through it as one flat shape a full
band darker than the lit upper face. The quantize pass (6) flattens whatever
softness the model still adds. Keep any light accent off the veil's upper edge —
it runs across the face and falls under 8.4.1. If a variant blurs, the untested
fallback is a coarse open net with a few large diamond openings.

#### 8.4.6 Appearance is stated, or the model picks it

Left unstated, Leonardo returns one recurring head across the whole roster:
mid-brown skin, straight black hair, broad flat cheekbones, a strong straight
nose. A roster meant to be drawn from four factions and half a dozen regions then
reads as one extended family from one place.

**Appearance belongs to the character, not to the Role.** It is assigned in the
character's own subject block, alongside its occupation and costume, and it is
never recorded in the accent registry or anywhere else keyed by Role. Two
characters on the same Role should look less alike than two characters on
different ones.

**Specify with three nouns, and add a region label where one is wanted.**

1. **The skin row**, named from the 3.2 table.
2. **The face structure** — two or three nouns for the shape of the skull and
   features, from a cluster no recently approved character used.
3. **The hair as a mass** — length, how it is bound, and the shape of its
   outline, since 8.4.3 makes hair a silhouette tool and it carries as much of the
   read as the face does at 300 px.
4. **A region or origin label, when the character is meant to read as from
   somewhere.** Alongside the nouns, not instead of them.

**On the label.** Put it inside the face clause with the feature nouns, not as a
standalone sentence, and check the costume at acceptance like any other clause.
Feature nouns alone do not reliably reach an intended regional read; the label
does, and a controlled pair differing in that phrase alone showed no costume
drift. Keep the nouns anyway — the label sets the read and the nouns keep the
character off the model's default within it.

A named origin imports a real-world culture into a world with its own four
factions. The prompt is a private document, so a label in it only reaches the
fiction if it is allowed through into the character's name, dress or dialogue.
Keep player-facing vocabulary in the world's own terms.

**Hair mass is the element most often left vague.** Tight coiled hair cropped
close reads as a rounded mass hugging the skull; the same hair grown out reads as
a wide soft dome and is one of the strongest head silhouettes available. Straight
hair takes a hard-edged mass with a clean parting line. Loose curls take a broken
outline, which is the one to avoid on a figure whose silhouette is already busy.
All of them stay flat inside, as 8.4.1 requires.

**Face-structure clusters, for rotation.** Pick one per character and check the
last three approved characters before writing:

| Cluster | Nouns |
|---|---|
| Round and heavy | round jaw, full cheeks, short snub nose, low brow ridge |
| Narrow and fine | narrow face, straight thin nose, small pointed chin, fine brow |
| Broad and flat | wide cheekbones, broad flat nose, heavy jaw, shallow brow |
| Long and angular | long face, high narrow bridge, hollow cheek, square chin |
| Gaunt and severe | shelf brow, hooked nose, hard-set jaw, hollow cheek |
| Young and unmarked | soft jawline, smooth unlined skin, even features, wide-set eyes |

The gaunt-severe row is the model's own favourite and needs a stated age pushing
against it every time. Broad-and-flat is close to the unstated default above, so
a character on it should be there on purpose.

**Rule of thumb: no more than a third of the fielded roster on any one skin row,
and no two of the next three approved characters on the same row.** A running
count looked at when a new character is designed, not a quota applied to the whole
roster at once. Only three champions are fielded at a time, so what the player
sees is any three of them standing together.

### 8.5 Wear is shape, not texture

Dirt, grime, stains and grease do not survive the post-processing pass — four
flat value bands quantize a smudge into nothing.

**Stain blotches, under test.** Structural wear alone left the Scavenger Skirmisher
looking new; `blotches of stains across` the garments and `dried bug blood on` the
weapons made him look used, and the same wording held on the Sporeback Matron
(9.6.1). *Blotches* asks for shapes, which may be why it works. Confirm after the
quantize step (19.2).

Wear that reads at 300 px is structural: a sleeve burned off at the elbow, a hem
torn and re-panelled, a mended patch with hard angular edges, a strap replaced
with the wrong material, a scar as a solid band 1 shape.

**Tie the wear to the Role's mechanics wherever possible.** The Sorcerer's Arcane
Instability surges damage him along with everyone else, so his burned-away right
sleeve and blackened forearm are the visible cost of how he fights — a mark no
other Role can carry. Wear derived from the kit is characterisation; wear applied
for grit is texture.

**Scarring is band 1, never the accent** (8.9). Burn marks, brands and glyph
scars are solid ink black shapes, which means they read as silhouette against a
light skin row and need to sit on the lit plane or against an edge to read at all
on a dark one.

#### 8.5.1 Layering, and history carried as structure

Kit-derived wear says how a character fights. It does not say where they came
from, and a roster where every figure's only story is its job is thin in a way
the accent budget gets blamed for and is not responsible for (8.6.1).

**Layer the clothing.** A single garment over a tunic gives one hem, one collar
and one closure, and there is nothing else for the eye to do. Two or three
garments in different materials give overlapping hems, an asymmetric closure, a
border where one meets another, and a second garment hue that costs nothing from
the accent.

**Four kinds of history, all of them structural.** Each is a shape at 300 px, not
a texture, and none of them is the accent:

- **Kept for warmth or protection.** A garment carried long past its season or
  its life — a heavy mantle worn on one shoulder indoors, a padded layer under a
  working garment. It says the character has been somewhere cold, or expects to be.
- **Cultural or inherited cut and motif.** A border band with a repeated
  geometric motif, an unusual closure — wrapped and fastened at the hip rather
  than buttoned down the front — a hem or sleeve cut nobody else on the roster
  wears. This is the cheapest of the four and it carries the furthest, because a
  cut reads in silhouette.
- **Symbolic objects the character keeps on them.** Held to the counted-group
  budget and clustered in one region.
- **Repair rather than damage.** A patch in a *different weave* sewn in with hard
  angular stitching reads as something mended and kept; a tear reads as something
  merely worn out.

**Do not spend the accent on any of this.** The accent is the identity signal
(8.9) and has to stay clustered in the head and chest region at 15–20% to keep
working on the card border, damage numbers and skill art. Richness comes from a
second garment hue, from layering, and from these four. If a figure still reads
thin after all of that, the next lever is extending the accent to one further
region, named explicitly; it is never spreading it evenly.

**Hanging objects and the silhouette.** Anything on a chain or a cord at the hip
or the belt is what nibbles the outer contour, which is a reject under 7.1
however good the rest is. State that the cluster hangs in front of the garment
and clear of the outline, and check that edge first in the output.

### 8.6 The canonical general block

Substitute the bracketed slots from section 3. Everything else is identical in
every character prompt, word for word. The repetition is doing most of the
consistency work.

```
bold woodcut illustration with engraved structural linework, very thick
uniform black contour outline on the outer silhouette, clean uninterrupted
silhouette edge, flat color fields, hard-edged shadows, high contrast with
large areas of solid shadow in a deep {SHADOW BLACK}, that shadow mass and
the outline sitting at the same value, colors assigned by material: {SKIN}
skin, {GARMENT MAIN}, {MATERIAL NEUTRAL}, {LEATHER} leather straps and
boots, dull pewter grey metal fittings, all flat and unmodulated, warm bone
white reserved for small highlight shapes and the eyes, outline black
tinted slightly toward blue-violet, light from the upper left casting a
narrow bone white edge along the upper left contour, three levels of
detail: {FOCAL REGION} carrying the heaviest engraved detail and reading as
the focal point of the figure; {GARMENTS} carrying moderate engraved detail
through seams, panel divisions, border bands and fastenings; the limbs and
boots carrying light detail through wraps and fold lines rather than being
left empty, all marks large and structural, with saturated
{ACCENT} as the single accent covering roughly a fifth of the figure, flat
and uniform with little texture, used only on {PLACEMENT}, hand-carved edge
quality.
```

**Detail vocabulary.** Derive the nouns from this Role's own trade and materials
rather than reusing the list from the last character. The test is size, not
vocabulary: any mark that survives the round-trip in 5.5 qualifies. Counts, not
adjectives (5.4).

#### 8.6.1 The detail budget

Three levels, and none of them empty:

1. **Focal region** — heaviest engraved detail, where the Role's mechanic is
   visible.
2. **Garments** — moderate detail through seams, panel divisions, border bands
   and fastenings.
3. **Limbs and boots** — light detail through wraps and fold lines.

A single focal region with flat empty panels everywhere else gives two or three
things per character and a figure that reads flat. That is a *detail* budget
problem, not a color one: **the accent cap stays**, because dropping it costs the
identity system (8.5.1, 8.9) for a problem it does not cause.

**Skin is the exception the three levels do not cover.** A stated age above fifty
is otherwise read as licence to carve every wrinkle. The rule is in 8.4.1 — a
count and a mark weight, never an adjective. Figures with a stated age above
fifty, or with unusually large areas of bare skin, need it in the subject block as
well as the general block.

#### 8.6.2 Counted groups

Three counted groups in three regions is the default budget. It is a budget, not
a limit: the Appraiser (8.7.2) carries five deliberately, because the trinkets at
his hip *are* his occupation.

**When a figure goes over, write the cut order down with the prompt.** A variant
that comes back busy is then one edit away from a fix instead of a fresh
judgement call. Cut smallest and least meaningful first — decorative counts before
kit-derived ones, and the groups carrying history (8.5.1) last.

---
### 8.7 Reference examples

A new character is judged side by side against these. **At most three prompts
are recorded here.** Adding one means removing another's prompt block.

#### 8.7.1 Plague Doctor

The working example of an element from outside reality (8.1) and of a partial
mask that keeps 8.4 intact. Three hues — saturated dark mustard garment,
aubergine-black band 1, moss accent — with the shadow tinted against the garment
main as 2.2 recommends: purple under yellow, so band 1 buys a real third hue
instead of reinforcing the second.

Slots: garment main saturated dark mustard ochre waxed oilcloth, material neutral
warm sand-buff linen, leather oxblood, shadow black aubergine-black, accent deep
moss on the gall's cracked interior, the goggle lenses and the collar lining,
focal region the beak and the caged gall. Occupation: a quarantine physician in
the Reclaimed City's jungle who builds her tools from what she cuts out of it.

Decisions recorded with it:

- **Half-beak, not full mask.** The beak covers only nose and mouth; goggles are
  pushed up onto the forehead, so the accent reaches the head without landing on
  the eyes (8.9). The mouth line is lost as an expression tool, and brow plus tilt
  carry it. Concealment is not this Role's identity; the beak is (8.4.5).
- **One object carries the kit.** The pole is Septic Lance, the venting gall is
  Miasma. Nothing on the chest holds containers, which is what keeps her clear of
  the Alchemist.
- **A gall, not a fungus.** A fungal mass in moss green would sit beside the
  Symbiote's fungal accent in an adjacent hue, and a plant tumour is closer to a
  disease Role.
- **Young face from the narrow, fine cluster.** Early thirties. The neck vein
  marks are kit-derived wear (8.5), and on a young face they read as a story, not
  age.
- **No hat.** A high hair knot gives the head its vertical against the horizontal
  beak (8.4.3).

```
bold woodcut illustration with engraved structural linework, very thick uniform black contour outline on the outer silhouette, clean uninterrupted silhouette edge, flat color fields, hard-edged shadows, high contrast with large areas of solid shadow in a deep aubergine-black, that shadow mass and the outline sitting at the same value, colors assigned by material: warm tan skin, a saturated dark mustard ochre waxed oilcloth jerkin, warm sand-buff linen wraps and cord, oxblood leather straps and boots, dull pewter grey metal fittings, all flat and unmodulated, warm bone white reserved for small highlight shapes and the eyes, outline black tinted slightly toward blue-violet, light from the upper left casting a narrow bone white edge along the upper left contour, the chitin beak and the caged gall at the end of the pole carrying the heaviest engraved detail and reading as the focal point of the figure, the rest of the body held as large flat angular panels with only sparse structural marks, all marks large and structural, with saturated deep moss green as the single accent covering roughly a fifth of the figure, flat and uniform with little texture, used only on the cracked-open interior of the gall, the round goggle lenses and the lining of the high collar, hand-carved edge quality.
full body character, a grim woman in her early thirties who works as a quarantine physician in a jungle of monstrous growth, building her tools from what she has cut out of it, forward-leaning wedge silhouette, weight forward on the front foot, both hands gripping a long iron-shod pole longer than she is tall, levelled forward toward the right like a lance and slightly raised, at its far end an iron cage of three curved prongs holding a giant warty tree gall the size of her head, a tumour-like growth cut from a jungle tree, cracked open along one jagged seam and venting one thick solid plume of smoke that curls up and back over her head, a hooked black chitin beak cut from a jungle creature strapped over only her nose and mouth and projecting forward to a point, a pair of round goggles pushed up onto her forehead, the upper half of the face fully open and lit, realistic adult head proportion, face lit with no shadow across the eyes, shadow falling on the side of the head away from the light and beneath the jaw, eyes as two bone white almond shapes each with a solid ink black pupil looking to the right, sized to read clearly but no larger than an adult eye, a narrow fine-boned face with a straight thin nose and a small pointed chin, a stern hard stare, narrow straight brows drawn hard together, chin tucked, head tilted toward the gall, black hair pulled back tight into one high knot at the crown as one flat mass, three ink black vein marks creeping up the side of her neck from beneath the collar, a fitted high-collared waxed oilcloth jerkin laced down one side, forearms bound tight in linen wraps from wrist to elbow, oxblood leather gloves, a skirt of four heavy blackened oilcloth panels split to the hip and hanging to mid-calf above tall laced boots, each panel ending in a ragged hard-edged hem, the panels and the lower right side of the figure falling into solid aubergine-black shadow, boots with a simple sole division, in contact with a single flat ground line, three-quarter view facing right, eye-level camera at chest height, orthographic, isolated on a plain flat background of one uniform color, full figure visible with headroom.
```

Counted groups: three cage prongs at the weapon head, four skirt panels at the
hem, three vein marks at the neck — three, in three regions, with the two goggles
as a small fourth. **Cut order:** the ragged hems before any of the counts.

This prompt carries the flat-panel clause and an occupation clause, both of which
8.6.1 and 5.7 have since replaced. Recorded as generated; do not copy those two
clauses forward.


#### 8.7.2 Diviner

Generated and judged good; not yet composited against an approved character,
which 18 requires before she is marked approved. Composite against the Plague
Doctor (the other Act 1 woman with her lower face covered) and the Thief (the
other narrow vertical, 8.3).

The first prompt recorded with no occupation or lore clause (5.7), and the
working example of a partial semi-transparent veil (8.4.5), of a light accent kept
off a brown-row face (8.4.1), and of an element from outside reality made strange
by arrangement rather than by added parts (8.1).

Slots: garment main saturated deep burnt sienna wrap-coat, material neutral warm
sand-tan linen, leather tar-dark blackened, shadow black green-black — tinted
against the garment main, so band 1 buys a green third hue under the warm garment
— skin brown row, accent pale lilac on the lit faces of the crystal shards, the
veil border at the crown and the sigil plate at the throat, focal region the shard
ball and the upper face. Occupation, for the design only: an omen-walker who walks
point for salvage crews into the Reclaimed City's jungle.

Decisions recorded with it:

- **The crystal ball is six floating raw shards.** Jagged, unpolished, like ore
  from a mine, hovering over an open palm in the shape of a ball, with narrow gaps
  between them. It keeps the ball read and one shape language, and it is
  impossible by arrangement alone (8.1).
- **The veil is split in function.** Pinned at the back of the crown and falling
  straight down her back to the knees, it gives the narrow vertical a rear mass
  that separates her from the Thief's hood without shoulder width. Drawn across the
  nose and mouth as a sheer layer, it keeps the diviner read while the eyes and
  upper face stay lit (8.4.5).
- **Accent kept off the face.** The registry's veil trim sits at the crown edge,
  behind the hair dome, because pale lilac out-lights a brown-row face (8.4.1).
  Nothing light touches the veil's edge across the nose.
- **Combat read from a tool, not a weapon.** A short hooked jungle blade held low
  and close at the thigh, pewter, hook turned outward. No long shaft, so the
  three-shaft count in 8.3 is unchanged.
- **Robed-Role exit through the hem.** Kilted up to the knee on the near side,
  mid-calf on the far side (8.3).
- **Face and appearance.** Brown skin row, long-and-angular cluster, late
  thirties, tight coiled black hair grown out into a high rounded dome — none
  repeating the last three approved characters (8.4.6). No region label was used.
- **Vocabulary.** "Fortune teller", "crystal ball", "robe", "headscarf" and coins
  were kept out of the prompt, on the suspicion that stereotypical diviner
  vocabulary is a basin of its own. Untested; not added to 5.3.

```
bold woodcut illustration with engraved structural linework, very thick uniform black contour outline on the outer silhouette, clean uninterrupted silhouette edge, flat color fields, hard-edged shadows, high contrast with large areas of solid shadow in a deep green-black, that shadow mass and the outline sitting at the same value, colors assigned by material: brown skin, a saturated deep burnt sienna wrap-coat, warm sand-tan linen trousers and wraps, tar-dark blackened leather straps, bracers, gloves and boots, dull pewter grey metal fittings, all flat and unmodulated, warm bone white reserved for small highlight shapes and the eyes, outline black tinted slightly toward blue-violet, light from the upper left casting a narrow bone white edge along the upper left contour, three levels of detail: the floating crystal shards above her raised hand and her upper face carry the heaviest engraved detail and read as the focal point of the figure; the wrap-coat, sash and veil carry moderate engraved detail through seams, panel divisions, border bands and wrapped fastenings; the limbs and boots carry light detail through wraps and fold lines rather than being left empty; the face and neck held as flat unbroken color carrying no more than four engraved lines in total, each one large and structural, all marks large and structural, with saturated pale lilac as the single accent covering roughly a fifth of the figure, flat and uniform with little texture, used only on the lit faces of the crystal shards, the border band of the veil at her crown and the sigil plate at her throat, hand-carved edge quality.
full body character, a woman in her late thirties, narrow tall vertical silhouette with a tight outline and no shoulder mass, standing upright in a guarded ready stance with her weight settled on the rear foot and the front foot pointed toward the right, one arm raised with the elbow tucked close to her side, the gloved hand held open palm up at shoulder height forward and clear of her face, above the open palm six large jagged raw crystal shards hovering in a tight cluster arranged into the shape of a ball the size of her head, each shard rough and unpolished with broken angular faces like ore fresh from a mine, the shards separated by narrow gaps and read together as one round mass with a jagged outer edge, the lit faces of the shards pale lilac and their shadow faces green-black, her other hand low and close against her thigh gripping a short hooked jungle blade of dull pewter with the hook turned outward, realistic adult head proportion, face lit with no shadow across the eyes, shadow falling on the side of the head away from the light and beneath the jaw, eyes as two bone white almond shapes each with a solid ink black pupil looking toward the shards, sized to read clearly but no larger than an adult eye, a long angular face with a high narrow bridge, a square chin and a hollow beneath the cheekbone, the lit upper face set against the dark hair and dark veil around it, a sheer near-black green gauze veil drawn across her nose and mouth and fastened behind the ears, its upper edge one hard straight line across the bridge of the nose beneath the eyes, her nose, lips and jaw visible through it as one flat shape a full band darker than the lit upper face, calm level brows, chin raised slightly, head tilted toward the shards, tight coiled black hair grown out into a wide high rounded dome as one flat mass, the veil continuing from the back of the crown behind the hair and falling straight down her back close to the body to the backs of her knees, its edge at the crown bound in a pale lilac border band, a high blackened leather collar band at her throat carrying one flat pale lilac sigil plate cut in the shape of an open eye, a fitted burnt sienna wrap-coat closed across the body and fastened with a knotted sash at the hip, the coat skirt kilted up into the sash to the knee on the near side and falling to mid-calf on the far side, the hem edged with a woven border band of five large repeated diamond motifs, the sleeves bound close to the forearms with blackened leather bracers, sand-tan linen trousers bound from ankle to knee in four heavy wrap bands, a square patch of a different weave sewn onto one knee of the wrappings with hard angular stitching, the coat and the lower right side of the figure falling into solid green-black shadow, tall blackened boots with a simple sole division, in contact with a single flat ground line, three-quarter view facing right, eye-level camera at chest height, orthographic, isolated on a plain flat background of one uniform color, full figure visible with headroom.
```

Counted groups: six shards at the raised hand, five diamond motifs at the hem,
four wrap bands on the shins — three, in three regions. **Cut order:** the diamond
motifs first. The knee patch is the history and is cut last.

Three failure modes on any revision. **Shard spacing:** if the gaps widen and the
cluster scatters, go to five shards and hairline gaps; if the shards fuse into one
rock, widen the gaps slightly. Either way the cluster's outer edge is the
silhouette risk under 7.1. **Accent coverage:** six lilac-faced shards is the
largest accent area on the figure; if it runs over a fifth, keep lilac on the
upper faces only. **Hue adjacency:** the burnt sienna garment sits near the
Thief's rust orange accent — check it in the composite.

#### 8.7.3 Warlord


Slots: garment main warm ivory parchment tabard, material neutral steel blue-grey
quilted doublet, leather bark-brown, shadow ash-blue-black, skin pale, accent deep
brick red on the standing collar, pauldron trim and baldric tags. Occupation, for
the design only: an Iron Ledger bailiff who fights with confiscated gear.

- **Seized arsenal.** "Master of none" as five hafts with different heads and
  three armor pieces from three suits, inventoried rather than scavenged (8.1).
  Runner-up occupation, kept for a second Warlord: a Margins barricade warden.
- **Stained glass shield** as the element, unreal by design (8.1).

```
bold woodcut illustration with engraved structural linework, very thick uniform black contour outline on the outer silhouette, clean uninterrupted silhouette edge, flat color fields, hard-edged shadows, high contrast with large areas of solid shadow in a deep ash-blue-black, that shadow mass and the outline sitting at the same value, colors assigned by material: pale skin, a warm ivory parchment tabard, a steel blue-grey quilted doublet, bark-brown leather straps, baldric and boots, dull pewter grey metal fittings, all flat and unmodulated, warm bone white reserved for small highlight shapes and the eyes, outline black tinted slightly toward blue-violet, light from the upper left casting a narrow bone white edge along the upper left contour, three levels of detail: the stained glass shield and the pauldron carry the heaviest engraved detail and read as the focal points of the figure; the tabard, doublet and baldric carry moderate engraved detail through quilting seams, panel divisions, border bands and strap fastenings; the limbs and boots carry light detail through wraps and fold lines rather than being left empty; the face and neck held as flat unbroken color carrying no more than four engraved lines in total, each one large and structural, all marks large and structural, with saturated deep brick red as the single accent covering roughly a fifth of the figure, flat and uniform with little texture, used only on the whole standing collar, the trim of the pauldron and the tags along the baldric, hand-carved edge quality.
full body character, a broad-shouldered solidly built man in his mid-forties, standing planted behind a tall ornate shield with his weight driven forward onto the front foot and his near shoulder set against the back of the shield, the shield standing on the ground line in front of him on the side toward the right, its top reaching his chest, his near forearm through its straps and his far hand gripping its upper edge, the shield wide at the top and rising to a pointed arch crowned by three short iron spires, its sides pinched inward at the middle and flaring out wide again at the base into two curled iron hooks that bite into the ground, a heavy black iron rim running around its whole outline, its face a stained glass design of twelve bold flat panes of colored glass held in thick black iron tracery with curling scrollwork, a round rose of panes at its center, the panes in deep sapphire blue, warm amber and dusky violet with a few pale clear panes among them, each pane one flat color, a bundle of five weapon hafts strapped diagonally across his back and rising in a tight bundle close above his far shoulder, each ending in a different head: an axe blade, a hook, a flanged mace, a spear point and a hammer, realistic adult head proportion, face lit with no shadow across the eyes, shadow falling on the side of the head away from the light and beneath the jaw, eyes as two bone white almond shapes each with a solid ink black pupil looking to the right, sized to read clearly but no larger than an adult eye, a round heavy face with a round jaw, full cheeks, a short snub nose and a low brow ridge, dark brown hair cropped close to the skull as one flat mass, a short squared dark brown beard as one flat mass, level unimpressed brows, chin up and head tilted slightly back, one corner of the mouth drawn back, a stiff standing collar at the throat, a steel blue-grey quilted doublet with clean square seams and a row of six pewter buttons down its front, over it a sleeveless ivory parchment tabard cut in four long panels falling to the knee, each panel ending in a scalloped hem, the hem and armholes edged with a border band of three hard parallel ruled lines, one large squared fluted pewter pauldron on the near shoulder, its edge trimmed in brick red, a bark-brown leather baldric running across the chest from the far shoulder carrying four flat brick red tags in a row, three mismatched armor pieces each from a different suit: a dented dark blued iron vambrace on the far forearm, a battered pale steel knee cop on the rear knee and a riveted blackened iron elbow cop on the far arm, the tabard and the whole lower right side of the figure falling into solid ash-blue-black shadow, tall square-toed bark-brown boots with a simple sole division, in contact with a single flat ground line, three-quarter view facing right, eye-level camera at chest height, orthographic, isolated on a plain flat background of one uniform color, full figure visible with headroom.
```


Fixes, if a revision fails:

- **Goes pale:** replace `the tabard and the whole lower right side` with `the far
  half of the tabard, the doublet sleeves and the whole lower right side`.
- **Glass competes with the accent:** replace `with a few pale clear panes among
  them` with `mostly in deep sapphire blue with only a few amber and violet panes`.
- **Reads as a window:** replace `rising to a pointed arch crowned by three short
  iron spires` with `rising to a sharp central point flanked by two swept-back iron
  horns`.
- **Tabard reads as a monk's habit:** replace `cut in four long panels falling to
  the knee` with `cut short and square at the knee, stiff and flared like plate`.
- **Build comes back fat:** replace `a broad-shouldered solidly built man` with `a
  broad-shouldered hard-bodied man with a thick neck and heavy forearms`.

### 8.8 Portrait and card crops

Portraits are **cut from the approved full figure**, not generated separately.
Each character preset carries a `_headshot_region` — a crop rectangle in
normalized (0–1) coordinates of its own art file, so it survives a re-export at
another resolution. Left at the full `0, 0, 1, 1`, the character shows its whole
figure.

The crop is what small slots draw: the roster and sacrifice grids, party-select
slots, post-battle results, and tally board. The full figure is what the
inspect-menu character portrait, the turn bar, the opponent preview, and the
battle sprite draw.

Compose the figure so a head-and-shoulders crop is available without the accent
falling outside it. Minimum face size in the crop, and whether the accent budget
is recounted within it, are open.

### 8.9 Accent registry

One color per Role, no sharing. Hue alone cannot separate twenty entries at phone
size, so **value** and **placement** carry the same signal in parallel.

| Role | Accent | Hex | Value | Placement |
|---|---|---|---|---|
| Thief | rust orange | #C25A1E | mid | hood lining, blade edges at belt |
| Bloodmage | crimson | #A32036 | dark | chest channels, forearm staining, belt-chain cord |
| Bar Brawler | terracotta | #B8563A | mid | apron, knuckle wraps |
| Lancer | flame copper | #E07B2C | light | lance pennant, helmet crest |
| Jester | saffron | #EDB431 | light | cap bells, collar motley, wrapped knife grips |
| Architect | muted brass | #C69A4B | mid-light | drafting instruments on chest, hat band |
| Appraiser | antique gold | #8F7326 | dark | lens ring at the wheel hub, stamped collar plates at the throat, one gauge disc among the hip trinkets |
| Scholar | ledger parchment | #DCCFA8 | lightest | open ledger at chest, spectacle rims |
| Alchemist | acid chartreuse | #A8BF3A | light | flask contents, apron spill stain |
| Symbiote | verdant green | #4E8C3F | mid | fungal mass on shoulder and skull |
| Plague Doctor | deep moss | #2F5D3A | dark | cracked interior of the caged gall, goggle lenses on the forehead, collar lining |
| Tidal Corsair | sea teal | #2E8C8C | mid | coat sash, pistol furniture |
| Chronophage | ice cyan | #8FD4DC | light | clock-face at chest |
| Sorcerer | unstable cobalt | #2F52C4 | mid | slab inscriptions at the chest, hood lining, stone in the rod crown |
| Emissary | ink indigo | #26326B | dark | seal wax on chest documents, badge |
| Diviner | pale lilac | #B9A5D9 | light | lit faces of the floating crystal shards, veil border at the crown, throat sigil |
| Cultist | deep amethyst | #5B2A78 | dark | throat brand, robe lining, stained fingers |
| Herald of the Loom | violet magenta | #8E3A91 | mid | active thread through chest loom-frame |
| Tactician | rose magenta | #C2447A | mid | map case, marker rods |
| Warlord | steel blue-grey & deep brick red | #6B7A88 #7E3222 | mid/dark | whole standing collar, pauldron trim, tags along the baldric |

**Watch these three pairs:** Architect brass / Appraiser gold, Sorcerer cobalt /
Emissary indigo, Cultist amethyst / Herald magenta. The value gap does the
separating in each case, so if a hex is adjusted, never adjust it toward its
neighbour's brightness. Placement differs in all three pairs as a backup.

**Check the accent against the Role's own garment too.** Hue adjacency between a
saturated garment main and the accent is a live failure mode. When they merge,
move the garment's value; never shift either hue.

**Eyes are never the accent.** Accent-colored eyes read as menacing and break 8.4.

**Accent never lands on skin.** Scars, brands and burns are band 1 shapes (8.5).

**Only three champions are fielded at a time**, so full-roster clashes are largely
theoretical. What matters is that any three the player picks stay separable.

**Extend each accent beyond the sprite** — card border, map icon, damage numbers,
skill VFX. Twenty hues is a lot to learn from sprites alone, but the association
forms within an hour or two of play when the same color appears in four places.

#### 8.9.1 Accent hexes that need attention

A dull accent on a dull garment gives a figure with no vibrancy anywhere:

- **Warlord** — resolved: steel blue-grey paired with deep brick red (8.7.4).
- **Appraiser `#8F7326`** and **Scholar `#DCCFA8`** are both close to being
  materials rather than accents. Raise chroma and let value and placement keep
  doing the separating.

Generate accents as flat uniform fills so they can be masked and boosted in post.
Asking Leonardo for a brighter accent drags the whole figure with it; recoloring
the mask does not.

---

## 9. Enemies and bosses

Enemies inherit everything in Part I and most of section 8. What follows is the
difference.

**Enemies face left.** Champions face right, so enemies are generated facing left
with the light still from the upper left — never mirrored in the engine, which
moves the light. Their tail is 4.2 with `three-quarter view facing left`.

### 9.1 Detail tier by content tier

- **Player Roles** — the block as written.
- **Fodder enemies** — the block as written, four values and the three-level
  detail spec (8.6.1), with no accent. The old tier of `minimal interior detail,
  large simple shapes, three values` returned figures with two features each.
- **Bosses** — same block as player Roles plus one additional counted focal
  element. Do not raise the detail ceiling. Distinguish bosses by scale and by the
  extra focal element.

### 9.2 Fodder

The 8.6 block with `no accent color` (9.1). Creature fodder follows 9.4 as well.

- **Dress for the biome.** Clothing, tools and protection are what the place
  demands. The fantasy layer is protection against its wildlife, harvested from
  its creatures and heaviest on the figures who fight up close. Gear from ordinary
  real objects alone reads as a farmer (8.1).
- **Faces may be shown.** A brim or creature-shell helmet is a costume choice,
  not a fodder rule; when used, it comes from the biome, never from another
  climate. Eyes are optional at this tier (9.4).
- **Worn, not new.** Structural wear (8.5) plus stain blotches and creature blood
  on weapons.
- **One garment hue per encounter**, from dyes the biome supplies, chosen fresh
  each time and kept off the champion accents (8.9).
- **Separate the bodies of one encounter in pure black** — the Skirmisher's low X
  against the Marksman's tall bow.

**Jungle kit:** thin long sleeves cinched at the wrist, trousers tucked into tall
laced boots, palm fibre, beetle carapace, split-cane shin splints, mud as one
hard-edged mass to the shin.

> **Not yet written.** Fodder bodies per area, and whether recolours are allowed.

### 9.3 Mini-bosses and bosses

- **The face is shown**, under the full 8.4 rules.
- **Scale is set in the engine**, not the prompt (9.1).
- **The extra focal element may be a creature the boss commands** — the Salvage
  Baron's chained wasp, which is also his element from outside reality (8.1).
- **Menace is aggression aimed at the player.** Brows crushed low, head pushed
  forward, a glare from beneath the brow, a snarl; a pose with intent, weapon
  raised and weight forward; the companion let loose. A resting weapon reads calm
  whatever the face. Enlarged eyes push toward cartoon (17).

> **Not yet written.** Mini-boss rules.

### 9.4 Non-humanoid and creature forms

Creatures are mutations of their biome's wildlife — never a real animal, and
never carrying an embedded artifact or stone. A familiar base such as a hound is
fine when the twist is visible in the still image.

**The motif comes from the variant, not the area.** Two variants of one area
share neither fauna nor theme (10.6): a jungle insect placed in the Ruins still
reads as Jungle. Where a variant is made of things rather than wildlife — ruins,
workshops, mines — the creature is built from the place's own materials and the
forces at work in it. Check the motif against the variant's vocabulary before
the prompt.

- **The mutation is the element from outside reality** (8.1): a body plan no
  animal has — six stilt legs, rows of eyes, fungus growing as part of the body.
- **One encounter, one family, separate body plans.** Share hide, markings,
  fungus and eyes. Separate members by body plan, never by age, size or pose; a
  grown version of the same creature comes back as the same creature.
- **Adapted, not starved.** A thin ribby beast reads as a city stray.
- **The environment is on them** (8.5): mud caked to the knee as one hard-edged
  mass, debris snagged on the legs and growth, claw scars, a crusted wound with
  dried blood, stain blotches. Wear takes the moderate and light tiers (8.6.1).
- **Eyes are optional.** Round bone white eyes are the first thing to cut when a
  creature reads cartoonish. Hide them in solid shadow beneath a brow, never
  glowing out of it (17), or leave the head eyeless; head carriage and the mouth
  then carry the menace. Where eyes are shown, 8.4.1. Mouth and head carriage
  carry the role — closed and mild on a support creature, open on an attacker. A
  gaping split jaw reads as horror.
- **Anatomy is counted, growth is loose** (5.4): legs and eyes take numbers,
  fungus and foliage on the body do not.
- **Camera:** the 4.2 tail with `eye-level camera` in place of `eye-level camera
  at chest height`.
- **Humanoid creatures.** A human body plan described by material and color
  alone returns a person with odd skin. The inhuman part has to break the
  silhouette: the material failing at joints, digits and hems (shards, splits),
  one stretched proportion, and `full body creature` as the subject opener. Name a
  solid mass on the head as what it is, not as hair; the noun brings strands back.
  Humanoid creatures keep the 4.2 tail at chest height.
- **Constructs.** A figure made of a decorative material reads as decoration, and
  a built object given a face reads as animation. Give the construct a
  hunting body plan of its own and let the material be its skin and skeleton,
  shaped from the variant's architecture (9.6.3). Flat-by-nature materials follow
  3.7.
- **Familiar parts keep their real form.** A thing the viewer knows — a person,
  a statue, a bell, a skull, a gilded bust — comes with an expectation of how it
  looks. The model fuses parts with smooth seamless joins, and a familiar thing
  deviating smoothly reads as a generation error, not a design. Keep each familiar
  part whole and unaltered and let only the whole be invented; where two meet,
  show the join as built — pins, brackets, lashings — or keep them apart. An
  invented being has no expectation to break, so limb count and placement are
  free there.
- **Bone leans horror; offset it.** Against life — bone as armour on a living
  creature — or against craft — gilding, brass fittings, velvet, as in ossuary
  devotional art. On fodder, a compact rounded body tempers it further and lands
  between cute and unsettling; move only the body dial, never head size with it
  (17). A boss may keep the scarier archetype (9.3). Example: 9.6.4.

> **Not yet written.** Band 1 coverage and accent placement on creatures, and
> statues.

### 9.5 Enemy color policy

> **Not yet written.** Whether enemies draw from the champion accent registry,
> from the area scene light, or from a separate reserved set — and how enemy color
> avoids being read as a champion's identity color during a fight.

**Stated so far.** Fodder carries no accent (9.2). The Salvage Baron's amber is
the first boss accent, between Jester saffron and Lancer copper (19.2).

### 9.6 Reference examples

Enemies keep their own budget of **at most three prompts**, separate from 8.7,
since they follow different rules from champions. Adding one means removing
another's prompt block.

#### 9.6.1 Sporeback Matron

The working example of 9.4. Fodder healer of the Sporeback Pack, beside two Spore
Hounds: a different body plan from the hounds, sharing only the blotched teal hide,
the coral fungus and the three-eye rows.

- **Six stilt legs and a back garden** are the mutation; the garden's spore puffs
  are Sporeburst Mend made visible.
- **Mild closed face** for a support creature that never attacks.
- **World-wear gets its own tier**: mud, snagged debris, scars, the crusted wound.

```
bold woodcut illustration with engraved structural linework, very thick uniform black contour outline on the outer silhouette, clean uninterrupted silhouette edge, flat color fields, hard-edged shadows, four values, high contrast with large areas of solid shadow in a deep green-black, that shadow mass and the outline sitting at the same value, colors assigned by material: saturated deep teal-green hide broken by bold green-black blotches, saturated coral fungus, desaturated dark blue-green ferns and moss, dull umber mud, all flat and unmodulated, warm bone white reserved for small highlight shapes and the eyes, outline black tinted slightly toward blue-violet, light from the upper left casting a narrow edge along the upper left contour, three levels of detail: the garden on her back and her head carry the heaviest engraved detail and read as the focal point; the body and neck carry moderate engraved detail through matted fur clumps, scars and stain blotches; the six legs carry light detail through mud, joints and hanging debris rather than being left empty, all marks large and structural, no accent color, hand-carved edge quality.
full body creature, a tall slow towering jungle beast standing high on six long thin jointed legs, its body a short heavy barrel carried well off the ground, a long drooping neck hanging forward and low ending in a small long-faced head with a mild calm expression, three small bone white eyes with ink black pupils set in a row along each side of the head, the hide teal-green with large irregular blotches like a frog's markings, the fur along the neck and shoulders matted into thick clumps with moss growing in them, her whole back a living garden: tall coral fungus stalks with broad flat caps rising like a small canopy, ferns and spiky bromeliads crowded between their bases, long strands of vine trailing down her flanks, several coral caps breaking open and releasing round clumped puffs of spores drifting upward, three old parallel claw scars torn across the near flank, a crusted wound on the shoulder with dried blood blotched down from it, blotches of stains across the belly, thick dried mud caked on every leg from the foot to the knee as one hard-edged mass, snapped vine strands and torn leaves snagged on the legs and hanging from the belly, the belly, the far legs and the underside of the neck falling into solid green-black shadow, in contact with a single flat ground line, three-quarter view facing left, eye-level camera, orthographic, isolated on a plain flat background of one uniform color, full figure visible with headroom.
```

Counted groups: six legs, three eyes per side, three claw scars. **Cut order:**
the ferns and bromeliads first, then the claw scars. The garden, the mud and the
wound are never cut.

#### 9.6.2 Hue-Eater

The working example of a humanoid creature (9.4) and of a boss with no baked
accent (9.5): her color is the crystal die, a separate code-tinted layer, as is her
translucency (a shader), so the sprite is her solid state.

- **Smooth glass shattered at the joints** is the mutation: shards at shoulders
  and elbows, finger points, a shattered hem. One shape language, one break.
- **Sensual by pose, not vocabulary**: an S-curve and a long neck; the face
  carries the menace (9.3).
- **Reads as stone or crystal, not glass** (17). Accepted.

```
bold woodcut illustration with engraved structural linework, very thick uniform black contour outline on the outer silhouette, clean uninterrupted silhouette edge, flat color fields, hard-edged shadows, four values, high contrast with large areas of solid shadow in a deep aubergine-black, that shadow mass and the outline sitting at the same value, colors assigned by material: pale grey glass with a cool green cast like old window glass for her body, a gown of the same glass a full value darker, near-black smoked glass for the mass on her head, every broken edge showing a thick pale green-grey rim where the glass is seen edge-on, all flat and unmodulated, warm bone white reserved for small angular glints and the eyes, outline black tinted slightly toward blue-violet, light from the upper left catching as small hard angular bone white glints on the shard tips and along the upper left edges, three levels of detail: the head, the shoulder shards and the glass mass on her head carry the heaviest engraved detail and read as the focal point of the figure; the gown and its shattered hem carry moderate engraved detail through long hard-edged folds and fracture lines; the arms carry light detail through long curved engraved lines following their form rather than being left empty; the face held as flat unbroken color carrying no more than four engraved lines in total, each one large and structural, all marks large and structural, no accent color, hand-carved edge quality.
full body creature, a tall slender woman-shaped being made of smooth seamless glass that has shattered at its joints, standing in a slow S-curve with her weight sunk onto one hip, arms longer than a human's, her far arm hanging loose with its hand reaching below the knee, her near hand raised before her chest with its fingers spread, every finger drawn out into a long tapering point of glass twice the length of a human finger, a cluster of three jagged glass shards breaking out of the near shoulder and two out of the far shoulder, pointing up and back, one long jagged shard breaking out of the back of each elbow, each shard a sharp-edged splinter of broken pane glass, long elegant neck, realistic adult head proportion, the face of a woman in her late twenties, a long oval face with high sharp cheekbones, a narrow straight nose and a small closed mouth, one thin crack running from her hairline down across one cheek, face lit with no shadow across the eyes, shadow falling on the side of the head away from the light and beneath the jaw, eyes as two solid bone white almond shapes with no pupils, sized to read clearly but no larger than an adult eye, head tilted slightly down, watching from beneath a level brow, one corner of the mouth drawn up, in place of hair one solid poured mass of smoked glass with a smooth unbroken surface, swept back from her brow in one single wave like molten glass frozen mid-flow and falling down her back to the backs of her knees, its end snapped off in one hard jagged broken edge, a sleeveless glass gown cut straight across the collarbones, fitted close from the chest to the hips, then falling straight and pooling on the ground line in four long hard folds, its hem shattered into jagged broken shards splayed along the ground line, the far side of the gown, the far arm and the underside of the glass mass falling into solid aubergine-black shadow, in contact with a single flat ground line, three-quarter view facing left, eye-level camera at chest height, orthographic, isolated on a plain flat background of one uniform color, full figure visible with headroom.
```

Counted groups: five shoulder shards, two elbow shards, ten finger points, one
facial crack. **Cut order:** the far shoulder shards first, then the near hand's
raised pose. The finger points, elbow shards, head mass and shattered hem are
never cut.

#### 9.6.3 Stained-Glass Figure

Design notes only; its prompt gave way to 9.6.4. The working example of a construct
(9.4), of a flat-by-nature material as a whole body (3.7), of named menace (5.2)
and of an eyeless head. Fodder of the Burning Glass encounter, Ruins; places Lava
Zone.

- **Built from the variant's architecture.** Ruin window ironwork as the
  skeleton, lancet arches as the ribs; a hunting four-legged body plan, not a
  window or a person.
- **Soot-dark glass**, ruby and amber only where the soot has flaked; ember orange
  only at the molten belly and jaw, which is the mechanic.
- **Blind head.** Menace from the low stalking carriage and the parted jaw.

#### 9.6.4 Almsbearer

The working example of familiar parts kept whole (9.4) and of bone offset by craft
on a compact fodder body (9.4). Fodder of the Chanter and Gatherers encounter,
Ruins, beside the Vesper; builds the triangle.

- **A reliquary built to gather.** Bone frame, brass hinge pins, gold wire and
  riveted bands; every join shown as made.
- **The gold bust is intact and unaltered**, eyelids carved shut, mounted on a
  brass rod — the face with no eye problem.
- **Compact on purpose.** Barrel body and short legs, head at its own size; one
  arm and one shard keep it simple.

```
bold woodcut illustration with engraved structural linework, very thick uniform black contour outline on the outer silhouette, clean uninterrupted silhouette edge, flat color fields, hard-edged shadows, four values, high contrast with large areas of solid shadow in a deep violet-black, that shadow mass and the outline sitting at the same value, colors assigned by material: aged ivory bone, hammered gold leaf, dull brass, faded oxblood velvet, flat pale cyan crystal, all flat and unmodulated, warm bone white reserved for small angular glints, outline black tinted slightly toward blue-violet, light from the upper left catching as small hard angular bone white glints along the upper left edges, three levels of detail: the gold reliquary head and the reaching hand with its crystal carry the heaviest engraved detail and read as the focal point of the figure; the ribcage and velvet cloth carry moderate engraved detail through wire bindings, rivets and a torn edge; the legs carry light detail through brass hinge pins and stain blotches rather than being left empty, all marks large and structural, no accent color, hand-carved edge quality.
full body creature, a small compact reliquary construct built from ossuary bones, wary and dangerous, crouched low, a short round barrel-shaped ribcage for a body, its ribs bound with coils of gold wire and one riveted brass band, carried on four short sturdy legs of thick bones joined at the knee by visible brass hinge pins, a faded oxblood velvet cloth draped over its back, torn at one corner, a short neck of stacked vertebrae threaded on a brass rod, the head a hammered gold reliquary bust of a saint's head, intact and unaltered, a calm face with eyelids carved shut, a straight nose and a small closed mouth, held low and forward, gold leaf flaked away in patches, one arm of thick bones mounted on a brass hinge bracket at the shoulder reaching forward toward the left, its hand of brass-pinned finger bones curled like claws around one flat triangular shard of pale cyan crystal, green verdigris blotches on the brass, dark stain blotches across the bone, the far legs and the underside of the body falling into solid violet-black shadow, in contact with a single flat ground line, three-quarter view facing left, eye-level camera, orthographic, isolated on a plain flat background of one uniform color, full figure visible with headroom.
```

Counted groups: four legs, one arm, one shard — under budget deliberately. If it
tips into cute, push the carriage (`crouched low and tense, the head pushed
forward`), never the head size.

---
## 10. Environments

There are **four kinds of environment art**, and they do not share a camera.

**Battle stages** (10.3) obey section 4 exactly, because characters stand in
them. They are built from four draw-order bands.

**Overworld views** (10.4) are the navigation screens — vistas, or high-above
views the player clicks points of interest on. A chest-height orthographic camera
cannot show a region, and a region has neither eight material fills nor character
scale, so they are exempt from section 4 and from the four-band rule (1.1).
Everything else in Part I still binds, and the outline weight and the
post-processing pass are what keep an overworld reading as the same game as the
battle it leads into. What the ramp becomes instead is 10.4.3.

**Selection panels** (10.8) show the viewpoint of a party looking into a place
they have not entered — what could be found if it were explored. Often epic, with
much verticality. They are exempt from section 4 as well (1.1), and they earn it
because nothing else is present beside them for the break to show against.

**Hub screens** (10.5) are home base — one plate per area, looked across from
inside the biome, with the hub's places on it as clickable regions. Exempt from
section 4 for the same reason as selection panels (1.1).

### 10.1 Rules

Applies to battle stages. Overworld views take the second and third bullets only.

- **Shallow stage.** A wall or skyline, and a floor plane of 170 px. Shallow is
  about how little sits between those two, not about the floor being thin.
- **No figures, no creatures** — state both.
- **Flat horizon low in frame**, at the fixed screen fraction from section 4.
- **Contrast budget behind the character line.** Whatever sits behind the six
  character slots stays a band or two off the figures. Density is free; value
  proximity is not.

#### 10.1.1 The contrast budget

The constraint is **value, not space.** Characters are roughly half band 1 (2.1),
so a champion in front of a band 3 foliage mass reads cleanly, and the same
champion in front of a band 1 trunk becomes a silhouette inside a silhouette.

The midband may therefore be packed wall to wall, as long as the region behind
the character slots holds the mids and leaves band 1 to the bands that have no
figures in front of them — the foreground and the far skyline. That is a budget
the layout spends, checked in the grey-box step (4.3, 10.3.5) rather than
enforced by a rule the engine knows about.

The floor keeps its own spatial rule: the scatter holds a clear radius around
every character's feet (10.3.3).

**A background may carry a character's accent hue.** Accent identity is carried
by card borders, damage numbers, skill art and the map icon, and a character's
accent is a flat 15–20% mass at mid-to-high chroma against a stage that is dark by
construction (10.2). If a saturated mid-value mass lands directly behind a
champion's accent, that is a value collision to fix in the layout, not a reason to
restrict the palette.

### 10.2 Scene light — the mood dial

Each variant gets a **scene light color** — one per variant, not one per area,
since a jungle and a ruin under the same sickly teal-green read as the same place.
It is not a Role accent and never appears on a character's costume. It lives in
the sky field, the haze band between bands, and the tint of the floor plane.

| Area | Variant | Sky field | Ground / skyline |
|---|---|---|---|
| Reclaimed City | Jungle | sickly teal-green #2E5A50 | #0E1614 |
| Reclaimed City | Ruins | violet #3A2A52 | #120E1A |
| Clockwork Spire | Construction areas | TBD | TBD |
| Clockwork Spire | Mine slums | TBD | TBD |
| Pirate Coves | Rocky islands | cold teal #2C5F72 | #0E1418 |
| Pirate Coves | Shanty town | TBD, warm (10.6) | TBD |
| The Iron Ledger | Slums | cold slate blue #33414D | #10161B |
| The Iron Ledger | Inner city | TBD (10.6) | TBD |

**Characters carry saturated hue of their own** (3.5), so check each new variant
against a fielded team of three: a saturated garment main can collide with a scene
light in a way a beige one never did. The fix is the variant, not the character.

**A shared hue is not a collision; a shared value is.** The check runs on a
composite at target size, and it fails when a figure stops separating from what is
behind it — not when a jungle and a Role are both green (10.1.1).

### 10.3 Battle stages — the four bands

Every battle stage is a scene authored by hand, laying its elements out across
four bands. A band is a budget as much as a layer: content that belongs to one
band does not appear in another, which is what lets elements be reused across
stages within an area.

They draw in the order **Background, Floor, Midband, characters, Foreground**.
A midband element that *stands on the ground* — a trunk, a shrub, a ruin — needs
its base to cover the floor's far edge; drawing the floor after it would cut a hard
horizontal line across it. This is a draw-order note for standing elements only.
Hanging masses, canopy strips and anything else that does not reach the ground owe
nothing to the floor edge.

#### 10.3.1 Background

Sky, clouds, moon, sun, mountains, silhouettes of far-away things. Carries the
scene light's sky field (10.2) as one flat saturated field. Lowest detail of the
four bands, and the only band permitted to reduce below the full value ramp.

One plate per stage, drawn to the full 1280×720 frame. The camera does not scroll
(10.3.5), so the sky and the far masses are one asset.

> **Not yet written.** Value range allowed, and whether distant masses are
> silhouette-only.

#### 10.3.2 Midband

The visible surroundings of the combat: buildings, trees, foliage, rocks, walls,
waterfalls. This is the band that says which area the player is in, and the band
that carries the stage's density.

Assembled from keyed elements, placed one by one in the stage scene. The band may
run full width with no gap; what it owes is the contrast budget in 10.1. Because
that is a value judgement rather than a placement rule, it is judged on the
grey-box against the six character positions (10.3.5) and again on the first
composite.

**Density is cheapest from above and behind.** Elements that hang from the top
edge — vine falls, aerial root curtains, a canopy underside strip closing the top
of the frame — fill the stage without adding mass at character height, which is
the one place mass costs readability.

**Midband elements are generated one per image** (10.3.7), and their color policy
is their own (10.3.10) — the floor's quiet rule does not carry up.

> **Not yet written.** Detail budget for a midband element relative to a champion
> standing in front of it. The floor set is held deliberately quiet (10.3.9) and
> gives no guidance here.

#### 10.3.3 Floor

**The floor is a plane, 170 px of the 720 px frame**, not a strip and not a line,
and **a character's Y position within it is their depth.**

Everything about that is handled in the engine and **no art accounts for it.**
Scale by depth is applied on placement, so an element is authored once at one size
and drawn at whatever size its Y calls for; draw order within the band follows Y
for the same reason. The art's only obligation is to survive being placed at a
size it was not drawn at, which is 5.5's structural-detail test doing its usual
job.

Clutter must not compete with a character's silhouette for the same value.

The plane itself is one shader-driven surface. The clutter over it is not baked
in: it is scattered by the engine from a small element set, authored per stage as
scatter rules — an element's textures, its density, its scale and rotation jitter,
and the radius it holds clear around every character's feet. The scatter is seeded
per battle, so the same fight re-entered looks the same.

##### 10.3.3.1 Every element is an upright billboard

**Nothing generated for this band lies on the ground.** Every element is an
upright billboard in side elevation, cut flat along the bottom (10.3.7), and that
holds for the midband and foreground too.

The reason is the tool, not the camera: **a generator cannot be made to hold a
consistent foreshortening.** A puddle, a paving slab or a fallen leaf drawn to the
plane's angle has to match every other ground-lying element in the scene and match
it again at the next placement depth, and no phrasing enforces that. One decal at
the wrong angle breaks the plane for everything standing on it.

So the ground-lying reads that a jungle floor might want are not element art:

| Wanted | Where it goes |
|---|---|
| Mud pools, puddles, standing water, wet patches | Floor shader |
| Paving, tile, cracked ground, scorch marks, worn paths | Floor shader |
| Contact shadows under elements and characters | Engine, drawn (10.3.8) |
| Fungus rings, scattered leaf litter, root runs | Not used, or re-formed as something standing |

**The shader owns the plane; the element set owns what stands on it.**

Re-forming is usually available and usually better. A leaf lying flat becomes a
litter mound or a leaf on a standing stem; flat debris becomes a slab tipped up
or a broken stub; a fungus ring becomes a cluster growing up out of the ground.
Ask what the element is *for* before writing it off.

#### 10.3.4 Foreground

The last band before UI: vines, weather (rain, snow, fog, sun rays), and
occasional silhouettes intruding from the bottom edge — crates, bushes, trash,
similar. Foreground reads as pure band 1 by default, since anything with interior
detail here fights the characters.

**No foreground element crosses a character slot.** Silhouettes are placed by hand
along the bottom edge, clear of the character line. Weather is neither art nor
shader in this band: it is a particle scene, chosen per encounter rather than per
stage, and it plays in front of the silhouettes — which is what keeps an indoor
fight dry on a stage otherwise used outdoors.

> **Not yet written.** Maximum screen coverage so the fight stays readable.

#### 10.3.5 Layer spec

The battle camera does not scroll, so the bands have no parallax ratio and nothing
sits off-screen at rest. Every band is authored to the full 1280×720 frame. Camera
shake moves the whole stage as one, bands and characters together — a band that
lagged behind the others under shake would read as a seam.

A stage is laid out against the six character positions and judged there, which is
the grey-box step (4.3) for this section.

> **Not yet written.** Section 6 assumes a haze quad between bands, so state where
> the haze sits relative to the four.

#### 10.3.6 Element catalog and reuse

Each variant owns a catalog of elements per band, and its stages are laid out from
that catalog — two or three stages per variant, so an element is seen again across
them. Reuse is what the catalog is for: a stage earns its distinctness from its
layout and its background plate, not from elements nothing else uses.

Elements are keyed individually rather than cut from a generated plate, since a
stage places them one at a time and at its own scale.

> **Not yet written.** How many elements a variant needs before its stages stop
> reading as the same place, and the rule for what may be reused across the two
> variants inside an area.

#### 10.3.7 Authoring a stage element

10.3.1–10.3.4 say what a band contains. This says how a single keyed element is
generated. The findings are craft rather than biome, and apply to every band and
every variant.

**The general block.** Prepended to every element prompt, the way 8.6 works for
characters. The bracketed clauses are filled per element.

```
bold woodcut illustration with engraved structural linework and visible
gouge marks, thick black contour outline on the outer silhouette, flat color
fields, hard-edged shadows, no gradients, orthographic side elevation seen
straight on at eye level, no highlight edge anywhere, [DEPTH CLAUSE],
[DETAIL CLAUSE], hand-carved edge quality, [FRAMING CLAUSE], [SUBJECT],
[FRAMING TAIL]
```

The framing clause and tail depend on how many subjects go on one image:

| Element size | Framing clause | Framing tail |
|---|---|---|
| Small — floor clutter, anything knee height | *three separate [subjects] standing far apart in a row with empty background between them* | *each cut off flat and straight along the bottom edge* |
| Large — anything tall enough to crowd a sheet of three (most of the midband) | *one single [subject] shown whole and complete with clear empty space on all sides, nothing cut off by the edges of the image* | *cut off flat and straight along the bottom edge, the whole subject visible with headroom above and margin to both sides* |

A subject that is meant to leave the frame says so for that part only and asks for
margin everywhere else — a hanging cluster's stem *runs up and out through the
top edge of the image*, and a trunk is *cut off cleanly along a straight
horizontal break at the top* (10.6.1.3).

**Background.** Generate with Leonardo's transparency setting and leave the
background clause out entirely. The earlier approved prompts end in *isolated on a
plain flat solid white background*, which is what a generation without
transparency still needs; see *Key color* below.

**Flat fields need the engraved line, or the element reads as a comic.** Flat
fields and engraved linework are a pair; removing the carving removes the style.
Nothing in this guide should ever ask for one without the other.

**No highlight edge on environment elements.** The bone white upper-left rim that
separates a focal mass in an icon (12.6.4) reads as comic-book inking on small
scatter props, and against a black contour it is the strongest cartoon cue
available. The light direction is still upper left and still carried by which side
falls into shadow; it just gets no drawn rim. Bone white in this band is spent on
the midband's lit masses, if anywhere.

**The depth clause is per material class** (5.6) — layers for masses of parts,
facets for solids. It is the clause that stops an element reading as a wooden
cutout, and it is the clause to strengthen when one still does: push it to *three
distinct depth layers, the back layer almost lost in black* rather than adding
detail elsewhere.

**Grit is structural** (5.5). On stone that means fracture lines, chipped edges,
pocked hollows, gouge marks and parallel hatching along the shadow side. *Rough*,
*weathered* and *mossy-looking* return nothing. On a soft mass the opposite holds:
leave it flat and uncarved, and the contrast against all that cutting is what
makes the stone read as hard.

**Organic subjects are described loosely** (5.4). Counts belong to built objects —
a crate, a lantern, a ruin's ironwork — wherever they appear.

**An element of two materials takes both depth clauses**, each tied to its own
material — layers for the foliage, facets for the stone showing through it; facets
for a trunk, layers for the growth clinging to it. The carving follows the same
split: engraved detail on the solid, the soft mass flat and uncarved. If the solid
starts reading as holes punched in the soft mass, the facet clause is losing — push
the solid's own value contrast up a band rather than enlarging it.

**The head noun sets the proportion.** Whatever the subject clause names is what
gets drawn, and everything described after it becomes decoration on it. *Broken
stone wall segments* with growth added afterwards returns a clean ruin with a
little moss, and *heavily overgrown* does not move it, for the same reason
*moderate detail* fails (5.4). To flip the proportion, flip the noun: name the
dominant mass first and the other thing as what is inside it — *dense masses of
jungle growth, each swallowing the remains of a stone wall almost entirely*. State
the minor part by how much of it is left showing, counted if it is built, so it
does not vanish altogether.

**Give the minor part the one shape the major part cannot make.** A swallowed ruin
stays a ruin, rather than becoming another bush, because a straight edge or a right
angle breaks its outer silhouette, which foliage cannot fake. When a variant comes
back as pure foliage, strengthen the hard-edge clause rather than raising the count.

**Small elements: three variants per sheet, in one generation.** A floor element
is generated as three of its kind spaced far apart in a row, described as *each a
different kind* with one loose phrase per variant. One generation gives three
slices and a choice, and the three read as siblings because they came out of the
same pass. When the variants drift together and merge at the bases, *far apart* is
the phrase to strengthen.

**Large elements: one per image.** Three colossal trunks on one sheet leaves each a
narrow column, and the model crops their sides to make them fit. A narrow column
also has no room for anything living on the subject, so a trunk comes back as a
bare shaft. Variants of a large element are separate generations of one prompt,
with the variant's shape wording swapped between them.

**Ask for the whole subject, never for a filled frame.** *Filling the frame* reads
as an instruction to push the subject past the edges, and every bloom generated
with it came back cropped. The large-element framing above is what fixed it. If a
subject still crops, weaken the scale words next — *enormous*, *taller than a man*
push outward on their own, and an element's scale comes from placement in the
engine anyway (10.3.3). *That last step is untested.*

**Key color, when transparency is not used, is flat white.** The contour is ink
black and the fills are muted, so a saturated key fringes every edge it touches.
Where a pale element fringes against white, drop the element's front layer a band
rather than changing the key color. With the transparency setting (above) there is
no key to fringe against.

#### 10.3.8 Grounding is an engine problem

Elements are cut flat along the bottom, which leaves them sitting on the plane
with a visible seam. **The join is made in the engine and never baked into the
art**, by three means together:

- **A contact shadow** drawn between the floor plane and the element — a flat band
  1 shape with a hard edge, offset down-right to agree with the upper-left light,
  scaled per element. Drawn in engine rather than generated: it is a flat shape
  with no interior detail, it costs nothing to draw, and it can be tuned live.
- **Sinking** the element a few pixels below the plane's near edge so the surface
  covers the cut.
- **Scatter bias** — the floor set placed in front of other elements' bases, which
  is the scatter rules (10.3.3) with one added bias toward bases rather than away
  from them.

The contact shadow does a second job on a 170 px plane: it is the cue that says
*where in the band* an element is standing. Elements are billboards and carry no
perspective of their own (10.3.3.1), so the shadow and the Y position are the only
depth information the floor has.

#### 10.3.9 Color policy for the floor band

The floor is the band the player least needs to look at, and the one closest to
their eye. Both pull the same way: **keep it quiet.** Quiet is a contrast
instruction, not a saturation one.

The policy is 10.8.5's, applied at element scale: **mass is low saturation,
incident is wide range.** The bulk of an element — stalks, stone, blade mass, dry
matter — sits muted and low in contrast. Small parts of it — a cap, a bloom, a cut
face — may carry real chroma, and should, because they are small enough that the
plane stays calm. Different hues across the set, so no single one reads as a
Role's accent.

The check is the composite: a saturated shape low in the frame is doing the same
job a character's accent does. If a cluster pulls the eye off a champion standing
beside it, **drop that element a value band rather than desaturating it.**

#### 10.3.10 Color policy for the midband

The floor is kept quiet because it is the band least worth looking at. The midband
is the opposite: it is the band that says which area the player is in (10.3.2), so
it is **not** held to 10.3.9. A trunk authored under the floor's rule came back
grey-brown from edge to edge and read as dead wood, not a jungle tree.

**The mass is muted; the chroma lives on it.** The structural mass of an element —
bark, stone, the bulk of a foliage clump — stays in the variant's mass direction
(10.6.1.1 for Jungle) and is the element's value anchor. The color arrives as
things *growing on or out of* that mass: epiphytes in the crooks, bromeliads in the
bark hollows, small blooms scattered through the growth, the coloured underside of
a leaf. That puts chroma on the element without asking for more carving on its
mass, which the quantize step would not keep anyway.

A dedicated chroma element — a giant bloom — is the opposite case: the petals are
the subject and carry saturated color at full area, while the stalk and leaves
stay in the mass direction.

**Spread hues across the set.** Each dedicated chroma element takes a different
hue so the band shows range rather than one color repeated, and no single hue reads
as a Role's accent. Small incident color — the blooms on a trunk — may borrow from
those hues. Where a midband hue repeats one from the floor set, check the
composite: two same-hue shapes landing in the same part of the frame means one of
them moves.

**The value rule still binds.** Chroma does not buy value. An element big enough to
sit entirely behind a character slot keeps its mass at bands 2–3, with near-black
confined to recesses and shadow sides (10.1.1). When one comes back too dark, cut
the dark growth patches before touching the mass — they are the cheapest area of
band 1 on the element.

> **Not yet decided.** Which band carries the stage's loudest chroma — the giant
> blooms, the growth on the trunks or the ground mushrooms (19.3).

### 10.4 Overworld and navigation views

One or more per area (10.6), used to navigate by clicking points of interest.

#### 10.4.1 Camera and framing

> **Not yet written.** Decide vista versus high-above, and whether that is one
> convention for all areas or a choice per area. Needs the camera treatment,
> whether the view scrolls or fits one screen, and how it holds the
> light-from-upper-left rule when the ground plane is no longer vertical.

#### 10.4.2 Points of interest

> **Not yet written.** What a clickable point looks like on the plate, its states
> (locked, available, cleared, current), how it stays legible against dense
> terrain, and whether it shares a visual language with the Adventure node icons
> in 12.3.

#### 10.4.3 Legibility at overworld scale

> **Not yet written.** State what survives at this camera: the outline weight at
> region scale, how many value bands replace the four this class is exempt from
> (1.1), and how an area reads as itself when its midband vocabulary is not
> visible.

### 10.5 Hub screens

One per area (10.6). The hub holds four places: the gate out of town, the Armory,
the Adventurer's Guild and the shop (`Concept_Document.md` 3.6). The gate is shaped
by where the area leads — a road through a wall in the Jungle, a sea arch in the
Pirate Coves.

**A hub is one illustrated plate with clickable regions**, generated as its own
composition. Each place is a landmark on the plate; its own screen is a separate
image. The plate gives each place one recognisable shape and leaves its contents
to that image, so the two never contradict each other.

Exempt from section 4, non-negotiable 2, 5.6's dark recession and the quantize
step (1.1). The outline, hard-edged shadows, no gradients and engraved line still
bind.

#### 10.5.1 Mood — lit and lived in

A hub is home base, not a fight. It does not take the variant's scene light
(10.2), and since no champion stands in front of it, neither the contrast budget
(10.1.1) nor the white-plate problem (10.6) applies.

**One cool cast over the environment, warm light only from the places.** Day or
night both work: the Jungle is daylit, the Pirate Coves cave is blue night. Either
way the plate is lit, never bleak.

Lived in is shown by signs of occupation, not by people: patched awnings, lantern
strings, cooking smoke.

#### 10.5.2 Camera — inside the biome, beneath its ceiling

High inside the biome, just beneath its own ceiling, looking out across it. The
ceiling closes the top of the frame, the nearest masses are cropped by the side
edges, and an opening in the ceiling supplies the light shafts. Jungle: the canopy,
light through the leaves. Pirate Coves: the cave roof, moonlight through a jagged
opening.

State verticality as terrain — ravine, hills, cliffs, ridge — and as masses taller
than any building.

#### 10.5.3 Depth

Overlapping planes, **each flatter and paler than the one in front**, the most
distant only pale flat shapes. The near frame stays dark. This is 5.6 reversed:
dark recession made the plate bleak.

#### 10.5.4 Places

- **Spread across the depth and the heights** — valley floor, hilltop, cliff side,
  highest ridge, one side of the valley. Bunched places blend.
- **Each enclosed by a boundary of its own material** — palisade, ring of columns,
  balustrade, tower walls, outer wall with its gate. Distinct outlines are what make
  each read as a separate place.
- **Each lit by its own shaft of light or fire.** The light points the eye at it.
- **Each in a color of its own, used nowhere in the environment.** The environment
  stays in one hue family; amber, green, red-orange and gold split the Coves places.
- **Natural masses stay flat; the places carry the detail.** Rock and foliage take
  large flat masses with a few broad lines, and the heaviest engraving goes on the
  built places — 10.3.7's flat soft mass at plate scale.
- **Described as built** — straight planks, beams, cut stone, hard right angles,
  roofs, towers, pennants. The shape natural masses cannot make (10.3.7).
- **One landmark per place, contents minimal** (5.7).
- No figures, no creatures, so far (19.3).

#### 10.5.5 Approved prompts

Neither is yet composited at screen size or post-processed.

**Reclaimed City (Jungle).** Predates the color and flat-mass rules in 10.5.4 and
the gate-for-war-room change; worked without them, likely because pale limestone
against green separated the places on its own. Add them on the next revision.

```
bold woodcut illustration with engraved structural linework and visible gouge marks, thick black contour outline on every mass, flat color fields, hard-edged shadows, no gradients, seven value bands, warm daylight, a wide view from high in a giant jungle just beneath the canopy, looking out across a deep ravine valley of steep hills and cliffs, the canopy closing across the top of the frame, colossal jungle trees far taller than any building rising from the valley floor up out of the top of the frame, their nearest trunks cropped by the left and right edges, the ruins of a vast noble city scattered through the valley at many heights, tall broken towers and arches of pale warm limestone half swallowed by the jungle, depth built from overlapping planes each flatter and paler than the one in front, the most distant towering ruins and trees only pale flat shapes, the city lived in by scavengers: patched cloth awnings in ochre, rust red and teal, strings of lanterns along the walkways, smoke rising from cooking fires, five separate walled-off places spread far apart across the valley, each lit by its own shaft of sunlight or fire: on the valley floor below, a camp enclosed by a ring of sharpened wooden palisade around the roots of one giant ancient tree, with three tents and two large campfires; on a hilltop in the middle distance, a round rotunda enclosed by its own ring of standing columns, half its dome fallen in, a striped market awning inside; high on the side of a cliff, a broad flat stone balcony enclosed by a stone balustrade, jutting out over the ravine with a stone table and two burning braziers; on the highest ridge, the tallest ruined tower, its roof broken open, orange forge light glowing from its windows and a shaft of sunlight falling into it; at one side of the valley, one large arched stone gate in a broken outer wall with a road leading out into the jungle, the places joined by long winding wooden walkways, sagging rope bridges across the ravine and stairs cut into the cliffs, the jungle in deep saturated green with vivid blooms in coral red, violet and amber, broad hard-edged straight shafts of sunlight cutting down through the canopy as flat cut shapes, no figures, no creatures
```

Fixes, if a revision fails:

- **A place is lost in the distance:** move it forward, e.g. replace `on a hilltop
  in the middle distance` with `on a hilltop in the near middle ground`.
- **Too crowded:** replace `at one side of the valley, one large arched stone gate
  in a broken outer wall with a road leading out into the jungle` with `a road
  leading out through the edge of the frame into the jungle`.
- **Places blend into each other:** give each enclosure its own floor — packed earth,
  tiled floor, flagstones. *Untested.*

**Pirate Coves.** The working example of every rule in 10.5.4.

```
bold woodcut illustration with engraved structural linework and visible gouge marks, thick black contour outline on every mass, flat color fields, hard-edged shadows, no gradients, seven value bands, deep blue night, a wide view from high inside a colossal vertical sea cave just beneath its rocky roof, looking out and down across the cavern, the roof closing across the top of the frame with long stalactites hanging down from it, one jagged opening in the roof letting broad hard-edged shafts of pale blue moonlight fall straight down through the cave as flat cut shapes, sheer cliffs and rock pillars rising from dark blue water far below, the nearest rock walls cropped by the left and right edges, the rock held as large flat masses of cool slate blue and blue-black with only a few broad fracture lines, all the heaviest engraved detail on the built places, depth built from overlapping planes each flatter and paler blue than the one in front, the most distant cliffs only pale blue flat shapes, the cave lived in by pirates: strings of lanterns along the walkways, washing hung on ropes between ledges, small boats moored along the water, four separate walled-off places spread far apart across the cave at different heights, each built of straight planks, beams and cut stone with hard right angles standing out against the rough rock, each glowing in its own warm color: at the water's edge below, a ramshackle two-storey wooden tavern on stilts with a pitched plank roof, a crooked chimney and a hanging sign, enclosed by its own railed pier, every window and the pier lanterns glowing warm amber; halfway up one cliff, a market built into a side grotto, its mouth framed by a square timber gateway under a striped awning of red and cream sailcloth, stacked crates inside lit by vivid green lanterns; high on the upper cliffs, a forge on a rock ledge enclosed by a low cut-stone wall, a tall square stone chimney and a plank roof, red-orange forge fire and sparks spilling out of its open front; at the far end of the cave, one great natural sea arch opening onto the moonlit sea, closed by a heavy chained timber sea gate between two square wooden watchtowers flying long pennants, golden torches burning along the tops of both towers, a single ship moored inside it, the places joined by long precarious rope bridges, pulley lifts with hanging platforms and plank stairs, no figures, no creatures
```

- **Rock still competes:** replace `with only a few broad fracture lines` with `left
  flat and uncarved`.
- **Too dark to read:** replace `cool slate blue and blue-black` with `cool slate
  blue and steel blue`.

#### 10.5.6 Place screens

Each hub place opens its own 1280 × 720 screen, built around its UI. The shop is
the first: items from x420 rightward, currency and back buttons above y100.

- **UI regions are one flat middle-value field** with a few broad lines. Middle,
  not dark or pale: gear icons carry an ink black contour and a bone white edge
  (11.1), and a dark or pale field swallows one of them.
- **Camera at standing eye level.** Mood as 10.5.1, with warm light from a source
  in the scene.
- **The plate matches its landmark on the hub** (10.5) — the shop is the
  rotunda's striped awning, seen from inside.
- **Plate and figure are generated separately** and composited in the engine,
  because the tool cannot place to the pixel.

#### 10.5.7 Scene figures

A figure who belongs to a place rather than the roster is written in the plate's
rule set, not section 8: the plate's outline, value bands, muted hues and shadow
color, lit by the plate's light. No accent.

- **No counts or detail budget.** Load the figure with gear, described loosely
  and clustered near the face.
- **Close framing, facing the viewer.** A foreground prop between viewer and
  figure carries the crop.
- **Only one side may crop.** A prop leaves the frame only on the side the engine
  crops. On the visible side it ends in a complete corner with clear space beyond
  it.

**Reclaimed City shopkeeper.** Shown at the left of the shop screen, inside
x0–410, left edge at the screen edge.

```
bold woodcut illustration with engraved structural linework and visible gouge marks, thick black contour outline on every mass, flat color fields, hard-edged shadows, no gradients, seven value bands, seen straight on from standing eye level, a close waist-up view of a lean hard-bodied old shopkeeper in his early seventies in a scavenger market stall inside a ruined jungle rotunda, a stack of rough wooden crates in the near foreground between the viewer and him, the crate stack running out through the left edge of the image and ending on the right in one complete squared corner, its whole outer side edge visible, with clear empty space between that corner and the right edge of the image, the crate fronts cut off by the bottom edge, his body hidden below the waist by the crates, facing the viewer straight on and leaning in toward the viewer over the crates, one elbow planted on the crate top with his weight on it and that hand raised loosely near his jaw, his other forearm laid flat along the crate top, looking directly at the viewer with a dry appraising half-smile, a gaunt weathered face with a heavy brow and a hooked nose, a long scar across one cheek and a notch missing from one ear, white hair gathered into a short thick braid, a short squared white beard, a battered wide-brimmed palm-fibre hat pushed back on his head with a stub of pencil and a bright jungle feather tucked in its band, a long-sleeved shirt in muted dusky teal with the sleeves rolled to the elbow, forearms crossed with old scars and wrapped in frayed linen, a sleeveless woven palm-fibre vest in muted sand stuffed full: rolled scraps of parchment and a folded ledger poking out of its pockets, a brass jeweller's loupe hanging on a cord at his chest beside a heavy ring of mismatched old keys, small carved stone charms, a cracked wax seal and a little bronze bell strung together on knotted cords around his neck, a leather bandolier across his chest crowded with buttoned pouches, a sheathed knife hilt and two scuffed brass tags, a dented beetle-carapace pauldron strapped on one shoulder, several mismatched rings on his fingers, blotches of stains across his vest and shirt, a patch of a different weave sewn onto one sleeve, on the crate top in front of him a small brass coin scale and a scatter of coins, warm amber lantern light falling on him from the upper left as flat hard-edged lit shapes across his face, hat brim, shoulder and the crate tops, the side of him away from the light falling into the same dark dusky teal shadow as the stall around him, his clothing in the same muted hues as the stall, held as large flat fields with a few broad fold lines, the heaviest carving on his face and the clutter at his chest, his hat near the top of the image with a little space above it, isolated on a plain flat background of one uniform color
```

- **Comes back full body:** replace `a close waist-up view` with `a close
  head-and-shoulders and chest view, cropped at the waist`.
- **Cut on the right:** replace `his hat near the top of the image with a little
  space above it` with `his hat near the top of the image with a little space
  above it, his whole figure clear of the right edge of the image with empty
  space beside him`.

### 10.6 Area catalog

Four areas are planned. Each has **two variants**, one hub (10.5), at least one
overview screen (10.4), and its own element catalog per battle band (10.3.6). Each
variant owes two or three battle stages (10.3) laid out from that catalog.
Variants are as distinct from each other as two areas would be, so treat a
variant, not an area, as the unit of work. Each also owes Adventure an element set
(10.7).

| Area | Variant A | Variant B |
|---|---|---|
| Reclaimed City | Jungle | Ruins |
| Clockwork Spire | Mechanical construction areas | Oily ad-hoc slums in mines |
| Pirate Coves | Rocky islands, harsh ocean presence | Candle-lit moist and mouldy shanty town, wood and sailcloth |
| The Iron Ledger | Run-down slums of a massive city | White glistering inner city |

**The Iron Ledger's inner city is the hardest asset in the plan.** White
glistering is a light-dominant environment, and section 2 gives band 1 roughly
half of every figure, so a champion in front of a white plate is a black cutout.
Either the inner city takes a treatment that keeps large committed darks in the
midband, or the character rules bend for that one variant — the same trade the
Jester takes in 2.2. Decide it deliberately rather than discovering it in a
composite.

**Pirate Coves variant B is the only candle-lit interior in the set**, which means
a warm scene light and a light source that is not upper-left at region scale.
Section 4's light rule holds for the assets themselves; as the only warm entry in
the 10.2 table it carries the contrast against the other seven on its own.

#### 10.6.1 Reclaimed City

**Variant A — Jungle.** Scene light (10.2): sky field sickly teal-green `#2E5A50`,
ground and skyline `#0E1614`. The intended read is a semi-dark dense jungle — very
tall trees, thick bushes, vines hanging everywhere, vibrant flowers.

**Foliage color direction.** The foliage *mass* is desaturated blue-green and
teal-green; mid-chroma yellow-green is kept out of large areas, where it flips the
biome from dark jungle to daylit. Chroma is carried by the flowers, blooms and
fungus caps, spread across several hues so no single one reads as a Role's
identity color (10.3.9).

**Variant B — Ruins.** Scene light: violet `#3A2A52` / `#120E1A`. No catalog yet.
The ruin masses in the Jungle background were planned to carry straight over, and
so were the swallowed ruin fragments in the midband. The fragments as approved are
now mostly jungle growth with stone showing through (10.6.1.3), so whether they
still belong in Ruins is open (19.3). This is the first concrete case for the
cross-variant reuse question in 10.3.6.

##### 10.6.1.1 Jungle band vocabulary

Status is per band. The floor set and the first midband set are generated and
approved; the rest is planned but not yet generated.

**Background** — one plate per stage, 2–3 stages. *Planned.*

Flat teal-green sky field with no gradient; one bone white moon disc, hard edged,
upper left, partly occluded by the far canopy; three or four hard-edged straight
shafts cutting down through the canopy, each a flat fill a band up from the sky,
stated as cut shapes rather than as glow; a far canopy skyline of colossal trunks
and crowns in pure silhouette, crowns leaving the top of the frame; two or three
far ruin masses in silhouette — a stepped temple shoulder, a leaning column, a
carved stone head half-swallowed; one vertical ravine or waterfall notch breaking
the skyline.

**Midband** — keyed elements, one per image (10.3.7).

*Approved*, two slices kept of each; example prompts in 10.6.1.3:

- **Swallowed ruin fragments** — a swallowed wall and a swallowed column: jungle
  growth with the ruin nearly hidden inside it, a hard stone edge breaking the
  silhouette (10.3.7).
- **Buttress-root colossi** — trunk sections cut off above head height, crown
  unseen, carrying epiphytes, bromeliads and small blooms (10.3.10). Three shape
  variants: straight, tapering, hollowed at the base.
- **Giant blooms** — trumpet bloom on a tall stalk (coral red), ground-level
  cabbage bloom (violet), hanging pod-flower cluster (amber orange).
- **Bushes** — broad-leaf clump and spiked palm crown, the two outline languages
  furthest apart.

*Planned, not generated:*

- A leaning trunk and a dead snag pierced with holes.
- Further bush masses, each with its own outline language — fern fan, low tangled
  briar, tall reed clump, broad low mound are candidates. Outline variety is what
  stops several bushes reading as one bush.
- Hanging masses — aerial root curtains and vine falls at different lengths and
  densities, the band's main density tool (10.3.2).
- A canopy underside strip, foliage intruding down across the full frame width,
  which closes the top of the stage.
- Fungus shelf clusters sized to attach to a trunk.
- A low stepped plinth, the third ruin fragment. Its first prompt predates the
  swallowed-ruin finding (10.3.7) and has to be rewritten the same way before it is
  generated.


**Floor** — three elements, three variants each. **Approved**, prompts in
10.6.1.2. Grass tufts, mossed rocks, ground mushrooms. Weather is not in the
catalog: it is a particle
scene chosen per encounter (10.3.4) — drifting spore motes, light rain through the
shafts, falling leaves, low drifting mist.

**Foreground** — ~7 elements, pure band 1. *Planned.*

One full-height cropped trunk at a side edge, which is the cheapest depth in the
stage; three split-leaf clusters intruding from the bottom corners with distinct
outlines; one fern fan, bottom left; one buttress root arc, bottom right; two thin
vine strands crossing the top edge only; one drooping bloom chosen for a shape
that still reads when filled black.

##### 10.6.1.2 Approved floor prompts

New floor elements for any variant are judged side by side against these at target
size. All three take the general block in 10.3.7 expanded in full.

**Grass tufts (3 variants)**

```
bold woodcut illustration, thick black contour outline on the outer
silhouette, flat color fields, hard-edged shadows, no gradients, orthographic
side elevation seen straight on at eye level, no highlight edge anywhere,
depth built from overlapping layers of blades at different values, the
nearest blades lightest and each layer behind them a full value band darker
receding into near-black, hand-carved edge quality, all in desaturated dark
blue-green, three separate clumps of wild jungle grass standing far apart in
a row with empty background between them, each a different shape: a tall
narrow upright clump with blades shooting up and crossing over one another
at uneven angles, a broad low spray wider than it is tall splaying out
loosely to both sides and sagging at the outer tips, and a ragged clump
tallest at one side and falling away to the other with several blades bent
and drooping over, each clump cut off flat and straight along the bottom
edge, isolated on a plain flat solid white background
```

Generated before the engraved-linework finding and before the color policy, and
approved as it stands. Regenerate with the linework clause if the tufts read flat
beside a carved rock once the midband is in.

**Mossed rocks (3 variants)**

```
bold woodcut illustration with engraved structural linework and visible
gouge marks cut into the stone, thick black contour outline on the outer
silhouette, flat color fields, hard-edged shadows, no gradients, orthographic
side elevation seen straight on at eye level, no highlight edge anywhere,
depth built from the stone breaking into facets at different values, one
side of each rock falling away into near-black, the stone carrying heavy
engraved detail through fracture lines, chipped edges, pocked hollows and
parallel hatching along its shadow side, hand-carved edge quality, three
separate mossed rocks standing far apart in a row with empty background
between them, each a different shape: a broad low boulder much wider than it
is tall, worn and rounded with its stone cracked unevenly, a narrower
upright wedge leaning to one side with harder angular breaks, and a squat
split rock broken open down its middle with the halves settled apart, all in
dull grey-green stone, a thick uneven cap of dark moss sitting over the top
of each and spilling raggedly down one side, the moss as one flat mass with
a torn lower edge and no interior detail, each rock cut off flat and
straight along the bottom edge, isolated on a plain flat solid white
background
```

The moss is deliberately the one uncarved mass in the prompt. If it stops reading
as moss and starts reading as a dark patch of the rock, the phrase to strengthen
is the torn lower edge — that hard ragged boundary is what says a soft thing
growing over a hard one. **Cut order:** hatching, then pocked hollows, then
chipped edges; the fracture lines and the moss edge are never cut.

**Ground mushrooms (3 variants)**

```
bold woodcut illustration with engraved structural linework and visible
gouge marks, thick black contour outline on the outer silhouette, flat color
fields, hard-edged shadows, no gradients, orthographic side elevation seen
straight on at eye level, no highlight edge anywhere, depth built from the
caps and stalks overlapping each other at different values, the nearest
lightest and those behind falling away into near-black, engraved detail
through the gill lines beneath the caps and the fibres running down the
stalks, hand-carved edge quality, three separate clusters of strange jungle
mushrooms growing up out of the ground, standing far apart in a row with
empty background between them, none taller than a man's knee, each cluster a
different kind: one a huddle of squat heavy mushrooms with thick stalks and
broad caps sagging and split at their rims, one a tall slender bunch whose
caps are stacked in several tiers up each stalk like narrow pagodas, and one
a low spread of small bulbous mushrooms with caps curling upward at the
edges into shallow cups, the stalks in muted damp earth tones, the caps in
rich saturated colour each cluster a different hue, deep coral red, vivid
amber orange and bright violet, their undersides dropping into deep shadow
of the same hue, each cluster cut off flat and straight along the bottom
edge, isolated on a plain flat solid white background
```

Invented forms are permitted here and the tiered variant is one — but the
weirdness stays in silhouette and structure. This is the element
that carries the set's chroma (10.3.9); watch it against a fielded team before the
set is locked.

##### 10.6.1.3 Midband example prompts

Three working examples from the approved midband set, one per finding they
demonstrate: the swallowed wall for the head-noun rule and mixed materials, the
trunk for midband color (10.3.10), and the trumpet bloom for whole-subject framing
(10.3.7). They are examples, not the full record. Each ends in the white-background
clause; generated with transparency, that clause is left off and nothing else
changes.

**Swallowed wall (3 variants)**

```
bold woodcut illustration with engraved structural linework and visible gouge
marks, thick black contour outline on the outer silhouette, flat color fields,
hard-edged shadows, no gradients, orthographic side elevation seen straight on
at eye level, no highlight edge anywhere, depth built from overlapping layers
of foliage at different values, the nearest leaves lightest and each layer
behind them a full value band darker receding into near-black, and from the
stone that shows through breaking into facets at different values with one
side falling away into near-black, the exposed stone carrying heavy engraved
detail through fracture lines, chipped edges and parallel hatching along its
shadow side while the growth stays flat and uncarved, hand-carved edge
quality, three separate dense masses of jungle growth standing far apart in a
row with empty background between them, each swallowing the remains of a stone
wall almost entirely, the growth piled thick over and across the stone and
spilling loosely down both sides and sagging at the outer edges, only a few
patches of bare masonry left visible anywhere on each, each mass a different
shape: a tall mass with one straight vertical corner of stone standing clear
of the foliage at the top and three exposed blocks below it, a broad low mound
with one long straight course of stone running horizontally out of the growth
at one side and two chipped blocks showing near the base, and a leaning mass
with a single hard square opening cut through the foliage where a window
survives and four blocks framing it, the straight stone edges cutting hard
across the ragged outline of the growth, the growth in desaturated dark
blue-green and the exposed stone in dull cool grey, each mass cut off flat and
straight along the bottom edge, isolated on a plain flat solid white
background
```

**Buttress-root colossus**

```
bold woodcut illustration with engraved structural linework and visible gouge
marks cut into the bark, thick black contour outline on the outer silhouette,
flat color fields, hard-edged shadows, no gradients, orthographic side
elevation seen straight on at eye level, no highlight edge anywhere, depth
built from the trunk and its buttress fins breaking into facets at different
values, the forward-facing faces lightest and the recesses between the fins
falling away into near-black, and from the growth clinging to it built as
overlapping layers at different values, the nearest leaves lightest and each
layer behind a full value band darker into near-black, the bark carrying heavy
engraved detail through deep vertical fissures, ridged ropes of bark, knots
and healed scars and parallel hatching along its shadow side while the growth
stays flat and uncarved, hand-carved edge quality, one single colossal jungle
tree trunk filling the frame, far thicker than a man, cut off cleanly along a
straight horizontal break at the top well above head height so the crown is
unseen, standing straight and rising from a spread of towering buttress roots
that flare out wide at the base and arch down to the ground, their fins
spreading evenly and readable on both sides, the root edges wandering rather
than running straight, the bark in muted warm brown, the trunk carrying a
whole hanging garden of life growing on it: broad clumps of dark blue-green
epiphytes wedged in the crooks where the fins meet the trunk, spiky rosettes
of teal-green bromeliads sitting in the bark hollows further up, long strands
of trailing growth hanging loosely down from them and swaying away from the
trunk, a few shelf fungi stepping out from the shadow side, and small vivid
blooms scattered among the growth in deep coral red and bright violet, their
undersides dropping into deep shadow of the same hue, the whole trunk cut off
flat and straight along the bottom edge, isolated on a plain flat solid white
background
```

**Trumpet bloom on a tall stalk**

```
bold woodcut illustration with engraved structural linework and visible gouge
marks, thick black contour outline on the outer silhouette, flat color fields,
hard-edged shadows, no gradients, orthographic side elevation seen straight on
at eye level, no highlight edge anywhere, depth built from overlapping layers
of petals and leaves at different values, the nearest lightest and each layer
behind a full value band darker receding into near-black, engraved detail
through the veins running down the petal throats and the ribs along the stalk
and leaves, hand-carved edge quality, one single enormous jungle flower shown
whole and complete with clear empty space on all sides, nothing cut off by the
edges of the image, taller than a man, a long thick stalk rising and bending
over under the weight of the bloom at its top, the bloom a deep trumpet
opening toward the viewer and slightly to one side, its mouth wide and its
petal edges curling back and splitting unevenly, the throat of the trumpet
dropping away into deep shadow of its own hue, a few heavy leaves sagging
outward low on the stalk, the petals in rich saturated deep coral red, the
stalk and leaves in desaturated dark blue-green, cut off flat and straight
along the bottom edge, the whole subject visible with headroom above and
margin to both sides, isolated on a plain flat solid white background
```


#### 10.6.2 Clockwork Spire

> **Not yet written.** Per variant: scene light, band vocabulary, approved plates.
> No scene light assigned yet at all (10.2).

#### 10.6.3 Pirate Coves

> **Not yet written.** Per variant: scene light, band vocabulary, approved plates.

#### 10.6.4 The Iron Ledger

> **Not yet written.** Per variant: scene light, band vocabulary, approved plates.
> Resolve the white-plate problem in 10.6 before generating.

**Faction palette, stated so far.** Bone white & ivory parchment belong to the Iron Ledger; green does not. The Ledger is wealthy, and
its made things carry style and ornament as well as function — stained glass in
iron tracery, fluting, scalloped hems. Established on the Warlord (8.7.4); binds
Ledger characters, and is the starting point for the stages when they are written.

### 10.7 Adventure — the derived overview

Adventure is reached from each of the four hubs, and a run starts in one of that
area's two variants (10.6). Every variant therefore owes Adventure an element set,
and **eight sets are in scope.** The screen where the player chooses the variant is
a selection panel pair (10.8).

It is a third camera case rather than a third kind of environment. Like an
overview (10.4) it shows a region the player clicks through, but it is not a
finished plate: the map is **composed at runtime from many small elements**, which
makes it the only environment in the game whose layout is decided by code rather
than by hand — a battle stage scatters only its floor clutter (10.3.3). That
inverts the usual acceptance route: a single element can pass every check in
section 7 and the assembled map still fail.

#### 10.7.1 Element set requirements

**Surface textures** — roads, paving, any ground drawn as a fill rather than
placed as an element — are generated looking straight down. A straight-down view
has no foreshortening to hold, so 10.3.3.1 does not bind them, and one texture
can serve both the map and the battle floor shader.

**Tiling comes from the prompt;** the locked model has no tiling option. Tested
once (Ruins brick road), tiled first time:

- The pattern runs off all four sides of the image, with no border or edge.
- Evenly lit; light direction is carried by each unit's lower-right shadow edge,
  never by shading across the surface.
- Wear spread evenly with no single large feature — one distinctive mark makes
  the repeat legible.
- Built units counted (rows per image), which also sets the tile's scale (5.4).
- A directional pattern points along the x-axis, which `Line2D` tiles along.

Check seams with a 50% wrap-around offset; fix by hand, since blend filters leave
gradients.

**Ruins brick road**

```
bold woodcut illustration with engraved structural linework and visible gouge
marks cut into the stone, flat color fields, hard-edged shadows, no gradients,
all held to four values, seamless tileable texture seen from directly above
looking straight down, orthographic with no perspective and no horizon, evenly
lit across the whole image, no highlight edge anywhere, an endless old brick
road surface filling the entire image edge to edge with the pattern running off
all four sides, rectangular paving bricks each twice as long as it is wide, laid
in a chevron pattern, the bricks meeting at a sharp point to form rows of nested
V shapes all pointing to the right, seven rows of V shapes from top to bottom of
the image, every brick bordered by a thick mortar joint in aubergine-black,
depth built from each brick's flat face sitting a full value band above its
lower right edge, which drops into a thin hard shadow, the stone carrying
engraved detail through chipped corners, short fracture lines and parallel
hatching along the shadow edges, the bricks slightly uneven in size and worn
round at the edges, the wear spread evenly across the whole surface with no
single large crack or feature, the bricks in a loose random mix of cool slate
grey, dusty grey-violet and pale weathered beige sandstone, low contrast between
neighbouring bricks, thin wisps of dark moss pushing up through the joints here
and there
```

> **Not yet written.** The rest of what runtime composition demands that a plate
> does not: how many variations of each element are needed before repetition is
> legible, how density and placement are
> driven, and how the outline weight survives elements being placed at differing
> scales next to each other. The catalog is per variant and derives from that
> variant's band vocabulary (10.3.6) rather than being drawn fresh.

#### 10.7.2 Map furniture

Node icons are 12.3.

> **Not yet written.** Path connectors and node states. Needs the same states as
> 10.4.2 and should share their answer.

#### 10.7.3 Composition acceptance

> **Not yet written.** Several generated maps viewed at target size, judged for
> repetition, for whether the variant is still recognisable once elements are
> scattered rather than composed by hand, and for whether nodes stay findable
> against a dense field.

#### 10.7.4 Scene light for Adventure

A run keeps the scene light of the variant it starts in (10.2). Adventure has no
light of its own: an expedition reads as a journey through that variant, and the
eight element sets stay eight places.

---
### 10.8 Selection panels — the third environment class

Battle stages (10.3) are inhabited. Overworld views (10.4) are navigated.
**Selection panels are looked into and not entered** — they are the plate a player
chooses a place *from*, and their job is to make that place worth choosing.

The first pair is the Adventure biome selector (`Concept_Document.md` 5.1): two
panels, each covering half the screen, one per variant of the area the run starts
in. Eight panels are in scope, for the same reason eight Adventure element sets
are (10.7).

A panel is a **window at standing height**, framed as if the party has stopped on
the path and is looking in. That framing is the whole class — everything below
follows from it.

Exempt from section 4 entirely, from non-negotiable 2, and from the quantize step
(1.1). A panel may take its key light from a source inside the scene, so long as
the source is visible or its opening is, so the light reads as belonging to the
place. What still binds: hard-edged shadows, no gradients, committed dark mass,
structural detail over texture (5.5), and no figures or creatures.

#### 10.8.1 Composition

- **State the entry side.** The path or threshold enters from a named edge —
  right, left, or underfoot — rather than being centered. A centered path reads as
  a poster; an offset one reads as somewhere you are standing.
- **The way in ends before the frame does.** The path bends out of sight into
  darkness; the interior stops at the second column. This is the single most
  load-bearing rule in the section. A panel that shows you the whole place has
  nothing left to offer the player who picks it.
- **Crop the scale out of frame.** Nearest masses cut by both side edges, the
  canopy or facade leaving the top edge unseen. Grandeur comes from what does not
  fit.
- **Vertical relief.** Trail rising and falling, stairs, a ravine, a drop. A flat
  ground plane costs the panel most of its scale even when everything else is
  right.
- **Tall vertical composition**, roughly half of the target screen. The inner edge
  meets the other panel, so weight the composition toward the outer edge and leave
  a dark mass low in frame for the label.
- The two panels of a pair are judged **side by side at target size**, never
  individually. They must read as two different places and as one screen.

#### 10.8.2 Value bands at plate scale

Four bands is a character and icon rule. It exists so eight material fills read as
a flat woodcut at 300 px, and a panel has neither eight fills nor that size.

**Panels state six to eight bands.** Approved: six for Jungle, eight for Magic
Ruins. Below six the depth planes collapse into each other; above eight the model
starts shading within a hue and the woodcut read is gone.

#### 10.8.3 Depth

Five overlapping flat planes, each darker than the one in front, receding into
black — 5.6 at plate scale, including the furthest-plane phrasing.

#### 10.8.4 Saturation by role

The panel palette splits by what a thing is doing, not by material:

- **Mass is low saturation.** Trunks, canopy, masonry, roots — the bulk of the
  frame, held subdued so it can carry the value structure.
- **Incident is wide-range.** Blooms, water, fungus, flame, spilled light — a
  small share of the area, permitted full chroma.

This is the 3.5 lever restated for environments. It also keeps 10.1's no-accent
rule intact: the saturated incidents are scattered and multi-hued, so none of them
reads as a character accent.

Scene light (10.2) still sets the panel's cast, but at panel scale it is one hue
among a range rather than a flat field.

#### 10.8.5 Approved prompts

The two were built differently and the divergence is unresolved — see 10.8.6.

**Jungle (Reclaimed City)**

```
A bold woodcut illustration of a colossal jungle, hard-edged shadows, six color value
bands, a wide dirt path entering from the right side and winding away
between cathedral-scale trees that twist and turn with buttress roots arching over it, the path
bending out of sight into the darkness on the left side of the screen, the nearest trunks cropped by both frame edges, canopy
leaving the top of the frame unseen, massive fantasy blooms, the trail going up and down, fungi growing on roots, a distant mossy stone shape almost completely fading into the black of the deep jungle, no figures, no creatures. Each layer quickly growing darker, fading into the black of the jungle. A large ravine splitting along the path, water falling down into the deep abyss. Trees in a subdued low saturated green, while flowers and water hold a wide color range
```

**Magic Ruins (Reclaimed City)**

```
bold woodcut illustration of a vast ruined stone temple, hard-edged shadows, eight value
bands, an enormous carved doorway viewed from a side angle three stories tall filling
the center with warm amber candlelight spilling out as flat hard-edged
shapes, forty small candle flames as bone white dots receding between two
rows of broken columns, the facade cropped by the top of the frame so its
height is unseen, five overlapping depth planes, colossal jungle roots cracking the
masonry in eight heavy coils, twenty relief carvings cut as large simple
shapes, a toppled statue half-buried in ferns, aubergine-black, cold violet,
moss green, teal, amber and rust all held to four values, tall vertical
composition, no figures, no creatures
```

#### 10.8.6 Open items for this class

- **The two panels use different palette methods.** Ruins names six hues
  explicitly and closes with *all held to four values*; Jungle names no hues and
  instead states the saturation split of 10.8.4. Both worked. Before the next six
  panels, generate one variant each way for the same place and decide which is the
  house method, because eight panels built two ways will not read as a set.
- **Ruins asks for eight bands and then for four values in the same prompt.** The
  contradiction may be doing real work — the first clause buying interior
  modelling, the second holding the palette — or it may be inert. Test by removing
  the tail clause alone.
- **Counts are used heavily in Ruins** (forty flames, eight coils, twenty
  carvings) **and almost not at all in Jungle.** Decide which is the house method
  at panel scale.
- Scene light hexes in 10.2 were specified for flat sky fields and no panel uses
  them as such. Decide whether the table now means "the panel's dominant cast" or
  stays a battle-stage spec with panels reading from it loosely.
- Remaining six panels unbuilt. Clockwork Spire and Iron Ledger inner city have no
  scene light assigned at all (10.2), and the inner city's white-plate problem
  (10.6) hits a panel harder than a stage, since a panel is mostly dark mass by
  construction.

---

## 11. Items, gear and reagents

Gear is shown as an icon in an inventory cell, and that icon is the only item art
(12.7). The rules below were established on seven Relics across all three slots
(11.6) and six standard items (11.7).

### 11.1 Gear icons — shared conventions

**100 × 120 px, portrait, inventory cell only.** Judge every candidate at exactly
that size, in a mocked inventory row beside an existing item.

The class is the engraved icon of 12.6 at a larger size: engraved structural
linework over four values, detail tiered and counted. The extra room over a 40 px
passive is spent on more counted groups and on pierced openings, which read as
silhouette where lines alone blur.

- **Diagonal from lower right to upper left.** The object's working end points to
  the upper left; any handle or shaft runs out through the lower right. Light
  stays upper left (4.1), so the working end sits in the lit corner.
- **Crop to the distinguishing part.** A long weapon shows its head, and only the
  handle end leaves the frame, stated for that part alone with margin everywhere
  else (10.3.7). A small or compact object is shown whole.
- **A whole object comes back small.** Crop the output in from the right and
  bottom edges afterwards rather than asking for a filled frame (10.3.7).
- **Three levels of detail** as 12.6.2: a focal region with the heaviest
  engraving, moderate on the main masses, light on the handle or strap. Every group
  counted, a cut order recorded with the prompt.
- **Materials named per part** — blued iron, dull bronze, bark-brown wood,
  oxblood leather. No shared-slot system and no tinted band 1, as in 12.1.
- **One broad bone white edge** along the upper rim of the main mass (12.6.3).
- **No Role accent.** Gear is not owned by a Role, so no 8.9 hex appears on it.
- **White key background** — the current model has no transparency setting (18).
- **Prompt describes the object only** — no mechanic, name or lore (5.7). The
  design notes carry why the object looks as it does.

### 11.2 Weapons, off-hands and boots

- **Weapons:** the head or blade, cropped (11.1).
- **Off-hands:** usually small enough to show whole, tilted on the 11.1 diagonal.
- **Boots:** always a pair, unless the item is not footwear. The near boot stands
  in front, the far boot offset toward the upper left and partly hidden; detail
  goes on the near boot only, so the pair does not double the busyness.

**Choose the item type before the concept, and spread it across the set.** Left
open, the concept defaults to a knife: two of the first three weapons came back as
one, and a knife in the Off-Hand slot reads as a weapon. The folllowing list is not complete but examples, other types are welcome too.

- **Weapons:** swords, maces, flails, spears, axes, halberds, staffs, wands,
  magical tools, worked horn or bone.
- **Off-hands:** spell-book, buckler, tower shield, lantern, totem, vial, prayer
  beads, rope, machine gear, root shield.

**A shield needs a shape only a shield takes.** A round disc facing the viewer
reads as a coin, medallion or seal. Turn it three-quarter so its thickness and
straps show, and prefer a heater, kite or tower outline.

No slot needs its own silhouette convention: the six standard items of 11.7 each
read as their slot without one.

### 11.3 Reagents

Reagents are objects, drawn as gear icons (11.1): same cell, diagonal, tiered and
counted detail, one broad bone white edge, no Role accent. What differs is below.

- **A remnant of the God of Magic's era.** A trinket, tablet, seal, chime, idol,
  key or marker dug out of a ruin (`Concept_Document.md` 3.3.3). Never a powder,
  potion, herb or spice. The Alchemist's brews are the one exception and are not
  yet designed.
- **One image per reagent.** Rarity is an engine background behind the icon,
  never a variant of the art.
- **One element from outside reality** (8.1), derived from the effect and visible
  in the still image. A Relic's ornate finish (11.6) is not required.
- **One saturated material**, on the strange element. Spread the hue across the
  catalog, as for Relics.
- **Vary the material across the set.** Stone, clay, iron, bronze, crystal, wood,
  parchment, glass, wax, glazed ceramic, cord. Three of the first five came back
  stone before this rule existed.
- **Vary the kind of strangeness too.** A figure leaving its object, material
  peeling or bending, parts floating free, impossible balance. Three reagents in a
  row with parts held by nothing read as one trick.
- **Smooth materials come back flat.** Crystal and polished stone invite plain
  planes. Ask for each facet at a different value, carve glyphs into the faces, and
  give the moderate and light tiers objects to carry: a band, a cord, a token.

| Reagent | Material | Strange element | Saturated |
|---|---|---|---|
| Mending Icon | soapstone | figure stepped out of its panel | coral |
| Absolving Tablet | fired clay | inlaid script peeling out of its grooves | cerulean |
| Thief's Regret | iron | key bit crumbling into drifting chips | lime |
| Unbinding Shard | slate | chain cut clean at the shard's edge, halves floating | magenta |
| Second Wind Chime | bronze | chime plate spreading into lifting feathers | turquoise |
| Pilgrim's Waystone | crystal | cairn stepping out past any balance | citrine |

#### 11.3.1 Approved prompts

At most three. Adding one means removing another's prompt.

**Mending Icon.** The icon's figure has left it to mend you; the empty panel is
what is left once it is spent.

```
bold woodcut icon with engraved structural linework, very thick black contour outline on the outer silhouette, hard-edged shadows, four values, hand-carved edge quality with visible gouge marks, a small ancient hinged stone icon of three panels shown whole and opened, tilted on a diagonal with its top leaning toward the upper left, the two side wings angled toward the viewer on bronze hinges, the central panel taller than the wings and rising to a rounded arch, a figure-shaped opening cut cleanly through the central panel in the exact outline of a standing robed figure with both arms held open, empty space showing through the opening, in front of the central panel a small carved statuette of that same robed figure with both arms held open, the same outline as the opening, stepping forward and down off the panel's lower ledge toward the lower right with one foot still resting on the ledge, three levels of detail: the opening and the statuette carry the heaviest engraved detail and read as the focal point, through the sharp cut edges of the opening and the robe folds and open hands of the statuette; the central panel and the arch carry moderate engraved detail through a border band of seven repeated spiral motifs around the arch and parallel hatching lines across the shadow side of the panel; the side wings carry light detail through three rows of carved angular script on each wing, all marks bold and structural, the panels in dull grey-green soapstone falling into ink black shadow on their lower right, the hinges in warm dull bronze, the statuette in flat saturated coral, one broad bone white edge along the upper rim of the arch, light from the upper left, the whole icon visible with margin on all sides
```

**Cut order:** hatching, script rows to two, spirals to five. The opening and the
statuette are never cut.

**Thief's Regret.** A key that ruins whatever it opens. A heftier, bulkier
version was tried and the slimmer original kept.

```
bold woodcut icon with engraved structural linework, very thick black contour outline on the outer silhouette, hard-edged shadows, four values, hand-carved edge quality with visible gouge marks, a single ancient ornate key shown whole on a diagonal, the bit at the upper left and the bow at the lower right, the bow a heavy pierced ring of four rounded lobes around a four-pointed opening, the shank long and straight with two raised collars, the bit at the far end crumbling apart: its first tooth broken down to a jagged stub, its second tooth cracked through and splitting away from the shank, its third tooth still whole, six small angular chips breaking off the bit and drifting away from it toward the upper left, the nearest chip almost touching the bit and each following chip further away and smaller, every broken face of the bit and every chip in flat saturated lime green, the rest of the key in dark iron, three levels of detail: the crumbling bit and its chips carry the heaviest engraved detail and read as the focal point, through the jagged fracture edges, the crack splitting the second tooth and the hard angular facets of each chip; the bow carries moderate engraved detail through a border band of eight repeated notched motifs around its lobes and parallel hatching lines across its shadow side; the shank carries light detail through its two collars alone, all marks bold and structural, the key in dark blued iron falling into ink black shadow on its lower right, one broad bone white edge along the upper rim of the bow, light from the upper left, the whole key and its drifting chips visible with margin on all sides
```

**Cut order:** hatching, bow motifs to five, chips to four. The stub, the cracked
tooth and the lime faces are never cut.

**Pilgrim's Waystone.** The working example of a smooth material given enough
carving to read.

```
bold woodcut icon with heavy engraved structural linework deeply cut into every surface, very thick black contour outline on the outer silhouette, hard-edged shadows, four values, hand-carved edge quality with visible gouge marks, a single small ancient trail cairn of five stacked crystal stones shown whole, each stone a chunk of clouded crystal broken into hard flat facets, each facet a different value so every stone reads as cut and solid, the stack stepping forward along a diagonal from the lower right toward the upper left: the first stone a broad heavy base, the second resting on it shifted a little forward, the third shifted further forward, the fourth jutting out well past the edge of the third, the fifth and smallest stone jutting out furthest of all over empty space far beyond any point it could balance, each stone resting on only a thin sliver at the back edge of the one beneath it, the first four stones in pale smoke-grey crystal, the fifth stone in flat saturated citrine yellow, three levels of detail: the fifth stone carries the heaviest engraved detail and reads as the focal point, through its sharp facet edges, one carved glyph of a walking foot cut deep into its lit face, and three fracture lines running into it from the thin contact edge where it rests on the fourth stone; the second, third and fourth stones carry moderate engraved detail, each with one deep carved trail glyph on its front face, the third wrapped by a band of warm dull bronze stamped with a row of five small square marks, the second wrapped by three turns of oxblood cord knotted at the front with two small cast pewter pilgrim tokens hanging close against the stone, and parallel hatching lines cut across the shadow facets of all three; the base stone carries light detail through four carved notches along its front edge as trail marks and two chipped corners, all marks bold and structural, the crystal falling into ink black shadow on the lower right of each stone, one broad bone white edge along the upper rim of the fifth stone, light from the upper left, the whole cairn visible with margin on all sides
```

**Cut order:** hatching, bronze band marks, pewter tokens, chipped corners. The
overhang, the citrine stone and its glyph are never cut.

### 11.4 Currencies and consumables

Each currency in `Concept_Document.md` 3.3.2 needs one unmistakable shape, held
the same in every asset that shows it — icon, reward panel, particle (13.5).

- **Silver.** An octagonal coin with straight flat edges and sharp corners, a
  broad bevelled rim, a ring of small raised beads inside the rim and a carved
  crown framed by a wreath at its center, in cool pale silver grey. Say
  *octagonal* on every coin clause, tumbling and edge-on coins included, or the
  model rounds them. Under warm light the coins print gold unless left pale
  against it. The icon keeps only the crown.
- **Supplies.** A single battered wooden crate heaped with a handful of
  chunky, brightly colored provisions.
- **Tally.** A short, wide pointed tag of honey-gold wood on a loop of cord, with
  notches along its edge and one large crimson wax seal.

- **Fortune's Favor.** A thick upright tablet in two contrasting materials, with a
  ring of glowing symbols around a solid black center. Light comes from the
  upper left; the magic's own light has one color and one outlet per tier:

| Tier | Materials | Light | Outlet besides the symbols | Needle |
|---|---|---|---|---|
| Bone | Scored ivory bone, near-black thorn vine | Lime green | Cracks in the slab | Bone claw, thorn |
| Brass | Reddish bronze, yellow brass | Cyan | Inlaid lines to the corners | Brass blade, bronze blade |
| Parchment | Pressed tan sheets, oxblood leather | Fire orange | Burning sheet edges, lines to the corners | Violet crystal, charred wood |

  The needle is a separate picture, vertical, with a stone in the tier's light at
  its hub. Each tablet has a `_light.png` map for the engine's moving light: red
  where it glows, green for the light cast around it.
  The icon is the tablet tilted, with one thick ring of light instead of the
  symbols, a short wide needle and a thin edge in the tier's light.
  Where there is room, such as the shop, the 180 px tall `_Large` picture shows the
  whole tablet with its needle.

Silver and Supplies come in two sizes. A 48 px `_Small` file, brightened and
sharpened after shrinking, serves the spots around 30 px; a 256 px file with
mipmaps, on nodes with the mipmap texture filter, serves the larger ones. The Tally
has only a 48 px file. Their prompts are in `prompt.txt` beside each icon.

#### 11.4.1 Approved prompts

**Bone Favor.**

```
bold woodcut icon with heavy engraved structural linework deeply cut into every surface, very thick black contour outline on the outer silhouette, hard-edged shadows, no gradients, four values, hand-carved edge quality with visible gouge marks, a single ancient magical tablet carved from one large thick slab of pale ivory yellow bone, shown whole and in one solid piece, upright, seen straight on from the front, one quarter taller than it is wide, roughly rectangular, heavy and weathered, its outer edges chipped and broken unevenly with one corner snapped off and the porous inside of the bone showing along the breaks, the flat face of the slab scored all over with rows of short rough hand-cut scratches and tally marks, a wide circle cut deep into the middle of the bone filling two thirds of the width of the slab, its rim a raised ridge of the same bone, inside the rim a dark sunken ring holding nine large bold simple claw-mark symbols glowing white hot with bright lime green edges, the center of the circle one large pure solid black empty disc, a few jagged cracks of different lengths running inward from the broken edges, wide at the edge and thin at the tip, filled with bright lime green light, two thick near-black thorn vines wrapping around the slab, one crossing the lower left corner and one curling over the upper right edge, leaving the circle and most of the bone bare, strong single light from the upper left, the upper left edges catching crisp pale highlights, the lower right half falling into large hard-edged shapes of deep umber and ink black shadow, hard-edged lime green light catching the bone beside the cracks, the ring of symbols the focal point, isolated on a plain flat solid white background with margin on all sides
```

**Brass Favor.**

```
bold woodcut icon with heavy engraved structural linework deeply cut into every surface, very thick black contour outline on the outer silhouette, hard-edged shadows, no gradients, four values, hand-carved edge quality with visible gouge marks, a single magnificent ancient magical tablet made of two different metals, dark reddish bronze and bright yellow brass, shown whole and in one solid piece, upright, seen straight on from the front, one quarter taller than it is wide, thick and heavy, the outer frame a broad smooth plain border of dark reddish bronze stepping down inward in three flat ledges, each of the four corners gripped by a heavy angular clasp of bright yellow brass, inside the frame the whole surface filled with dense raised scrollwork of curling leaves and knots in deep copper red bronze, a brass arc sweeping across each inner corner, the circle in the middle sunk deep behind a broad raised rim of bright yellow brass and filling two thirds of the width of the tablet, inside the rim a dark ring divided by brass bars into twelve framed segments, each segment holding one large bold angular rune glowing white hot with a bright cyan edge, a thin bright cyan line framing the ring, the center of the circle one large pure solid black empty disc, four carved channels filled with bright cyan light running from the rim diagonally out through the scrollwork and ending in one glowing rune inside each corner arc, strong single light from the upper left, the upper left faces of the frame, rim and scrollwork catching crisp pale highlights, the lower right half of the tablet falling into large hard-edged shapes of deep umber and ink black shadow, hard-edged cyan light catching the carved edges closest to the circle and the channels, three levels of detail: the ring of runes and the brass rim carry the heaviest engraved detail and read as the focal point, the scrollwork carries moderate detail, the frame is almost plain, the bronze clearly redder and darker than the brass, isolated on a plain flat solid white background with margin on all sides
```

**Parchment Favor.**

```
bold woodcut icon with heavy engraved structural linework deeply cut into every surface, very thick black contour outline on the outer silhouette, hard-edged shadows, no gradients, four values, hand-carved edge quality with visible gouge marks, a single magnificent ancient magical tablet made of two different materials, pale tan parchment and dark oxblood red leather, shown whole and in one solid piece, upright, seen straight on from the front, one quarter taller than it is wide, a thick heavy slab of hundreds of parchment sheets pressed together, the outer frame the stacked edges of the sheets stepping inward in uneven layers, their outermost edges charred black and lined with thin glowing fire orange embers, a broad flat strap of dark oxblood leather crossing each of the four corners diagonally, inside the frame the pale parchment surface filled with dense bold inked ornament of interlaced flowing pen strokes and curling flames, the circle in the middle sunk deep behind a broad raised rim of dark oxblood leather tooled with a simple repeated pattern and filling two thirds of the width of the tablet, inside the rim a dark ring divided by slim parchment bars into eight framed segments, each segment holding one large bold flowing calligraphic symbol glowing white hot with a bright fire orange edge, a thin bright fire orange line framing the ring, the center of the circle one large pure solid black empty disc, four flowing curved channels filled with bright fire orange light burned from the rim diagonally out through the parchment to the four corners, strong single light from the upper left, the upper left faces of the sheets, straps and rim catching crisp pale highlights, the lower right half of the tablet falling into large hard-edged shapes of deep umber and ink black shadow, hard-edged fire orange light catching the edges closest to the circle and the channels, three levels of detail: the ring of symbols and the leather rim carry the heaviest engraved detail and read as the focal point, the inked ornament carries moderate detail, the leather straps are almost plain, the leather clearly darker and redder than the parchment, isolated on a plain flat solid white background with margin on all sides
```

### 11.5 Rarity and gear-set signalling

> **Not yet written.** How rarity reads visually without a colored frame doing all
> the work, and how a gear set stays recognisable across three equipment slots.
> This competes with the champion accent system for the player's color vocabulary
> — decide the priority.

Reagents take rarity from an engine background behind the icon (11.3). Whether
gear uses the same mechanism is open. A standard item is one image per sub-type,
shown at every rarity (11.7), so its rarity cannot live in the art either.

**Decided for champions:** the reveal burst (13.5) takes the champion's rarity
color. Gear should use the same four hues; check them against 8.9 first.

### 11.6 Relics

A Relic (`Concept_Document.md` 3.3.1) must look like a find, not like a slightly
magical version of standard gear. Two things together do that; either alone reads
as common.

- **One element from outside reality** (8.1), derived from the Relic's effect and
  drawback, and visible in the still image.
- **An ornate made finish.** Sculpted fittings, pierced tracery, inlay in a second
  metal, an engraved border band. The made parts carry the richness, not only the
  strange one.

**It stays its item type.** The strangeness sits on one part — a heel, a boss, a
blade — never on the item's basic shape. A boot must still be something a
character could put on; a mirrored boot with a toe at each end stopped reading as
footwear.

**One saturated material**, flat, on the strange element or the part that shows
it. Provisional: whether it reads as rarity, as a Role, or as neither is part of
11.5. Spread the hue across the catalog; the Appearance lines in
`Relic_Design.md` record what is taken.

**Integrate, never stack.** Borrow elements from the second object and work them
into the item. Two complete objects set one on the other read as assembled: a
whole kiln as a knife's guard. A plate roundel drawn out into a nail, or wax poured
into a shield's iron rim as its mould, reads as one made thing.

**Its form must read as what it is** (8.1). Amber glaze running in drips read as
honey. A color reads as its cause when it appears at its source too — fire along
an edge and inside the kiln it came from reads as heat.

#### 11.6.1 Approved prompts

At most three, one per slot. Adding one means removing another's prompt.

**The Long Furrow (Weapon).** Ploughshare head with no point for the no-crit
drawback; the floating second share is the Echo.

```
bold woodcut icon with engraved structural linework, very thick black contour outline on the outer silhouette, hard-edged shadows, four values, hand-carved edge quality with visible gouge marks, the head of an ornate heavy lance on a diagonal from the lower right toward the upper left, the wooden shaft running out through the lower right edge of the frame, the lance head set into a socket cast in bronze as the head of an ox, the blade held in its open jaws, two long curved horns sweeping back from the ox head along the shaft, in place of a point the lance ends in a broad curved ploughshare blade with a blunt rounded tip and a thick unsharpened edge, three large pierced openings cut through the blade in a row, a thin gilded inlay line following the edge of the blade, a second smaller ploughshare blade of the same shape floating well ahead of it along the same diagonal, attached to nothing, pierced with the same three openings, a wide empty gap between the two blades, three levels of detail: the ox head carries the heaviest engraved detail and reads as the focal point, through its brow ridges, flared nostrils and a ring through its nose; the blades carry moderate engraved detail through the pierced openings, one chipped notch in the rim of the larger blade and parallel hatching lines across their shadow sides; the shaft carries light detail through four bands of cord binding, all marks bold and structural, the larger blade in dark blued iron falling into ink black shadow on its lower left, the ox head and horns in warm dull bronze, the shaft in bark-brown wood, the floating blade in flat saturated deep ultramarine, one broad bone white edge along the upper rim of the larger blade, light from the upper left, the whole head visible with margin on all sides except where the shaft leaves the frame
```

**Cut order:** hatching, cord bands, nose ring. The openings, horns and gap are
never cut.

**The Closed Wound (Off-Hand).** A metal shield with a wound stapled shut, for
healing denied to the team.

```
bold woodcut icon with engraved structural linework, very thick black contour outline on the outer silhouette, hard-edged shadows, four values, hand-carved edge quality with visible gouge marks, a small round buckler shield shown whole, facing the viewer and tilted on a diagonal with its top leaning toward the upper left, a long jagged gash torn across the face of the shield from the lower right toward the upper left, the gash clamped shut by six heavy iron staples driven across it at uneven intervals, the edges of the gash buckled and pulled tight against the staples, a thin flat line of saturated deep vermilion showing through the closed seam between the staples, a raised domed boss at the center of the shield cast as a clenched fist, three levels of detail: the gash and its staples carry the heaviest engraved detail and read as the focal point, through the torn metal lips of the gash, the staple heads and the puckered metal around each one; the boss and the rim carry moderate engraved detail through the knuckles of the fist, a border band of ten repeated triangular motifs running around the rim and parallel hatching lines across the shadow side of the shield; the back edge of the shield visible at the lower right carries light detail through a single leather strap, all marks bold and structural, the shield face in dark blued iron falling into ink black shadow on its lower right, the boss and the rim band in warm dull bronze, the strap in oxblood leather, one broad bone white edge along the upper left rim of the shield, light from the upper left, the whole shield visible with margin on all sides
```

Cropped in from the right and bottom after generation (11.1). **Cut order:**
hatching, then rim motifs to six. The staples and the seam are never cut.

**The Even Tread (Boots).** Plumb-bob heels, the measured and level made physical.

```
bold woodcut icon with engraved structural linework, very thick black contour outline on the outer silhouette, hard-edged shadows, four values, hand-carved edge quality with visible gouge marks, a matched pair of tall ornate riding boots shown whole in side profile, both toes pointing toward the left, the near boot standing in front and the far boot set just behind it offset toward the upper left, the far boot partly hidden by the near one, each boot with a pointed toe capped in cast bronze and a stiff leather shaft rising to below the knee, each shaft ending in a cuff folded down over its top, each boot with a flat sole sitting level on the ground and a short squat heel carved as a plumb bob, a faceted stone weight no taller than the toe cap, tapering to a blunt point just beneath the back of the sole, the near boot's plumb bob heel and the far boot's plumb bob heel identical, the near boot's shaft wrapped by two leather straps each fastened with a square bronze buckle, three levels of detail: the two plumb bob heels carry the heaviest engraved detail and read as the focal point, through their cut facets and a thin bronze collar where each meets the sole; the near boot's cuff and toe cap carry moderate engraved detail through a border band of six repeated ruled square motifs around the cuff and parallel hatching lines across the shadow side of the shaft; the straps carry light detail through the buckles alone, all marks bold and structural, the boots in bark-brown leather falling into ink black shadow on their lower right, the toe caps, border band, collars and buckles in warm dull bronze, the two plumb bob heels in flat saturated deep emerald, one broad bone white edge along the upper rim of the near boot's cuff, light from the upper left, both boots visible with margin on all sides
```

A heel described as *tapering to a sharp point* returns a stiletto; the flat-sole
clause and the height cap against the toe cap hold it.

### 11.7 Standard gear

A standard item belongs to a sub-type (`Concept_Document.md` 3.3.1), and the
sub-type is one image shown at every rarity, Common to Legendary. Pitch it between
the two: neither junk nor a find.

- **A plain worked finish** — lashings, rivets, cord, a bent band, a chipped
  edge, a missing piece. No ornate finish: that is what separates it from a Relic
  (11.6). Color and one strange but plausible part are allowed.
- **A plain object alone comes back bland** and reads only as its type. Each item
  needs a standout part, a silhouette of its own, and something hung or tied close
  against the form (a cloth strip, a ring, a cord with a token).
- **One soft-color part** (exempt in 1.1): iridescence, glow, mottling, a fade,
  veins. Scope it in the prompt with *the X alone carrying this soft color* and
  hold everything else in flat hard-edged fills. Vary the kind across the set.
  Within one material, color as hard flat bands reads as several materials; a
  color shift there needs the soft gradient. Mask the part out of quantize (6).
- **Material and form must not contradict the implicit.** Plate promises
  Defence, whatever the item's implicit says.
- **Draw the materials from the Adventure that drops the item**, so the two halves
  of an Act's gear pool look apart.

#### 11.7.1 Approved prompts

At most three, one per slot. Adding one means removing another's prompt.

**Glaive (Weapon).** One iridescent crystal blade with a back spur, in a plain
iron cage. A grey faceted shard read as worked stone; the color made it crystal.

```
bold woodcut icon with engraved structural linework, very thick black contour outline on the outer silhouette, hard-edged shadows, four values, hand-carved edge quality with visible gouge marks, the head of a sturdy glaive on a diagonal from the lower right toward the upper left, the wooden shaft running out through the lower right edge of the frame, the glaive head a single broad blade of crystal, single-edged, widening from the base toward the tip and curving gently to a sharp point at the upper left, the convex cutting edge along the upper side of the blade and the straight thick spine along its lower side, a long flat bevel running the full length of the cutting edge, a raised ridge running along the spine, one short hooked spur growing out of the middle of the spine and pointing back toward the lower left, the spur part of the same crystal as the blade, the whole blade one clear iridescent crystal whose color shifts softly through rose, violet, blue and teal across its surface, the colors melting into one another inside the crystal like oil on water, the blade alone carrying this soft shifting color, its edges, bevel and ridge cut sharp and hard so it reads as cut crystal, the base of the blade held in a cage of three forged iron bands wrapped tightly around it and riveted to the top of the shaft, the middle band slightly bent, below the cage a strip of faded ochre cloth knotted around the shaft with its torn tail hanging down close along the shaft, beside the knot two short cords hanging close against the shaft: the first cord holding a small pierced bronze disc, the second cord holding a small chip of the same crystal, three levels of detail: the crystal blade carries the heaviest engraved detail and reads as the focal point, through the sharp line of the bevel, the spine ridge, the hooked spur and two internal fracture planes cut as straight lines across the widest part of the blade; the iron cage, the cloth and the two hanging pieces carry moderate engraved detail through the rivet heads on the bands, the folds of the knot, the torn edge of the cloth tail, the hole through the bronze disc and parallel hatching lines across the shadow side of the cage; the shaft carries light detail through a single wrap of worn leather grip below the cloth, all marks bold and structural, the iron, cloth, bronze, cord and wood held in flat hard-edged fills, the cage in dark blackened iron falling into ink black shadow on its lower right, the cords in dull umber, the shaft in bark-brown wood, the grip in oxblood leather, one broad bone white edge along the cutting edge of the blade, light from the upper left, the whole head visible with margin on all sides except where the shaft leaves the frame
```

**Cut order:** hatching, leather grip, fracture planes, crystal chip. The blade's
curve, bevel, spur and cage are never cut.

**Pew Shield (Off-Hand).** A pew end cut down into a heater shield, old paint
left in its carved recess.

```
bold woodcut icon with engraved structural linework, very thick black contour outline on the outer silhouette, hard-edged shadows, four values, hand-carved edge quality with visible gouge marks, a heater shield cut down from the carved end panel of an old temple bench shown whole, turned three-quarter so its thickness and the straps on its back show along the right edge, tilted on a diagonal with its top leaning toward the upper left, the shield face one thick wooden panel bowed gently outward, its sides curving inward to a point at the bottom, the top rising into a carved finial of three rounded lobes with the right lobe broken off at a jagged stump, a thick carved scroll curling outward from the upper left edge, a flat iron rim running around the whole edge of the shield from the finial down to the point, a domed iron boss in the lower center of the face, above the boss a small recessed pointed arch carved into the panel holding one carved trefoil, old paint left inside the recess, worn soft and patchy, in faded violet and faded gold, the paint alone soft and worn, kept inside the walls of the recess, a long split running down from the broken lobe toward the arch, on the back of the shield two leather arm straps and one leather hand grip showing past the right edge, from the point at the bottom a short iron chain of three links hanging down ending in a broken book clasp, three levels of detail: the finial, the scroll, the boss and the painted arch recess carry the heaviest engraved detail and read as the focal point, through the carved lobes, the jagged break, the curl of the scroll, the dome and rivet ring of the boss, the sharp walls of the recess and the trefoil; the face and the rim carry moderate engraved detail through the wood grain lines along the panel, six rivet heads spaced along the rim, the split and parallel hatching lines across the shadow side of the face; the straps, grip and chain carry light detail through the strap buckles alone, all marks bold and structural, the wood and iron held in flat hard-edged fills, the panel in dark aged oak falling into ink black shadow on its lower right, the rim, boss, rivets, chain and clasp in dark blackened iron, the straps and grip in oxblood leather, one broad bone white edge along the upper rim of the finial, light from the upper left, the whole shield visible with margin on all sides
```

Cropped in from the right and bottom after generation (11.1). **Cut order:**
hatching, wood grain lines, chain. The outline, rim, boss, straps, finial and
painted recess are never cut.

**Hide boots (Boots).** Colorless hide drinking color up from the soles — a
strange part that signals Resistance, on a plain made boot.

```
bold woodcut icon with engraved structural linework, very thick black contour outline on the outer silhouette, hard-edged shadows, four values, hand-carved edge quality with visible gouge marks, a matched pair of tall soft knee boots shown whole in side profile, both toes pointing toward the left, the near boot standing in front and the far boot set just behind it offset toward the upper left, the far boot partly hidden by the near one, each boot made of pale colorless hide with a rounded toe and a thick flat sole of dark leather, each shaft rising to the knee and ending in a wide cuff turned down over its top, the edge of each cuff cut into four rounded tongues, the near boot's shaft wrapped by three bands of thin cord, a stitched seam running up the back of the near boot, from the top cord band a short tassel of colorless hair hanging down close against the shaft, thin soft veins of color seeping up into the hide from the soles like ink wicking into paper, following the grain of the hide in coral, amber, sea green and violet, each vein fading softly into the pale hide as it climbs, gone before the middle of the shin, the veins alone carrying this soft color, three levels of detail: the lower part of the near boot where the veins enter the hide carries the heaviest engraved detail and reads as the focal point, through the grain lines of the hide, the edge of the sole and the creases across the ankle; the near boot's shaft and cuff carry moderate engraved detail through the four cuff tongues, the three cord bands, the back seam and parallel hatching lines across the shadow side of the shaft; the far boot and the tassel carry light detail through the outline of the far boot's cuff alone, all marks bold and structural, the hide, sole, cord and hair held in flat hard-edged fills apart from the veins, the hide in pale ash-grey falling into ink black shadow on its lower right, the soles in dark umber leather, the cord in dull grey fiber, the tassel in colorless grey hair, one broad bone white edge along the upper rim of the near boot's cuff, light from the upper left, both boots visible with margin on all sides
```

Cropped in from the right and bottom after generation (11.1). **Cut order:**
hatching, back seam, cord bands to two. The veins, cuff tongues and dark soles
are never cut.

---

## 12. Icons

Icons are where the style either works or fails, because they are the smallest
thing on screen.

### 12.1 Rules

Governs map nodes, currency and resource icons. Active skill art (12.4), status
effect icons (12.5), passive icons (12.6) and gear icons (11.1) are separate
classes and do not follow these.

- **Target size first.** Decide the pixel size (map nodes ~48–64 px, skill icons
  ~64–96 px) and judge every candidate at exactly that size, never at full
  resolution.
- **Four values, carved.** Engraved structural linework, tiered and counted as
  12.6.2 at the icon's size. The old three-value, minimal-detail pattern returned
  flat glyphs outside the style (17).
- **Drop the material slot system.** Ink black, bone white and the icon's own
  color in two values. The tinted band 1 of 2.2 does not apply.
- **One idea per icon.** A single object, centered, filling the frame.
- **Silhouette must survive being filled black.**
- **Outline gets proportionally thicker**, not thinner, as size drops.
- **Each node type owns one color** (12.3), never a Role accent (8.9).
  Silhouette and motif separate nodes first; the color confirms it. Red means
  danger on the map (13.6), so only Escalate carries it.

### 12.2 Prompt pattern

```
bold woodcut icon with engraved structural linework, very thick black contour
outline on the outer silhouette, flat color fields, hard-edged shadows, four
values, hand-carved edge quality with visible gouge marks, all marks bold and
structural, readable at very small size, lit from the upper left with the lower
right side falling into ink black shadow carrying parallel hatching lines, one
broad bone white edge along the upper left rim, a single {SUBJECT}, {FOCAL}
carrying the heaviest engraved detail, {MASSES} carrying moderate detail, in
{COLOR} with a darker {COLOR} shadow side, isolated on a plain flat solid white
background
```

**A set generates as one sheet:** *three separate icons standing far apart in a
row with wide empty background between them*, each described in its own clause
with its color named inside that clause. The colors held apart on the first
sheet.

### 12.3 Node icon subjects (Adventure map)

One unmistakable object each, in its own color. Judged at 64 px.

| Node | Subject | Color |
|---|---|---|
| Fight | crossed blades | steel teal |
| Gauntlet | armoured gauntlet fist, upright | burnished bronze orange |
| Mini-boss | horned helm, front view | deep poison green |
| Boss | skull | deep royal violet |
| Rest Stop | tent | dusty rose |
| Gamble | bag of coins and dice | bright gold yellow |
| Escalate | bloodied parchment contract | crimson |
| Quiet | doused lantern, smoke rising | cool slate blue |
| Unique | not chosen | bone white / ivory |

Colors are approved on Gauntlet, Mini-boss and Quiet only; the rest are proposals
until those five icons are regenerated on 12.2 (19.4). Steel teal and slate blue
are the pair to watch; if they blur, separate them by value.

**Approved sheet — Quiet, Gauntlet, Mini-boss.** **Cut order:** hatching, then
dents and notches, then rivets. The smoke, knuckle ridges and horn rings stay.

```
bold woodcut icon sheet with engraved structural linework, very thick black contour outline on the outer silhouette, flat color fields, hard-edged shadows, four values, hand-carved edge quality with visible gouge marks, all marks bold and structural, readable at very small size, lit from the upper left with the lower right side of each icon falling into ink black shadow carrying parallel hatching lines, one broad bone white edge along the upper left rim of each icon, three separate icons standing far apart in a row with wide empty background between them, each icon a single object centered in its own space and each in its own color: on the left, a doused iron lantern standing upright, a squat square body of four glass panes held in a heavy frame, a peaked cap with one ring handle on top, the wick snuffed and the panes solid ink black inside, one thin solid ribbon of bone white smoke rising from the vent in the cap and curling away toward the right, the cap and the smoke carrying the heaviest engraved detail through the vent slots and the carved curl lines of the smoke, the frame carrying moderate detail through two rivets at each corner and one dent in its side, the frame and cap in cool slate blue with a darker slate blue shadow side; in the middle, an armoured gauntlet clenched into a fist, raised upright with the back of the hand facing the viewer, four heavy knuckle plates across the top of the fist, the thumb plate folded across the front of the fingers, three overlapping plates stepping down the back of the hand to a flared cuff cut off straight at the bottom, the knuckle plates carrying the heaviest engraved detail through a ridge along each plate and two scratched grooves, the lower plates carrying moderate detail through one rivet on each plate, the plates in burnished bronze orange with a darker bronze shadow side and the gaps between them in ink black; on the right, a closed war helm seen straight on from the front, a tall rounded crown with one raised ridge running down its center, a single narrow eye slit cut straight across as one solid ink black bar, a brow band with five rivets, cut off flat and straight at the neck, two thick curved horns sweeping out from the sides and curling upward, together wider than the helm itself, the horns carrying the heaviest engraved detail through ridged growth rings across each horn, the crown carrying moderate detail through the rivets and one chipped notch in the brow band, the helm in deep poison green with a darker green shadow side, the horns in bone white with their undersides in ink black, isolated on a plain flat solid white background
```

### 12.4 Active skill art — the chiaroscuro print class

The largest art set in the game, one or more per skill across twenty Roles. Skill
art is **not** built in the Lit Woodcut character style. It is built as a
**chiaroscuro woodcut** — the sixteenth-century technique (Burgkmair, Ugo da
Carpi) of printing one detailed black line block over two or three flat tone
blocks.

The class exists because the flat icon rules remove the carving, and **a woodcut
with the cutting taken out is a vector cartoon.** A real woodcut gets its richness
from the density and direction of cut marks, not from color or shading.
Chiaroscuro is also the closest print tradition to this guide's own foundations:
its tone blocks *are* a small number of flat value bands, and its key block
restores the engraved structural linework that 8.6 asks for and 12.1 drops.

Exempt from non-negotiables 1, 2, 3 and 6, from 12.1–12.2 entirely, and from the
quantize step (1.1). Light may come from a source named in the scene — moonlight
glinting on the blade, morning light behind a wave — as long as the source reads
as belonging to it. Carved hatching and visible wood grain are the content of this
class, so 5.5's ban on texture applies only to *asked-for grime*: dirt and stain
words remain wasted budget.

What still binds: no gradients in the tone blocks, one idea per piece, section 5's
prompting method, and the caster's accent (12.4.4).

#### 12.4.1 The technique block

Word for word in every skill prompt, closing it. The repetition is what makes
different subjects read as one set.

```
a detailed black key block with engraved hatching and contour lines
printed over two overlapping tone blocks of clearly different colors,
a light tone block in {LIGHT TONE} carrying the lit masses and a dark
tone block in {DARK TONE} carrying the shadows and background,
{HIGHLIGHTS} cut away to bare cream paper, slight registration offset
between blocks, visible wood grain in the tone blocks
```

And one phrase opening it: `chiaroscuro woodcut print,`

**Name each tone's job.** Given only `two tone blocks in X and Y`, Leonardo
merges two related colors into one, and the print comes back as a single color at
four values. Assigning one tone to the lit masses and the other to the shadows,
and stating that they differ, is what keeps both. Which slot the accent takes is
set per Role in 12.4.4.

The three approved prompts in 12.4.6 predate this wording and are recorded as
generated (18).

#### 12.4.2 Subject conventions

The subject block sits between the two.

- **Any subject that carries the skill, caught in the act.** The subject is
  whatever makes the mechanic readable, and the Role's tool is only one option:
  - **The tool** — a weapon mid-thrust, a thrown object mid-flight.
  - **The caster, whole or in part** — the body doing the skill, a stance, a
    lunge, a figure braced under a weight.
  - **The target or the consequence** — what the skill does to someone or
    something, with the caster absent or at the edge.
  - **A concept or thematic image** — the skill's idea made into a carved
    subject: a dolphin of seawater carrying swords, a heap, a scale tipping.
  Choose per skill, not per Role. What is ruled out is a UI glyph — a flat
  symbol with no carving, no action and nothing to look at.
- **Motion on a diagonal or arc**, toward the right where there is a direction,
  matching the battle layout. Speed is shown as *curved gouge strokes trailing the
  arc*, never blur.
- **Partial figures are allowed.** A hand and a striped sleeve gripping the
  cutlass, the rest beyond the frame. The Role is signalled by a costume detail at
  the frame edge, not by a face.
- **Highlights are cut to paper.** Name what glows or gleams — flames, a blade
  edge, foam and spray — and cut it away to bare cream paper.
- **Background is optional and sparse.** When present, it is carried by sparse cut
  lines and held in the darker tone so the subject stands forward.
- **Count the elements that create density.** Where a sword count or a shard count
  drives line clutter, state it and record a cut order.
- **Name every light shape separately, and say where it starts.** This class
  carries more light shapes than any other, and they are the first thing a summary
  clause inflates (5.4).
- **One object, one state** (5.8). A thrown thing is shown either in flight or
  arrived, never both. The trailing gouge strokes carry where it came from.
- **Transparency is replaced by breaking through.** Carved lines of a see-through
  form compete with the carved lines of what is inside it. Put objects *in* the
  form with their ends breaking out through its surface.

#### 12.4.3 A failure needs a cause in frame

A skill that negates something — a blocked shot, a broken bolt — has no readable
image if the thing simply breaks against empty air. Give the failure something to
happen against.

Build a barrier as smoke, not as a force field: a clean dome or disc reads as
science fiction. A solid mass with a hard torn edge and carved curls inside it,
irregular and offset from center, is the form that works (14.1). *Vapor* holds;
*solid smoke* or *carved cloud mass* is the fallback phrasing if a variant comes
back soft.

#### 12.4.4 Accent in the tone blocks

**One tone block carries the caster's accent family.** It stays a tone block —
flat, sharing the print with the second tone — not a spot color. This is how 8.9's
identity system reaches skill art.

**The second tone is the Role's partner tone**, fixed per Role in the table
below. A single-color print has too little contrast to read at small sizes: the
subject, the background and the lit masses merge into one shape. The partner has
to differ from the accent on two axes:

- **Value: the opposite end.** A light accent gets a dark partner, and a dark
  accent gets a light one. A mid accent can go either way, and the table fixes
  which. The print then has four distinct steps: black key, dark tone, light
  tone, paper.
- **Hue: roughly opposite temperature.** At minimum, the two are never neighbors
  on the wheel. Two shades of one hue family fail even when their values are far
  apart. Warm ochre and deep rust is the case on record (12.4.6).

**All partners come from one muted print palette** of earthen, stone and ink
tones, like those used in historical chiaroscuro prints. The accent stays the only
saturated color in the print. That keeps skill art identifiable by its accent,
stops a partner from reading as another Role's accent, and makes the whole set look
like it came from one print shop.

**The garment main is no longer the default second tone.** Several garment mains
sit next to their own accent's hue. On the figure, 3.5 separates them by value
band, but a two-block print has no room for that separation. Use the garment main
only where it passes both axes, as the Plague Doctor's does.

| Role | Accent (value) | Accent block | Partner tone | Starting hex | Rationale |
|---|---|---|---|---|---|
| Thief | rust orange (mid) | light | dark slate blue-grey | #3A4652 | complement; night work |
| Bloodmage | crimson (dark) | dark | pale cold blue-grey | #B8C4CC | blood against the bloodless |
| Bar Brawler | terracotta (mid) | light | deep bottle green | #22382C | tavern glass; red/green complement |
| Lancer | flame copper (light) | light | deep blue-violet charcoal | #2E2F48 | heraldic dark field under the pennant |
| Jester | saffron (light) | light | deep muted plum | #3A2A3E | classic motley complement |
| Architect | muted brass (mid-light) | light | dark verdigris | #2D4A44 | brass and its own oxidation |
| Appraiser | antique gold (dark) | dark | pale dove indigo | #A9B0C8 | taken from his mantle |
| Scholar | ledger parchment (lightest) | light | deep oxide teal | #2F4A4A | see the warning below |
| Alchemist | acid chartreuse (light) | light | deep oxblood | #4E1F24 | yellow-green against red |
| Symbiote | verdant green (mid) | dark | pale dusty flesh rose | #D2A89C | host flesh under the fungus |
| Plague Doctor | deep moss (dark) | dark | pale mustard sand | #D8B866 | lightened garment main family |
| Tidal Corsair | sea teal (mid) | dark | pale sand ochre | #D9C28E | approved in 12.4.6 |
| Chronophage | ice cyan (light) | light | deep burnt umber | #4A2A1C | warm against frozen |
| Sorcerer | unstable cobalt (mid) | dark | pale apricot | #E0B48A | blue/orange complement |
| Emissary | ink indigo (dark) | dark | pale seal-wax vermilion | #D99A84 | ink and wax |
| Diviner | pale lilac (light) | light | deep burnt sienna | #6B3520 | approved in 12.4.6 |
| Cultist | deep amethyst (dark) | dark | pale ash sage | #BFC4A0 | purple against yellow-green |
| Herald of the Loom | violet magenta (mid) | dark | pale straw thread | #DDCC96 | the loom's thread |
| Tactician | rose magenta (mid) | light | deep campaign olive | #3D4428 | field map under the marker rods |
| Warlord | deep brick red (dark) | dark | steel blue-grey | #7E3222 | taken from his doublet |

The hexes are starting points to measure against, not lock values. The prompt
names the color in words; the hex is what the output is judged against.

- **Scholar.** Parchment `#DCCFA8` is almost the cream paper, so the accent block
  disappears into the highlights and the print comes back as a single color
  whatever the partner is. Settle 8.9.1 for this Role before building its set.
- **Thief and Lancer** both get dark blue-greys, because blue is the complement of
  every orange accent. The accent separates them, but check any composite that
  puts the two side by side.

**Choose the accent before the first prompt of a set, not after the first piece.**

**Vary the accent's coverage across a set, never its hue.** Most in the piece
where the accent-colored mass *is* the subject; least where it is held to a few
lit faces and their trailing strokes. Across a set that reads as range. Three
plates at the same saturation read as one plate printed three times.

#### 12.4.5 Building a Role's whole set

A set has a failure mode a single piece cannot show: **four assets built on one prop are one
image four times.**

**Decide the split before the first prompt.** What the set shares and what varies
decides whether the opening piece is even allowed to show the whole prop.

- **Not every skill gets the same prop.** A skill that resolves on someone else is not
  the caster's moment. The caster's presence there is the tone block alone
  (12.4.4), which is enough.
- **Reserve something for the passive.** 12.6.2 dissuades the passive repeating its
  Role's active art for the same mechanic. Two actives on a prop and one off it
  leaves the passive free.
- **Judge a new piece against its own set first, then against 12.4.6.**
  Within-set sameness is the risk the reference set cannot catch.

Where a Role's kit has no single signature element, the vocabulary can be the
*motion* instead — an arc into the right of the frame, a water-and-steel pairing.

#### 12.4.6 Approved prompts

Three pieces across three Roles, spanning the three background treatments: none,
a sparse cut-line field, and a full scene. A new piece is judged side by side
against all three.

**Burning Bolas (Jester)**

```
chiaroscuro woodcut print, burning bolas thrown through the air in a spinning arc toward the right, two heavy iron balls joined by a thick twisted rope, each ball wreathed in curling flames, a detailed black key block with engraved hatching and contour lines printed over two overlapping tone blocks in warm ochre and deep rust, highlights cut away to bare cream paper, flames glowing where the paper shows through, curved gouge strokes trailing the arc, slight registration offset between blocks, visible wood grain in the tone blocks
```

The reference for a subject carried with no background at all, and for flames as
the paper showing through. Its warm ochre and deep rust are both in the Jester's
saffron family. The piece predates the partner-tone rule (12.4.4), and those two
tones are the single-hue pairing that rule replaces. Keep it as the reference for
subject and background treatment only. On regeneration, it becomes saffron and
deep muted plum.

**Corsair's Reckoning (Tidal Corsair)**

```
chiaroscuro woodcut print, a dolphin formed entirely of seawater leaping out of a breaking wave toward the viewer, its body built from curling carved current lines and swirling eddies, five cutlasses and sabres caught inside the water at different angles, their hilts and blade tips breaking out through its back and flanks, a great wave curling behind it with claw-like foam crests, a detailed black key block with engraved hatching and contour lines printed over two overlapping tone blocks in sea teal and pale sand ochre, foam, spray and the sword edges cut away to bare cream paper, a strip of beach and distant sea below in sparse horizontal cut lines, morning light from behind the wave, flying droplets as small gouged marks, slight registration offset between blocks, visible wood grain in the tone blocks
```

The reference for a subject that *is* the Role's concept rather than its tool, for
objects breaking out through a form instead of showing through it, and for a
carried scene. Counted groups: five swords. **Cut order:** the swords to three if
a variant tangles.

**Fateful Glimpse (Diviner)** — damage plus a heal on the most injured ally

```
chiaroscuro woodcut print, one large jagged raw crystal shard hovering alone at the center of the frame, tilted on a diagonal, rough and unpolished with five broken angular faces like ore fresh from a mine, one narrow hard-edged shaft of light entering from the upper left and striking its upper face, two shafts of light leaving the shard toward the lower right coming from the same point from the crystal shard, the first a narrow beam tapering to a sharp point, the second a wide fan of four broad bands spreading open beneath it, both the beam coming from the top left and the two exiting on the other side cut away to bare cream paper as hard-edged straight shapes, six short gouged marks bursting at the point where the entering light strikes the shard, the background a sparse field of straight cut lines radiating outward from the shard and held in the darker tone so the shard and the light stand forward, a detailed black key block with engraved hatching and contour lines printed over two overlapping tone blocks in pale lilac and deep burnt sienna, highlights cut away to bare cream paper, slight registration offset between blocks, visible wood grain in the tone blocks
```

Two outputs from one skill, in one object: a single shard used as a prism, with
the cut beam and the mending fan leaving the same point. They separate by **shape,
not softness** — narrow and tapering against a wide fan of broad bands — because
this class has no blur or gradient to separate them with.

Counted groups: five faces, four bands in the fan, six gouged marks. **Cut
order:** background radiating lines first, then the fan to three bands, then the
gouged marks to four. The five faces and the two-beam split are never cut.

#### 12.4.7 Open items for this class

- **Display size is unverified.** The pilot was judged at full resolution. Skill
  art shows in the skill bar and tooltips; decide the sizes, then check whether the
  chiaroscuro structure survives where the hatching does not. If it fails at the
  skill-bar size, the likely answer is two assets per skill — this illustration for
  tooltips and cards, and a cropped or simplified icon for the bar — rather than a
  return to 12.1.
- **Background convention.** Pieces with no scene now outnumber those with one.
  Decide whether the sparse cut-line field is the default and a scene is the thing
  that has to be earned.
- **Accent rule on a clashing element.** Nothing has yet forced a conflict: Jester
  fire sits near saffron, Corsair sea is teal. Test a skill whose element fights
  its Role's accent — a Sorcerer fire skill under cobalt — to settle whether
  element color or caster accent wins the accent block. The partner tone may make
  the conflict smaller: it is chosen near the accent's complement, and the
  Sorcerer's pale apricot can already carry fire.
- **Partner tones are unproven.** Only the Corsair and Diviner pairings have been
  generated. Generate one piece per new pairing and judge it at display size
  before locking its hex. Where a pairing still returns a single color, fix the
  wording of the technique block before changing the hue.
- **Status icon collision.** Burning (12.5) will want flames too. The status icon
  must not look like a crop of the Bolas art.
- **Relationship to VFX (14).** The in-battle effect for a skill is in the Lit
  Woodcut battle style; the skill art is not. Decide whether that split is
  accepted, or whether VFX borrow anything from the print (gouge-stroke motion,
  paper-cut highlights).

### 12.5 Status effect icons

Eight slots sit in 2 rows (`Concept_Document.md` 1.1.4) at 25 × 25 px. Author at
64 × 64 px and judge at 25 px.

- **Two flat colors, no outline:** a background field and one motif on top.
- **The background carries polarity in both color and shape.** Buff: `#2F5D8C`,
  full square. Debuff: `#9E2B25`, square with 45° clipped corners (12 px at
  64 px).
- **The motif is bone white `#EFE6D2` on every icon**, so the silhouette alone
  names the status. One chunky silhouette in the upper center, no interior lines,
  both bottom corners left clear.
- **A buff and the debuff that opposes it share one motif** (Empower and
  Enfeeble, Haste and Slow); the background tells them apart.

The UI draws the counters over the icon; they are never painted into it.

- **Duration**, bottom right: bone white number with an ink black `#14121A`
  outline. Hidden on a status with no duration.
- **Stack count**, bottom left, for a status that stacks inside one slot: ink
  black number with a bone white outline. Hidden when the status has no stacks.

### 12.6 Passive icons — the engraved icon class

Every Role has one passive, shown as a small round icon: **40 × 40 px, masked to a
circle**. That is smaller than any skill art and close to status icon size, so
this class sits between the two others in this chapter. It keeps the icon rules'
scale discipline — one idea, thick outline, high contrast — and takes back the
engraved line that 12.1 removes.

The flat icon rules return an idea that reads but does not belong to the game, at
40 px exactly as at skill-art size. Chiaroscuro is not the answer either: at 40 px
a hatching line in a key block lands below one pixel, and two tone blocks with a
registration offset turn into a smear.

What works is the character block's own vocabulary (8.6) cut down to one object:
**engraved structural linework over four values, with the detail tiered and
counted.** At 40 px many individual lines will not resolve on their own; together
they read as worn-metal grit over the key shapes, which is what makes the icon
read as part of the set instead of as a vector glyph.

#### 12.6.1 Subject convention: the mechanic already working

- **Show the state, not the strike.** Active skill art catches the tool *in the
  act* (12.4.2). A passive is always on, so its icon shows the effect **already in
  progress** — the blade already wedged in and twisting, not the thrust that put it
  there.
- **Keep clear of the Role's active skill for the same mechanic.** The two should
  read as setup and follow-through, never as the same image twice.
- **Three large shapes carry the idea.** Hands, cuffs and costume details at the
  frame edge — the way skill art signals the Role — do not survive 40 px and are
  left out. The accent does the Role signalling instead (12.6.3).
- **The key shape is the highest-contrast shape.** Give the idea one solid ink
  black mass against a light one. State it as wide — a thin gap vanishes at size.
- **Motion on a diagonal toward the upper right**, entering from the lower left,
  as elsewhere in the game.

#### 12.6.2 Detail — tiered and counted

The three-level spec from 8.6.1, applied to one object:

1. **Focal point, heaviest detail.** Where the mechanic happens.
2. **Main masses, moderate detail.** Dents, notches, rivets, parallel hatching
   across the shadow sides.
3. **The tool, light detail.** One groove.

**Grit is structural wear, not grime.** Dents, notches, scratched grooves, gouge
marks and bent edges are shapes and survive the pipeline; dirt, stains and rust
spots are texture words and do not (5.5). Where a wear mark can show the mechanic
— grooves at a seam are the prying made visible — it belongs in the focal tier.

**Every group is a count** (5.4), and **every prompt records its cut order.** If a
variant turns to mush at 40 px, cut the moderate-tier groups first, starting with
the hatching, and keep the focal-tier marks until last.

#### 12.6.3 Values and color

- **Four values, not three.** Ink black, one mid neutral with its shadow side,
  bone white on one broad edge.
- **One broad bone white edge**, on the rim of the focal mass along the upper
  left. It separates the key shape from its neighbour at size.
- **The accent goes on the Role's tool** and follows its placement in 8.9. One
  accent, flat and uniform. Unlike node icons (12.1), passives carry the accent: a
  passive is Role identity, not map furniture.
- **No material slots and no tinted band 1**, as in 12.1.

#### 12.6.4 Frame and generation

**The circle is applied in the engine, not baked into the art.** Generate square at
1:1 on a plain flat background of one uniform color, with the subject compact and
centered and the four corners empty. The mask and any rim or frame are UI (13.1).
Post-processing per section 6.

#### 12.6.5 Approved prompt

New passive icons are judged side by side against this at 40 px.

**Between the Plates (Thief)**

```
bold woodcut icon with engraved structural linework, very thick black contour outline on the outer silhouette, hard-edged shadows, four values, hand-carved edge quality with visible gouge marks, a close-up of two overlapping curved steel armor plates, battered from long use, with a single narrow stiletto blade wedged into the seam between them and twisted, the blade entering from the lower left, the upper plate levered up and away on a diagonal toward the upper right, one wide solid ink black gap opening beneath the lifted plate, three levels of detail: the seam where the blade bites carries the heaviest engraved detail and reads as the focal point, with the metal edge bent and curling up around the blade tip and three short scratched grooves cut where the blade has worked the seam; the plates carry moderate engraved detail through three hammered dents, one chipped notch in the rim, two rivets on each plate and parallel hatching lines across their shadow sides; the blade carries light detail through a single groove running down its length, all marks bold and structural, the whole subject compact and centered inside a circle with open space in all four corners, light from the upper left, the plates in dull pewter grey falling into ink black shadow on their lower right, one broad bone white edge along the rim of the lifted plate, with saturated rust orange as the single flat accent on the stiletto blade, isolated on a plain flat background of one uniform color
```

Counted groups: three grooves and the curled edge at the seam, three dents, one
notch, four rivets and the hatching across the plates, one groove on the blade.
**Cut order:** hatching, then dents, then rivets.

Fixes for when a variant fails:

- **The gap does not read.** Widen it explicitly — *a wide dark gap, as wide as
  the blade is long*.
- **The plates read as a shell or a book.** Rivets are the cheapest cue that says
  armor; add or keep them.
- **The blade reads as a cartoon knife.** *Stiletto* or *thin spike blade* instead
  of *dagger* pushes it toward precision.

#### 12.6.6 Open items for this class

- **Post-processing pass unverified.** The quantize and accent-correction steps
  have not been run on a passive icon. Check that quantizing does not flatten the
  engraved grit that is the point of this class; if it does, passives take the
  overlay only, as skill art does.
- **Frame and rim.** Whether the UI circle carries a rim, and whether that rim is
  ink black at contour weight or tinted to the Role's accent. Belongs to 13.1 once
  written.
- **Grafting and thread-stance buttons.** The Symbiote's graft and the Herald's
  thread switch are persistent UI affordances rather than descriptions of a
  mechanic, and may belong with 13.1. Decide whether they take this class, get
  their own, or move.
- **Confirmed on one Role.** Watch the next two passives, especially one whose
  mechanic has no natural object (Plague Doctor's Comorbidity, Emissary's Standing
  Record), before treating the subject convention as settled.

### 12.7 Item and reagent icons

Gear: the icon is the item art, one asset, specified in 11.1. Reagents: the same
class, specified in 11.3.

### 12.8 Currency and resource icons

> **Not yet written.** Energy, currencies, experience. Read constantly in HUD
> chrome, so they must survive at the smallest size of all and must not compete
> with status icons for attention.

---
## 13. UI art

> **Not yet written.** The style has strong opinions (thick outline, four values,
> no gradients) that a default engine UI will contradict on the first screen.

### 13.1 Frames, panels and buttons

**Button states are motion and tint, made in the engine.** No state art. Touch has
no hover, so press and release carry the feedback and hover is a desktop extra.
Feedback is tint and movement, never glow or outline (14.1, 14.2). Worked example:
the hung Haul button, `Scripts/UI/Adventure/haul_button.gd`.

**A slate plaque lying on a window or a map casts a hard drop shadow**, offset down
and to the right (`Laid_Plaque_Button.tscn`). Plaques hung from chains and gold thread
buttons, which are sewn into the cloth, cast none.

> **Not yet written.** Outline weight at UI scale, corner treatment, panel fill
> values, button states (idle, pressed, disabled), and whether UI chrome sits
> inside the four-band ramp or is exempt.

#### 13.1.1 Approved prompts

**Haul button** — the reference for slate and gold UI pieces. For a piece without the
satchel, drop its clauses and keep the opening block, the plaque and its colors.

```
woodcut print, printed in ink from hand-carved woodblocks onto cream paper, every form built from carved strokes, the dark areas cut through with rows of fine parallel pale gouge lines where the block was carved away, flat color fields with visible wood grain running through them, hard-edged shadows, no gradients, four values, slight registration offset between the colors, orthographic, seen straight on from the front with no perspective, light from the upper left, one single small square plaque of polished dark slate shown whole with clear empty space on all sides, its top edge one straight unbroken horizontal line with both top corners square, its two lower corners each finishing in a small carved scroll curling inward, a thin raised gold rim running around its face just inside the edge, engraved with small repeated notches, in front of the plaque and filling most of its face a worn leather travel satchel, squared and boxy with a stiff body and rounded lower corners, stuffed so full it bulges, its front flap pushed partly open by what is inside, one leather carrying loop on top, two leather straps running down over the flap each fastened with a square iron buckle, the left strap buckled and the right strap undone and hanging loose, out of the gap under the flap peeking two eight-sided octagonal silver coins with straight flat edges, the rolled end of a parchment scroll and the hilt of a short blade, the satchel and the loot carrying the heaviest carving through the coin rims, the curl of the scroll, the wrapped grip of the hilt and a stitched seam around the flap edge, the plaque carrying moderate carving through its gold rim and the curls of its scrolls, the slate in deep blue-grey carved through with pale parallel cut lines along its lit upper faces, its lower edge and the inside of each scroll falling into solid near-black, the satchel in warm tan leather with a darker umber shadow side, the buckles in dark iron, the coins in cool pale silver grey, the scroll in pale parchment, the gold in warm dull gold, isolated on a plain flat solid white background
```

### 13.2 Typography

> **Not yet written.** Typeface choice for headers and body, and whether numbers
> in combat get their own treatment. A woodcut style is unusually sensitive to
> this — a neutral UI sans will read as a different game.

### 13.3 Combat HUD

> **Not yet written.** Health and resource bars, turn order, damage numbers, and
> the Echo sequence presentation required by `Concept_Document.md` 1.1.5. Damage
> numbers carry the caster's accent (8.9), so they are style assets, not engine
> defaults.

#### 13.3.1 Turn bar zones — the receding class

Zones (`Concept_Document.md` 3.2.4.1) sit in sections of the turn bar, and
character markers move through them. The zone has to say *what* occupies a section
and *whose* it is, while the markers stay the first thing the player reads. Every
rule in this class follows from that ranking: **characters lead, zones recede.**

Exempt from non-negotiables 1, 2 and 3, from section 4's light direction, and from
14.1's outline and key background (1.1). What still binds: **orthographic pure
side profile** (4.1), one idea per sprite, flat fields, and section 5's prompting
method.

##### What is an asset and what is the engine

A zone is assembled in Godot from a small number of generated sprites. Only the
sprites are art assets.

| Layer (back to front) | Made in | Gilded Deck example |
|---|---|---|
| Tint field | Engine — `ColorRect` or shader, alpha set in engine | Pale blue field over the whole section |
| Particles | Asset sprites, driven by a particle node | Wave crests drifting within the section |
| Centerpiece | Asset sprite, animated by tween | Pirate ship rocking back and forth |
| Character markers | Existing HUD | Always in front of every zone layer |

Transparency is always applied in the engine, never baked into the asset. The
asset is delivered opaque on a key color and keyed out.

##### Dimensions

- **Turn bar section:** 248 × 80 px. Height is the binding limit.
- **Centerpiece:** around 100 × 60 px. Leave vertical headroom for motion — a 6–8°
  rock adds several pixels of height, and a centerpiece that fits 80 px when level
  will clip when tilted. Generate in a landscape aspect (3:2) so the subject comes
  out wide and low.
- **Particles:** 20–32 px each.
- At these sizes a carved line lands at about one pixel. Keep interior line counts
  to three or four on the centerpiece and one or two per particle.

##### Substitute rules

- **Outlines are drawn in a darker shade of each fill color.** This keeps the
  woodcut contour while removing the heaviest attention-grabbing mark in the style.
- **Fills are soft, muted and low in contrast.** Flat fields and no gradients still
  hold.
- **The Role's accent family may be the main body color**, because the whole zone
  is already at low opacity.
- **Keep any shading flat and minimal.** The objects are too small for a cast
  shadow to matter.

##### Color

- **The palette ties to the placing Role.** The Gilded Deck's hull is sea teal,
  the Corsair's accent family. This keeps zones inside the existing color-identity
  system rather than starting a separate one.
- **One named detail carries the zone's identity.** For the Gilded Deck it is the
  gold gilded trim on the rail and stern, and nothing else competes with it.
- **Particles take a simple two-color scheme** that fits the element: soft sea
  blue bodies with a white foam lip.
- **The tint field is an engine value.** Its color and alpha are tuned live in
  Godot.

##### Generation

- **Key color: flat magenta.** It appears in neither the Gilded Deck's teal, gold
  and off-white nor its blue and white waves. If magenta fringes into light edges
  (foam, sails), switch to plain bright green. Use a transparent-background output
  instead if the model offers one.
- **Particles as a sheet.** Ask for five separate shapes spaced apart in a row.
  The sheet slices cleanly and gives the particle system variety.
- **Centerpiece with a clean pivot edge.** Anything that rocks or bobs needs a
  flat, straight edge at its pivot — the Gilded Deck's hull is cut straight along
  the waterline. Set the rotation pivot at the waterline in the engine, not at the
  sprite's center.
- **Post-processing** per section 6.

##### Approved prompts

The Gilded Deck (Tidal Corsair, placed by Corsair's Reckoning), implemented in the
engine and approved.

**Ship (centerpiece)**

```
woodcut print style illustration of a small pirate ship in pure side profile facing right, a wide low hull with two masts and three square sails in weathered off-white canvas, hull of deep sea teal painted wood with one band of gold gilded trim along the rail and a gilded ornament on the stern, one small teal flag on the main mast, the hull cut straight and flat along the waterline at the bottom, flat color fields with three or four carved lines for planks and sail folds, soft muted colors, gentle low contrast, outlines drawn in darker shades of each color, large simple shapes readable at very small size, the whole ship centered, isolated on a plain flat solid magenta background
```

**Waves (particle sheet)**

```
woodcut print style illustration, a sheet of five small separate curling wave crests spaced apart in a row, each a different shape, bodies in soft sea blue with a white foam lip along each curl, one or two carved lines following each curl, flat color fields, outlines drawn in a darker shade of blue, soft muted colors, large simple shapes readable at very small size, isolated on a plain flat solid magenta background
```

##### Open items for this class

- **Lore family language.** Every zone belongs to the order, unstable or momentum
  family, and that family defines its visual language (`Concept_Document.md`
  3.2.4.1). The Gilded Deck's family has not been recorded here, and neither has
  which of its choices are family language (field treatment, how particles move)
  and which belong to this zone alone (the ship). Decide before the second zone of
  that family, or the first zone becomes the family by accident.
- **What the tint means.** Either the tint derives from the placing Role's accent
  — keeping one color-identity system — or it signals ally versus enemy ownership,
  which is a second system.
- **Enemy-placed zones.** Decide whether ownership is shown at all, and if so
  whether by tint, a marker, or nothing.
- **Charge readout.** Whether remaining charges show as a number, as particle
  density, or both.
- **Arrival and dissipation.** How a zone appears when placed and leaves when its
  last charge is consumed. Engine animation, but one convention across all zones.

#### 13.3.2 Turn bar passive overlays

A passive that acts on a stretch of the turn bar around its holder — the
Warlord's Shield Wall, the Diviner's Foresight, the Tactician's Plan — shows
that stretch as an overlay. It takes 13.3.1's ranking and substitute rules;
what differs is below.

- **An area, not an object.** The overlay fills the whole covered stretch edge
  to edge, so the player reads every pixel of it as affected. No centerpiece,
  no particles, and no background, so no key color is needed.
- **The far end is the boundary.** One heavy shape closes the outer edge.
  The holder's edge stays open.
- **One half, mirrored in the engine.** Author the side that extends to the
  left of the holder, holder at the right edge; the engine mirrors it for a
  two-sided passive. Nothing is drawn along the holder's edge, or the mirrored
  pair shows a doubled line through the holder. A one-sided passive uses the
  half alone.
- **Size.** Turn bar 1240 px; each half is its percentage of that by 74 px
  (Shield Wall, 15%: 186 × 74). Generate at 8× and downscale.
- **The motif is the character's element from outside reality** (8.1), reduced
  to a few large shapes in the Role's accent family. Opacity is set in the
  engine.

**Shield Wall (Warlord).** Generated as the right-hand half and flipped
horizontally afterwards.

woodcut print style illustration, a flat panel of leaded stained glass filling the entire image edge to edge, seen straight on, shaped as one half of a rose window: five straight lead lines radiating out from the middle of the left edge and fanning across the panel toward the right, crossed by one curved lead line arcing from the top edge to the bottom edge halfway across, dividing the glass into twelve large panes, the panes alternating soft muted pale steel blue-grey and pale ash grey, the outermost panes along the right side in muted pale brick red, the right edge closed by one thick upright bar of dark iron running from the top edge to the bottom edge, painted muted deep brick red, its top and bottom ends each finished in a small curled hook turning inward, two or three carved lines across the larger panes, lead lines and outlines drawn in darker shades of each color, flat color fields, soft muted colors, gentle low contrast, large simple shapes readable at very small size, the glass cut off flat and straight along the left, top and bottom edges of the image

### 13.4 Layout and screen inventory

> **Not yet written.** One entry per screen, each with its grey-box (4.3) before
> any art is generated.

### 13.5 Reward reveal panels

Spending a Fortune's Favor (`Concept_Document.md` 3.6.3) fills the screen with
nine irregular panels, one at a time: one per reward slot, fillers for the rest,
the last always in the center. The last lands as a tease and resolves either into
a large reward or into the champion reveal, where the panels blow outward.

The rule set is the place screens' (10.5.6); exemptions in 1.1. The panels are
the game world, not prints: chiaroscuro (12.4) was tried and set them apart from
the champions and gear (17).

#### 13.5.1 The panel net

- **One generated image, cut into pieces.** Each cell gives a mask (its blank
  interior) and a border (the selection grown by the border width). Shared lines
  sit in both neighbours, so every shard flies off with its full edge.
- **Name every cell separately** by position, shape and size, with a tilted
  center panel slightly off center. A pattern word for the layout returns one cell
  repeated (5.4).
- **Borders continuous, closed and even; cells blank white**, so a cell
  selection cannot leak. Generate wider than the screen.
- **Engine:** the mask Sprite2D clips its content child (Clip Children "Clip
  Only"), the border draws above it, particles sit outside the mask. Export pieces
  at full canvas size so they align with no offsets, or trim and record offsets
  where memory matters.

#### 13.5.2 Panel art

- **Square.** Outer-cell art may land in any cell, so the subject sits compact
  inside the inscribed circle and the background runs to the edges. The center
  cell's shape is known; the large rewards and the tease are composed for it.
- **The place-screen opening block, seven bands, then the saturation split:**
  the hall in low-saturation warm browns, the reward and festive objects the only
  bright shapes, fine engraved hatching on shadow sides only. Dense hatching and
  a dark tone carrying the background came back too dark to celebrate.
- **Three large background shapes**, the hall pushed back behind the reward.
  Hands and figures at the edges pull focus from it.
- **Each panel its own festive props;** a small/big pair may share. Silver:
  lanterns, bunting, tankards. Supplies: hearth, flower garland, fiddle; then
  candle chandelier, painted banner, tapped barrel.
- **State what everything rests on** — *every coin resting on the heap or the
  table*. A loose object with nothing to throw it reads as an error.

#### 13.5.3 Reward, filler and tease

- **Reward:** warm lantern, fire or candle light in a festive hall.
- **Filler:** the same hall the morning after — cool grey window light,
  grey-browns and slate, the party's props spent (tipped tankards, burnt-down
  candles, fallen bunting, a left fiddle). No reward object, ever.
- **Tease:** a closed stage curtain, light at its gap and hem, darker than the
  rewards but not grey. No figure, since it can resolve either way. A reward
  crossfades in; a champion blows out from the gap.

#### 13.5.4 Particles

- **Sheets** on the place-screen opening block, white key (18), objects in a grid
  with wide gaps. A flat icon block returned cheap, simple objects next to the
  panels.
- **Coins as flipbook rows:** face, half-tilted, edge-on. Equal canvas per frame,
  centered on one point, driven by `CanvasItemMaterial` particle animation.
- **Glow and motes are engine textures.** A champion's burst takes its rarity
  color (11.5).

#### 13.5.5 Approved prompts

**Silver, large (center)**

```
bold woodcut illustration with engraved structural linework and visible gouge marks, thick black contour outline on every mass, flat color fields, hard-edged shadows, no gradients, seven value bands, the table, walls and rafters held in low-saturation warm browns, the lanterns, the bunting, the brass fittings and the coins as the only saturated or bright shapes, fine engraved hatching on the shadow sides of the strongbox and the table edge, a large open iron-bound wooden strongbox with brass corner fittings seen close up, filling most of the frame, on a heavy dark walnut tavern table, its lid thrown back, overflowing with a great heap of eight-sided octagonal silver coins with straight flat edges and sharp corners, the heap rising above the rim and sliding over its front edge, coins spilled across the table in a wide fan in front of it, two octagonal coins leaning on edge against the front of the strongbox showing their flat sides, every coin resting on the heap or the table, the coins in cool pale silver grey with bone white glints along their edges, behind it a brightly lit festive hall shown in three large shapes: a string of four round paper lanterns in warm saffron and vermilion sagging across the top of the frame, two broad swags of bunting flags in vermilion, teal and cream hanging from the rafters on both sides, and two pewter tankards standing at the far end of the table behind the strongbox, partly hidden by it, cream foam on their rims, the hall in warm amber lantern light with its shadows falling into deep plum, the hall pushed back behind the strongbox as large flat fields with a few broad lines, the heaviest carving on the coins and the strongbox, lantern light falling on the heap as flat hard-edged lit shapes
```

**Filler — tipped tankards**

```
bold woodcut illustration with engraved structural linework and visible gouge marks, thick black contour outline on every mass, flat color fields, hard-edged shadows, no gradients, seven value bands, everything held in low-saturation grey-browns and cool slate, a heavy dark walnut tavern table after a feast seen close up at the center of the frame, three empty pewter tankards tipped over on their sides, a pool of spilled ale spreading across the boards and dripping over the table edge, a stool knocked over on the floor beside the table, one crumpled napkin, pale grey morning light falling from a window at the upper left as flat hard-edged shapes across the table, the hall behind held as large flat quiet fields in cool slate with a few broad lines, the heaviest carving on the tankards and the spilled ale
```

**Tease (center)**

```
bold woodcut illustration with engraved structural linework and visible gouge marks, thick black contour outline on every mass, flat color fields, hard-edged shadows, no gradients, seven value bands, the floor, walls and rafters held in low-saturation warm browns falling into deep plum shadow, the curtain and the light as the only saturated or bright shapes, a small raised wooden stage at the end of the hall seen close up, filling most of the frame, closed by a heavy pair of drawn curtains in deep crimson velvet with a gold fringe along the hem and gold tasselled tiebacks hanging loose, the curtains falling in tall straight folds carved as flat hard-edged bands, one broad hard-edged beam of warm saffron light falling on the curtains from the upper left as a flat cut shape, a bright sliver of bone white light glowing through the narrow gap where the two curtains meet and spilling out beneath the hem across the stage boards, the faint outline of an unclear shape pressing against the cloth from behind, the hall around the stage held dark and quiet as large flat fields with a few broad lines, the heaviest carving on the curtain folds and the fringe, the stage boards catching the spilled light as flat hard-edged lit shapes
```

### 13.6 Emblems of the gods

One flat color, the symbol cut out of an octagon with a thin cut-out ring, the shape
of the silver coin. The images in `Assets/Champ_Collector/Icons/God_Emblems/` are
white and take their color in the engine.

| God | Symbol | Color |
|---|---|---|
| Adventure | A road winding between two mountains to a four-pointed star | Green `#1A5836` |
| Rules | Scales balanced on a pen nib | Blue `#243A7A` |
| Magic | A solid triangle that could not exist | Violet `#582870` |

An emblem shows what its owner stands for; events in their history stay out of it. What
each one means is in `Concept_Document.md` 4.1.

- **Accepted quests:** a worn green print of Adventure's emblem.
- **Attention Waystone:** all three symbols without the octagon, carved in gold.

---

## 14. Effects and VFX

### 14.1 Rules

Effects are the one place the accent may exceed its budget, because they are
transient. Everything else holds.

- **Same thick black outline**, even on magic. An unlined glow does not belong to
  this game.
- **Shape over glow.** Radiating lines, chunky sparks, solid smoke masses, cracked
  rings. Not soft bloom.
- **Effects inherit the caster's accent color.** This is the single strongest
  reinforcement of the identity color system.
- Generate on **plain black or plain white**, keyed out afterward, never on a
  scene.
- **Turn bar zone particles are not VFX** for these rules. They follow 13.3.1.

### 14.2 Where the juice actually comes from

Most perceived impact is code, not art, and costs far less than more VFX assets:

- Whole-sprite squash and stretch via Tween on `scale`, plus `skew`
- Hit-flash shader, white or the accent color, two frames
- Hitstop of 60–100 ms, screen shake
- Idle bob of 2–3 px plus 1–2% scale on a long sine

Build this layer before commissioning more effect art.

### 14.3 Status effect visual language

> **Not yet written.** A status is on a target for several rounds and must be
> visible on the sprite, not only in the status bar. Needs a persistent-effect
> vocabulary distinct from the transient hit effects above.

### 14.4 Impact and cascade library

> **Not yet written.** The burst resolves as a visible sequence of Echoes
> (`Concept_Document.md` 1.1.5): escalating tempo and magnitude across many
> resolutions. Needs a shared impact set and a rule for how an Echo differs
> visually from the action that spawned it.

---

## 15. Animation

Cutout skeletal animation suits this style — flat fields and hard outlines survive
being chopped apart.

- **Give every cut piece its own closed black outline.** Half-committing, where
  some edges are lined and some are raw, is the failure mode.
- **Cut with generous overlap**, not at the joint. Round the end of each limb
  piece so rotation sweeps inside the shape.
- **Three-quarter view costs extra work**: the far arm and leg are occluded and
  must be redrawn, plus whatever sits behind each piece.
- **Sprite2D on Bone2D** for rigid limbs. Polygon2D skinned to Skeleton2D only for
  genuinely soft things (tendrils, coat hems).
- **Keep the eyes on their own layer.** They are hand-placed and they are the
  first thing that breaks when a head piece rotates.

**Do the cheap layer first** (14.2). At 300 px on a phone, whole-sprite
squash/stretch plus hit-flash plus hitstop delivers most of the perceived quality.

**Middle option:** generate 3–4 pose variants per character and hard-cut between
them, no tweening. Limited animation is period-correct, hides a multitude of sins,
and plays better with generated art than rigging does.

---

## 16. Marketing and out-of-game art

> **Not yet written.** Store capsules, screenshots, wordmark and key art are
> consumed by players and fall under the same disclosure obligation as in-game art
> (18). They also break the composition tail in 4.2 — a capsule is a composition,
> not an isolated figure — so they need their own rules rather than an exception
> granted case by case.

### 16.1 Logo and wordmark

> **Not yet written.** Studio name is settled; the wordmark treatment is not.

### 16.2 Store capsules and screenshots

> **Not yet written.** Sizes, which champions appear, and whether capsule art is
> generated or composited from approved assets.

---

# Part III — Record and process

---

## 17. Do not retry

Directions that were generated and judged, or ruled out on a stated ground. Each
line is a trap, not a history; the rule it produced lives in the section named.

**Faces and proportion**

- Enlarged head plus enlarged eyes. Moving both dials at once is the cartoon
  recipe (8.4.1).
- Bone white eyes glowing out of a shadowed upper face. A horror device (8.4.1).
- A face-structure cluster with no stated age. Returns the model's default
  forty-year-old handsome man (8.4.2).
- Skin as a fully flat field, or skin left unconstrained. Both endpoints were
  reached by adjective; the answer is a count and a mark weight (8.4.1).

**Character concepts**

- A pale nobleman in a high-collared coat. Lands on Dracula, cape and fangs
  included (5.3).
- A frail wilderness outcast. Reads as an NPC; low status is what "shunned" looks
  like (8.1).
- Torn strips, bare chest and a notched blade. Reads as a barbarian (5.3).
- A plain working coat and flat cap. Removes all fantasy content (8.1).
- A soft floppy cap, wide grin and a wiry build. Cartoon; `wiry` shrinks the body
  and makes the head read as oversized (5.2).
- A field surveyor in a travel coat, gaiters and pack roll. Fleeing the wizard
  basin with travel vocabulary lands in the outdoorsman basin (5.3).
- Historically accurate props — a lancet cane, a hand bellows, a chest rack of
  vials. Legible, mundane, and the rack duplicated another Role's chest (5.3, 8.1).
- `heavy broad-built` plus `barrel chest` plus a round-and-heavy face. Returns fat
  rather than powerful (8.7.2).
- A jagged raw crystal with smooth spheres grown out of it; a cluster of small
  spheres in rope netting; spheres strung together and held. Two shape languages
  read as growths on a rock; small spheres die in the quantize step; a hanging
  strand nibbles the contour (8.1).
- A real object given an invisible property — a seized vault door that pulls
  enemy blades onto itself. Shows only a door with blades in it; the intent
  cannot be inferred from the image and it does not intrigue (8.1).
- Leaded glass panes in an iron lattice on a squared slab. Returns a window, not
  a shield (5.3, 8.1).
- A garment hue chosen for contrast with the accent alone — a saturated bottle
  green tabard under a red accent on an Iron Ledger figure. The green became the
  character's color and is off-faction (3.5).

**Prompt and rule failures**

- `the rest of the body held as large flat angular panels with only sparse
  structural marks`. Empties every part of the figure the focal region does not
  name (8.6.1).
- A desaturated garment main, taken as a default nobody wrote. Produces a roster
  of beige (3.5).
- Appearance left unstated. Returns the same head every time and the roster
  converges while every individual output passes its checklist (8.4.6).
- Banning region labels in the face clause. Feature nouns alone cannot reach an
  intended regional read; a controlled pair showed no costume drift (8.4.6).
- A stage-wide empty-center rule. Makes a dense biome impossible to build (10.1.1).
- Requiring backgrounds to carry no character accent. Hue exclusivity is not what
  the accent system rests on (10.1.1).
- The floor as a near-invisible strip. Characters do not fit a stage laid out that
  way (10.3.3).
- One silhouette family per Role, with any shared family treated as a design
  problem. Two-word families cannot stay unique across a roster with several
  characters per Role; the composite in pure black is the test (8.3).
- Reading "element from outside reality" as magic only. A shape or material no
  culture made qualifies just as well (8.1).
- A design that depends on reading as glass. Without transparency the woodcut
  returns stone or crystal; leave transparency to an engine shader, or accept a
  crystal reading (9.6.2).

**Icons and skill art**

- Skill art on the flat icon rules. Comes back too simple and reads as cartoon —
  the rules remove the carved line (12.4).
- Passive icons on the flat icon rules. The same finding at 40 px (12.6).
- Passive icons as chiaroscuro prints. At 40 px the key block's hatching falls
  below one pixel and the tone blocks smear. Revisit only if passives get a larger
  display (12.6).
- Skill art in Renaissance black-line, white-line wood engraving, ukiyo-e or
  expressionist woodcut. Not failures, but chiaroscuro is closest to this guide's
  flat-band foundations. Revisit only if chiaroscuro fails at display size (12.4).
- Chiaroscuro for champions or in-world scene art. Coherent as a print, but a
  champion reads as a picture from a page rather than a figure acting, and comes
  back monotone with no outline. Kept for skill art (12.4, 13.5).
- Skill art tone blocks from one hue family, such as warm ochre and deep rust, or
  the accent paired with a garment main next to it on the wheel. Leonardo merges
  them and returns a single-color print that loses contrast at small sizes
  (12.4.4).
- Zone art as single-ink shapes recolored by `modulate`. Technically flexible, but
  waves are expected blue and white and the ship colored (13.3.1).
- A Relic as a plain object with one strange trick. Reads as a lesser magical
  item, not a find; it needs the ornate finish as well (11.6).
- A single boot for a Boots item. Boots are a pair (11.2).
- A knife as an Off-Hand. Reads as a weapon (11.2).
- A reagent as a carved pointing hand on a waymarker post, its finger stretched
  long. Generated and rejected (11.3).

**Creatures**

- Magic artifacts or ruin stone embedded in a creature. Reads as a prop stuck on
  an animal, not a mutation (9.4).
- A lower jaw split into gaping mandibles. Reads as stock horror (9.4).
- The old fodder tier — `minimal interior detail, large simple shapes, three
  values`. Returns a barren figure with two features (9.1).
- A humanoid creature told apart from a person by material and color only.
  Returns a human with odd skin (9.4).
- Round bone white eyes on a creature. The cartoon cue that survived every other
  fix (9.4).
- A creature from the neighbouring variant's fauna — an insect in the Ruins.
  Reads as the wrong place (9.4).
- A subject block with no mood words. Returns a harmless figure whatever the
  pose (5.2).
- Bone as corpse flesh on fodder — skin over bone, ribs pressing through, human
  arms walking as legs. Body horror (5.3, 9.4).
- Broken statue pieces blended into a beast. The seamless joins read as a
  generation error, not a design (9.4).

**Environment elements**

- Flat color fields with no engraved linework. Reads as a vector cartoon prop
  (10.3.7).
- A bone white highlight edge on floor clutter. A comic-book ink cue against a
  black contour (10.3.7).
- Counts on organic elements. Every blade placed and nothing growing (5.4).
- Ground-lying floor elements as generated art — mud pools, paving, fungus rings,
  root runs, flat leaves. A generator cannot be held to a consistent
  foreshortening (10.3.3.1). Straight-down tiling textures are a separate class
  (10.7.1).
- An oversized fallen leaf, lying, propped or leaning. Lying it is a dark dash;
  leaning it needs something to lean on that the scatter system will not provide
  (10.3.3.1).
- Shelf fungi as a floor element. Correct in form, wrong band — brackets want a
  trunk (10.6.1.1).
- Floor clutter desaturated wholesale. Gives a jungle floor of grey, dead-looking
  plants; quiet is a contrast instruction (10.3.9).
- Baked ground patches under floor elements. A patch lands wrong on every floor it
  was not drawn for and trades one hard edge for another (10.3.8).
- Magenta or bright green as the key color for environment elements. Both fringe a
  muted palette under a black contour (10.3.7).
- A ruin named as the subject with growth described on top of it. Returns a clean
  ruin with a little moss; *heavily overgrown* does not move it (10.3.7).
- Three colossal subjects on one sheet. The model crops their sides to fit them,
  and a narrow column leaves no room for growth on the subject (10.3.7).
- *Filling the frame* on a subject meant to be seen whole. Returns it cropped at
  the edges (10.3.7).
- A midband element muted from edge to edge under the floor's quiet rule. A jungle
  trunk comes back grey-brown and dead (10.3.10).

**Hub screens**

- The battle-stage mood on a hub — Jungle scene light, dark recession, muted grey
  stone. Bleak and empty, not lived in (10.5.1).
- A hub camera at character chest height. Reads as setting out, not overview
  (10.5.2).
- A hub camera above the canopy. Flattens the tiers into a map, and the light
  shafts lose their cause (10.5.2).
- Places told apart by wording such as *standing clear against darker growth*.
  Nothing drawable separates them; enclosures and their own light do (10.5.4).
- Engraved detail asked of every mass on a hub. The places sink into the rock
  around them (10.5.4).
- A scene figure built on the champion rules (section 8). Reads as pasted onto
  the plate (10.5.7).
- A foreground prop cropped by both side edges. The visible edge shows a box
  cut in half in game (10.5.7).

---

## 18. Operational notes

**Lock the model and settings.** Same Leonardo model, same Style Reference /
Elements, same generation settings across the whole set. Record them here once
chosen. Changing model mid-roster is the fastest way to break cohesion.

**Transparent background.** Not offered on the project's current model.
Elements, gear and reagents go back to the white key in 10.3.7, and zone art to
13.3.1's magenta. Wherever a section below says to generate with transparency,
read the white key until a model with it is locked (above).

**Pass and record prompts whole.** A subject block sent without the general block
in front of it loses the entire woodcut style. Every prompt handed over for
generation, and every prompt recorded as approved, includes the general block in
full and is recorded verbatim as generated.

**Composite early.** Perspective and value problems are obvious in a composite and
nearly invisible when looking at assets one at a time in a browser tab. Never
accept a character without dropping it into the battle scene next to one already
approved.

**Document ownership.** This guide owns style. Do not restate slot tables, accent
hexes or prompt blocks in `Concept_Document.md`; where the two disagree, this
guide is correct and the concept document is stale.

**Steam disclosure.** Valve requires disclosure of AI-generated content that ships
with the game and is consumed by players, including in-game art and store-page
marketing. AI dev tools used behind the scenes are exempt under the January 2026
rewrite. Write the disclosure as the public-facing document it is — it appears on
the store page.

**Commercial terms.** Confirm the Leonardo plan tier grants commercial rights and
the export resolution needed before building further on this pipeline.

---

## 19. Open decisions

### 19.1 Retrofit questions

The roster and the floor set predate several current rules. All four are the same
shape of question, and the answer to each is a composite, not a guess. Settle them
together, at six characters rather than at fifteen.

- **The pre-lever five.** Whether the saturation levers (3.5) are a requirement or
  a permission, and what happens to the characters approved under the old
  arithmetic.
- **Characters approved before 8.4.6.** Generated without a stated skin row, face
  cluster or hair mass, so they sit mostly on the model's default head.
- **Characters approved before the three-level detail spec.** The cheapest of the
  four, because it is a one-clause change rather than a redesign (8.6.1).
- **The Jungle grass tufts.** They predate both the engraved-linework finding and
  the color policy (10.6.1.2). Composite them beside the rocks and mushrooms before
  regenerating.

### 19.2 Characters

- **Whether the region label holds.** 8.4.6 was revoked on one character's
  evidence. Watch the next two: if either shows costume drift from the label,
  record it in 17 and narrow the rule rather than restoring the ban wholesale.
- **Appraiser act placement.** `Concept_Document.md` 5.5 lists him under Act 1
  Reclaimed City; his toothed wheel is Clockwork Spire vocabulary. Either the
  concept document moves him to Act 2 or it records the guild-assayer framing that
  reconciles the two (8.7.2).
- **Diviner composite.** Pending against the Plague Doctor and the Thief before she
  is marked approved (8.7.3).
- **Warlord composite.** Pending against the Bloodmage, Bar Brawler, Jester and
  Scholar before he is marked approved (8.7.4). The Jester check also decides
  whether 2.2's "one light-dominant Role" holds with a parchment-tabard Warlord on
  the roster, or needs the same composite-first wording 8.3 now has.
- **Silhouette table retrofit.** The families in 8.3 were written as allocations.
  They are now a record; entries for Roles with no approved character are
  placeholders and can be rewritten from the figure when it is approved.
- **Occupation clauses in the approved prompts.** 5.7 says they do not belong in
  prompts; 8.7.1 carries one. Leave it as recorded-as-generated, or
  strip it on the next revision.
- **Spore Hound at the new tier.** Approved under the old three-value fodder
  tier; regenerate with the 9.1 detail spec and world-wear (9.4) before locking.
- **Mood words or design.** The Stained-Glass Figure gained its menace when mood
  words, a predatory body plan and dark glass arrived together (9.6.3). Run the
  9.6.4 prompt once with `wary and dangerous, crouched low` replaced by `crouched
  low`; if the threat holds, narrow 5.2's mood-word rule.

### 19.3 Environments

- **The contrast budget is untested.** The Jungle midband is the first stage dense
  enough to test 10.1.1; if a band-3 foliage mass behind a champion is not enough
  separation at target size, the budget needs a stated minimum rather than "a band
  or two".
- **Midband detail budget.** No finding yet for how much detail a midband element
  carries relative to a champion standing in front of it (10.3.2).
- **Where the stage's loudest chroma sits.** The ground mushrooms, the growth on
  the trunks and the giant blooms all carry saturated color, and coral red and
  violet appear in all three. The proposal is blooms loudest, trunk growth a step
  below, mushrooms as they are; the composite decides it (10.3.10).
- **The trunks against the contrast budget.** A colossus is the one midband element
  large enough to sit entirely behind a champion. It is the first thing to check on
  the Jungle composite (10.3.10).
- **Swallowed ruin fragments in Ruins.** They were planned to carry over, but as
  approved they are mostly jungle growth. Either that reads correctly for a ruin
  the forest swallowed, or Ruins gets its own fragments with the growth dropped.
  The stone is a neutral cool grey rather than the floor rocks' grey-green, so that
  it can sit under the violet light; whether the LUT reconciles it with the rocks
  on the Jungle stage is unchecked (10.6.1).
- **World-specific midband elements.** Seven candidates are listed in 10.6.1.1 and
  none is chosen. Without at least one, the Jungle catalog is a plausible real
  jungle and nothing in it could only grow in this world.
- **What the floor shader owes.** Puddles, wet patches, paving and worn paths were
  all handed to the shader (10.3.3.1), which has no specification yet. Decide what
  it draws before the Jungle stage is called finished, or the band ends up as bare
  fill plus three standing elements.
- **Whether the floor set is biome-specific.** Three elements at three variants is
  nine slices for one variant, and eight variants are in scope (10.6). Decide how
  much is generic ground clutter recolored per variant before generating the second
  one.
- **The white inner city.** A light-dominant environment against figures that are
  half band 1. Either the midband keeps committed darks or the character rules bend
  for one variant (10.6).
- **Overworld camera.** Vista or high-above, one convention or per area (10.4.1).
- **One point-of-interest language or two.** The overview screens (10.4.2) and the
  Adventure map (10.7.2) both need clickable points with states. Answering them
  separately teaches the player two vocabularies.
- **Selection panel palette method.** Named hues or a stated saturation split
  (10.8.6).
- **Hub figures.** Whether a few tiny distant figures improve the lived-in read,
  or the hub keeps the no-figures rule (10.5.4).
- **Hub click affordance.** How a place shows it is clickable and its states; share
  the answer with 10.4.2 and 10.7.2.
- **Hubs for the Spire and the Iron Ledger.** The ceiling rule held from canopy to
  cave roof; whether it carries to a desert and to an open city is untested (10.5.2).
- **Hub and place screen post-processing.** Overlay only is untested (6).

### 19.4 Icons, UI and pipeline

- **Rarity colors versus accent colors.** Two color-identity systems competing for
  the same player attention (11.5). Decided for the champion reveal: rarity color
  (13.5). Gear is still open, and Relics add a third candidate: their one
  saturated material (11.6).
- **The style split.** Skill art is chiaroscuro; champions, gear, environments and
  the reward panels are full-color Lit Woodcut, and side by side they read as two
  styles. A unified-look test is planned (12.4, 17).
- **Alchemist brews.** The one reagent exception to the object rule (11.3); no
  visual direction yet.
- **Reagent and Relic hues.** Both catalogs spread one saturated material across
  their entries; whether they must avoid each other's hues is undecided (11.3, 11.6).
- **Kiln Brand's guard.** Kept for now, but a whole kiln stacked on a knife (11.6).
  Rework with kiln elements worked into the guard.
- **Gear icon post-processing.** Whether quantize keeps the engraved detail and
  pierced openings, and whether masking a standard item's soft-color part out of
  it leaves a visible seam (6, 11.7).
- **Skill art display size.** One illustration per skill or two assets — tooltip
  art plus bar icon — decided once the skill-bar size is known (12.4.7).
- **Element color or caster accent** in the skill art accent block, when the two
  clash (12.4.7).
- **Partner tone lock.** Eighteen of the twenty pairings in 12.4.4 have not been
  generated yet. Lock each hex after its first piece, and settle Scholar in 8.9.1
  first (12.4.7).
- **Background convention for skill art.** Make the sparse cut-line field the
  default, or state what earns a scene (12.4.7).
- **Foresight passive subject.** The Diviner's actives deliberately leave the
  crystal shards free of the passive (12.4.5), and no replacement subject has been
  chosen (12.6.1).
- **Passive icon post-processing.** Full pass or overlay only, once the quantize
  step has been tried on engraved grit at 40 px (12.6.6).
- **Grafting and thread-stance buttons.** Passive icon class, their own class, or
  UI chrome under 13.1 (12.6.6).
- **Zone tint meaning.** Caster accent or ally/enemy ownership (13.3.1).
- **Zone lore family language.** Which Gilded Deck choices belong to its family and
  which to the zone alone (13.3.1).
- **Model and settings lock.** Not yet recorded (18).
- **Node icon colors.** Proposals in 12.3. The five older icons need regenerating
  on 12.2 before the set is locked, and `Concept_Document.md` 7 asks for an
  explicit decision on any new color-coded system — record it there.
- **Non-negotiable 7 retrofit.** Selection panels (10.8) and the Jungle grass tufts
  (10.6.1.2) were approved without the carved line; decide whether they get it or
  an exemption.
