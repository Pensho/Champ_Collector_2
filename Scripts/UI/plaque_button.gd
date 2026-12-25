## A button on a hung plaque: it drops while held and rises back on release. Its other states come
## from the theme.
class_name PlaqueButton extends Button

@export var _press_drop: float = 0.0
@export var _press_seconds: float = 0.0

var _tween: Tween

func _ready() -> void:
	button_down.connect(_MoveTo.bind(_press_drop))
	button_up.connect(_MoveTo.bind(0.0))

func _MoveTo(p_offset: float) -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween().set_trans(Tween.TRANS_SINE)
	_tween.tween_property(self, "offset_transform_position:y", p_offset, _press_seconds)
