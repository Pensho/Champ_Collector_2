class_name AdventureStatusRow extends HBoxContainer

@export var _icon: TextureRect
@export var _tooltip: ToolTip
@export var _label_remaining: Label
@export var _permanent_icon: TextureRect

func SetEntry(p_entry: AdventureStatusPanel.Entry) -> void:
	_icon.texture = p_entry.data.icon
	_tooltip.title_text = p_entry.display_name
	_tooltip.description_text = HollowLedgerWindow.GlossaryDescription(p_entry.data)
	var is_permanent: bool = AdventureStatusPanel.IsPermanent(p_entry.combats)
	_label_remaining.text = str(p_entry.combats)
	_label_remaining.visible = not is_permanent
	_permanent_icon.visible = is_permanent
