## A gauntlet in progress, held in memory only: leaving the game mid-gauntlet ends it.
class_name GauntletRun extends RefCounted

const ARGUMENT_KEY: String = "Gauntlet_Run"

var fight_index: int = 0
## What the team gained, filled when the run finishes.
var experience_gains: Dictionary[Character, ExperienceGain] = {}

var _fights: Array[Context_Battle] = []
var _budget_growth: float = 0.0
var _team: Array[Character] = []
var _carried_health: Dictionary[Character, int] = {}
## Every won fight's rewards, paid only when the last fight is won.
var _held: AdventureHaul = AdventureHaul.new()

func _init(p_context: ContextGauntlet) -> void:
	_fights = p_context.fights
	_budget_growth = p_context.budget_growth

static func Of(p_context: ContextContainer) -> GauntletRun:
	return p_context._arguments.get(ARGUMENT_KEY) as GauntletRun

func CurrentFight() -> Context_Battle:
	return _fights[fight_index]

func IsLastFight() -> bool:
	return fight_index >= _fights.size() - 1

func BudgetScale() -> float:
	return 1.0 + _budget_growth * fight_index

## The node is spent once the first fight starts, so quitting cannot reopen it.
func Start(p_state: AdventureState, p_team: Array[Character]) -> void:
	_team = p_team.duplicate()
	p_state.MarkCurrentNodeComplete()

func RecordHealth(p_character: Character) -> void:
	_carried_health[p_character] = maxi(0, p_character._current_health)

func CarriedHealth(p_character: Character, p_full_health: int) -> int:
	return mini(_carried_health.get(p_character, p_full_health), p_full_health)

func SetAside(p_drop: LootTable.DropResult) -> void:
	_held.Add(p_drop)
	_held.contents._experience += p_drop._experience
	_held.contents._supplies += p_drop._supplies

func HeldRewards() -> LootTable.DropResult:
	return _held.contents

## Moves on to the next fight and returns the team fielded in it; a knocked-out champion stays down.
func Advance() -> Array[Character]:
	fight_index += 1
	var standing: Array[Character] = []
	for character: Character in _team:
		if 0 < _carried_health.get(character, 0):
			standing.append(character)
	return standing

## Grants the held experience to the team and returns every reward held.
func Finish() -> LootTable.DropResult:
	for character: Character in _team:
		if character.IsInRoster():
			experience_gains[character] = ExperienceGain.Grant(character, _held.contents._experience)
	return _held.contents
