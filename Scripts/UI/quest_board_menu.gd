class_name QuestBoardMenu extends Control

@export var _main_note: QuestNote
@export var _challenge_note: QuestNote
@export var _side_notes: Array[QuestNote]
@export var _detail_panel: QuestDetailPanel
@export var _label_restock: Label
@export var _countdown_timer: Timer

var _self_context: ContextContainer
var _act: ActData

func _ready() -> void:
	_detail_panel.visibility_changed.connect(_on_detail_panel_visibility_changed)

static func AssignNotes(p_quests: Array[QuestBoardHandler.PostedQuest], p_main_note: QuestNote,
		p_challenge_note: QuestNote, p_side_notes: Array[QuestNote]) -> Array[QuestNote]:
	var notes: Array[QuestNote] = []
	var side_index: int = 0
	for posted: QuestBoardHandler.PostedQuest in p_quests:
		match posted.quest.kind:
			QuestData.Kind.MAIN:
				notes.append(p_main_note)
			QuestData.Kind.CHALLENGE:
				notes.append(p_challenge_note)
			_:
				notes.append(p_side_notes[side_index] if side_index < p_side_notes.size() else null)
				side_index += 1
	return notes

func Init(p_context_container: ContextContainer) -> void:
	_self_context = p_context_container
	_act = main.GetInstance()._progress.GetCurrentAct()
	if _act.quest_board != null and _act.quest_board.side_quest_maximum > _side_notes.size():
		push_error("%s allows more side quests than the board has notes" % _act.quest_board.resource_path)

	var handler: QuestBoardHandler = main.GetInstance()._quest_board
	handler.stock_changed.connect(Refresh)
	for note: QuestNote in _AllNotes():
		note.pressed.connect(_detail_panel.Open)
	_detail_panel.accepted.connect(_on_quest_accepted)
	_detail_panel.withdrawn.connect(_on_quest_withdrawn)
	_countdown_timer.timeout.connect(_on_countdown_tick)

	handler.EnsureFresh(_act)
	Refresh()
	_on_countdown_tick()

func Refresh() -> void:
	var board: QuestBoardHandler.Board = main.GetInstance()._quest_board.GetBoard(_act)
	var notes: Array[QuestNote] = AssignNotes(board.quests, _main_note, _challenge_note, _side_notes)
	var shown: Array[QuestBoardHandler.PostedQuest] = []
	var shown_notes: Array[QuestNote] = []
	var rects: Array[Rect2] = []
	var seeds: Array[int] = []
	var main_index: int = -1
	for index in board.quests.size():
		if notes[index] == null:
			continue
		if board.quests[index].quest.kind == QuestData.Kind.MAIN:
			main_index = shown.size()
		shown.append(board.quests[index])
		shown_notes.append(notes[index])
		rects.append(board.quests[index].Rect())
		seeds.append(board.quests[index].note_seed)

	for note: QuestNote in _AllNotes():
		note.hide()
	var resolved: Array[Rect2] = QuestBoardLayout.ResolveLayout(rects, main_index, seeds)
	for index in shown.size():
		shown_notes[index].ShowQuest(shown[index], resolved[index])

func _AllNotes() -> Array[QuestNote]:
	var notes: Array[QuestNote] = [_main_note, _challenge_note]
	notes.append_array(_side_notes)
	return notes

func _on_countdown_tick() -> void:
	var handler: QuestBoardHandler = main.GetInstance()._quest_board
	handler.EnsureFresh(_act)
	var seconds_left: int = handler.GetSecondsUntilNextQuest(_act)
	if seconds_left <= 0 and handler.IsSideQuestMaximumReached(_act):
		_label_restock.text = "Next quest when a spot frees up"
	else:
		_label_restock.text = tr("Next quest in {time}").format({"time": ShopMenu.FormatRestockCountdown(seconds_left)})

func _on_detail_panel_visibility_changed() -> void:
	for note: QuestNote in _AllNotes():
		note.SetToolTipEnabled(not _detail_panel.visible)

func _on_quest_accepted(p_posted: QuestBoardHandler.PostedQuest) -> void:
	main.GetInstance()._quest_board.Accept(_act, p_posted)

func _on_quest_withdrawn(p_posted: QuestBoardHandler.PostedQuest) -> void:
	main.GetInstance()._quest_board.Withdraw(_act, p_posted)

func _on_back_pressed() -> void:
	_self_context._scene = _self_context._previous_scene
	main.GetInstance().change_scene(_self_context)
