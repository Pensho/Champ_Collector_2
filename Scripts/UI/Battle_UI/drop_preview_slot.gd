class_name DropPreviewSlot extends Control

@export var _rarity_frame: RarityFrame
@export var _label_unknown: Label
@export var _label_type: Label
@export var _label_band: Label
@export var _tooltip: ToolTip

## p_gear names a gear drop; its name replaces the loot type label.
func Setup(p_entry: Dictionary, p_icon: Texture, p_gear: EquipmentPreset = null) -> void:
	_rarity_frame.SetPicture(p_icon)
	var has_rarity: bool = p_entry["type"] in [LootManager.LootType.Equipment, LootManager.LootType.Reagent]
	_label_unknown.visible = has_rarity and null == p_icon
	if has_rarity:
		_rarity_frame.SetRarity(p_entry["rarity"] as Types.Rarity)
	else:
		_rarity_frame.ClearRarity()
	_label_type.text = DropPreview.TypeLabel(p_entry["type"]) if null == p_gear else p_gear._name
	_label_band.text = DropPreview.BandLabel(p_entry)
	_label_band.visible = not _label_band.text.is_empty()
	_SetupToolTip(p_entry, p_gear)

func _SetupToolTip(p_entry: Dictionary, p_gear: EquipmentPreset) -> void:
	if null != p_gear:
		_tooltip.SetItemText(p_gear._name, DropPreview.GearItemText(p_gear, p_entry["rarity"] as Types.Rarity))
		_tooltip.visible = true
		return
	_tooltip.ClearItemText()
	_tooltip.title_text = DropPreview.ResourceTitle(p_entry["type"])
	_tooltip.description_text = DropPreview.ResourceDescription(p_entry["type"])
	_tooltip.visible = not _tooltip.title_text.is_empty()
