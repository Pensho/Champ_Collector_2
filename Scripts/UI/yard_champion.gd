## One place in the recruitment yard, with its origin at the champion's feet. The node's scale
## sets how far back the place is.
class_name YardChampion extends Control

## Feet of each picture seen so far, so its pixels are read once.
static var _feet: Dictionary[Texture2D, Vector2] = {}

@export var _silhouette: TextureRect
## Taller pictures are drawn at this height; shorter ones keep their own.
@export var _largest_height: float
@export var _fade_duration: float

var champion: CharacterPreset
var _tween: Tween


func _ready() -> void:
	modulate.a = 0.0


## Fades out whoever stands here, then fades in p_champion; null leaves the place empty.
func StandIn(p_champion: CharacterPreset, p_edge_color: Color) -> void:
	champion = p_champion
	if(null != _tween):
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 0.0, _fade_duration * modulate.a)
	if(null == p_champion):
		return
	_tween.tween_callback(_Draw.bind(p_champion, p_edge_color))
	_tween.tween_property(self, "modulate:a", 1.0, _fade_duration)


func _Draw(p_champion: CharacterPreset, p_edge_color: Color) -> void:
	var texture: Texture2D = TextureCache.Get(p_champion._texture) as Texture2D
	_silhouette.texture = texture
	if(null == texture):
		return
	var drawn_scale: float = minf(1.0, _largest_height / texture.get_height())
	_silhouette.size = texture.get_size() * drawn_scale
	_silhouette.position = -_FeetOf(texture) * drawn_scale
	(_silhouette.material as ShaderMaterial).set_shader_parameter("edge_color", p_edge_color)


static func _FeetOf(p_texture: Texture2D) -> Vector2:
	if(not _feet.has(p_texture)):
		var image: Image = p_texture.get_image()
		var drawn: Rect2i = image.get_used_rect() if null != image else Rect2i(Vector2i.ZERO, p_texture.get_size())
		_feet[p_texture] = Vector2(drawn.get_center().x, drawn.end.y)
	return _feet[p_texture]
