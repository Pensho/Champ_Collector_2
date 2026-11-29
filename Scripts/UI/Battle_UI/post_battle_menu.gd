extends Control

@export var _character_result_UI: Array[CharacterDamageResultUI]
@export var _reward_summary: RewardSummaryUI
@export var _button_edit_team: Button
@export var _button_replay: Button

var _context: ContextContainer = ContextContainer.new()

@onready var _h_box_container: HBoxContainer = $MarginContainer/VBoxContainer/HBoxContainer
@onready var _heading: Label = $MarginContainer/VBoxContainer/Label
@onready var _texture_rect_background: TextureRect = $TextureRect_Background

func _ready() -> void:
	focus_button()

func Init(p_context_container: ContextContainer) -> void:
	_context = p_context_container
	if(not p_context_container._arguments.has("Battle_Result")):
		print("There was no definition of win or loss after battle.")
		get_tree().quit()
	
	# Win or loss handling
	if(p_context_container._arguments["Battle_Result"] == "Loss"):
		_texture_rect_background.texture = load("res://Assets/Champ_Collector/UI/Loss_Screen/Loss_1.png")
		_texture_rect_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_texture_rect_background.size.x = 1280
		_texture_rect_background.size.y = 720
		_heading.text = "Lost"
		if(null != _reward_summary):
			_reward_summary.hide()
	elif(p_context_container._arguments["Battle_Result"] == "Victory"):
		var adventure_path: String = _context._arguments.get("Adventure_Path", "")
		if not adventure_path.is_empty():
			# A won Adventure encounter is complete and cannot be refought.
			_button_edit_team.hide()
			_button_replay.hide()
			focus_button()
		if adventure_path.is_empty():
			main.GetInstance()._progress.MarkDifficultyCompleted(
					_context._static_context.resource_path, _context._arguments["Difficulty"])
		elif _context._arguments.get("Is_Boss", false):
			# Bait raises the fight, not the player's adventure progress.
			var bait_increase: int = CombatPreparation.DifficultyIncrease(
					_context._arguments.get(CombatPreparation.ARGUMENT_KEY, CombatPreparation.Choice.NONE))
			main.GetInstance()._progress.MarkDifficultyCompleted(
					adventure_path, _context._arguments["Difficulty"] - bait_increase)
		var battle_context: Context_Battle = p_context_container._static_context as Context_Battle
		for tier in battle_context._loot_table._drop_result._fortunes_favor.keys():
			main.GetInstance()._resources.AddFortunesFavor(tier, battle_context._loot_table._drop_result._fortunes_favor[tier])
		main.GetInstance()._resources._silver += battle_context._loot_table._drop_result._silver
		main.GetInstance()._resources.AddSupplies(battle_context._loot_table._drop_result._supplies)
		for reagent_key in battle_context._loot_table._drop_result._reagents:
			main.GetInstance()._reagent_collection.Add(reagent_key)
		if(null != _reward_summary):
			_reward_summary.SetRewards(battle_context._loot_table._drop_result)
		if _context._adventure_state != null:
			_context._adventure_state.MarkCurrentNodeComplete()
			_context._adventure_state.DecrementAdventureEffects()
	
	var total_damage_dealt = 0
	for character_ID in _context._player_battle_characters.size():
		total_damage_dealt += _context._arguments["character_dmg_" + str(character_ID)]
	
	for character_ID in _context._player_battle_characters.size():
		_character_result_UI[character_ID].SetName(_context._player_battle_characters[character_ID]._name)
		var character: Character = _context._player_battle_characters[character_ID]
		_character_result_UI[character_ID].SetTexture(
				TextureCache.GetHeadshot(character._texture, character._headshot_region))
		_character_result_UI[character_ID].SetDamageDealt(
				_context._arguments["character_dmg_" + str(character_ID)], total_damage_dealt)
		_character_result_UI[character_ID].show()

	main.GetInstance()._save_manager.RequestAutosave()

func focus_button() -> void:
	if _h_box_container:
		for button: Button in _h_box_container.get_children():
			if button.visible:
				button.grab_focus()
				return

func _on_visibility_changed() -> void:
	if visible:
		focus_button()

func _on_button_end_pressed() -> void:
	if(TutorialFlow.IsFinished(_context._adventure_state)):
		main.GetInstance().FinishTutorial()
		return
	_context._scene = _context._previous_scene
	main.GetInstance().change_scene(_context)

func _on_button_replay_pressed() -> void:
	_context._scene = "uid://cc883blynrgq2"
	main.GetInstance().change_scene(_context)

func _on_button_edit_team_pressed() -> void:
	_context._scene = "uid://d3hg8jxy8xj8n"
	main.GetInstance().change_scene(_context)
