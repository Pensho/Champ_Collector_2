## A champion's level and experience before and after a battle paid out.
class_name ExperienceGain extends RefCounted

## Holds a Dictionary[Character, ExperienceGain] for the post-battle screen.
const ARGUMENT_KEY: String = "Experience_Gains"

var from_level: int = 0
var from_experience: int = 0
var to_level: int = 0
var to_experience: int = 0

static func Grant(p_character: Character, p_experience: int) -> ExperienceGain:
	var gain: ExperienceGain = ExperienceGain.new()
	gain.from_level = p_character._level
	gain.from_experience = p_character._experience
	LevelSystem.AddExperience(p_character, p_experience)
	gain.to_level = p_character._level
	gain.to_experience = p_character._experience
	return gain

func HasLeveledUp() -> bool:
	return from_level < to_level

## How far the bar fills at p_level, as start and end shares of that level's requirement.
func FillAt(p_level: int) -> Vector2:
	return Vector2(
			_Share(from_level, from_experience) if p_level == from_level else 0.0,
			_Share(to_level, to_experience) if p_level == to_level else 1.0)

func _Share(p_level: int, p_experience: int) -> float:
	return minf(1.0, p_experience / LevelSystem.GetExperienceRequirement(p_level))
