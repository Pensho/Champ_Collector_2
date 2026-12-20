## What a modifier zone claims and how it looks: how many nodes, how far apart they may lie, and
## the outline, fill and particles drawn over them.
class_name ModifierZoneDefinition extends Resource

@export var minimum_nodes: int = 0
@export var maximum_nodes: int = 0
## How far, on the map layout, a node may lie from one already in the zone to join it.
@export var reach: float = 0.0
@export var outline_color: Color = Color.TRANSPARENT
@export var fill_color: Color = Color.TRANSPARENT
## Emits inside the outline; its emitters are given points scattered over the zone.
@export var particles: PackedScene
## The zone stops showing once its heart node is complete.
@export var fade_on_completion: bool = false
