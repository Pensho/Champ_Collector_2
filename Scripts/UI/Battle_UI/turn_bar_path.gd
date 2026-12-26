class_name TurnBarPath extends ColorRect

## The ground the turn bar runs along: one winding path whose sections take the color of
## the zone placed on them. The current battle stage supplies the ground color and the
## props that mark the borders between sections.

const NO_SECTION: int = -1

## Props standing on the path's upper and lower edge, at the section borders.
@export var _far_props: Array[Sprite2D]
@export var _near_props: Array[Sprite2D]
@export var _far_prop_max_height: float = 0.0
@export var _near_prop_max_height: float = 0.0

var _zone_colors: PackedColorArray
var _highlights: PackedFloat32Array

func _ready() -> void:
	_zone_colors.resize(Game_Balance.NUMBER_OF_TURN_BAR_ZONES)
	_zone_colors.fill(Color.TRANSPARENT)
	_highlights.resize(Game_Balance.NUMBER_OF_TURN_BAR_ZONES)
	material.set_shader_parameter("zone_colors", _zone_colors)
	material.set_shader_parameter("highlights", _highlights)
	material.set_shader_parameter("path_size", size)
	material.set_shader_parameter(
			"sections_span", Vector2(-position.x, -position.x + get_parent_control().size.x))
	for prop: Sprite2D in _far_props + _near_props:
		prop.material = prop.material.duplicate()

func Dress(p_stage: BattleStage, p_generation_seed: int) -> void:
	material.set_shader_parameter("ground_color", p_stage.GetPathColor())
	var random := RandomNumberGenerator.new()
	if (p_generation_seed >= 0):
		random.seed = p_generation_seed
	var picks: Array[PropPick] = PickProps(
			p_stage.GetClutterEntries(), _far_props.size() + _near_props.size(), random)
	for i in _far_props.size():
		_ShowProp(
				_far_props[i], picks[i] if i < picks.size() else null,
				_far_prop_max_height, p_stage.GetPathColor())
	for i in _near_props.size():
		var pick_index: int = _far_props.size() + i
		_ShowProp(
				_near_props[i], picks[pick_index] if pick_index < picks.size() else null,
				_near_prop_max_height, p_stage.GetPathColor())

## Deals the stage's props like a shuffled deck, so every prop appears before one repeats.
static func PickProps(
		p_entries: Array[StageClutterEntry], p_count: int, p_random: RandomNumberGenerator) -> Array[PropPick]:
	var deck: Array[PropPick] = []
	for entry: StageClutterEntry in p_entries:
		for prop_texture: Texture2D in entry.textures:
			if (null != prop_texture):
				deck.append(PropPick.new(prop_texture, entry.tint))
	var picks: Array[PropPick] = []
	if (deck.is_empty()):
		return picks
	while picks.size() < p_count:
		for i in range(deck.size() - 1, 0, -1):
			var other: int = p_random.randi_range(0, i)
			var swapped: PropPick = deck[i]
			deck[i] = deck[other]
			deck[other] = swapped
		picks.append_array(deck.slice(0, p_count - picks.size()))
	return picks

func SetZoneColor(p_section_ID: int, p_color: Color) -> void:
	_zone_colors[p_section_ID] = p_color
	material.set_shader_parameter("zone_colors", _zone_colors)

func ClearZoneColor(p_section_ID: int) -> void:
	SetZoneColor(p_section_ID, Color.TRANSPARENT)

func SetHighlightedSections(p_section_IDs: Array[int]) -> void:
	for i in _highlights.size():
		_highlights[i] = 1.0 if p_section_IDs.has(i) else 0.0
	material.set_shader_parameter("highlights", _highlights)

func SetHoveredSection(p_section_ID: int) -> void:
	material.set_shader_parameter("hovered_section", p_section_ID)

func _ShowProp(p_sprite: Sprite2D, p_pick: PropPick, p_max_height: float, p_ground_color: Color) -> void:
	p_sprite.visible = null != p_pick
	if (null == p_pick):
		return
	var texture_size: Vector2 = p_pick.texture.get_size()
	p_sprite.texture = p_pick.texture
	p_sprite.material.set_shader_parameter("ground_color", p_ground_color)
	p_sprite.material.set_shader_parameter("stage_tint", p_pick.tint)
	p_sprite.offset = Vector2(-texture_size.x * 0.5, -texture_size.y)
	p_sprite.scale = Vector2.ONE * minf(p_max_height / texture_size.y, 0.6)

class PropPick:
	var texture: Texture2D
	var tint: Color

	func _init(p_texture: Texture2D, p_tint: Color) -> void:
		texture = p_texture
		tint = p_tint
