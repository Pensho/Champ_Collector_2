class_name Battle extends Node2D

## The battle scene: feeds input into BattleResolver and renders the CombatResult
## records it produces (life bars, combat text, status icons, turn-bar effects).
## Turn flow is an explicit state machine; all combat mutation lives in the resolver.

enum BattleState
{
	Advancing,
	Awaiting_Player_Input,
	Selecting_Zone,
	Selecting_Reagent_Target,
	Selecting_Reagent_Zone,
	Selecting_Graft_Target,
	Enemy_Acting,
	Presenting_Turn_Start,
	Resolving,
	Battle_Over,
}

const ZoneType = preload("uid://bdjrfif0s60v4")

const NO_CHARACTERS_TURN: int = -1
const ENEMY_ID_OFFSET: int = 3
# Presentation wait ceiling for Concept_Document.md 1.1.5's cascade sequencing: a safety
# valve so a long cascade cannot stall the battle, not a budget a normal burst should hit.
const PRESENTATION_DEADLINE: float = 2.0
const PHASE_TEXT_SIZE_SCALE: float = 1.5
const PHASE_TEXT_DURATION_SCALE: float = 1.8
const FREE_BASIC_STAGGER_DURATION_MIN: float = 0.04
const FREE_BASIC_STAGGER_DURATION_MAX: float = 0.12

# Covers an encounter that names no stage of its own.
const DEFAULT_STAGE_SCENE: PackedScene = preload(
		"res://Scenes/Battle_Stages/battle_stage_default.tscn")

@export var _character_representations: Array[CharacterRepresentation]
@export var _opening_guide: OpeningGuide
@export var _info_box: InfoBox

@export var _stage_anchor: Node2D
@export var _weather_anchor: Node2D
@export var _effect_layer: BattleEffectLayer
@export var _presentation_archetypes: PresentationArchetypes
@export var _result_reactions: ResultReactions

var _self_context: ContextContainer
var _battlecontext: Context_Battle
var _resolver: BattleResolver
var _state: BattleState = BattleState.Advancing
var _turn_character_ID: int = -1
var _selected_skill_ID: int = 0
var _initialized: bool = false
var _battle_seconds: float = 0.0
var _targeting_order: Array[int]
var _sides: CombatSides
# Maps resolver status-effect IDs to the representation's status-icon IDs.
var _status_visual_IDs: Dictionary[int, int] = {}
# Maps a character ID to the status-effect ID of its active Barrier, if any.
var _barrier_status_ID: Dictionary[int, int] = {}
var _status_list: BattleStatusList = BattleStatusList.new()
var _reagent_loadout: ReagentLoadout
var _selected_reagent_index: int = -1
var _pending_turn_bar_reset: Dictionary[int, float] = {}
# Whether the current Selecting_Zone pick is clearing an occupied section (e.g.
# Refutation) rather than placing a new zone into an empty one.
var _clearing_zone_mode: bool = false
# Cascade instance ordinal within the current action, stamped onto every SpawnCombatText
# call so BurstPacing can escalate delay/scale/color across a cascade; 0 outside one.
var _cascade_instance_ordinal: int = 0
# Counts down while held results are presented; the turn moves on when it reaches zero or
# everything is presented and the combat text queue drains, whichever comes first.
var _presentation_deadline: float = 0.0
var _shake_tween: Tween
# True while the resolver runs an action whose results are presented later, by
# _action_presentation, instead of as they are produced.
var _holding_results: bool = false
var _action_presentation: ActionPresentation = null
var _action_target_IDs: Array[int] = []
# Free_Basic_Used results waiting to play, each with its remaining delay at the same index.
var _pending_free_basics: Array[CombatResult] = []
var _pending_free_basic_delays: Array[float] = []

@onready var _battle_ui: BattleUI = $"CanvasLayer/Battle UI"
@onready var _turn_indicator: TextureRect = $Turn_Indicator
@onready var _camera: Camera2D = $Camera2D
@onready var _characters: Dictionary[int, Character]
@onready var _global_scene_darkness: DirectionalLight2D = $DirectionalLight2D
@onready var _global_scene_light: PointLight2D = $PointLight2D

func ApplyAdventureEffects(p_character_ID: int) -> void:
	if _self_context._adventure_state == null:
		return
	for buff_type: Types.Buff_Type in _self_context._adventure_state.BattleBuffTypes():
		var buff: StatusEffects.Buff = StatusEffects.Buff.new()
		buff.type = buff_type
		buff.duration = GameBalance.ADVENTURE_BUFF_COMBAT_DURATION
		buff.name = Types.Buff_Type.keys()[buff_type]
		_resolver.GetStatusResolver().ApplyBuff(p_character_ID, buff)
	for debuff_type: Types.Debuff_Type in _self_context._adventure_state.BattleDebuffTypes():
		var debuff: StatusEffects.Debuff = StatusEffects.Debuff.new()
		debuff.type = debuff_type
		debuff.duration = GameBalance.ADVENTURE_BUFF_COMBAT_DURATION
		debuff.name = Types.Debuff_Type.keys()[debuff_type]
		_resolver.GetStatusResolver().ApplyDebuff(p_character_ID, debuff)
	_characters[p_character_ID]._current_health = _resolver.GetMaxHealth(p_character_ID)
	_character_representations[p_character_ID]._damage_trail_bar.SnapTo(_characters[p_character_ID]._current_health)
	UpdateLifeBar(p_character_ID)

## A gauntlet's later fights start each champion at the Health carried from the fight before.
func ApplyCarriedHealth(p_character_ID: int) -> void:
	var gauntlet_run: GauntletRun = GauntletRun.Of(_self_context)
	if gauntlet_run == null:
		return
	var character: Character = _characters[p_character_ID]
	character._current_health = gauntlet_run.CarriedHealth(character, character._current_health)
	_character_representations[p_character_ID]._damage_trail_bar.SnapTo(character._current_health)
	UpdateLifeBar(p_character_ID)

## Prepare starts the team ahead on the turn bar; Ambush markers start the opponents ahead.
func ApplyHeadStarts() -> void:
	var team_fraction: float = CombatPreparation.StartingTurnBarFraction(
			_self_context._arguments.get(CombatPreparation.ARGUMENT_KEY, CombatPreparation.Choice.NONE))
	var state: AdventureState = _self_context._adventure_state
	var opponent_fraction: float = state.OpponentHeadStart() if state != null else 0.0
	for character_ID: int in _characters:
		var fraction: float = team_fraction if _sides.player.Has(character_ID) else opponent_fraction
		if 0.0 < fraction:
			_battle_ui._turn_bar.BumpCharacter(character_ID, fraction)

func SetTargetingOrder() -> void:
	var sorted_keys = _characters.keys()

	sorted_keys.sort_custom(func(key_a, key_b):
		return Skills.TargetingPriority(_characters[key_a]) > Skills.TargetingPriority(_characters[key_b])
		)
	_targeting_order = sorted_keys

# A reproducible seed for the resolver when the encounter comes from a generated
# adventure (mirroring how adventure generation is seeded); -1 randomizes otherwise.
func BattleSeed() -> int:
	if(_self_context._adventure_state != null and _self_context._adventure_state._generation_seed >= 0):
		var seed_parts: Array = [
				_self_context._adventure_state._generation_seed, _self_context._adventure_state.current_node_index]
		if GauntletRun.Of(_self_context) != null:
			seed_parts.append(GauntletRun.Of(_self_context).fight_index)
		return abs(hash(seed_parts))
	return -1

func BuildStage() -> void:
	_global_scene_darkness.color = _battlecontext._global_scene_darkness
	_global_scene_darkness.height = _battlecontext._scene_darkness_height
	_global_scene_light.color = _battlecontext._global_scene_light

	var asset_cache: AssetCache = main.GetInstance()._asset_cache
	var stage_scene: PackedScene = asset_cache.Get(_battlecontext._stage_scene_path) as PackedScene
	if stage_scene == null:
		stage_scene = DEFAULT_STAGE_SCENE
	var stage: BattleStage = stage_scene.instantiate() as BattleStage
	if stage == null:
		push_warning("Stage scene %s does not have a BattleStage root." % stage_scene.resource_path)
	else:
		_stage_anchor.add_child(stage)
		stage.GenerateClutter(_CharacterFootPositions(), BattleSeed())
		_battle_ui._turn_bar.DressPath(stage, BattleSeed())

	for effect_path: String in _battlecontext._environment_effect_paths:
		var effect: PackedScene = asset_cache.Get(effect_path) as PackedScene
		if effect != null:
			_weather_anchor.add_child(effect.instantiate())

