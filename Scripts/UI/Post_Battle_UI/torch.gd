class_name Torch extends Node2D

@export var _fire: Node2D
@export var _smoke: CPUParticles2D
@export var _torch: Sprite2D

func SetLit(p_is_lit: bool) -> void:
	_fire.visible = p_is_lit
	_smoke.visible = not p_is_lit
	_torch.use_parent_material = not p_is_lit
