class_name ShopSlot extends Control

const SECONDS_PER_DAY: int = 86400
const SECONDS_PER_HOUR: int = 3600
const SECONDS_PER_MINUTE: int = 60
const SOLD_OUT_PICTURE: Color = Color(0.4, 0.4, 0.4, 1.0)
const SOLD_OUT_TEXT: Color = Color(1.0, 1.0, 1.0, 0.5)
const RARITY_TEXT_LIGHTENING: float = 0.35

@export var _ID: int = -1
@export var _tooltip: ToolTip
@export var _rarity_frame: RarityFrame
@export var _label_name: Label
@export var _label_rarity: Label
@export var _price: Control
@export var _texture_rect_silver: TextureRect
@export var _label_price: Label
@export var _button_buy: Button
@export var _label_sold_out: Label

var _entry: Dictionary

func Setup(p_entry: Dictionary) -> void:
	_entry = p_entry
	_rarity_frame.SetPicture(_IconFor(p_entry))
	_label_name.text = _NameFor(p_entry)
	_texture_rect_silver.texture = ResourceHandler.SILVER_COIN_SMALL_TEXTURE
	_ShowRarity(p_entry)
	_tooltip.title_text = _label_name.text
	ClearSoldOut()

func ClearSoldOut() -> void:
	_ShowSoldOut(false)
	_label_price.text = str(_entry["price"])
	if(Types.Category.Gear == _entry["category"]):
		_tooltip.SetItemText(_label_name.text, GearItemText(_entry))
	else:
		_tooltip.ClearItemText()
		_tooltip.description_text = _DescriptionFor(_entry)

func SetSoldOut(p_sold_out: bool) -> void:
	if(not p_sold_out):
		return
	_ShowSoldOut(true)
	_label_sold_out.text = "Sold Out"

func SetFavorCooldownDisplay(p_seconds_left: int) -> void:
	_ShowSoldOut(true)
	_label_sold_out.text = tr("{time} left").format({"time": _FormatCooldown(p_seconds_left)})

func _ShowSoldOut(p_sold_out: bool) -> void:
	_price.visible = not p_sold_out
	_button_buy.visible = not p_sold_out
	_label_sold_out.visible = p_sold_out
	_rarity_frame.modulate = SOLD_OUT_PICTURE if p_sold_out else Color.WHITE
	_label_name.modulate = SOLD_OUT_TEXT if p_sold_out else Color.WHITE
	_label_rarity.modulate = SOLD_OUT_TEXT if p_sold_out else Color.WHITE

func _FormatCooldown(p_seconds_left: int) -> String:
	if(p_seconds_left >= SECONDS_PER_DAY):
		@warning_ignore("integer_division")
		var days: int = (p_seconds_left + SECONDS_PER_DAY - 1) / SECONDS_PER_DAY
		return tr_n("{count} day", "{count} days", days).format({"count": days})
	@warning_ignore("integer_division")
	var hours: int = p_seconds_left / SECONDS_PER_HOUR
	@warning_ignore("integer_division")
	var minutes: int = (p_seconds_left % SECONDS_PER_HOUR) / SECONDS_PER_MINUTE
	return tr("{hours}h {minutes}m").format({"hours": hours, "minutes": minutes})

func ConnectButton(p_callback: Callable) -> void:
	_button_buy.connect("pressed", p_callback.bind(_ID))

func _ShowRarity(p_entry: Dictionary) -> void:
	var has_rarity: bool = (
			p_entry["category"] == Types.Category.Gear
			or p_entry["category"] == Types.Category.Reagent)
	_label_rarity.visible = has_rarity
	if(not has_rarity):
		_rarity_frame.ClearRarity()
		return
	var rarity: Types.Rarity = p_entry["rarity"] as Types.Rarity
	_rarity_frame.SetRarity(rarity)
	_label_rarity.text = Types.RarityName(rarity)
	_label_rarity.add_theme_color_override(
			"font_color", RarityColors.TEXT[rarity].lightened(RARITY_TEXT_LIGHTENING))

func _NameFor(p_entry: Dictionary) -> String:
	match p_entry["category"]:
		Types.Category.Gear:
			return GearPresetFor(p_entry)._name
		Types.Category.Reagent:
			return ReagentRegistry.Get(p_entry["payload"]).display_name
		Types.Category.Supplies:
			return tr("Supplies Bundle")
		Types.Category.FortunesFavor:
			return "Fortune's Favor"
	return ""

func _IconFor(p_entry: Dictionary) -> Texture2D:
	match p_entry["category"]:
		Types.Category.Gear:
			return TextureCache.Get(GearPresetFor(p_entry)._texture_path)
		Types.Category.Reagent:
			return ReagentRegistry.Get(p_entry["payload"]).icon
		Types.Category.Supplies:
			return ResourceHandler.SUPPLIES_TEXTURE
		Types.Category.FortunesFavor:
			return ResourceHandler.FORTUNES_FAVOR_LARGE[FortuneFavorTier.TierType.BONE]
	return null

func _DescriptionFor(p_entry: Dictionary) -> String:
	match p_entry["category"]:
		Types.Category.Reagent:
			return ReagentRegistry.Get(p_entry["payload"]).description
		Types.Category.Supplies:
			return tr("Grants {amount} Supplies.").format({"amount": p_entry["amount"]})
		Types.Category.FortunesFavor:
			return tr("Used to recruit new champions.")
	return ""

static func GearPresetFor(p_entry: Dictionary) -> EquipmentPreset:
	var item_type: int = p_entry.get("item_type", Types.Item_Type.Standard)
	if(Types.Item_Type.Relic == item_type):
		return EquipmentPresetRegistry.GetRelic(p_entry["payload"])
	return EquipmentPresetRegistry.Get(p_entry["payload"])

static func GearItemText(p_entry: Dictionary) -> ItemText:
	var attributes: Dictionary[Types.Attribute, int] = {}
	for attribute_name in p_entry["attributes"].keys():
		if(Types.Attribute.has(attribute_name)):
			attributes[Types.Attribute[attribute_name]] = int(p_entry["attributes"][attribute_name])
	var item_type: Types.Item_Type = p_entry.get("item_type", Types.Item_Type.Standard)
	return ItemText.ForPreset(GearPresetFor(p_entry), item_type, p_entry["rarity"] as Types.Rarity, attributes)