func _CharacterFootPositions() -> Array[Vector2]:
	var positions: Array[Vector2] = []
	for representation: CharacterRepresentation in _character_representations:
		positions.append(representation.FootPosition())
	return positions

func Init(p_context: ContextContainer) -> void:
	_battlecontext = p_context._static_context as Context_Battle
	_self_context = p_context
	BuildStage()

	if(_battlecontext._enemies_wave_1.is_empty()):
		print("Accidental load to battle scene without enemies, terminating application")
		get_tree().quit()
	elif(p_context._player_battle_characters.is_empty()):
		print("Accidental load to battle scene without player characters, terminating application")
		get_tree().quit()

	var player_IDs: Array[int] = []
	for i in p_context._player_battle_characters.size():
		player_IDs.append(i)
	var enemy_IDs: Array[int] = []
	for i in _battlecontext._enemies_wave_1.size():
		enemy_IDs.append(ENEMY_ID_OFFSET + i)
	_sides = CombatSides.new(player_IDs, enemy_IDs)

	_resolver = BattleResolver.new(
			_characters, _sides, TurnBarPositions.new(_battle_ui._turn_bar), BattleSeed())
	_resolver.result_produced.connect(_on_resolver_result_produced)

	_reagent_loadout = ReagentLoadout.new(p_context._battle_reagents)
	_opening_guide.Init(_battlecontext._scripted_opening, _characters, _sides, _character_representations)
	_info_box.Init(_battlecontext._info_box_text)

	for i in p_context._player_battle_characters.size():
		_characters[i] = p_context._player_battle_characters[i]
		_characters[i]._current_health = (_characters[i].GetTotalAttribute(Types.Attribute.Health) *
				Game_Balance.ATTRIBUTE_HEALTH_MULTIPLIER)
		_self_context._arguments["character_dmg_" + str(i)] = 0
		VisualizeCharacter(i)
		ApplyAdventureEffects(i)
		ApplyCarriedHealth(i)

	var difficulty: int = 1
	if(_self_context._arguments.has("Difficulty")):
		difficulty = _self_context._arguments["Difficulty"]
	else:
		_self_context._arguments["Difficulty"] = difficulty

	for i in _battlecontext._enemies_wave_1.size():
		var enemy_ID: int = ENEMY_ID_OFFSET + i
		_characters[enemy_ID] = Character.new()
		_characters[enemy_ID].InstantiateNew(_battlecontext._enemies_wave_1[i], -1)
		_characters[enemy_ID]._attributes[Types.Attribute.Speed] += _resolver.GetRandom().randi_range(-3, 3)
		var art_scale: float = _battlecontext._enemies_wave_1[i]._art_scale
		_character_representations[enemy_ID].ScaleArt(Vector2(art_scale, art_scale))
		LevelSystem.SetOpponentLevel(_characters[enemy_ID], difficulty)
		_characters[enemy_ID]._current_health = (_characters[enemy_ID].GetTotalAttribute(Types.Attribute.Health) *
				Game_Balance.ATTRIBUTE_HEALTH_MULTIPLIER)
		VisualizeCharacter(enemy_ID)

	for i in _characters.keys():
		for j in _characters[i]._skills.size():
			_battle_ui.LoadSkillTexture(_characters[i]._skills[j].icon_path)
		for source: CharacterTrait in _characters[i].HookSources():
			source.ResetForBattle()
		for active_trait: CharacterTrait in Skills.ActiveHooks(_characters[i], Types.Combat_Event.Start_Combat):
			active_trait.StartOfBattle(i, _resolver)
		if(null != _characters[i]._trait):
			var brew_key: String = _characters[i]._trait.BrewReagentKey(_resolver.GetRandom())
			if("" != brew_key):
				_reagent_loadout.AddBrewed(brew_key, _characters[i]._trait.GetBrewPotencyBonus())
			_characters[i]._trait.RefreshVisuals(_character_representations[i])

	_ReservePresentationPool()
	_battle_ui.Init()
	_battle_ui._turn_bar.Init(_characters, _on_turn_bar_zone_selected, _sides.player)
	ApplyHeadStarts()
	RefreshTurnBarSpeeds()
	_state = BattleState.Advancing
	_initialized = true

func RefreshTurnBarSpeeds() -> void:
	var speeds: Dictionary[int, int] = {}
	for character_ID in _characters.keys():
		if(_characters[character_ID]._current_health > 0):
			speeds[character_ID] = _resolver.GetEffectiveAttributes(character_ID)[Types.Attribute.Speed]
	_battle_ui._turn_bar.RefreshSpeeds(speeds)

func _process(p_delta: float) -> void:
	if(not _initialized or BattleState.Battle_Over == _state):
		return
	_battle_seconds += p_delta
	_AdvancePendingFreeBasics(p_delta)
	match _state:
		BattleState.Advancing:
			AdvanceTurnBar(p_delta)
		BattleState.Awaiting_Player_Input, BattleState.Selecting_Zone:
			_turn_indicator.position.y = (_character_representations[_turn_character_ID].position.y -
					_turn_indicator.size.y + (sin(Time.get_ticks_msec() * 0.005) * 5))
		BattleState.Presenting_Turn_Start:
			if(_AdvancePresentation(p_delta)):
				ContinueTurn()
		BattleState.Resolving:
			if(_AdvancePresentation(p_delta)):
				CompleteTurn()
		_:
			pass

func _input(p_event: InputEvent) -> void:
	if(BattleState.Selecting_Graft_Target == _state and _battle_ui.IsClickAwayFromGraft(p_event)):
		# Deferred, so the skill buttons coming back do not receive this same click.
		_LeaveGraftTargeting.call_deferred()

func AdvanceTurnBar(p_delta: float) -> void:
	for character_ID in _characters.keys():
		if(_characters[character_ID]._current_health <= 0):
			continue
		var moved_fraction: float = _battle_ui._turn_bar.Update(p_delta, character_ID)
		if(moved_fraction > 0.0):
			_resolver.AccumulateTurnBarMovement(character_ID, moved_fraction)
		_turn_character_ID = _battle_ui._turn_bar.GetActiveTurnID()
		if(NO_CHARACTERS_TURN != _turn_character_ID):
			StartTurn()
			return

func StartTurn() -> void:
	_cascade_instance_ordinal = 0
	_turn_indicator.position.x = (_character_representations[_turn_character_ID].position.x +
			(_character_representations[_turn_character_ID]._character_texture.size.x * 0.5) - (_turn_indicator.size.x * 0.5))
	_turn_indicator.position.y = _character_representations[_turn_character_ID].position.y - _turn_indicator.size.y
	_turn_indicator.show()

	_holding_results = true
	var results: Array[CombatResult] = _resolver.BeginTurn(_turn_character_ID)
	_holding_results = false
	_presentation_deadline = PRESENTATION_DEADLINE
	if(_PresentHeldResults(results)):
		_state = BattleState.Presenting_Turn_Start
		return
	ContinueTurn()

