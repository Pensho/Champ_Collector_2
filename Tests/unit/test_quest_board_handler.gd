extends GutTest

const INTERVAL: int = 600
const MAXIMUM: int = 6
const NOW: int = 1_000_000
const FIRST_VISIT: int = 1

var _handler: QuestBoardHandler
var _act: ActData


func before_each() -> void:
	_handler = QuestBoardHandler.new()
	add_child_autofree(_handler)
	_act = ActData.new()
	_act.quest_board = QuestBoardData.new()
	_act.quest_board.restock_interval_seconds = INTERVAL
	_act.quest_board.side_quest_maximum = MAXIMUM
	_act.quest_board.first_visit_side_quests = FIRST_VISIT
	for index in 3:
		_act.quest_board.side_quests.append(_Quest(QuestData.Kind.SIDE))
	_act.quest_board.challenge_quests.append(_Quest(QuestData.Kind.CHALLENGE))
	_act.quest_board.challenge_quests.append(_Quest(QuestData.Kind.CHALLENGE))


func _Quest(p_kind: QuestData.Kind) -> QuestData:
	var quest: QuestData = QuestData.new()
	quest.kind = p_kind
	quest.frequency = 1
	return quest


func _Board() -> QuestBoardHandler.Board:
	return _handler.GetBoard(_act)


func _SideCount() -> int:
	return _Board().CountOfKind(QuestData.Kind.SIDE)


func test_first_visit_posts_its_set_count() -> void:
	_handler.RestockAt(_act, NOW)
	assert_eq(_SideCount(), FIRST_VISIT, "A first visit posts only its set count")


func test_one_quest_posts_per_interval_while_there_is_room() -> void:
	_Board().restock_anchor_unix = NOW
	_handler.RestockAt(_act, NOW + INTERVAL - 1)
	assert_eq(_SideCount(), 0, "Nothing posts before the interval")
	_handler.RestockAt(_act, NOW + INTERVAL * 2 + 5)
	assert_eq(_SideCount(), 2, "Each elapsed interval posts one quest")
	assert_eq(_handler.GetBoard(_act).restock_anchor_unix, NOW + INTERVAL * 2, "The remainder carries to the next quest")


func test_countdown_stops_at_zero_on_a_full_board() -> void:
	var result: Vector2i = QuestBoardHandler.Restock(NOW, NOW + INTERVAL * 10, INTERVAL, 0, FIRST_VISIT)
	assert_eq(result.x, 0, "A full board posts nothing")
	assert_eq(QuestBoardHandler.SecondsUntilNextQuest(result.y, NOW + INTERVAL * 10, INTERVAL), 0,
			"The countdown sits at zero")
	assert_eq(QuestBoardHandler.Restock(result.y, NOW + INTERVAL * 10, INTERVAL, 3, FIRST_VISIT).x, 1,
			"Only the one waiting quest posts once spots free")


func test_consuming_after_a_long_full_wait_posts_one_quest() -> void:
	_handler.RestockAt(_act, NOW)
	_handler.RestockAt(_act, NOW + INTERVAL * (MAXIMUM - FIRST_VISIT))
	assert_eq(_SideCount(), MAXIMUM, "The board fills over the intervals")
	for posted: QuestBoardHandler.PostedQuest in _Board().quests.slice(0, 3):
		_handler.Accept(_act, posted)

	_handler.ConsumeActive(_act, NOW + INTERVAL * 30)
	_handler.RestockAt(_act, NOW + INTERVAL * 30)

	assert_eq(_SideCount(), MAXIMUM - 2, "Freed spots get the one waiting quest, not one per elapsed interval")


func test_accept_withdraw_and_consume() -> void:
	_handler.RestockAt(_act, NOW)
	_handler.RestockAt(_act, NOW + INTERVAL)
	var accepted: QuestBoardHandler.PostedQuest = _Board().quests[0]
	var withdrawn: QuestBoardHandler.PostedQuest = _Board().quests[1]
	_handler.Accept(_act, accepted)
	_handler.Accept(_act, withdrawn)
	_handler.Withdraw(_act, withdrawn)

	var consumed: Array[QuestData] = _handler.ConsumeActive(_act, NOW + INTERVAL)

	assert_eq(consumed, [accepted.quest] as Array[QuestData], "Only the still-accepted quest is used up")
	assert_false(_Board().quests.has(accepted), "A used-up quest leaves the board")
	assert_true(_Board().quests.has(withdrawn), "A withdrawn quest stays posted")


