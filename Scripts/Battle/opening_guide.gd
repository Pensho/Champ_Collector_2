## Walks the player through a battle's scripted opening turns with the spotlight: first the
## required skill button, then its target. The player makes every click.
class_name OpeningGuide extends Node

@export var _overlay: SpotlightOverlay
@export var _battle_ui: BattleUI

var _opening: ScriptedOpening = ScriptedOpening.new()
var _characters: Dictionary[int, Character]
var _sides: CombatSides
var _representations: Array[CharacterRepresentation]
var _caster_ID: int = -1


func Init(p_skill_IDs: Array[int], p_characters: Dictionary[int, Character], p_sides: CombatSides,
		p_representations: Array[CharacterRepresentation]) -> void:
	_opening = ScriptedOpening.new(p_skill_IDs)
	_characters = p_characters
	_sides = p_sides
	_representations = p_representations
	_battle_ui.battle_skill_selected.connect(_on_skill_selected)


func BeginPlayerTurn(p_caster_ID: int) -> void:
	_caster_ID = p_caster_ID
	if(ScriptedOpening.Step.FREE == _opening.BeginPlayerTurn()):
		return
	_battle_ui.HideSkillFocus()
	_battle_ui.skill_hotkeys_enabled = false
	_overlay.ShowAt(SpotlightOverlay.ScreenRectOf(_battle_ui._skill_buttons[_opening.RequiredSkill()]))


func EndTurn() -> void:
	if(ScriptedOpening.Step.FREE == _opening.CurrentStep()):
		return
	_opening.TurnResolved()
	_overlay.HideSpotlight()
	_battle_ui.skill_hotkeys_enabled = true


func _on_skill_selected(p_skill_ID: int) -> void:
	if(ScriptedOpening.Step.TARGET != _opening.SkillSelected(p_skill_ID)):
		return
	var opponent_ID: int = _sides.EnemiesOf(_caster_ID).AliveMembers(_characters).min()
	var target: Control = _representations[opponent_ID].TargetButton()
	if(Skills.HasZoneEffect(_characters[_caster_ID]._skills[p_skill_ID])):
		var turn_bar: TurnBar = _battle_ui._turn_bar
		target = turn_bar.GetSectionButton(turn_bar.GetSectionIndex(opponent_ID))
	_overlay.ShowAt(SpotlightOverlay.ScreenRectOf(target))
