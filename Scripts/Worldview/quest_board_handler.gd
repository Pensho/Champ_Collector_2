class_name QuestBoardHandler extends Node

signal stock_changed

class PostedQuest:
	var quest: QuestData
	var is_active: bool = false
	var position: Vector2
	var note_seed: int

	func Rect() -> Rect2:
		return QuestBoardLayout.NoteRect(quest.kind, position)

	func ToDictionary() -> Dictionary:
		return {
			"quest_path": quest.resource_path,
			"is_active": is_active,
			"position_x": position.x,
			"position_y": position.y,
			"seed": note_seed,
		}

	static func FromDictionary(p_data: Dictionary) -> PostedQuest:
		var quest_path: String = String(p_data.get("quest_path", ""))
		if quest_path.is_empty() or not ResourceLoader.exists(quest_path):
			return null
		var posted: PostedQuest = PostedQuest.new()
		posted.quest = load(quest_path) as QuestData
		if posted.quest == null:
			return null
		posted.is_active = bool(p_data.get("is_active", false))
		posted.position = Vector2(float(p_data.get("position_x", 0.0)), float(p_data.get("position_y", 0.0)))
		posted.note_seed = int(p_data.get("seed", 0))
		return posted

class Board:
	var quests: Array[PostedQuest] = []
	var restock_anchor_unix: int = 0

	func CountOfKind(p_kind: QuestData.Kind) -> int:
		return quests.filter(func(p_posted: PostedQuest) -> bool: return p_posted.quest.kind == p_kind).size()

	func FindOfKind(p_kind: QuestData.Kind) -> PostedQuest:
		for posted: PostedQuest in quests:
			if posted.quest.kind == p_kind:
				return posted
		return null

	func Rects() -> Array[Rect2]:
		var rects: Array[Rect2] = []
		for posted: PostedQuest in quests:
			rects.append(posted.Rect())
		return rects

var _boards: Dictionary[String, Board] = {}

func _ready() -> void:
	self.name = self.get_script().get_global_name()
	add_to_group(SaveManager.GROUP_SAVEABLE)

static func Restock(p_anchor_unix: int, p_now_unix: int, p_interval: int, p_free_slots: int,
		p_first_visit_count: int) -> Vector2i:
	if p_anchor_unix <= 0:
		return Vector2i(clampi(p_first_visit_count, 0, maxi(p_free_slots, 0)), p_now_unix)
	@warning_ignore("integer_division")
	var due: int = maxi(p_free_slots, 0) if p_interval <= 0 else (p_now_unix - p_anchor_unix) / p_interval
	var posted: int = clampi(due, 0, maxi(p_free_slots, 0))
	var anchor: int = maxi(p_anchor_unix + posted * p_interval, p_now_unix - p_interval)
	return Vector2i(posted, anchor)

static func SecondsUntilNextQuest(p_anchor_unix: int, p_now_unix: int, p_interval: int) -> int:
	return clampi(p_interval - (p_now_unix - p_anchor_unix), 0, p_interval)

static func PickWeighted(p_pool: Array[QuestData], p_rng: RandomNumberGenerator) -> QuestData:
	var total: int = 0
	for quest: QuestData in p_pool:
		total += maxi(quest.frequency, 0)
	if total <= 0:
		return null
	var roll: int = p_rng.randi_range(1, total)
	for quest: QuestData in p_pool:
		if quest.frequency <= 0:
			continue
		roll -= quest.frequency
		if roll <= 0:
			return quest
	return null

func GetBoard(p_act: ActData) -> Board:
	return _boards.get_or_add(p_act.resource_path, Board.new())

func EnsureFresh(p_act: ActData) -> void:
	RestockAt(p_act, int(Time.get_unix_time_from_system()))

func RestockAt(p_act: ActData, p_now_unix: int) -> void:
	var data: QuestBoardData = p_act.quest_board
	if data == null:
		return
	var board: Board = GetBoard(p_act)
	var free_slots: int = data.side_quest_maximum - board.CountOfKind(QuestData.Kind.SIDE)
	var result: Vector2i = Restock(board.restock_anchor_unix, p_now_unix, data.restock_interval_seconds, free_slots,
			data.first_visit_side_quests)
	board.restock_anchor_unix = result.y
	var has_posted: bool = false
	for _index in result.x:
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		var quest: QuestData = PickWeighted(data.side_quests, rng)
		if quest == null:
			break
		_Post(board, quest, rng.randi())
		has_posted = true
	if has_posted:
		stock_changed.emit()

