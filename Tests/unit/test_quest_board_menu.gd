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
