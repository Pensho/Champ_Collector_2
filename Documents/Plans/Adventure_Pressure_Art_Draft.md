# Adventure Pressure Art Draft

Throwaway first draft of the Adventure pressure assets to generate. What works after
generation moves into `Art_Style_Guide.md`; then this file is deleted.

## Images

### Map border
- **Purpose:** a carved stone border along the top of the Adventure map, covering the seam
  between the black header area and the map. The waystone grows out of it at the centre.
- **Placement:** spans the full screen width along the map's top edge.
- **Size:** 1280×12, one image; the game always renders 1280 wide.

### Waystone
- **Purpose:** the Attention meter, a raised section of the map border. Three worn god marks at
  the centre: a balance (Rules), a compass star (Adventure), a cracked spiral (Magic). A carved
  groove runs from the marks out to both ends; a red glow fills it outward from the centre.
  Stakes appear at the groove's outer ends on their way to the map.
- **Placement:** top centre over the map, merging into the border on both sides and extending
  below it into the map.
- **Size:** ~520×48. Each groove half is 224×6, mirrored from the centre.

### Groove glow
- **Purpose:** the red glow filling one groove half; mirrored for the other.
- **Size:** 224×6.

### Pulse glow
- **Purpose:** a red glow behind the waystone that flares when Attention reaches a new level.
- **Placement:** behind the waystone, reaching ~60 px past each side and ~36 px above and below.
- **Size:** ~640×120, soft-edged all round.

### Stake
- **Purpose:** a danger marker. It flies from the waystone to its node and stands in a ring
  around the node, always tip-first toward the node, so one short end must read clearly as
  the point.
- **Placement:** up to 8 in a ring 60 px from the centre of an 80 px node icon, over any
  biome's ground.
- **Size:** ~8×28, drawn tip-down.

### Dust puff
- **Purpose:** particle where a flying stake lands at its node.
- **Size:** small.

### Stone chips
- **Purpose:** particles a removed stake crumbles into.
- **Size:** small.

### Node icons
- **Purpose:** map and preview icons, following the `Art_Style_Guide.md` 12.2 pattern. Quiet: a
  doused lantern. Gauntlet: an armoured gauntlet fist, distinct from the Fight node's crossed
  blades. Mini-boss: a horned helm, distinct from the Boss skull.
- **Size:** 64 px.

### Backpack satchel
- **Purpose:** the Haul button's icon, opening the haul collected so far.
- **Placement:** on the 80×56 Haul button at the map's top left.
- **Size:** 48 px.

## Sounds

- **Stake spawn:** a stake appears at the waystone; short and light.
- **Stake thud:** a stake lands in the ground by its node.
- **Stake crumble:** a stake breaks into stone chips.
- **Item tick:** each haul item appearing in the payout; very short, and must still sound
  right pitched from 0.8× to 1.5×.
- **Payout chime:** the payout's Silver reaching its total.
- **Loss sting:** a short sad phrase, played once when the Lost screen opens.