# The rest of StartTurn, once the start-of-turn results have been presented.
func ContinueTurn() -> void:
	SetTargetingOrder()
	RefreshAllTraitVisuals()

	if (CheckAndHandleBattleOver()):
		return

	if(_characters[_turn_character_ID]._current_health <= 0):
		_state = BattleState.Resolving
		_presentation_deadline = PRESENTATION_DEADLINE
		return

	if(IsStunned(_turn_character_ID)):
		_state = BattleState.Resolving
		_resolver.ResolveStunTurn(_turn_character_ID)
		_presentation_deadline = PRESENTATION_DEADLINE
		return

	if(_sides.IsPlayerControlled(_turn_character_ID, _characters)):
		for i in _battle_ui._skill_buttons.size():
			_battle_ui.SetSkill(
				_characters[_turn_character_ID]._skills[i].icon_path,
				_characters[_turn_character_ID]._skills[i].name,
				_SkillTooltipDescription(_turn_character_ID, _characters[_turn_character_ID]._skills[i]),
				i)
			_battle_ui._skill_buttons[i].show()
			if(_characters[_turn_character_ID]._skills[i].cooldown_left > 0):
				_battle_ui._skill_buttons[i].SetCooldown(_characters[_turn_character_ID]._skills[i].cooldown_left)
			else:
				_battle_ui._skill_buttons[i].ClearCooldown()
		_selected_skill_ID = 0
		_battle_ui.ActiveSkillGlow(_selected_skill_ID)
		for i in mini(_reagent_loadout.Size(), _battle_ui._reagent_buttons.size()):
			var reagent: ReagentData = ReagentRegistry.Get(_reagent_loadout.KeyAt(i))
			_battle_ui.SetReagent(reagent.icon, reagent.rarity, reagent.display_name, reagent.description, i)
			_battle_ui._reagent_buttons[i].show()
			if(_reagent_loadout.IsSpent(i)):
				_battle_ui._reagent_buttons[i].MarkSpent()
		if(_reagent_loadout.Size() > 0):
			_battle_ui.ShowReagentUI()
		if(Types.Role.Symbiote == _characters[_turn_character_ID]._role and
				null == _characters[_turn_character_ID]._graft):
			_battle_ui._graft_button.show()
		if(Types.Role.Herald_Of_The_Loom == _characters[_turn_character_ID]._role):
			var herald_trait: WeftAndWarpTrait = _characters[_turn_character_ID]._trait as WeftAndWarpTrait
			if(null != herald_trait):
				_battle_ui._thread_switch_button.RefreshVisual(herald_trait.GetCurrentThread())
				_battle_ui._thread_switch_button.show()
		_state = BattleState.Awaiting_Player_Input
		_opening_guide.BeginPlayerTurn(_turn_character_ID)
		_RefreshTargetingHelp()
	else:
		_state = BattleState.Enemy_Acting
		if(_sides.enemy.Has(_turn_character_ID) and _info_box.ShowOnce()):
			_info_box.dismissed.connect(HandleEnemyTurn, CONNECT_ONE_SHOT)
			return
		HandleEnemyTurn()

func _SkillTooltipDescription(p_caster_ID: int, p_skill: Skill) -> String:
	var ramp_bonus: float = _resolver.SkillRampBonus(p_caster_ID, p_skill)
	if(ramp_bonus <= 0.0):
		return p_skill.description
	return tr(p_skill.description) + "\n" + tr("Current bonus: +{percent}% damage.").format(
			{"percent": roundi(ramp_bonus * 100.0)})

func SelectEnemySkillID() -> int:
	var skills: Array[Skill] = _characters[_turn_character_ID]._skills
	for i in range(skills.size() - 1, -1, -1):
		if(0 < skills[i].cooldown_left):
			continue
		if(Skills.HasZoneEffect(skills[i])):
			if(_resolver.GetZoneResolver().AvailableZoneIDs().is_empty()):
				continue
		elif(Skills.HasClearZoneEffect(skills[i])):
			if(_resolver.GetZoneResolver().GetZones().is_empty()):
				continue
		elif(not Skills.HasLivingTarget(_turn_character_ID, skills[i].target, _characters, _sides,
				_resolver.GetMaxHealth)):
			continue
		return i
	return 0

func HandleEnemyTurn() -> void:
	_selected_skill_ID = SelectEnemySkillID()
	var cast_skill: Skill = _characters[_turn_character_ID]._skills[_selected_skill_ID]

	if(Skills.HasZoneEffect(cast_skill) or Skills.HasClearZoneEffect(cast_skill)):
		print(_characters[_turn_character_ID]._name, " used skill with ID: ", _selected_skill_ID)
		ResolveTurn([])
		return
	for i in Skills.EnemyTargetOrder(_targeting_order, _turn_character_ID, _characters, _sides):
		if(_characters[i]._current_health < 1):
			continue
		var target_IDs: Array[int] = _resolver.FindSkillTargets(i, _turn_character_ID, cast_skill.target)
		if(target_IDs.is_empty()):
			continue  # not a valid target for this caster (e.g. an ally), keep looking
		print(_characters[_turn_character_ID]._name, " used skill with ID: ", _selected_skill_ID)
		ResolveTurn(target_IDs)
		return  # A skill has resolved.

func ResolveTurn(p_target_IDs: Array[int]) -> void:
	_opening_guide.EndTurn()
	_cascade_instance_ordinal = 0
	_state = BattleState.Resolving
	_battle_ui.HideSkillUI()
	_battle_ui.HideReagentUI()
	_battle_ui.HideGraftUI()
	_battle_ui.HideThreadSwitchUI()
	_RefreshTargetingHelp()
	var cast_skill: Skill = _characters[_turn_character_ID]._skills[_selected_skill_ID]
	_action_target_IDs = p_target_IDs
	_holding_results = true
	var results: Array[CombatResult] = _resolver.ResolveSkill(_turn_character_ID, p_target_IDs, _selected_skill_ID)
	_holding_results = false
	_presentation_deadline = PRESENTATION_DEADLINE
	if(not _PresentWithEffect(cast_skill, results, p_target_IDs)):
		if(not p_target_IDs.is_empty()):
			_PlayAttackLunge(_turn_character_ID, p_target_IDs[0])
		_PresentHeldResults(results)

# Starts the skill's effect instances and hands its held results to them. False when the
# skill shows no effect: no presentation, the skip setting, or nowhere to play it.
func _PresentWithEffect(p_skill: Skill, p_results: Array[CombatResult], p_target_IDs: Array[int]) -> bool:
	if(_GetSettings().skip_skill_effects):
		return false
	var presentation: SkillPresentation = PresentationDefaults.ForSkill(p_skill, _presentation_archetypes)
	if(null == presentation):
		return false
	var sample: SkillEffectScene = _effect_layer.Peek(presentation.archetype)
	var field_wide: bool = SkillPresentation.Spawn_Mode.Field_Wide == presentation.spawn_mode
	var instance_keys: Array[int] = []
	var instance_target_IDs: Array[int] = []
	PresentationTimeline.PlanInstances(presentation.spawn_mode, p_results, p_target_IDs, instance_keys,
			instance_target_IDs)
	if(null == sample or instance_target_IDs.is_empty()):
		return false
	var stagger: float = presentation.StaggerSeconds()
	var starts: Array[ActionPresentation.InstanceStart] = []
	for index in instance_target_IDs.size():
		var start: ActionPresentation.InstanceStart = _InstanceStart(sample, presentation.archetype,
				presentation.variant, _turn_character_ID, instance_target_IDs[index], field_wide)
		start.instance_key = instance_keys[index]
		start.delay = stagger * index
		starts.append(start)
	var lead_in_seconds: float = _PrependCastTraitEffect(p_results, starts)
	var effect_impact_indices: Array[int] = []
	for effect: SkillEffect in p_skill.effects:
		effect_impact_indices.append(effect.impact_index)
	var timeline: PresentationTimeline = PresentationTimeline.new(p_results, effect_impact_indices,
			presentation.spawn_mode, instance_keys, sample.ImpactCount())
	var caster_ID: int = _turn_character_ID
	var lunge_target_ID: int = instance_target_IDs[0]
	_action_presentation = ActionPresentation.new(timeline, starts, sample.ImpactCount(), _effect_layer,
			_PresentReleasedResults,
			func() -> void:
				if(lunge_target_ID >= 0):
					_PlayAttackLunge(caster_ID, lunge_target_ID))
	_presentation_deadline = (PRESENTATION_DEADLINE + lead_in_seconds + sample.Length()
			+ stagger * (starts.size() - 1))
	return true

# Plays a trait effect emitted at cast ahead of the skill's own effect instances, which wait for
# it. Returns the seconds they wait.
func _PrependCastTraitEffect(
		p_results: Array[CombatResult], p_starts: Array[ActionPresentation.InstanceStart]) -> float:
	var effect: CombatResult = PresentationTimeline.CastTraitEffect(p_results)
	if(null == effect):
		return 0.0
	var sample: SkillEffectScene = _effect_layer.Peek(effect.visual_scene)
	if(null == sample):
		return 0.0
	var lead_in_seconds: float = sample.Length()
	for start: ActionPresentation.InstanceStart in p_starts:
		start.delay += lead_in_seconds
	var lead_in: ActionPresentation.InstanceStart = _InstanceStart(
			sample, effect.visual_scene, null, effect.source_ID, effect.target_ID, true)
	lead_in.releases_results = false
	p_starts.push_front(lead_in)
	return lead_in_seconds

