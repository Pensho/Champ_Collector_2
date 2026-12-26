class_name QuestBoardLayout extends RefCounted

## The area notes are pinned within, in quest board scene coordinates.
const BOARD_RECT: Rect2 = Rect2(76.0, 142.0, 1128.0, 518.0)
const NOTE_SIZES: Dictionary[QuestData.Kind, Vector2] = {
	QuestData.Kind.SIDE: Vector2(120.0, 150.0),
	QuestData.Kind.CHALLENGE: Vector2(160.0, 200.0),
	QuestData.Kind.MAIN: Vector2(196.0, 270.0),
}
const NOTE_SPACING: float = 16.0
const PLACEMENT_ATTEMPTS: int = 60
const WEDGED_PLACEMENT_ATTEMPTS: int = 1000
const PUSH_STEP: float = 4.0
const MAX_PUSH_STEPS: int = 400
const SEPARATION_PASSES: int = 32

static func NoteRect(p_kind: QuestData.Kind, p_position: Vector2) -> Rect2:
	return Rect2(p_position, NOTE_SIZES[p_kind])

static func CentrePosition(p_kind: QuestData.Kind) -> Vector2:
	return BOARD_RECT.get_center() - NOTE_SIZES[p_kind] * 0.5

static func Gap(p_a: Rect2, p_b: Rect2) -> float:
	var gap_x: float = maxf(p_a.position.x - p_b.end.x, p_b.position.x - p_a.end.x)
	var gap_y: float = maxf(p_a.position.y - p_b.end.y, p_b.position.y - p_a.end.y)
	return maxf(gap_x, gap_y)

static func RollPosition(
		p_kind: QuestData.Kind, p_placed: Array[Rect2], p_rng: RandomNumberGenerator) -> Vector2:
	return _FreePosition(NOTE_SIZES[p_kind], p_placed, p_rng, PLACEMENT_ATTEMPTS)

static func ResolveLayout(p_rects: Array[Rect2], p_main_index: int, p_seeds: Array[int]) -> Array[Rect2]:
	var rects: Array[Rect2] = p_rects.duplicate()
	if p_main_index >= 0:
		rects[p_main_index].position = BOARD_RECT.get_center() - rects[p_main_index].size * 0.5
		for index in rects.size():
			if index != p_main_index:
				rects[index] = _PushClear(rects[index], rects[p_main_index], p_seeds[index])
	for _pass in SEPARATION_PASSES:
		var has_moved: bool = false
		for first in rects.size():
			for second in range(first + 1, rects.size()):
				if Gap(rects[first], rects[second]) >= NOTE_SPACING:
					continue
				has_moved = true
				if second == p_main_index:
					rects[first].position += _SeparatingPush(rects[first], rects[second])
				elif first == p_main_index:
					rects[second].position += _SeparatingPush(rects[second], rects[first])
				else:
					var push: Vector2 = _SeparatingPush(rects[first], rects[second]) * 0.5
					rects[first].position += push
					rects[second].position -= push
		for index in rects.size():
			rects[index] = _ClampToBoard(rects[index])
			if p_main_index >= 0 and index != p_main_index:
				rects[index] = _PushClear(rects[index], rects[p_main_index], p_seeds[index])
		if not has_moved:
			return rects
	_RerollWedgedNotes(rects, p_main_index, p_seeds)
	return rects

static func _FreePosition(
		p_size: Vector2, p_placed: Array[Rect2],
		p_rng: RandomNumberGenerator, p_attempts: int) -> Vector2:
	var best_position: Vector2 = BOARD_RECT.position
	var best_gap: float = -INF
	for _attempt in p_attempts:
		var candidate: Vector2 = Vector2(
				p_rng.randf_range(BOARD_RECT.position.x, BOARD_RECT.end.x - p_size.x),
				p_rng.randf_range(BOARD_RECT.position.y, BOARD_RECT.end.y - p_size.y)).round()
		var gap: float = _SmallestGap(Rect2(candidate, p_size), p_placed)
		if gap >= NOTE_SPACING:
			return candidate
		if gap > best_gap:
			best_gap = gap
			best_position = candidate
	return best_position

static func _RerollWedgedNotes(p_rects: Array[Rect2], p_main_index: int, p_seeds: Array[int]) -> void:
	for index in p_rects.size():
		var others: Array[Rect2] = p_rects.duplicate()
		others.remove_at(index)
		if index == p_main_index or _SmallestGap(p_rects[index], others) >= NOTE_SPACING:
			continue
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = p_seeds[index]
		p_rects[index].position = _FreePosition(
				p_rects[index].size, others, rng, WEDGED_PLACEMENT_ATTEMPTS)

static func _SmallestGap(p_rect: Rect2, p_placed: Array[Rect2]) -> float:
	var smallest: float = INF
	for placed: Rect2 in p_placed:
		smallest = minf(smallest, Gap(p_rect, placed))
	return smallest

static func _PushClear(p_rect: Rect2, p_obstacle: Rect2, p_seed: int) -> Rect2:
	var direction: Vector2 = p_rect.get_center() - p_obstacle.get_center()
	if direction.length_squared() < 0.001:
		direction = Vector2.from_angle(deg_to_rad(float(absi(p_seed) % 360)))
	direction = direction.normalized()
	var rect: Rect2 = _ClampToBoard(p_rect)
	for _step in MAX_PUSH_STEPS:
		if Gap(rect, p_obstacle) >= NOTE_SPACING:
			break
		var previous: Vector2 = rect.position
		rect.position += direction * PUSH_STEP
		rect = _ClampToBoard(rect)
		if rect.position.is_equal_approx(previous):
			direction = Vector2(signf(direction.x) if direction.x != 0.0 else (1.0 if p_seed % 2 == 0 else -1.0), 0.0)
	return rect

static func _SeparatingPush(p_moving: Rect2, p_fixed: Rect2) -> Vector2:
	var push_x: float = (
			p_fixed.position.x - NOTE_SPACING - p_moving.end.x
			if p_moving.get_center().x < p_fixed.get_center().x
			else p_fixed.end.x + NOTE_SPACING - p_moving.position.x)
	var push_y: float = (
			p_fixed.position.y - NOTE_SPACING - p_moving.end.y
			if p_moving.get_center().y < p_fixed.get_center().y
			else p_fixed.end.y + NOTE_SPACING - p_moving.position.y)
	var horizontal: Vector2 = Vector2(push_x, 0.0)
	var vertical: Vector2 = Vector2(0.0, push_y)
	var horizontal_fits: bool = _FitsBoard(Rect2(p_moving.position + horizontal, p_moving.size))
	var vertical_fits: bool = _FitsBoard(Rect2(p_moving.position + vertical, p_moving.size))
	if horizontal_fits != vertical_fits:
		return horizontal if horizontal_fits else vertical
	return horizontal if absf(push_x) <= absf(push_y) else vertical

static func _FitsBoard(p_rect: Rect2) -> bool:
	return BOARD_RECT.encloses(p_rect)

static func _ClampToBoard(p_rect: Rect2) -> Rect2:
	var rect: Rect2 = p_rect
	rect.position = rect.position.clamp(BOARD_RECT.position, BOARD_RECT.end - rect.size)
	return rect
