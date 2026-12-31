extends GutTest

# --- 1. MOCK Setup ---
# GUT uses "doubles" (mocks/stubs) for dependencies.

const MainInstanceScript = preload("res://Scripts/main_instance.gd")
const CHARACTER_COLLECTION_SCRIPT = preload("res://Scripts/Character/character_collection.gd")

# Declare the mock instance of the nested Main_Instance class.
var MainMock_Instance: Object

# Define a mock for the ContextContainer class.
# Assuming ContextContainer is not nested and available globally/via preload.
class MockContextContainer extends ContextContainer:
	pass

# Define a mock for the Character class.
# Assuming Character is not nested and available globally/via preload.
class MockCharacter extends Character:
	pass

var character_collection_mock: Object
var mock_char_1: MockCharacter
var mock_char_2: MockCharacter
var mock_char_3: MockCharacter
var chars_in_collection: Array

# --- 2. Test Scene Setup ---
var screen: Control
var context: ContextContainer

func before_all():
	pass

func before_each():
	
	# 1. Setup the core dependencies
	MainMock_Instance = double(MainInstanceScript).new()
	character_collection_mock = double(CHARACTER_COLLECTION_SCRIPT).new()
	
	# 2. Stub essential functions on the mock Main_Instance
	stub(MainMock_Instance, "change_scene")
	stub(MainMock_Instance, "Init") # Prevent unnecessary real Init calls
	
	# 3. Inject the CharacterCollection mock into the Main_Instance mock
	MainMock_Instance._character_collection = character_collection_mock
	MainMock_Instance._resources = double(preload("res://Scripts/Worldview/resource_handler.gd")).new()
	MainMock_Instance._save_manager = double(preload("res://Scripts/Worldview/save_manager.gd")).new()
	stub(MainMock_Instance._resources, "SpendSupplies").to_return(true)
	
	# 6. CRITICAL DEPENDENCY INJECTION: Inject the mock instance
	# This uses the 'main_service' variable defined in battle_over.gd for DI.
	#screen.main_service = MainMock_Instance
	main._instance = MainMock_Instance

	# 7. Add to scene tree so grab_focus() works
	screen = load("res://Scenes/ui/Battle_Over.tscn").instantiate()
	add_child_autoqfree(screen)

	# 8. Setup mock characters and state for tests
	mock_char_1 = MockCharacter.new()
	mock_char_2 = MockCharacter.new()
	mock_char_3 = MockCharacter.new()
	context = ContextContainer.new() # Initialize a real ContextContainer

func after_each():
	# Clean up resources created during setup
	# screen is freed automatically by add_child_autoqfree
	if is_instance_valid(context):
		context.free()
	if is_instance_valid(character_collection_mock):
		character_collection_mock.free()

	chars_in_collection.clear()
	# No need to free MainMock_Instance as it's a double and cleared by GUT

# --- 3. Test Cases ---

func test_a_win_shows_each_champions_damage_against_the_highest_and_its_level_ups():
	for character: Character in [mock_char_1, mock_char_2, mock_char_3]:
		character._texture = "res://Assets/Champ_Collector/Creatures/Plague_Doctor/plague_doctor.png"

	# Setup progress mock for the Victory branch (calls MarkDifficultyCompleted)
	var progress_mock = double(preload("res://Scripts/Worldview/progress_handler.gd")).new()
	stub(progress_mock, "MarkDifficultyCompleted")
	MainMock_Instance._progress = progress_mock

	# Setup mock context with 3 characters and damage values
	var mock_context = MockContextContainer.new()
	mock_context._arguments["Battle_Result"] = "Victory"
	mock_context._arguments["Difficulty"] = 7
	mock_context._arguments["Is_Boss"] = true
	mock_context._arguments["Adventure_Path"] = "res://adventure.tres"
	mock_context._adventure_state = AdventureState.new()
	mock_context._adventure_state.difficulty = 2
	var nodes: Array[NodeData] = [NodeData.new()]
	mock_context._adventure_state.nodes = nodes
	mock_context._arguments["character_dmg_0"] = 100
	mock_context._arguments["character_dmg_1"] = 200
	mock_context._arguments["character_dmg_2"] = 150
	var typed_chars: Array[Character] = []
	typed_chars.assign([mock_char_1, mock_char_2, mock_char_3])
	mock_context._player_battle_characters = typed_chars
	var battle_ctx = Context_Battle.new()
	battle_ctx._loot_table = LootTable.new()
	mock_context._static_context = battle_ctx

	battle_ctx._loot_table._drop_result._silver = 125
	mock_context._arguments["Battle_Seconds"] = 222.4
	mock_char_2._level = 3
	mock_char_2._experience = 10
	var gain := ExperienceGain.new()
	gain.from_level = 2
	gain.to_level = 3
	gain.to_experience = 10
	var gains: Dictionary[Character, ExperienceGain] = {mock_char_2: gain}
	mock_context._arguments[ExperienceGain.ARGUMENT_KEY] = gains

	screen.Init(mock_context)

	var results: Array[CharacterDamageResultUI] = screen._character_result_UI
	assert_eq(results[0]._damage_bar.max_value, 200.0, "Bars are measured against the highest damage.")
	assert_eq(results[0]._damage_bar.value, 100.0)
	assert_eq(results[1]._damage_label.text, "200")
	assert_false(results[0]._experience.visible, "No experience bar without a gain.")
	assert_true(results[1]._experience.visible)
	assert_string_contains(results[1]._label_level.text, "3")
	assert_eq(screen._label_battle_time.text, "3:42")

	# Verify progress was marked
	assert_called(progress_mock, "MarkDifficultyCompleted", ["res://adventure.tres", 2])

	assert_eq(screen._reward_summary._label_silver.text, "125")
	mock_context.free()

