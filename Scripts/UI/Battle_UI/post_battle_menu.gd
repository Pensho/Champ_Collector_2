extends Control

@export var _character_result_UI: Array[CharacterDamageResultUI]
@export var _reward_summary: RewardSummaryUI
@export var _loss_summary: LossSummaryUI
@export var _button_edit_team: Button
@export var _button_replay: Button
@export var _button_end: Button
@export var _button_keep_fighting: Button
@export var _buttons: HBoxContainer
@export var _loss_sting_cue: SoundCue
@export_group("Look")
@export var _results: Control
@export var _battle_picture: TextureRect
@export var _heading: Label
@export var _label_battle_time: Label
@export var _victory_banner: Control
@export var _defeat_banner: Control
@export var _torches: Array[Torch]
@export var _confetti: CPUParticles2D
@export var _defeat_heading_color: Color = Color.WHITE
@export_subgroup("Victory", "_victory_")
@export var _victory_picture_light: Color = Color.WHITE
@export var _victory_picture_saturation: float = 1.0
@export var _victory_fade_seconds: float = 0.0
@export_subgroup("Defeat", "_defeat_")
@export var _defeat_picture_light: Color = Color.WHITE
@export var _defeat_picture_saturation: float = 1.0
@export var _defeat_fade_seconds: float = 0.0
@export_subgroup("")
@export var _results_fade_seconds: float = 0.0

var _context: ContextContainer = ContextContainer.new()
var _experience_gains: Dictionary[Character, ExperienceGain] = {}

func Init(p_context_container: ContextContainer) -> void:
	_context = p_context_container
	if _context._arguments.has(ExperienceGain.ARGUMENT_KEY):
		_experience_gains = _context._arguments[ExperienceGain.ARGUMENT_KEY]
	if(not p_context_container._arguments.has("Battle_Result")):
		print("There was no definition of win or loss after battle.")
		get_tree().quit()
	
	var is_victory: bool = p_context_container._arguments["Battle_Result"] == "Victory"
	_Dress(is_victory)

	# Win or loss handling
	if(p_context_container._arguments["Battle_Result"] == "Loss"):
		Audio_Handler.Play(_loss_sting_cue)
		_TakeLostBattlePayment()
		if GauntletRun.Of(_context) != null:
			# A lost gauntlet is spent, so none of its fights can be refought.
			_button_replay.hide()
			_button_edit_team.hide()
			_context._arguments.erase(GauntletRun.ARGUMENT_KEY)
		if _context._adventure_state != null:
			_RaiseBaitAttention()
			_context._adventure_state.ResolveLostBattle()
	elif(p_context_container._arguments["Battle_Result"] == "Victory"):
		var adventure_path: String = _context._arguments.get("Adventure_Path", "")
		if not adventure_path.is_empty():
			# A won Adventure encounter is complete and cannot be refought.
			_button_edit_team.hide()
			_button_replay.hide()
			_button_end.text = "Continue"
		if adventure_path.is_empty():
			main.GetInstance()._progress.MarkDifficultyCompleted(
					_context._static_context.resource_path, _context._arguments["Difficulty"])
		elif _context._arguments.get("Is_Boss", false):
			# Bait and Hardened raise the fight, not the player's adventure progress.
			var bait_increase: int = CombatPreparation.DifficultyIncrease(
					_context._arguments.get(CombatPreparation.ARGUMENT_KEY, CombatPreparation.Choice.NONE))
			var danger_increase: int = DangerMarkers.DifficultyIncrease(
					_context._adventure_state.MarkersOn(_context._adventure_state.current_node_index))
			main.GetInstance()._progress.MarkDifficultyCompleted(
					adventure_path, _context._arguments["Difficulty"] - bait_increase - danger_increase)
		var drop_result: LootTable.DropResult = (
				(p_context_container._static_context as Context_Battle)._loot_table._drop_result)
		var gauntlet_run: GauntletRun = GauntletRun.Of(_context)
		if gauntlet_run == null:
			_PayVictory(drop_result)
		else:
			gauntlet_run.SetAside(drop_result)
			if gauntlet_run.IsLastFight():
				_FinishGauntlet(gauntlet_run)
			else:
				_ShowGauntletProgress(gauntlet_run)
	
	_ShowTeam()

	main.GetInstance()._save_manager.RequestAutosave()
	_PlayFade(is_victory)

func _Dress(p_is_victory: bool) -> void:
	_battle_picture.texture = _context._arguments.get(BattlePicture.ARGUMENT_KEY) as Texture2D
	_context._arguments.erase(BattlePicture.ARGUMENT_KEY)
	_victory_banner.visible = p_is_victory
	_defeat_banner.visible = not p_is_victory
	_reward_summary.visible = p_is_victory
	_loss_summary.hide()
	for torch: Torch in _torches:
		torch.SetLit(p_is_victory)
	if not p_is_victory:
		_heading.text = "Defeat"
		_heading.add_theme_color_override("font_color", _defeat_heading_color)
	var seconds: int = int(_context._arguments.get("Battle_Seconds", 0.0))
	@warning_ignore("integer_division")
	_label_battle_time.text = "%d:%02d" % [seconds / 60, seconds % 60]