func _InstanceStart(p_sample: SkillEffectScene, p_archetype: PackedScene, p_variant: EffectVariant,
		p_caster_ID: int, p_target_ID: int, p_field_wide: bool) -> ActionPresentation.InstanceStart:
	var start: ActionPresentation.InstanceStart = ActionPresentation.InstanceStart.new()
	start.archetype = p_archetype
	start.variant = p_variant
	start.target_ID = p_target_ID
	start.caster_position = _character_representations[p_caster_ID].CenterPosition()
	start.target_position = (_FieldCenter(p_caster_ID, p_target_ID) if p_field_wide
			else _character_representations[p_target_ID].CenterPosition())
	start.origin = _AnchorPoint(p_sample, p_caster_ID, p_target_ID)
	return start

# Presents everything up to a trait effect at once, then holds the rest until its scene ends.
func _PresentTraitEffect(p_results: Array[CombatResult]) -> bool:
	var split: int = PresentationTimeline.TraitEffectEnd(p_results)
	if(0 == split or _GetSettings().skip_skill_effects):
		return false
	var effect: CombatResult = p_results[split - 1]
	var sample: SkillEffectScene = _effect_layer.Peek(effect.visual_scene)
	if(null == sample):
		return false
	_PresentReleasedResults(p_results.slice(0, split))
	var starts: Array[ActionPresentation.InstanceStart] = [
			_InstanceStart(sample, effect.visual_scene, null, effect.source_ID, effect.target_ID, true)]
	_action_presentation = ActionPresentation.new(PresentationTimeline.new(p_results.slice(split)), starts,
			sample.ImpactCount(), _effect_layer, _PresentReleasedResults)
	_presentation_deadline += sample.Length()
	return true

# Presents results the resolver produced while they were held: at once, or with the cascade
# released one echo at a time. True when an ActionPresentation now owns the release.
func _PresentHeldResults(p_results: Array[CombatResult]) -> bool:
	if(_PresentTraitEffect(p_results)):
		return true
	var timeline: PresentationTimeline = PresentationTimeline.new(p_results)
	if(0 == timeline.EchoCount()):
		for result: CombatResult in p_results:
			_PresentHeldResult(result)
		return false
	var starts: Array[ActionPresentation.InstanceStart] = []
	_action_presentation = ActionPresentation.new(
			timeline, starts, 1, _effect_layer, _PresentReleasedResults)
	return true

# A released batch lands together, its combat text included.
func _PresentReleasedResults(p_results: Array[CombatResult]) -> void:
	for result: CombatResult in p_results:
		_PresentHeldResult(result)
	_battle_ui.FlushCombatText()

# Counts down the presentation deadline and advances the held results. True once everything
# is presented and the combat text has drained, or the deadline has passed.
func _AdvancePresentation(p_delta: float) -> bool:
	_presentation_deadline -= p_delta
	if(_presentation_deadline <= 0.0):
		if(null != _action_presentation):
			_action_presentation.Flush()
		_action_presentation = null
		_battle_ui.FlushCombatText()
		return true
	if(null != _action_presentation):
		_action_presentation.Advance(p_delta)
		if(not _action_presentation.IsDone()):
			return false
		_action_presentation = null
	if(_battle_ui.IsPresenting()):
		return false
	_battle_ui.FlushCombatText()
	return true

func _AnchorPoint(p_scene: SkillEffectScene, p_caster_ID: int, p_target_ID: int) -> Vector2:
	var caster: CharacterRepresentation = _character_representations[p_caster_ID]
	var has_target: bool = p_target_ID >= 0
	match p_scene.anchor:
		SkillEffectScene.Anchor.Caster:
			return caster.CenterPosition()
		SkillEffectScene.Anchor.Caster_Feet:
			return caster.FootPosition()
		SkillEffectScene.Anchor.Target, SkillEffectScene.Anchor.Target_Feet, SkillEffectScene.Anchor.Target_Top:
			if(has_target):
				return _character_representations[p_target_ID].TargetAnchorPosition(p_scene.anchor)
		SkillEffectScene.Anchor.Caster_Marker:
			return caster.GetVisualEffects().MarkerPosition(p_scene.anchor_marker, caster.CenterPosition())
	return _FieldCenter(p_caster_ID, p_target_ID)

# The middle of the target's side, or of the caster's enemies when there is no target.
func _FieldCenter(p_caster_ID: int, p_target_ID: int) -> Vector2:
	var side: CombatTeam = _sides.SideOf(p_target_ID) if p_target_ID >= 0 else _sides.EnemiesOf(p_caster_ID)
	var total: Vector2 = Vector2.ZERO
	for member_ID in side.members:
		total += _character_representations[member_ID].CenterPosition()
	return total / maxf(1.0, float(side.members.size()))

func _PlayEffect(
		p_archetype: PackedScene, p_variant: EffectVariant, p_caster_ID: int, p_target_ID: int,
		p_scale: float = 1.0) -> void:
	var instance: SkillEffectScene = _effect_layer.Peek(p_archetype)
	if(null == instance):
		return
	instance.Play(_AnchorPoint(instance, p_caster_ID, p_target_ID),
			_character_representations[p_caster_ID].CenterPosition(),
			_character_representations[p_target_ID].CenterPosition(), p_variant, p_scale)

# A skill echo replays the cast skill's effect on the action's targets, growing through the
# cascade. A status echo needs nothing here: its re-tick result plays the status's own effect.
func _PlayEchoEffect(p_bracket: CombatResult) -> void:
	if(_GetSettings().skip_skill_effects or not _characters.has(p_bracket.target_ID)):
		return
	var subject_ID: int = p_bracket.target_ID
	var skills: Array[Skill] = _characters[subject_ID]._skills
	if(p_bracket.skill_ID < 0 or p_bracket.skill_ID >= skills.size()):
		return
	var presentation: SkillPresentation = PresentationDefaults.ForSkill(
			skills[p_bracket.skill_ID], _presentation_archetypes)
	if(null == presentation):
		return
	var target_IDs: Array[int] = [subject_ID]
	if(not _action_target_IDs.is_empty()):
		target_IDs = _action_target_IDs
	var echo_scale: float = BurstPacing.EffectScaleForStep(_cascade_instance_ordinal)
	for target_ID in target_IDs:
		_PlayEffect(presentation.archetype, presentation.variant, subject_ID, target_ID, echo_scale)

func _QueueFreeBasic(p_result: CombatResult) -> void:
	var delay: float = 0.0
	if(not _pending_free_basic_delays.is_empty()):
		delay = _pending_free_basic_delays.back() + randf_range(
				FREE_BASIC_STAGGER_DURATION_MIN, FREE_BASIC_STAGGER_DURATION_MAX)
	_pending_free_basics.append(p_result)
	_pending_free_basic_delays.append(delay)

func _AdvancePendingFreeBasics(p_delta: float) -> void:
	for index in _pending_free_basic_delays.size():
		_pending_free_basic_delays[index] -= p_delta
	while(not _pending_free_basics.is_empty() and _pending_free_basic_delays[0] <= 0.0):
		_PlayFreeBasic(_pending_free_basics.pop_front())
		_pending_free_basic_delays.pop_front()

func _PlayFreeBasic(p_result: CombatResult) -> void:
	if(not _characters.has(p_result.source_ID) or not _characters.has(p_result.target_ID)):
		return
	_PlayAttackLunge(p_result.source_ID, p_result.target_ID)
	var skills: Array[Skill] = _characters[p_result.source_ID]._skills
	if(_GetSettings().skip_skill_effects or p_result.skill_ID < 0 or p_result.skill_ID >= skills.size()):
		return
	var presentation: SkillPresentation = PresentationDefaults.ForSkill(
			skills[p_result.skill_ID], _presentation_archetypes)
	if(null != presentation):
		_PlayEffect(presentation.archetype, presentation.variant, p_result.source_ID, p_result.target_ID)

# A status's own effect at its moment: each time an Applied status lands or refreshes, and on
# each damage or heal a Triggered status deals, growing inside a cascade.
func _PlayStatusEffects(p_result: CombatResult) -> void:
	if(not _characters.has(p_result.target_ID)):
		return
	if(CombatResult.Kind.Status_Applied == p_result.kind):
		var applied: StatusEffectData = (StatusEffectRegistry.BuffData(p_result.buff_type) if p_result.is_buff
				else StatusEffectRegistry.DebuffData(p_result.debuff_type))
		if(null != applied and StatusEffectData.Effect_Moment.Applied == applied.effect_moment):
			_PlayStatusEffect(applied, p_result.target_ID, 1.0)
		return
	var effect_scale: float = BurstPacing.EffectScaleForStep(
			BurstPacing.StepForDepth(_cascade_instance_ordinal, p_result.cascade_depth))
	for status: StatusEffectData in p_result.triggered_by:
		if(StatusEffectData.Effect_Moment.Triggered == status.effect_moment):
			_PlayStatusEffect(status, p_result.target_ID, effect_scale)

