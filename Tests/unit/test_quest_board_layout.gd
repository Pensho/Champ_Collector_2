extends GutTest

const SEED_COUNT: int = 200


func _RollFullBoard(p_seed: int) -> Array[Rect2]:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = p_seed
	var rects: Array[Rect2] = []
	var kinds: Array[QuestData.Kind] = [QuestData.Kind.SIDE, QuestData.Kind.SIDE, QuestData.Kind.SIDE,
			QuestData.Kind.SIDE, QuestData.Kind.SIDE, QuestData.Kind.SIDE]
	kinds.insert(rng.randi_range(0, kinds.size()), QuestData.Kind.CHALLENGE)
	for kind: QuestData.Kind in kinds:
		rects.append(QuestBoardLayout.NoteRect(kind, QuestBoardLayout.RollPosition(kind, rects, rng)))
	return rects


func _SmallestGap(p_rects: Array[Rect2]) -> float:
	var smallest: float = INF
	for first in p_rects.size():
		for second in range(first + 1, p_rects.size()):
			smallest = minf(smallest, QuestBoardLayout.Gap(p_rects[first], p_rects[second]))
	return smallest


func _AllOnBoard(p_rects: Array[Rect2]) -> bool:
	return p_rects.all(func(p_rect: Rect2) -> bool:
		return QuestBoardLayout.BOARD_RECT.grow(0.01).encloses(p_rect))


func test_gap_is_negative_on_overlap_and_positive_apart() -> void:
	var rect: Rect2 = Rect2(0, 0, 100, 100)
	assert_lt(QuestBoardLayout.Gap(rect, Rect2(50, 50, 100, 100)), 0.0, "Overlapping rects have a negative gap")
	assert_eq(QuestBoardLayout.Gap(rect, Rect2(130, 0, 100, 100)), 30.0, "Gap is the distance along the separating axis")


func test_rolled_notes_keep_spacing_on_the_board() -> void:
	for board_seed in SEED_COUNT:
		var rects: Array[Rect2] = _RollFullBoard(board_seed)
		assert_gte(_SmallestGap(rects), QuestBoardLayout.NOTE_SPACING, "Seed %d: notes keep their spacing" % board_seed)
		assert_true(_AllOnBoard(rects), "Seed %d: notes stay on the board" % board_seed)


func test_main_note_takes_the_centre_and_others_clear_it() -> void:
	for board_seed in SEED_COUNT:
		var rects: Array[Rect2] = _RollFullBoard(board_seed)
		rects.append(QuestBoardLayout.NoteRect(QuestData.Kind.MAIN, Vector2.ZERO))
		var seeds: Array[int] = []
		for index in rects.size():
			seeds.append(board_seed * 31 + index)

		var resolved: Array[Rect2] = QuestBoardLayout.ResolveLayout(rects, rects.size() - 1, seeds)

		assert_eq(resolved[-1].get_center(), QuestBoardLayout.BOARD_RECT.get_center(),
				"Seed %d: the main note is centred" % board_seed)
		assert_gte(_SmallestGap(resolved), 0.0, "Seed %d: no notes overlap" % board_seed)
		assert_true(_AllOnBoard(resolved), "Seed %d: notes stay on the board" % board_seed)


func test_note_centred_on_the_main_note_is_still_pushed_out() -> void:
	var side: Rect2 = QuestBoardLayout.NoteRect(QuestData.Kind.SIDE,
			QuestBoardLayout.CentrePosition(QuestData.Kind.SIDE))
	var main: Rect2 = QuestBoardLayout.NoteRect(QuestData.Kind.MAIN, Vector2.ZERO)

	var resolved: Array[Rect2] = QuestBoardLayout.ResolveLayout([side, main], 1, [7, 0])

	assert_gte(QuestBoardLayout.Gap(resolved[0], resolved[1]), QuestBoardLayout.NOTE_SPACING,
			"A note with no outward direction is pushed in its seeded direction")


func test_layout_without_main_keeps_rolled_positions() -> void:
	var rects: Array[Rect2] = _RollFullBoard(3)
	var seeds: Array[int] = []
	seeds.resize(rects.size())

	assert_eq(QuestBoardLayout.ResolveLayout(rects, -1, seeds), rects, "Notes stay where they were rolled")