func _ShowTeam() -> void:
	var team: Array[Character] = _context._player_battle_characters
	var highest_damage: int = 0
	for index: int in team.size():
		highest_damage = maxi(highest_damage, _context._arguments["character_dmg_" + str(index)])
	for index: int in _character_result_UI.size():
		_character_result_UI[index].visible = index < team.size()
	for index: int in team.size():
		var character: Character = team[index]
		var result: CharacterDamageResultUI = _character_result_UI[index]
		result.SetName(character._name)
		result.SetTexture(TextureCache.GetHeadshot(character._texture, character._headshot_region))
		result.SetDamageDealt(_context._arguments["character_dmg_" + str(index)], highest_damage)
		result.SetExperience(character._level, _experience_gains.get(character) as ExperienceGain)

## The battle's last moment dims, then the results appear over it.
func _PlayFade(p_is_victory: bool) -> void:
	var picture: ShaderMaterial = _battle_picture.material as ShaderMaterial
	picture.set_shader_parameter("light", _victory_picture_light if p_is_victory else _defeat_picture_light)
	picture.set_shader_parameter(
			"saturation", _victory_picture_saturation if p_is_victory else _defeat_picture_saturation)
	_results.hide()
	var tween: Tween = create_tween()
	tween.tween_method(func(p_progress: float) -> void: picture.set_shader_parameter("progress", p_progress),
			0.0, 1.0, _victory_fade_seconds if p_is_victory else _defeat_fade_seconds)
	tween.tween_callback(_RevealResults.bind(p_is_victory))
	tween.tween_property(_results, "modulate:a", 1.0, _results_fade_seconds).from(0.0)

func _RevealResults(p_is_victory: bool) -> void:
	_results.modulate.a = 0.0
	_results.show()
	focus_button()
	for result: CharacterDamageResultUI in _character_result_UI:
		if result.visible:
			result.PlayReveal()
	if p_is_victory:
		_confetti.restart()
		_reward_summary.PlayReveal()
	else:
		_loss_summary.PlayReveal()

func _PayVictory(p_drop_result: LootTable.DropResult) -> void:
	main.GetInstance()._resources.AddSupplies(p_drop_result._supplies)
	if _context._adventure_state != null:
		_context._adventure_state.haul.Add(p_drop_result)
	else:
		for tier in p_drop_result._fortunes_favor.keys():
			main.GetInstance()._resources.AddFortunesFavor(tier, p_drop_result._fortunes_favor[tier])
		main.GetInstance()._resources._silver += p_drop_result._silver
		for reagent_key in p_drop_result._reagents:
			main.GetInstance()._reagent_collection.Add(reagent_key)
	_reward_summary.SetRewards(p_drop_result)
	if _context._adventure_state != null:
		_context._adventure_state.MarkCurrentNodeComplete()
		_context._adventure_state.DecrementAdventureEffects()
		_RaiseBaitAttention()
		_context._adventure_state.RaiseAttentionFor(_context._adventure_state.CurrentNode().node_type)

func _ShowGauntletProgress(p_gauntlet_run: GauntletRun) -> void:
	_reward_summary.SetRewards(p_gauntlet_run.HeldRewards(), tr("Won so far"))
	_button_end.text = "Leave"
	_button_keep_fighting.show()

## Leaving after a win or winning the last fight pays every held reward and completes the node.
func _FinishGauntlet(p_gauntlet_run: GauntletRun) -> void:
	_PayVictory(p_gauntlet_run.Finish())
	_experience_gains = p_gauntlet_run.experience_gains
	_context._arguments.erase(GauntletRun.ARGUMENT_KEY)

func focus_button() -> void:
	for button: Button in _buttons.get_children():
		if button.visible:
			button.grab_focus()
			return

## Bait draws Attention whether the battle is won or lost.
func _RaiseBaitAttention() -> void:
	var settings: AttentionSettings = _context._adventure_state.AttentionSettingsOrNull()
	var preparation: CombatPreparation.Choice = _context._arguments.get(
			CombatPreparation.ARGUMENT_KEY, CombatPreparation.Choice.NONE)
	if settings != null and CombatPreparation.Choice.BAIT == preparation:
		_context._adventure_state.ChangeAttention(settings.bait_gain)

func _TakeLostBattlePayment() -> void:
	var state: AdventureState = _context._adventure_state
	if null == state or null == state.adventure or null == state.adventure.lost_battle_payment:
		return
	var taken: LootTable.DropResult = state.adventure.lost_battle_payment.Take(main.GetInstance()._resources, state.haul)
	_loss_summary.SetLosses(taken, main.GetInstance()._resources.GetSupplies())
	_loss_summary.show()

func _on_button_end_pressed() -> void:
	var gauntlet_run: GauntletRun = GauntletRun.Of(_context)
	if gauntlet_run != null:
		_FinishGauntlet(gauntlet_run)
		main.GetInstance()._save_manager.RequestAutosave()
	_context._scene = _context._previous_scene
	main.GetInstance().change_scene(_context)

func _on_button_keep_fighting_pressed() -> void:
	var gauntlet_run: GauntletRun = GauntletRun.Of(_context)
	_context._player_battle_characters = gauntlet_run.Advance()
	_context._static_context = gauntlet_run.CurrentFight()
	_context._arguments.erase("Battle_Result")
	_context._scene = "uid://cc883blynrgq2"
	main.GetInstance().change_scene(_context)

func _on_button_replay_pressed() -> void:
	_context._scene = "uid://cc883blynrgq2"
	main.GetInstance().change_scene(_context)

func _on_button_edit_team_pressed() -> void:
	_context._scene = "uid://d3hg8jxy8xj8n"
	main.GetInstance().change_scene(_context)