func _PlayStatusEffect(p_status: StatusEffectData, p_target_ID: int, p_scale: float) -> void:
	_PlayEffect(PresentationDefaults.StatusArchetype(p_status, _presentation_archetypes),
			PresentationDefaults.StatusVariant(p_status), p_target_ID, p_target_ID, p_scale)

# The shared reaction to a presented result, plus the target's own hurt or death cue.
func _PlayResultReaction(p_result: CombatResult) -> void:
	if(not _characters.has(p_result.target_ID)):
		return
	var reaction: ResultReaction = (_result_reactions.ReactionFor(p_result)
			if null != _result_reactions else null)
	if(null != reaction):
		if(CombatResult.Kind.Heal == p_result.kind):
			var intensity: float = ImpactIntensity.Normalize(p_result.amount, _MaxHealthDisplay(p_result.target_ID))
			_character_representations[p_result.target_ID].GetSpriteAnimator().PlayFlash(
					reaction.flash_color, intensity)
		if(null != reaction.archetype):
			_PlayEffect(reaction.archetype, reaction.variant, p_result.target_ID, p_result.target_ID)
		if(null != reaction.cue):
			Audio_Handler.Play(reaction.cue)
	var target: Character = _characters[p_result.target_ID]
	var vocal_cue: SoundCue = ResultReactions.VocalCueFor(p_result, target)
	if(null != vocal_cue):
		Audio_Handler.Play(vocal_cue, target._vocal_pitch)

# Instances every effect scene this battle can play, so none is created mid-battle.
func _ReservePresentationPool() -> void:
	if(null == _presentation_archetypes):
		_presentation_archetypes = PresentationArchetypes.new()
	var side_size: int = maxi(_sides.player.members.size(), _sides.enemy.members.size())
	for character_ID in _characters.keys():
		var skills: Array[Skill] = []
		skills.append_array(_characters[character_ID]._skills)
		skills.append_array(_characters[character_ID]._phase_two_skills)
		for skill: Skill in skills:
			var presentation: SkillPresentation = PresentationDefaults.ForSkill(skill, _presentation_archetypes)
			if(null != presentation):
				_effect_layer.Reserve(presentation.archetype, maxi(side_size, skill.effects.size())
						if SkillPresentation.Spawn_Mode.Per_Effect == presentation.spawn_mode else side_size)
				_effect_layer.ReserveForEchoes(presentation.archetype)
		if(null != _characters[character_ID]._trait):
			for archetype: PackedScene in _characters[character_ID]._trait._effect_archetypes:
				_effect_layer.Reserve(archetype, 1)
	var statuses: Array[StatusEffectData] = []
	statuses.append_array(StatusEffectRegistry.BUFFS.values())
	statuses.append_array(StatusEffectRegistry.DEBUFFS.values())
	for status: StatusEffectData in statuses:
		var archetype: PackedScene = PresentationDefaults.StatusArchetype(status, _presentation_archetypes)
		if(StatusEffectData.Effect_Moment.Triggered == status.effect_moment):
			_effect_layer.ReserveForEchoes(archetype)
		_effect_layer.Reserve(archetype, _characters.size())
	if(null == _result_reactions):
		return
	for reaction: ResultReaction in _result_reactions.All():
		if(null != reaction):
			_effect_layer.Reserve(reaction.archetype, _characters.size())

func _PlayAttackLunge(p_caster_ID: int, p_target_ID: int) -> void:
	var caster_position: Vector2 = _character_representations[p_caster_ID].position
	var target_position: Vector2 = _character_representations[p_target_ID].position
	var direction: float = signf(target_position.x - caster_position.x)
	_character_representations[p_caster_ID].GetSpriteAnimator().PlayLunge(direction)

func IsStunned(p_character_ID: int) -> bool:
	for debuff in _characters[p_character_ID]._active_debuffs:
		if(Types.Debuff_Type.Stun == debuff.type):
			return true
	return false

func CompleteTurn() -> void:
	if(_pending_turn_bar_reset.has(_turn_character_ID)):
		_battle_ui._turn_bar.TurnCompleteForCharacter(_turn_character_ID, _pending_turn_bar_reset[_turn_character_ID])
		_pending_turn_bar_reset.erase(_turn_character_ID)
	else:
		_battle_ui._turn_bar.TurnCompleteForCharacter(_turn_character_ID)
	RefreshAllTraitVisuals()
	_turn_character_ID = NO_CHARACTERS_TURN
	_action_target_IDs = []
	_turn_indicator.hide()
	_battle_ui.HideSkillUI()
	_battle_ui.HideReagentUI()
	_battle_ui.HideGraftUI()
	if(not CheckAndHandleBattleOver()):
		RefreshTurnBarSpeeds()
		_state = BattleState.Advancing

func RefreshAllTraitVisuals() -> void:
	for i in _characters.keys():
		if(null != _characters[i]._trait):
			_characters[i]._trait.RefreshVisuals(_character_representations[i])

func WorldToUI(p_world_position: Vector2) -> Vector2:
	return get_viewport().get_canvas_transform() * p_world_position

func CombatTextPosition(p_character_ID: int) -> Vector2:
	return WorldToUI(_character_representations[p_character_ID].position + _battle_ui.COMBAT_TEXT_SPAWN_POINT)

func _on_resolver_result_produced(p_result: CombatResult) -> void:
	if(not _holding_results or _ChangesTurnBar(p_result)):
		PresentResult(p_result)

# The turn bar is still combat state the resolver reads (TurnBarPositions: zone presence and
# marker positions), so these results apply as they are produced, even while held.
func _ChangesTurnBar(p_result: CombatResult) -> bool:
	match p_result.kind:
		CombatResult.Kind.Turn_Bar_Bump, CombatResult.Kind.Zone_Placed, CombatResult.Kind.Zone_Triggered, \
				CombatResult.Kind.Zone_Charges_Changed, CombatResult.Kind.Zone_Cleared:
			return true
	return false

# Presents a held result, skipping what already applied when it was produced.
func _PresentHeldResult(p_result: CombatResult) -> void:
	if(not _ChangesTurnBar(p_result)):
		PresentResult(p_result)

