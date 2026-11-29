## Tracks which click a battle's scripted opening expects next, from
## Context_Battle._scripted_opening: the skill slot the player uses on each of their first
## turns. Turns past the end of the list are free.
class_name ScriptedOpening extends RefCounted

enum Step
{
	FREE,
	SKILL_BUTTON,
	TARGET,
}

const NO_SKILL: int = -1

var _skill_IDs: Array[int]
var _player_turns_started: int = 0
var _step: Step = Step.FREE


func _init(p_skill_IDs: Array[int] = []) -> void:
	_skill_IDs = p_skill_IDs


## Call when a player-controlled turn starts.
func BeginPlayerTurn() -> Step:
	_player_turns_started += 1
	_step = Step.FREE if NO_SKILL == RequiredSkill() else Step.SKILL_BUTTON
	return _step


func SkillSelected(p_skill_ID: int) -> Step:
	if(Step.SKILL_BUTTON == _step and p_skill_ID == RequiredSkill()):
		_step = Step.TARGET
	return _step


func TurnResolved() -> void:
	_step = Step.FREE


func CurrentStep() -> Step:
	return _step


func RequiredSkill() -> int:
	var index: int = _player_turns_started - 1
	if(index < 0 or index >= _skill_IDs.size()):
		return NO_SKILL
	return _skill_IDs[index]
