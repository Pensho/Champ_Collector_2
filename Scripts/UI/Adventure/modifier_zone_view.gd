## One modifier zone on the map: a faint fill and an outline round its nodes, with the quest's
## particles drifting inside.
class_name ModifierZoneView extends Control

@export var _fill: Polygon2D
@export var _outline: Line2D
@export var _particle_holder: Node2D
## How far the outline keeps from each node's centre.
@export var _padding: float = 0.0
@export var _wobble: float = 0.0
@export var _particle_points: int = 0

var _particle_scene: PackedScene
var _particles: Node

## p_centres are the on-screen centres of the zone's nodes.
func ShowArea(p_zone: ModifierZone, p_centres: Array[Vector2]) -> void:
	var seed_value: int = hash(p_zone.node_indices)
	var outline: PackedVector2Array = ModifierZoneOutline.Build(p_centres, _padding, _wobble, seed_value)
	_fill.polygon = outline
	_fill.color = p_zone.definition.fill_color
	_outline.points = outline
	_outline.default_color = p_zone.definition.outline_color
	_SetParticles(p_zone.definition.particles, ModifierZoneOutline.ScatterInside(outline, _particle_points, seed_value))
	show()

## The quest supplies its particle scene, so it is instanced here; a view keeps it while the
## scene stays the same.
func _SetParticles(p_scene: PackedScene, p_points: PackedVector2Array) -> void:
	if p_scene != _particle_scene and _particles != null:
		_particles.queue_free()
		_particles = null
	_particle_scene = p_scene
	if p_scene == null:
		return
	if _particles == null:
		_particles = p_scene.instantiate()
		_particle_holder.add_child(_particles)
	for emitter: Node in _particles.find_children("*", "CPUParticles2D"):
		(emitter as CPUParticles2D).emission_shape = CPUParticles2D.EMISSION_SHAPE_POINTS
		(emitter as CPUParticles2D).emission_points = p_points
		(emitter as CPUParticles2D).restart()