# Translates one resolver result into visuals (and post-battle damage attribution).
func PresentResult(p_result: CombatResult) -> void:
	var text_step: int = BurstPacing.StepForDepth(_cascade_instance_ordinal, p_result.cascade_depth)
	match p_result.kind:
		CombatResult.Kind.Damage:
			if(p_result.critical):
				_battle_ui.SpawnCombatText(
						tr("Critical Strike!"), CombatTextPosition(p_result.target_ID), Color(1.0, 0.729, 0.0, 1.0),
						text_step)
			if(p_result.amount > 0):
				_battle_ui.SpawnCombatText(
						str(p_result.amount), CombatTextPosition(p_result.target_ID),
						Color(1.0, 1.0, 1.0, 1.0), text_step)
				PlayImpactReaction(p_result.target_ID, p_result.amount)
				AttributeDamage(p_result.source_ID, p_result.amount)
			UpdateLifeBar(p_result.target_ID, p_result)
		CombatResult.Kind.Debuff_Tick:
			_battle_ui.SpawnCombatText(
					str(p_result.amount), CombatTextPosition(p_result.target_ID), Color(1.0, 0.45, 0.1, 1.0),
					text_step)
			PlayImpactReaction(p_result.target_ID, p_result.amount)
			for source_ID in p_result.amount_by_source.keys():
				AttributeDamage(source_ID, p_result.amount_by_source[source_ID])
			UpdateLifeBar(p_result.target_ID, p_result)
		CombatResult.Kind.Debuff_Resisted:
			_battle_ui.SpawnCombatText(
					tr("Resisted debuff!"), CombatTextPosition(p_result.target_ID), Color(0.801, 0.0, 0.0, 1.0),
					text_step)
		CombatResult.Kind.Status_Effect_Denied:
			_battle_ui.SpawnCombatText(
					tr("Status Effects Full!"), CombatTextPosition(p_result.target_ID), Color(0.6, 0.6, 0.6, 1.0),
					text_step)
		CombatResult.Kind.Status_Applied:
			ShowStatusApplied(p_result)
			if(p_result.is_buff and Types.Buff_Type.Barrier == p_result.buff_type):
				_barrier_status_ID[p_result.target_ID] = p_result.status_ID
				SetBarrierBar(p_result.target_ID, p_result.amount)
			UpdateLifeBar(p_result.target_ID, p_result)
		CombatResult.Kind.Status_Duration:
			_status_list.SetDuration(p_result.status_ID, p_result.duration)
			if(_status_visual_IDs.has(p_result.status_ID)):
				_character_representations[p_result.target_ID].SetStatusEffectDuration(
						_status_visual_IDs[p_result.status_ID], p_result.duration)
		CombatResult.Kind.Statuses_Removed:
			var repr_effect_IDs: Array[int] = []
			for status_ID in p_result.status_IDs:
				_status_list.Remove(status_ID)
				if(_status_visual_IDs.has(status_ID)):
					repr_effect_IDs.append(_status_visual_IDs[status_ID])
					_status_visual_IDs.erase(status_ID)
				if(_barrier_status_ID.get(p_result.target_ID, -1) == status_ID):
					_barrier_status_ID.erase(p_result.target_ID)
					SetBarrierBar(p_result.target_ID, 0)
			_character_representations[p_result.target_ID].RemoveStatusEffects(repr_effect_IDs)
			UpdateLifeBar(p_result.target_ID, p_result)
		CombatResult.Kind.Statuses_Cleared:
			_status_list.ClearCharacter(p_result.target_ID)
			_character_representations[p_result.target_ID].ClearAllStatusEffects()
			if(_barrier_status_ID.has(p_result.target_ID)):
				_barrier_status_ID.erase(p_result.target_ID)
				SetBarrierBar(p_result.target_ID, 0)
			UpdateLifeBar(p_result.target_ID, p_result)
		CombatResult.Kind.Barrier_Absorbed:
			if(p_result.amount > 0):
				_battle_ui.SpawnCombatText(
						str(p_result.amount), CombatTextPosition(p_result.target_ID), Color(0.298, 0.565, 0.871, 1.0),
						text_step)
			SetBarrierBar(p_result.target_ID,
					int(_character_representations[p_result.target_ID]._barrier_bar.value) - p_result.amount)
		CombatResult.Kind.Turn_Bar_Bump:
			_battle_ui._turn_bar.BumpCharacter(p_result.target_ID, p_result.fraction)
		CombatResult.Kind.Zone_Placed:
			_battle_ui._turn_bar.SpawnZoneEffect(
					p_result.zone_ID,
					p_result.charges,
					_sides.player.Has(p_result.source_ID),
					p_result.visual_scene)
		CombatResult.Kind.Zone_Triggered, CombatResult.Kind.Zone_Charges_Changed:
			_battle_ui._turn_bar.ZoneTriggered(p_result.zone_ID, p_result.charges)
		CombatResult.Kind.Zone_Cleared:
			_battle_ui._turn_bar.RemoveZoneEffect(p_result.zone_ID)
		CombatResult.Kind.Turn_Bar_Reset_Pending:
			_pending_turn_bar_reset[p_result.target_ID] = p_result.fraction
		CombatResult.Kind.Heal:
			if(p_result.amount > 0):
				_battle_ui.SpawnCombatText(
						str(p_result.amount), CombatTextPosition(p_result.target_ID), Color(0.2, 0.85, 0.3, 1.0),
						text_step)
			UpdateLifeBar(p_result.target_ID, p_result)
		CombatResult.Kind.Trait_Text:
			_battle_ui.SpawnCombatText(
					p_result.text, CombatTextPosition(p_result.target_ID), p_result.color, text_step)
		CombatResult.Kind.Turn_Skipped:
			_battle_ui.SpawnCombatText(
					tr("Stunned!"), CombatTextPosition(p_result.target_ID), Color(0.801, 0.68, 0.0, 1.0),
					text_step)
		CombatResult.Kind.Death:
			_battle_ui._turn_bar.ShowCharacterAsDead(p_result.target_ID)
			_character_representations[p_result.target_ID].GetSpriteAnimator().PlayDeath()
			UpdateLifeBar(p_result.target_ID, p_result)
		CombatResult.Kind.Phase_Changed:
			_character_representations[p_result.target_ID].GetVisualEffects().PlayPhasePulse()
			if("" != p_result.text):
				_battle_ui.SpawnCombatText(
						p_result.text, CombatTextPosition(p_result.target_ID), Color(0.9, 0.45, 0.1, 1.0),
						text_step, PHASE_TEXT_SIZE_SCALE, PHASE_TEXT_DURATION_SCALE)
			for skill: Skill in _characters[p_result.target_ID]._skills:
				_battle_ui.LoadSkillTexture(skill.icon_path)
			if(null != _characters[p_result.target_ID]._trait):
				_characters[p_result.target_ID]._trait.RefreshVisuals(
						_character_representations[p_result.target_ID])
		CombatResult.Kind.Cascade_Triggered:
			# Emitted immediately before each burst instance's own results (a real cascade
			# instance or a trait-local repeat routed through EmitBurstInstance), so the
			# ordinal is already correct when those results arrive and drive BurstPacing.
			_cascade_instance_ordinal += 1
			_PlayEchoEffect(p_result)
		CombatResult.Kind.Free_Basic_Used:
			_QueueFreeBasic(p_result)
		CombatResult.Kind.Trait_Effect:
			RefreshAllTraitVisuals()
	_PlayResultReaction(p_result)
	_PlayStatusEffects(p_result)

# Credits damage to the player who dealt it, for the post-battle totals.
func AttributeDamage(p_source_ID: int, p_amount: int) -> void:
	if(_sides.player.Has(p_source_ID)):
		_self_context._arguments["character_dmg_" + str(p_source_ID)] += p_amount

func ShowStatusApplied(p_result: CombatResult) -> void:
	var data: StatusEffectData
	var title: String
	var text_color: Color
	if(p_result.is_buff):
		data = StatusEffectRegistry.BuffData(p_result.buff_type)
		title = Types.BuffName(p_result.buff_type)
		text_color = Color(0.335, 0.575, 0.838, 1.0)
	else:
		data = StatusEffectRegistry.DebuffData(p_result.debuff_type)
		title = Types.DebuffName(p_result.debuff_type)
		text_color = Color(0.681, 0.152, 0.31, 1.0)
	var description: String = data.FormatDescription(p_result.amount, p_result.fraction, p_result.status_value)
	_status_list.Record(
			p_result.status_ID, p_result.target_ID, data.icon, title, description, p_result.duration, p_result.stacks)
	var repr: CharacterRepresentation = _character_representations[p_result.target_ID]
	if(_status_visual_IDs.has(p_result.status_ID)):
		repr.UpdateStatusEffect(
				_status_visual_IDs[p_result.status_ID], p_result.duration, p_result.stacks, title, description)
	else:
		_status_visual_IDs[p_result.status_ID] = repr.AddStatusEffect(
				data.icon, p_result.duration, p_result.stacks, title, description)
	if("" != p_result.text):
		_battle_ui.SpawnCombatText(
				title, CombatTextPosition(p_result.target_ID), text_color,
				BurstPacing.StepForDepth(_cascade_instance_ordinal, p_result.cascade_depth))

func _MaxHealthDisplay(p_characterID: int) -> int:
	return _resolver.GetMaxHealth(p_characterID)

# Display-only: combat mutation (clamping, death handling) happens in the resolver. Shows
# p_result's own Health snapshot when it carries one, otherwise live state.
func UpdateLifeBar(p_characterID: int, p_result: CombatResult = null) -> void:
	var current_health: int = _characters[p_characterID]._current_health
	var max_health: int = _MaxHealthDisplay(p_characterID)
	if(null != p_result and CombatResult.NO_HEALTH_SNAPSHOT != p_result.target_health_after):
		current_health = p_result.target_health_after
		max_health = p_result.target_max_health_after
	_character_representations[p_characterID]._lifebar.max_value = max_health
	_character_representations[p_characterID]._lifebar.value = current_health
	_character_representations[p_characterID]._damage_trail_bar.max_value = max_health
	_character_representations[p_characterID]._damage_trail_bar.Follow(current_health)
	_character_representations[p_characterID].RefreshHealthText()