func GetSecondsUntilNextQuest(p_act: ActData) -> int:
	if p_act.quest_board == null:
		return 0
	return SecondsUntilNextQuest(GetBoard(p_act).restock_anchor_unix, int(Time.get_unix_time_from_system()),
			p_act.quest_board.restock_interval_seconds)

func IsSideQuestMaximumReached(p_act: ActData) -> bool:
	return (p_act.quest_board != null
			and GetBoard(p_act).CountOfKind(QuestData.Kind.SIDE) >= p_act.quest_board.side_quest_maximum)

func Accept(p_act: ActData, p_posted: PostedQuest) -> void:
	_SetActive(p_act, p_posted, true)

func Withdraw(p_act: ActData, p_posted: PostedQuest) -> void:
	_SetActive(p_act, p_posted, false)

func ConsumeActive(p_act: ActData, p_now_unix: int = -1) -> Array[QuestData]:
	RestockAt(p_act, p_now_unix if p_now_unix >= 0 else int(Time.get_unix_time_from_system()))
	var board: Board = GetBoard(p_act)
	var consumed: Array[QuestData] = []
	var kept: Array[PostedQuest] = []
	for posted: PostedQuest in board.quests:
		if posted.is_active:
			consumed.append(posted.quest)
		else:
			kept.append(posted)
	if consumed.is_empty():
		return consumed
	board.quests = kept
	stock_changed.emit()
	return consumed

func PostChallenge(p_act: ActData) -> void:
	if p_act.quest_board == null:
		return
	var quest: QuestData = PickWeighted(p_act.quest_board.challenge_quests, RandomNumberGenerator.new())
	if quest != null:
		_PostChallengeQuest(p_act, quest)

func PostMain(p_act: ActData, p_quest: QuestData) -> bool:
	var board: Board = GetBoard(p_act)
	if board.FindOfKind(QuestData.Kind.MAIN) != null:
		return false
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	_Post(board, p_quest, rng.randi())
	stock_changed.emit()
	return true

func Post(p_act: ActData, p_quest: QuestData) -> bool:
	match p_quest.kind:
		QuestData.Kind.MAIN:
			return PostMain(p_act, p_quest)
		QuestData.Kind.CHALLENGE:
			return _PostChallengeQuest(p_act, p_quest)
		_:
			if p_act.quest_board == null or IsSideQuestMaximumReached(p_act):
				return false
			_Post(GetBoard(p_act), p_quest, randi())
			stock_changed.emit()
			return true

func ClearBoard(p_act: ActData) -> void:
	GetBoard(p_act).quests.clear()
	stock_changed.emit()

func Serialize() -> Dictionary:
	var boards: Dictionary = {}
	for act_path: String in _boards:
		var quests: Array[Dictionary] = []
		for posted: PostedQuest in _boards[act_path].quests:
			quests.append(posted.ToDictionary())
		boards[act_path] = {
			"quests": quests,
			"restock_anchor_unix": _boards[act_path].restock_anchor_unix,
		}
	return {"boards": boards}

func Deserialize(p_data: Dictionary) -> void:
	_boards.clear()
	var boards: Dictionary = p_data.get("boards", {})
	for act_path in boards:
		var board: Board = Board.new()
		board.restock_anchor_unix = int(boards[act_path].get("restock_anchor_unix", 0))
		for entry in boards[act_path].get("quests", []):
			var posted: PostedQuest = PostedQuest.FromDictionary(entry)
			if posted != null:
				board.quests.append(posted)
		_boards[String(act_path)] = board

func Reset() -> void:
	_boards.clear()

func _Post(p_board: Board, p_quest: QuestData, p_seed: int) -> void:
	var posted: PostedQuest = PostedQuest.new()
	posted.quest = p_quest
	posted.note_seed = p_seed
	if p_quest.kind == QuestData.Kind.MAIN:
		posted.position = QuestBoardLayout.CentrePosition(p_quest.kind)
	else:
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = p_seed
		posted.position = QuestBoardLayout.RollPosition(p_quest.kind, p_board.Rects(), rng)
	p_board.quests.append(posted)

func _PostChallengeQuest(p_act: ActData, p_quest: QuestData) -> bool:
	var board: Board = GetBoard(p_act)
	var current: PostedQuest = board.FindOfKind(QuestData.Kind.CHALLENGE)
	if current != null and current.is_active:
		return false
	board.quests.erase(current)
	_Post(board, p_quest, randi())
	stock_changed.emit()
	return true

func _SetActive(p_act: ActData, p_posted: PostedQuest, p_is_active: bool) -> void:
	if not GetBoard(p_act).quests.has(p_posted) or p_posted.is_active == p_is_active:
		return
	p_posted.is_active = p_is_active
	stock_changed.emit()
