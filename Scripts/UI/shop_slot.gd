class_name ShopSlot extends Control

const SECONDS_PER_DAY: int = 86400
const SECONDS_PER_HOUR: int = 3600
const SECONDS_PER_MINUTE: int = 60

@export var _ID: int = -1
@export var _tooltip: ToolTip

var _entry: Dictionary

@onready var _label_category: Label = $Label_Category
@onready var _label_ribbon: Label = $Label_Ribbon
@onready var _texture_rect_icon: TextureRect = $TextureRect_Icon
@onready var _texture_rect_icon_darken: TextureRect = $TextureRect_IconDarken
@onready var _label_cooldown: Label = $Label_Cooldown
@onready var _content: Control = $Content
@onready var _label_name: Label = $Content/Label_Name
@onready var _texture_rect_silver: TextureRect = $Content/TextureRect_Silver
@onready var _label_price: Label = $Content/Label_Price
@onready var _button_buy: Button = $Content/Button_Buy

func Setup(p_entry: Dictionary) -> void:
	_entry = p_entry
	_label_category.text = _CategoryName(p_entry["category"])
	_texture_rect_icon.texture = _IconFor(p_entry)
	_texture_rect_icon_darken.texture = _texture_rect_icon.texture
	_label_name.text = _NameFor(p_entry)
	_texture_rect_silver.texture = ResourceHandler.SILVER_COIN_TEXTURE
	_texture_rect_icon.material.set("shader_parameter/color", RarityColors.GetFill(p_entry["rarity"]))
	_SetRarityLabel(p_entry)
	_tooltip.title_text = _label_name.text
	ClearSoldOut()

func ClearSoldOut() -> void:
	_content.modulate.a = 1.0
	_texture_rect_icon_darken.visible = false
	_label_cooldown.visible = false
	_button_buy.text = "Buy"
	_button_buy.disabled = false
	_label_price.text = str(_entry["price"])
	if(Types.Category.Gear == _entry["category"]):
		_tooltip.SetItemText(_label_name.text, GearItemText(_entry))
	else:
		_tooltip.ClearItemText()
		_tooltip.description_text = _DescriptionFor(_entry)

func SetSoldOut(p_sold_out: bool) -> void:
	if(not p_sold_out):
		return
	_content.modulate.a = 0.4
	_texture_rect_icon_darken.visible = true
	_button_buy.text = "Sold Out"
	_button_buy.disabled = true

func SetFavorCooldownDisplay(p_seconds_left: int) -> void:
	SetSoldOut(true)
	_label_price.text = ""
	_label_cooldown.text = tr("{time} left").format({"time": _FormatCooldown(p_seconds_left)})
	_label_cooldown.visible = true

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

func _SetRarityLabel(p_entry: Dictionary) -> void:
	var has_rarity: bool = (
			p_entry["category"] == Types.Category.Gear
			or p_entry["category"] == Types.Category.Reagent)
	_label_ribbon.visible = has_rarity
	if(not has_rarity):
		return
	_label_ribbon.text = Types.RarityName(p_entry["rarity"])

func _CategoryName(p_category: Types.Category) -> String:
	match p_category:
		Types.Category.Gear:
			return tr("Gear")
		Types.Category.Reagent:
			return "Reagent"
		Types.Category.Supplies:
			return "Supplies"
		Types.Category.FortunesFavor:
			return "Fortune's Favor"
	return ""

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
			return ResourceHandler.FORTUNES_FAVOR_BONE_1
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