func SetBarrierBar(p_characterID: int, p_barrier: int) -> void:
	_character_representations[p_characterID]._barrier_bar.value = p_barrier
	_character_representations[p_characterID]._barrier_bar.visible = p_barrier > 0
	_character_representations[p_characterID].RefreshHealthText()

func VisualizeCharacter(p_characterID: int) -> void:
	_character_representations[p_characterID]._level.text = str(_characters[p_characterID]._level)
	var character_canvas_texture = CanvasTexture.new()
	if(_characters[p_characterID].IsInRoster()):
		character_canvas_texture.diffuse_texture = (main.GetInstance()._character_collection
				.GetCharacterTexture(_characters[p_characterID]._name))
	else:
		character_canvas_texture.diffuse_texture = TextureCache.Get(_characters[p_characterID]._texture)
	if("" != _characters[p_characterID]._normal_map):
		character_canvas_texture.normal_texture = TextureCache.Get(_characters[p_characterID]._normal_map)
	_character_representations[p_characterID]._character_texture.texture = character_canvas_texture
	_character_representations[p_characterID].GetSpriteAnimator().SyncSilhouetteOutline()
	var max_health: int = _MaxHealthDisplay(p_characterID)
	_character_representations[p_characterID]._lifebar.max_value = max_health
	_character_representations[p_characterID]._damage_trail_bar.max_value = max_health
	_character_representations[p_characterID]._barrier_bar.max_value = max_health
	_character_representations[p_characterID]._damage_trail_bar.SnapTo(_characters[p_characterID]._current_health)
	UpdateLifeBar(p_characterID)
	SetBarrierBar(p_characterID, 0)
	_character_representations[p_characterID].show()

func CheckAndHandleBattleOver() -> bool:
	var battle_state: BattleResolver.Winner = _resolver.IsTheBattleOver()
	if (BattleResolver.Winner.Ongoing != battle_state):
		EndBattle(battle_state)
		return true
	return false

func EndBattle(p_winner: BattleResolver.Winner) -> void:
	_state = BattleState.Battle_Over
	_battle_ui.DisableBattleMenu()
	_battle_ui.CleanUp()
	var fielded_team: Array[Character] = []
	for player_ID in _sides.player.members:
		fielded_team.append(_characters[player_ID])

	if(p_winner == BattleResolver.Winner.Monsters_Won):
		_self_context._arguments["Battle_Result"] = "Loss"
	elif(p_winner == BattleResolver.Winner.Player_Won):
		_self_context._arguments["Battle_Result"] = "Victory"
		BattleSettlement.RollVictoryRewards(
				_battlecontext._loot_table, _self_context._arguments["Difficulty"], fielded_team, _self_context)
	BattleSettlement.ResetTeam(fielded_team, p_winner == BattleResolver.Winner.Player_Won,
			_battlecontext._loot_table._drop_result._experience, _self_context)

	_self_context._battle_reagents = _reagent_loadout.GetReagentsForContext()

	_self_context._arguments["Battle_Seconds"] = _battle_seconds
	_self_context._scene = "uid://d3ooarqabyw0p"

	_self_context._arguments[BattlePicture.ARGUMENT_KEY] = await BattlePicture.Take(
			get_viewport(), _character_representations, [_battle_ui, _turn_indicator])
	main.GetInstance().change_scene(_self_context)

func _on_character_battle_target_selected(p_target_ID: int) -> void:
	if(BattleState.Selecting_Reagent_Target == _state):
		_OnReagentTargetSelected(p_target_ID)
		return
	if(BattleState.Selecting_Graft_Target == _state):
		_OnGraftTargetSelected(p_target_ID)
		return
	if(BattleState.Awaiting_Player_Input != _state):
		return
	if(_characters[p_target_ID]._current_health <= 0):
		print("Invalid target for skill, target is dead.")
		return
	var target_type: Types.Skill_Target = _characters[_turn_character_ID]._skills[_selected_skill_ID].target
	if(Skills.SpottedForbidsTarget(p_target_ID, _turn_character_ID, target_type, _characters, _sides)):
		print("Invalid target for skill, a Spotted enemy must be targeted.")
		return
	var target_IDs: Array[int] = _resolver.FindSkillTargets(p_target_ID, _turn_character_ID, target_type)
	if(target_IDs.size() > 0):
		ResolveTurn(target_IDs)
	else:
		print("Invalid target for skill")

func _OnReagentTargetSelected(p_target_ID: int) -> void:
	if(_characters[p_target_ID]._current_health <= 0):
		print("Invalid target for reagent, target is dead.")
		return
	var reagent: ReagentData = ReagentRegistry.Get(_reagent_loadout.KeyAt(_selected_reagent_index))
	var mapped_target: Types.Skill_Target = TargetingHelp.ReagentTargetType(reagent.target_kind)
	var target_IDs: Array[int] = _resolver.FindSkillTargets(p_target_ID, _turn_character_ID, mapped_target)
	if(target_IDs.is_empty()):
		print("Invalid target for reagent")
		return
	_ResolveReagentConsumption(_selected_reagent_index, p_target_ID)

func _OnGraftTargetSelected(p_target_ID: int) -> void:
	_LeaveGraftTargeting()
	if(not TargetingHelp.GraftTargets(_characters).has(p_target_ID)):
		return
	var preview: GraftEffect = _characters[p_target_ID]._graft_effect.duplicate(true)
	preview.Init(_characters[_turn_character_ID]._rarity)
	_battle_ui.ShowGraftDescription(p_target_ID, preview._title, preview.Body())

func _LeaveGraftTargeting() -> void:
	_state = BattleState.Awaiting_Player_Input
	_battle_ui._graft_button.SetChoosingTarget(false)
	_battle_ui.ShowSkillButtons()
	_battle_ui.ActiveSkillGlow(_selected_skill_ID)
	_RefreshTargetingHelp()

func _on_battle_ui_battle_skill_selected(p_skill_ID: int) -> void:
	if(BattleState.Awaiting_Player_Input != _state and BattleState.Selecting_Zone != _state):
		return
	if(_characters[_turn_character_ID]._skills[p_skill_ID].cooldown_left > 0):
		print("Selected skill: ", p_skill_ID, " is on cooldown with: ",
				_characters[_turn_character_ID]._skills[p_skill_ID].cooldown_left, " more turns left.")
		return
	_selected_skill_ID = p_skill_ID
	var selected_skill: Skill = _characters[_turn_character_ID]._skills[_selected_skill_ID]
	if(Skills.HasZoneEffect(selected_skill) or Skills.HasClearZoneEffect(selected_skill)):
		_clearing_zone_mode = Skills.HasClearZoneEffect(selected_skill)
		_state = BattleState.Selecting_Zone
		_battle_ui._turn_bar.DisableZones(false)
	else:
		_state = BattleState.Awaiting_Player_Input
		_battle_ui._turn_bar.DisableZones(true)
	_RefreshTargetingHelp()

func _on_turn_bar_zone_selected(p_zone_ID: int) -> void:
	if(BattleState.Selecting_Reagent_Zone == _state):
		if(not _resolver.GetZoneResolver().HasZone(p_zone_ID)):
			print("No zone to clear there")
			return
		_ResolveReagentConsumption(_selected_reagent_index, p_zone_ID)
		return
	var occupied: bool = _resolver.GetZoneResolver().HasZone(p_zone_ID)
	if(occupied != _clearing_zone_mode):
		print("Zone is already used" if occupied else "No zone to clear there")
		return
	_resolver.SetPendingZoneSection(p_zone_ID)
	ResolveTurn([])

func _on_battle_ui_battle_reagent_selected(p_reagent_index: int) -> void:
	if(BattleState.Awaiting_Player_Input != _state):
		return
	if(_reagent_loadout.IsSpent(p_reagent_index)):
		print("Reagent at index ", p_reagent_index, " has already been consumed this battle.")
		return
	var reagent: ReagentData = ReagentRegistry.Get(_reagent_loadout.KeyAt(p_reagent_index))
	_battle_ui.ShowReagentConfirm(p_reagent_index, reagent.display_name, reagent.description)

func _on_battle_ui_reagent_confirmed(p_reagent_index: int) -> void:
	if(BattleState.Awaiting_Player_Input != _state or _reagent_loadout.IsSpent(p_reagent_index)):
		return
	var reagent: ReagentData = ReagentRegistry.Get(_reagent_loadout.KeyAt(p_reagent_index))
	match reagent.target_kind:
		ReagentData.TargetKind.Self_Target:
			_ResolveReagentConsumption(p_reagent_index, _turn_character_ID)
		ReagentData.TargetKind.One_Ally, ReagentData.TargetKind.One_Enemy:
			_selected_reagent_index = p_reagent_index
			_state = BattleState.Selecting_Reagent_Target
		ReagentData.TargetKind.Zone_Section:
			_selected_reagent_index = p_reagent_index
			_state = BattleState.Selecting_Reagent_Zone
			_battle_ui._turn_bar.DisableZones(false)
	_RefreshTargetingHelp()

