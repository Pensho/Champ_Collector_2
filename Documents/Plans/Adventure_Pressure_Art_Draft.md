# Adventure Pressure Art Draft

Throwaway first draft of the Adventure pressure visuals and sounds. What works after
generation moves into `Art_Style_Guide.md`; then this file is deleted.

## Attention: the waystone

- A low, wide carved stone band in the current Attention bar's place. Three worn god marks
  at the centre: a balance (Rules), a compass star (Adventure), a cracked spiral (Magic).
  A carved groove runs from the marks to both ends. No numbers.
- Rising Attention: a red glow slides along the groove outward from the centre on both sides.
  Filling it to the ends gains a level and the glow resets; falling Attention drains it. While
  it rises, a small gradient ellipse rides each leading edge, fading in and out quickly.
- Crossing a level:
  1. Spawn: a red gradient glow pulses behind the stone; one red stake per placed marker
     appears at the groove's outer ends, in turn.
  2. Travel: each stake swings out toward its side of the screen, then homes in on its node at
     an even, unhurried pace, tip always pointing at the node; past the map edge if the node is
     off screen.
  3. Land: the flying stake vanishes in a dust puff and the node's marker stake drops into
     place with a thud.

## Danger markers

- One red stake per marker, spaced evenly around the node. A new one drops in.
- A removed or cleared marker's stake crumbles into stone chips.
- The count badge only shows past about 6 stakes.

## Haul payout

- Same for Victorious and Retreated.
- Slots pop in over a fixed total time, with a cap per slot.
- Each slot plays a short tick; pitch rises linearly from a minimum to a maximum across the
  items, so the last always lands on the maximum.
- Silver counts up from 0 while its font grows, snaps back at the final value, bursts
  `Silver_Reward_Particles.tscn` and plays a chime.

## Loss screen

- Supplies paid first. Lost items tint red, drop out of their slots and fade; Silver counts
  down. One sad sting plays once.

## Node icons

- Quiet: a doused lantern. Lie low plays a hush.
- Gauntlet: an armoured gauntlet fist.
- Mini-boss: a horned helm.

## Quest areas

- An irregular outline around the area's nodes, a highly transparent fill inside it, and
  particles themed by the quest. Each quest supplies its own colours and particle scene.
- Placeholder: neutral colour, no particles.

## Assets

| Asset | Size |
|---|---|
| Waystone band: god marks and groove | ~520×48 |
| Groove glow fill | groove size |
| Pulse glow behind the stone | ~640×120 |
| Leading-edge ellipse | ~16×32 |
| Red stake, flying and on the map | ~16×40 |
| Dust puff and stone chip particles | small |
| Node icons: doused lantern, gauntlet fist, horned helm (`Art_Style_Guide.md` 12.2 pattern) | 64 px |
| Backpack satchel | 48 px |

Sounds: stake spawn, stake thud, stake crumble, hush, item tick (placeholder
`soft_tick.wav`), payout chime, loss sting.