func test_challenge_replaces_unless_active() -> void:
	_handler.PostChallenge(_act)
	var first: QuestBoardHandler.PostedQuest = _Board().FindOfKind(QuestData.Kind.CHALLENGE)
	assert_not_null(first, "A completed Adventure posts a challenge quest")

	_handler.PostChallenge(_act)
	var second: QuestBoardHandler.PostedQuest = _Board().FindOfKind(QuestData.Kind.CHALLENGE)
	assert_ne(second, first, "An inactive challenge quest is replaced")
	assert_eq(_Board().CountOfKind(QuestData.Kind.CHALLENGE), 1, "The challenge slot holds one quest")

	_handler.Accept(_act, second)
	_handler.PostChallenge(_act)
	assert_eq(_Board().FindOfKind(QuestData.Kind.CHALLENGE), second, "An active challenge quest is kept")


func test_one_main_quest_at_a_time() -> void:
	assert_true(_handler.PostMain(_act, _Quest(QuestData.Kind.MAIN)), "A main quest posts on an empty slot")
	assert_false(_handler.PostMain(_act, _Quest(QuestData.Kind.MAIN)), "A second main quest is refused")


func test_boards_are_kept_per_act() -> void:
	var other_act: ActData = ActData.new()
	other_act.quest_board = _act.quest_board
	other_act.take_over_path("res://Tests/quest_board_other_act.tres")

	_handler.RestockAt(_act, NOW)

	assert_eq(_handler.GetBoard(other_act).quests.size(), 0, "Another Act's board is untouched")


func test_save_round_trip_keeps_quests_and_anchor() -> void:
	var act: ActData = load("res://Data/Adventure_Data/Acts/act_reclaimed_city.tres")
	_handler.RestockAt(act, NOW)
	_handler.RestockAt(act, NOW + act.quest_board.restock_interval_seconds * 2)
	var original: QuestBoardHandler.Board = _handler.GetBoard(act)
	_handler.Accept(act, original.quests[2])

	var restored: QuestBoardHandler = QuestBoardHandler.new()
	add_child_autofree(restored)
	restored.Deserialize(JSON.parse_string(JSON.stringify(_handler.Serialize())))
	var board: QuestBoardHandler.Board = restored.GetBoard(act)

	assert_eq(board.restock_anchor_unix, original.restock_anchor_unix, "The anchor survives a save")
	assert_eq(board.quests.size(), original.quests.size(), "Every posted quest survives a save")
	for index in board.quests.size():
		assert_eq(board.quests[index].quest, original.quests[index].quest, "Quest %d keeps its entry" % index)
		assert_eq(board.quests[index].position, original.quests[index].position, "Quest %d keeps its spot" % index)
		assert_eq(board.quests[index].is_active, original.quests[index].is_active, "Quest %d keeps its state" % index)


func test_post_follows_each_kinds_rules() -> void:
	for _index in MAXIMUM:
		assert_true(_handler.Post(_act, _Quest(QuestData.Kind.SIDE)), "A side quest posts while there is room")
	assert_false(_handler.Post(_act, _Quest(QuestData.Kind.SIDE)), "A side quest is refused at the maximum")

	var challenge: QuestData = _Quest(QuestData.Kind.CHALLENGE)
	assert_true(_handler.Post(_act, challenge), "A challenge quest posts")
	_handler.Accept(_act, _Board().FindOfKind(QuestData.Kind.CHALLENGE))
	assert_false(_handler.Post(_act, _Quest(QuestData.Kind.CHALLENGE)), "An active challenge quest is not replaced")
	assert_eq(_Board().FindOfKind(QuestData.Kind.CHALLENGE).quest, challenge, "The active challenge quest stays")