func _on_battle_ui_battle_graft_selected() -> void:
	if(BattleState.Selecting_Graft_Target == _state):
		_LeaveGraftTargeting()
		return
	if(BattleState.Awaiting_Player_Input != _state):
		return
	if(Types.Role.Symbiote != _characters[_turn_character_ID]._role or
			null != _characters[_turn_character_ID]._graft):
		return
	_state = BattleState.Selecting_Graft_Target
	_battle_ui._graft_button.SetChoosingTarget(true)
	_battle_ui.HideSkillFocus()
	_battle_ui.HideSkillButtons()
	_RefreshTargetingHelp()

func _on_battle_ui_graft_confirmed(p_target_ID: int) -> void:
	_ResolveGraft(_turn_character_ID, p_target_ID)

func _on_battle_ui_thread_switch_selected() -> void:
	if(BattleState.Awaiting_Player_Input != _state):
		return
	var herald_trait: WeftAndWarpTrait = _characters[_turn_character_ID]._trait as WeftAndWarpTrait
	if(null == herald_trait):
		return
	herald_trait.AdvanceThread()
	_battle_ui._thread_switch_button.RefreshVisual(herald_trait.GetCurrentThread())

func _on_battle_ui_status_list_requested() -> void:
	var living_names: Dictionary[int, String] = {}
	for character_ID: int in _characters.keys():
		if(_characters[character_ID]._current_health > 0):
			living_names[character_ID] = _characters[character_ID]._name
	_battle_ui.ShowBattleStatuses(_status_list.Sections(living_names))

func _on_battle_ui_battle_left() -> void:
	if(BattleState.Battle_Over == _state):
		return
	EndBattle(BattleResolver.Winner.Monsters_Won)

func _ResolveGraft(p_symbiote_ID: int, p_target_enemy_ID: int) -> void:
	var symbiote: Character = _characters[p_symbiote_ID]
	var graft_effect: GraftEffect = _characters[p_target_enemy_ID]._graft_effect
	symbiote.ApplyGraft(graft_effect)
	var collection_character: Character = (
			main.GetInstance()._character_collection.GetCharacter(symbiote._instance_ID))
	if(null != collection_character and collection_character != symbiote):
		collection_character.ApplyGraft(graft_effect)
	for active_trait: CharacterTrait in Skills.ActiveHooks(symbiote, Types.Combat_Event.Start_Combat):
		active_trait.StartOfBattle(p_symbiote_ID, _resolver)
	RefreshAllTraitVisuals()
	_state = BattleState.Awaiting_Player_Input
	_RefreshTargetingHelp()
	main.GetInstance()._save_manager.RequestAutosave()

func _ResolveReagentConsumption(p_reagent_index: int, p_target_ID: int) -> void:
	var was_brewed: bool = _reagent_loadout.IsBrewed(p_reagent_index)
	var had_catalyst: bool = _resolver.GetStatusResolver().HasBuffOfType(_turn_character_ID, Types.Buff_Type.Catalyst)
	if(not _reagent_loadout.TryConsume(p_reagent_index, main.GetInstance()._reagent_collection)):
		return
	var reagent: ReagentData = ReagentRegistry.Get(_reagent_loadout.KeyAt(p_reagent_index))
	_resolver.ResolveReagent(_turn_character_ID, _reagent_loadout.KeyAt(p_reagent_index), p_target_ID,
			_reagent_loadout.PotencyBonusAt(p_reagent_index))
	if(_resolver.TryRefundBrew(_reagent_loadout, p_reagent_index, _turn_character_ID, had_catalyst, was_brewed)):
		var refunded_reagent: ReagentData = ReagentRegistry.Get(_reagent_loadout.KeyAt(p_reagent_index))
		_battle_ui._reagent_buttons[p_reagent_index].ClearSpent()
		_battle_ui.SetReagent(refunded_reagent.icon, refunded_reagent.rarity, refunded_reagent.display_name,
				refunded_reagent.description, p_reagent_index)
	else:
		_battle_ui._reagent_buttons[p_reagent_index].MarkSpent()
	_battle_ui.SpawnCombatText(reagent.display_name, CombatTextPosition(_turn_character_ID), Color(0.6, 0.9, 1.0, 1.0))
	RefreshAllTraitVisuals()
	_selected_reagent_index = -1
	_state = BattleState.Awaiting_Player_Input
	_battle_ui._turn_bar.DisableZones(true)
	_RefreshTargetingHelp()
	main.GetInstance()._save_manager.RequestAutosave()

func PlayImpactReaction(p_target_ID: int, p_amount: int) -> void:
	var intensity: float = ImpactIntensity.Normalize(p_amount, _MaxHealthDisplay(p_target_ID))
	var knockback_direction: float = -1.0 if _sides.player.Has(p_target_ID) else 1.0
	var flash_color: Color = (_result_reactions.damage.flash_color
			if null != _result_reactions and null != _result_reactions.damage else Color.WHITE)
	_character_representations[p_target_ID].GetSpriteAnimator().PlayImpact(
			intensity, knockback_direction, flash_color)
	_PlayScreenShake(intensity)

func _PlayScreenShake(p_intensity: float) -> void:
	if(not _GetSettings().screen_shake_enabled):
		return
	var amplitude: float = ImpactIntensity.ShakeAmplitudeForIntensity(p_intensity)
	if(amplitude <= 0.0):
		return
	var duration: float = ImpactIntensity.ShakeSecondsForIntensity(p_intensity)
	if(_shake_tween):
		_shake_tween.kill()
	_camera.offset = Vector2.ZERO
	_shake_tween = create_tween()
	const SHAKE_STEPS: int = 5
	var step_duration: float = duration / SHAKE_STEPS
	for step in SHAKE_STEPS:
		var step_amplitude: float = amplitude * (1.0 - (float(step) / float(SHAKE_STEPS)))
		_shake_tween.tween_property(_camera, "offset",
				Vector2(randf_range(-step_amplitude, step_amplitude), randf_range(-step_amplitude, step_amplitude)),
				step_duration)
	_shake_tween.tween_property(_camera, "offset", Vector2.ZERO, step_duration)

func _RefreshTargetingHelp() -> void:
	_battle_ui._turn_bar.HideSectionHighlights()
	for representation: CharacterRepresentation in _character_representations:
		representation.GetSpriteAnimator().SetTargetOutline(false)
	if(not _GetSettings().targeting_help_enabled or not _sides.player.Has(_turn_character_ID)):
		return
	match _state:
		BattleState.Awaiting_Player_Input:
			_ShowTargetOutlines(_characters[_turn_character_ID]._skills[_selected_skill_ID].target)
		BattleState.Selecting_Reagent_Target:
			var reagent: ReagentData = ReagentRegistry.Get(_reagent_loadout.KeyAt(_selected_reagent_index))
			_ShowTargetOutlines(TargetingHelp.ReagentTargetType(reagent.target_kind))
		BattleState.Selecting_Graft_Target:
			_OutlineCharacters(TargetingHelp.GraftTargets(_characters))
		BattleState.Selecting_Zone:
			_battle_ui._turn_bar.ShowSectionHighlights(
					TargetingHelp.HighlightedSections(_clearing_zone_mode, _resolver.GetZoneResolver()))
		BattleState.Selecting_Reagent_Zone:
			_battle_ui._turn_bar.ShowSectionHighlights(
					TargetingHelp.HighlightedSections(true, _resolver.GetZoneResolver()))

func _ShowTargetOutlines(p_target_type: Types.Skill_Target) -> void:
	_OutlineCharacters(TargetingHelp.HighlightedCharacters(
			p_target_type, _turn_character_ID, _characters, _sides, _resolver.GetMaxHealth))

func _OutlineCharacters(p_character_IDs: Array[int]) -> void:
	for character_ID: int in p_character_IDs:
		_character_representations[character_ID].GetSpriteAnimator().SetTargetOutline(true)

func _GetSettings() -> Settings:
	return get_node("/root/Game_Settings")
