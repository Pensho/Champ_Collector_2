## Reads the danger markers stacked on one node: what they add to its battle and how they read.
class_name DangerMarkers extends RefCounted

static func StackCount(p_markers: Array[DangerEffect], p_effect: DangerEffect) -> int:
	return p_markers.count(p_effect)

static func AddsTo(p_markers: Array[DangerEffect], p_effect: DangerEffect) -> bool:
	return 0 == p_effect.max_stacks or StackCount(p_markers, p_effect) < p_effect.max_stacks

static func DifficultyIncrease(p_markers: Array[DangerEffect]) -> int:
	var total: int = 0
	for effect: DangerEffect in p_markers:
		total += effect.difficulty_increase
	return total

static func OpponentHeadStart(p_markers: Array[DangerEffect]) -> float:
	var percent: int = 0
	for effect: DangerEffect in p_markers:
		percent += effect.opponent_head_start_percent
	return percent / 100.0

## Each stack takes the next listed debuff that is neither carried already nor given by an earlier stack.
static func TeamDebuffs(
		p_markers: Array[DangerEffect], p_carried: Array[Types.Debuff_Type]) -> Array[Types.Debuff_Type]:
	var debuffs: Array[Types.Debuff_Type] = []
	for effect: DangerEffect in _Distinct(p_markers):
		var stacks: int = StackCount(p_markers, effect)
		for debuff: Types.Debuff_Type in effect.team_debuffs:
			if 0 >= stacks:
				break
			if debuff in p_carried or debuff in debuffs:
				continue
			debuffs.append(debuff)
			stacks -= 1
	return debuffs

static func BlocksPreparation(p_markers: Array[DangerEffect]) -> bool:
	return p_markers.any(func(p_effect: DangerEffect) -> bool: return p_effect.blocks_preparation)

static func SuppressesAdventureBuffs(p_markers: Array[DangerEffect]) -> bool:
	return p_markers.any(func(p_effect: DangerEffect) -> bool: return p_effect.suppresses_adventure_buffs)

## One line per effect, with its stack count when above one.
static func Describe(p_markers: Array[DangerEffect]) -> String:
	var lines: Array[String] = []
	for effect: DangerEffect in _Distinct(p_markers):
		var stacks: int = StackCount(p_markers, effect)
		var title: String = TranslationServer.translate(effect.display_name)
		if 1 != stacks:
			title = TranslationServer.translate("{name} x{count}").format({"name": title, "count": stacks})
		lines.append(TranslationServer.translate("{name}: {description}").format(
				{"name": title, "description": TranslationServer.translate(effect.description)}))
	return "\n".join(lines)

static func _Distinct(p_markers: Array[DangerEffect]) -> Array[DangerEffect]:
	var distinct: Array[DangerEffect] = []
	for effect: DangerEffect in p_markers:
		if not effect in distinct:
			distinct.append(effect)
	return distinct
