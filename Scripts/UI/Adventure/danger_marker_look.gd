## The drop shadow and glint shared by every danger marker stake.
class_name DangerMarkerLook extends RefCounted

## Where the shadow sits inside a stake turned by p_rotation, so it always falls toward
## p_screen_offset on screen.
static func ShadowPosition(p_screen_offset: Vector2, p_rotation: float) -> Vector2:
	return p_screen_offset.rotated(-p_rotation)

## Starts the glint at a point in its cycle chosen by p_seed, so stakes don't glint in sync.
static func OffsetGlint(p_body: CanvasItem, p_seed: int) -> void:
	var glint: ShaderMaterial = p_body.material as ShaderMaterial
	if glint == null:
		return
	var period: float = glint.get_shader_parameter("period")
	glint.set_shader_parameter("phase", float(absi(hash(p_seed)) % 1000) / 1000.0 * period)
