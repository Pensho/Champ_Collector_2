## Shows Attention on a carved stone: the groove glows outward from the centre in both
## directions and resets as each level is reached; a glow behind the stone pulses on a crossing.
class_name AttentionWaystone extends Control

@export var _glow_left: Range
@export var _glow_right: Range
@export var _pulse_glow: CanvasItem
## Glows that ride the groove's leading edges while Attention rises.
@export var _edge_glows: Array[Control] = []
@export var _edge_fade_seconds: float = 0.0
@export var _pulse_seconds: float = 0.0
## Seconds every Attention change takes to show, however far it moves the groove.
@export var _fill_seconds: float = 0.0

var _fill_tween: Tween
var _edge_tweens: Array[Tween] = []

## Moves the groove from p_from to p_to Attention, pulsing at each level gained. p_on_done is
## called at the last level gained, or at the end when none is. A new call cancels the running one,
## its p_on_done included.
func Animate(p_from: int, p_to: int, p_level_step: int, p_on_done: Callable) -> void:
	Stop()
	visible = 0 < p_level_step
	var segments: Array[Vector2] = AttentionGauge.FillSegments(p_from, p_to, p_level_step)
	if segments.is_empty():
		p_on_done.call()
		return
	var gains_left: int = segments.filter(func(p_segment: Vector2) -> bool:
		return 1.0 == p_segment.y and p_segment.x < 1.0).size()
	var total_length: float = 0.0
	for segment: Vector2 in segments:
		total_length += absf(segment.y - segment.x)
	_fill_tween = create_tween()
	for segment: Vector2 in segments:
		_fill_tween.tween_callback(_SetGlow.bind(segment.x))
		if segment.x != segment.y:
			var seconds: float = absf(segment.y - segment.x) / total_length * _fill_seconds
			if segment.x < segment.y:
				_fill_tween.tween_callback(_ShowEdgeGlows.bind(seconds))
			_fill_tween.tween_method(_SetGlow, segment.x, segment.y, seconds)
		if 1.0 == segment.y and segment.x < 1.0:
			_fill_tween.tween_callback(_Pulse)
			gains_left -= 1
			if 0 == gains_left:
				_fill_tween.tween_callback(p_on_done)
	if 0 == segments.filter(func(p_segment: Vector2) -> bool:
			return 1.0 == p_segment.y and p_segment.x < 1.0).size():
		_fill_tween.tween_callback(p_on_done)

## Cancels a running change, leaving the groove where it is and the edge glows hidden.
func Stop() -> void:
	if _fill_tween != null:
		_fill_tween.kill()
	for tween: Tween in _edge_tweens:
		tween.kill()
	_edge_tweens.clear()
	for edge: Control in _edge_glows:
		edge.modulate.a = 0.0

## Where each of p_count stakes rises: the groove's outer ends, in turn.
func StakeOrigins(p_count: int) -> Array[Vector2]:
	var ends: Array[Vector2] = [
		Vector2(_glow_left.get_global_rect().position.x, _glow_left.get_global_rect().get_center().y),
		Vector2(_glow_right.get_global_rect().end.x, _glow_right.get_global_rect().get_center().y)]
	var origins: Array[Vector2] = []
	for index: int in p_count:
		origins.append(ends[index % 2])
	return origins

func _SetGlow(p_fraction: float) -> void:
	for glow: Range in [_glow_left, _glow_right]:
		glow.max_value = 1.0
		glow.value = p_fraction
	if 2 > _edge_glows.size():
		return
	var left_x: float = _glow_left.position.x + _glow_left.size.x * (1.0 - p_fraction)
	var right_x: float = _glow_right.position.x + _glow_right.size.x * p_fraction
	var y: float = _glow_left.position.y + _glow_left.size.y * 0.5
	_edge_glows[0].position = Vector2(left_x, y) - _edge_glows[0].size * 0.5
	_edge_glows[1].position = Vector2(right_x, y) - _edge_glows[1].size * 0.5

## Fades the edge glows in quickly and out again by the end of a p_seconds rise.
func _ShowEdgeGlows(p_seconds: float) -> void:
	var fade: float = minf(_edge_fade_seconds, p_seconds * 0.5)
	_edge_tweens.clear()
	for edge: Control in _edge_glows:
		var tween: Tween = create_tween()
		_edge_tweens.append(tween)
		tween.tween_property(edge, "modulate:a", 1.0, fade)
		tween.tween_interval(p_seconds - fade * 2.0)
		tween.tween_property(edge, "modulate:a", 0.0, fade)

func _Pulse() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(_pulse_glow, "modulate:a", 1.0, _pulse_seconds * 0.3)
	tween.tween_property(_pulse_glow, "modulate:a", 0.0, _pulse_seconds * 0.7)
