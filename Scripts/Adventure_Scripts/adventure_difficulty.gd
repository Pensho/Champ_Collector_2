## The named difficulties of an adventure, numbered from 1, and the opponent levels behind them.
class_name AdventureDifficulty extends RefCounted

const EASIEST: int = 1

static func Hardest() -> int:
	return GameBalance.DIFFICULTY_FIRST_LEVELS.size()

static func DisplayName(p_difficulty: int) -> String:
	var names: Array[String] = [
		Types.tr("Normal"), Types.tr("Hard"), Types.tr("Veteran"), Types.tr("Brutal"), Types.tr("Nightmare")]
	return names[clampi(p_difficulty, EASIEST, Hardest()) - 1]

## The opponents' level at the start of the adventure.
static func FirstLevel(p_difficulty: int) -> int:
	return GameBalance.DIFFICULTY_FIRST_LEVELS[clampi(p_difficulty, EASIEST, Hardest()) - 1]

## Saves from before the named difficulties stored an opponent level instead.
static func FromLevel(p_level: int) -> int:
	var difficulty: int = EASIEST
	while difficulty < Hardest() and FirstLevel(difficulty + 1) <= p_level:
		difficulty += 1
	return difficulty