# --- Gauntlet ---

func _GauntletContext(p_result: String, p_fight_count: int) -> MockContextContainer:
	var state := AdventureState.new()
	var node := NodeData.new()
	node.node_type = NodeData.Node_Type.GAUNTLET
	state.nodes = [node]
	state.AddAdventureBuff(Types.Buff_Type.Empower, 3)
	var gauntlet := ContextGauntlet.new()
	for _fight: int in p_fight_count:
		var fight := Context_Battle.new()
		fight._loot_table = LootTable.new()
		fight._loot_table._drop_result._silver = 10
		gauntlet.fights.append(fight)
	var gauntlet_context := MockContextContainer.new()
	gauntlet_context._adventure_state = state
	gauntlet_context._arguments["Battle_Result"] = p_result
	gauntlet_context._arguments["Adventure_Path"] = "res://adventure.tres"
	gauntlet_context._arguments[GauntletRun.ARGUMENT_KEY] = GauntletRun.new(gauntlet)
	gauntlet_context._static_context = gauntlet.fights[0]
	return gauntlet_context

func test_a_gauntlet_win_before_the_last_holds_its_rewards_and_offers_both_choices() -> void:
	var gauntlet_context: MockContextContainer = _GauntletContext("Victory", 2)
	screen.Init(gauntlet_context)
	var state: AdventureState = gauntlet_context._adventure_state
	assert_eq(state.haul.contents._silver, 0, "Rewards wait for the last win.")
	assert_eq(state.active_buffs[Types.Buff_Type.Empower], 3, "Adventure-spanning effects do not count down yet.")
	assert_true(screen._button_keep_fighting.visible, "Keep fighting is offered.")
	assert_true(screen._button_end.visible, "The player may leave after any win.")
	gauntlet_context.free()

func test_leaving_after_a_gauntlet_win_pays_what_was_won_and_counts_one_combat() -> void:
	var gauntlet_context: MockContextContainer = _GauntletContext("Victory", 3)
	screen.Init(gauntlet_context)
	screen._on_button_end_pressed()
	var state: AdventureState = gauntlet_context._adventure_state
	assert_eq(state.haul.contents._silver, 10, "Leaving pays the rewards won so far.")
	assert_eq(state.active_buffs[Types.Buff_Type.Empower], 2, "The gauntlet counts as one combat.")
	assert_null(GauntletRun.Of(gauntlet_context), "The gauntlet run ends when the player leaves.")
	gauntlet_context.free()

func test_winning_the_last_gauntlet_fight_pays_every_fight_and_counts_one_combat() -> void:
	var gauntlet_context: MockContextContainer = _GauntletContext("Victory", 2)
	var gauntlet_run: GauntletRun = GauntletRun.Of(gauntlet_context)
	gauntlet_run.SetAside(gauntlet_run.CurrentFight()._loot_table._drop_result)
	gauntlet_run.Advance()
	gauntlet_context._static_context = gauntlet_run.CurrentFight()
	screen.Init(gauntlet_context)
	var state: AdventureState = gauntlet_context._adventure_state
	assert_eq(state.haul.contents._silver, 20, "Both fights pay into the haul.")
	assert_eq(state.active_buffs[Types.Buff_Type.Empower], 2, "The gauntlet counts as one combat.")
	gauntlet_context.free()

func test_a_lost_gauntlet_pays_nothing_and_cannot_be_refought() -> void:
	var gauntlet_context: MockContextContainer = _GauntletContext("Loss", 2)
	GauntletRun.Of(gauntlet_context).SetAside(LootTable.new()._drop_result)
	screen.Init(gauntlet_context)
	assert_eq(gauntlet_context._adventure_state.haul.contents._silver, 0, "A lost gauntlet pays nothing.")
	assert_false(screen._button_replay.visible, "A lost gauntlet offers no replay.")
	assert_null(GauntletRun.Of(gauntlet_context), "The gauntlet run ends with the loss.")
	gauntlet_context.free()
