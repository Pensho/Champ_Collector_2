extends GutTest


func _Posted(p_kind: QuestData.Kind) -> QuestBoardHandler.PostedQuest:
	var posted: QuestBoardHandler.PostedQuest = QuestBoardHandler.PostedQuest.new()
	posted.quest = QuestData.new()
	posted.quest.kind = p_kind
	return posted


func test_each_kind_draws_from_its_own_notes_and_extras_get_none() -> void:
	var main_note: QuestNote = autofree(QuestNote.new())
	var challenge_note: QuestNote = autofree(QuestNote.new())
	var side_notes: Array[QuestNote] = [autofree(QuestNote.new())]
	var quests: Array[QuestBoardHandler.PostedQuest] = [
		_Posted(QuestData.Kind.SIDE), _Posted(QuestData.Kind.MAIN),
		_Posted(QuestData.Kind.SIDE), _Posted(QuestData.Kind.CHALLENGE)]

	var notes: Array[QuestNote] = QuestBoardMenu.AssignNotes(quests, main_note, challenge_note, side_notes)

	assert_eq(notes, [side_notes[0], main_note, null, challenge_note] as Array[QuestNote],
			"Quests take their kind's notes in board order; a side quest past the pool gets none")


func test_an_open_quest_turns_off_the_tooltips_behind_it() -> void:
	var board: QuestBoardMenu = load("res://Scenes/Hubs/Quest_Board/Quest_Board.tscn").instantiate()
	add_child_autofree(board)
	var posted: QuestBoardHandler.PostedQuest = _Posted(QuestData.Kind.SIDE)
	board._side_notes[0].ShowQuest(posted, Rect2(100, 200, 120, 150))

	board._detail_panel.Open(posted)
	assert_false(board._side_notes[0]._tooltip.is_visible_in_tree(), "Hidden behind the open quest")
	board._detail_panel.hide()
	assert_true(board._side_notes[0]._tooltip.is_visible_in_tree(), "Back once it closes")


func test_a_pinned_note_keeps_its_place_on_the_board() -> void:
	var rect: Rect2 = Rect2(100, 200, 120, 150)
	var pivot: Vector2 = Vector2(60, 15)
	var turn: float = deg_to_rad(4.0)

	var position: Vector2 = QuestNote.PinnedPosition(rect, pivot, turn)

	var centre: Vector2 = position + pivot + (rect.size * 0.5 - pivot).rotated(turn)
	assert_almost_eq(centre, rect.get_center(), Vector2(0.01, 0.01), "The tilt leaves the centre in place")
