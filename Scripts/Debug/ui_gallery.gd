## Shows the theme's controls and the game's slots side by side, to judge UI art outside the game.
## Run the scene on its own; the Normal sample also reacts to the pointer.
class_name UIGallery extends Control

const EMPTY_SLOT_COUNT: int = 4

@export var _tab_bar: TabBar
## In the order of the tabs.
@export var _pages: Array[Control] = []
@export var _hover_samples: Array[Button] = []
@export var _pressed_samples: Array[Button] = []
@export var _item_slots: Array[MenuItemSlot] = []
@export var _reward_slots: Array[RewardItemSlotUI] = []
@export var _shop_slots: Array[ShopSlot] = []
@export var _item_textures: Array[Texture2D] = []
@export var _champion: CharacterPreset

func _ready() -> void:
	_tab_bar.tab_changed.connect(_ShowPage)
	for sample: Button in _hover_samples:
		_HoldState(sample, "hover", "font_hover_color")
	for sample: Button in _pressed_samples:
		_HoldState(sample, "pressed", "font_pressed_color")
	_FillItemSlots()
	_FillRewardSlots()
	_FillShopSlots()

func _ShowPage(p_index: int) -> void:
	for index: int in _pages.size():
		_pages[index].visible = index == p_index

## Draws a resting button with the look its theme gives another state.
func _HoldState(p_sample: Button, p_style: StringName, p_font_color: StringName) -> void:
	p_sample.add_theme_stylebox_override("normal", p_sample.get_theme_stylebox(p_style))
	p_sample.add_theme_color_override("font_color", p_sample.get_theme_color(p_font_color))

## The first row shows a champion with renown, the last slots stay empty.
func _FillItemSlots() -> void:
	for index: int in _item_slots.size() - EMPTY_SLOT_COUNT:
		var slot: MenuItemSlot = _item_slots[index]
		slot.SetRarityBackdrop(_SampleRarity(index))
		slot.SetToolTip("Sample", "Hovering a slot shows the tooltip.")
		slot.level.text = str(index + 1)
		if index < EMPTY_SLOT_COUNT:
			slot.SetHeldObjectTexture(
					TextureCache.GetHeadshot(_champion._texture, _champion._headshot_region))
			slot.SetRenownRank(index + 1)
		else:
			slot.SetHeldObjectTexture(_item_textures[index % _item_textures.size()])

func _FillRewardSlots() -> void:
	for index: int in _reward_slots.size():
		_reward_slots[index].SetTexture(_item_textures[index % _item_textures.size()])
		_reward_slots[index].SetRarity(_SampleRarity(index))
		_reward_slots[index].SetCount(str(index + 1))
		_reward_slots[index].SetToolTip("Sample", "Hovering a slot shows the tooltip.")

## One slot per rarity from the lowest; the last one is sold out.
func _FillShopSlots() -> void:
	for index: int in _shop_slots.size():
		_shop_slots[index].Setup({
			"category": Types.Category.Reagent,
			"payload": ReagentRegistry.REAGENTS.keys()[index],
			"rarity": _SampleRarity(index),
			"price": 250,
		})
	_shop_slots.back().SetSoldOut(true)

func _SampleRarity(p_index: int) -> Types.Rarity:
	return Types.Rarity.values()[p_index % Types.Rarity.size()]
