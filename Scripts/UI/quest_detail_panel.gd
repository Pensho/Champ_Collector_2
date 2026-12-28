class_name QuestDetailPanel extends Control

signal accepted(p_posted: QuestBoardHandler.PostedQuest)
signal withdrawn(p_posted: QuestBoardHandler.PostedQuest)

const KIND_NAMES: Dictionary[QuestData.Kind, String] = {
	QuestData.Kind.SIDE: "Side quest",
	QuestData.Kind.CHALLENGE: "Challenge quest",
	QuestData.Kind.MAIN: "Main quest",
}

@export var _label_kind: Label
@export var _label_title: Label
@export var _label_description: Label
@export var _label_status: Label
@export var _button_confirm: Button

var _posted: QuestBoardHandler.PostedQuest

func Open(p_posted: QuestBoardHandler.PostedQuest) -> void:
	_posted = p_posted
	_label_kind.text = KIND_NAMES[p_posted.quest.kind]
	_label_title.text = p_posted.quest.display_name
	_label_description.text = p_posted.quest.description
	_label_status.visible = p_posted.is_active
	_button_confirm.text = tr("Withdraw") if p_posted.is_active else tr("Accept")
	show()

func _on_confirm_pressed() -> void:
	hide()
	if _posted.is_active:
		withdrawn.emit(_posted)
	else:
		accepted.emit(_posted)

func _on_cancel_pressed() -> void:
	hide()

func _on_dim_gui_input(p_event: InputEvent) -> void:
	var click: InputEventMouseButton = p_event as InputEventMouseButton
	if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
		hide()
