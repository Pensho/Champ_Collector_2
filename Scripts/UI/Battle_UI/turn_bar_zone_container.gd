class_name TurnBarContainer extends Node2D

## Only its color is used: the turn bar path paints the zone's section with it.
@export var background: ColorRect
@export var particles: Array[CPUParticles2D]
@export var label: Label
## Shown in place of the charges on a zone that never runs out.
@export var endless_icon: TextureRect
