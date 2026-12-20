## Flies danger marker stakes from the waystone to their nodes: each appears at its origin, swings
## out toward its side of the screen, then homes in on its node, tip first. The pool is
## preallocated; a stake beyond it lands at once.
class_name StakeFlightLayer extends Control

@export var _stakes: Array[FlyingStake] = []
@export var _spawn_cue: SoundCue
@export var _land_cue: SoundCue
@export var _spawn_seconds: float = 0.0
@export var _travel_seconds: float = 0.0
## How far a stake swings out sideways before it turns toward its node.
@export var _outward_distance: float = 0.0
@export var _stagger_seconds: float = 0.0

var _flights: Array[Tween] = []

## Calls p_on_landed with each stake's index in p_targets as it lands. A target's position is read
## every frame, so a stake follows its node while the map scrolls.
func Launch(p_origins: Array[Vector2], p_targets: Array[Control], p_on_landed: Callable) -> void:
	for index: int in p_targets.size():
		if index >= _stakes.size() or index >= p_origins.size():
			p_on_landed.call(index)
			continue
		_Fly(_stakes[index], p_origins[index], p_targets[index], index * _stagger_seconds,
				func() -> void: p_on_landed.call(index))

func _Fly(p_stake: FlyingStake, p_origin: Vector2, p_target: Control, p_delay: float,
		p_on_landed: Callable) -> void:
	var side: float = -1.0 if p_origin.x < get_global_rect().get_center().x else 1.0
	var outward: Vector2 = p_origin + Vector2(side, 0.5) * _outward_distance
	var tween: Tween = create_tween()
	_flights.append(tween)
	tween.tween_interval(p_delay)
	tween.tween_callback(func() -> void:
		p_stake.Begin(p_origin)
		p_stake.scale = Vector2.ZERO
		_PlaceOnPath(0.0, p_stake, p_origin, outward, p_target)
		Audio_Handler.Play(_spawn_cue))
	tween.tween_property(p_stake, "scale", Vector2.ONE, _spawn_seconds)
	tween.tween_method(_PlaceOnPath.bind(p_stake, p_origin, outward, p_target), 0.0, 1.0, _travel_seconds)
	tween.tween_callback(func() -> void:
		p_stake.Land()
		Audio_Handler.Play(_land_cue)
		p_on_landed.call())
	tween.tween_interval(p_stake.DustSeconds())
	tween.tween_callback(p_stake.hide)

## Stops every stake in flight without landing it, before the nodes it flies to are replaced.
func Cancel() -> void:
	for tween: Tween in _flights:
		tween.kill()
	_flights.clear()
	for stake: FlyingStake in _stakes:
		stake.hide()

## A quadratic curve through the outward point, so the stake swings out before it homes in.
func _PlaceOnPath(p_progress: float, p_stake: FlyingStake, p_from: Vector2, p_outward: Vector2,
		p_target: Control) -> void:
	if not is_instance_valid(p_target):
		return
	var to: Vector2 = p_target.get_global_rect().get_center()
	p_stake.PlaceTip(p_from.lerp(p_outward, p_progress).lerp(p_outward.lerp(to, p_progress), p_progress))
	p_stake.PointAt(to)
