class_name StatusRow extends HBoxContainer

@export var _icon: TextureRect
@export var _title_label: Label
@export var _remaining_label: Label
@export var _description_label: Label

func SetEntry(p_entry: BattleStatusList.Entry) -> void:
	_icon.texture = p_entry.icon
	_title_label.text = p_entry.title
	_remaining_label.text = RemainingText(p_entry.duration, p_entry.stacks)
	_description_label.text = KeyWordColors.Strip(p_entry.description)

static func RemainingText(p_duration: int, p_stacks: int) -> String:
	var stacks: String = TranslationServer.translate_plural("{count} stack", "{count} stacks", p_stacks).format(
			{"count": p_stacks})
	var turns: String = TranslationServer.translate_plural("{count} turn", "{count} turns", p_duration).format(
			{"count": p_duration})
	if(p_stacks > 0 and p_duration > 0):
		return TranslationServer.translate("{stacks}, {turns}").format({"stacks": stacks, "turns": turns})
	if(p_stacks > 0):
		return stacks
	return turns if p_duration > 0 else ""
