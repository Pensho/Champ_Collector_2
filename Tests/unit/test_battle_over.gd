extends GutTest

# --- 1. MOCK Setup ---
# GUT uses "doubles" (mocks/stubs) for dependencies.

const MainInstanceScript = preload("res://Scripts/main_instance.gd")
const BattleOverScreen = preload("uid://b4s2d8usop6na")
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
	
	# 4. Create the scene structure and assign the script
	screen = Control.new()
	screen.name = "BattleOverScreen"
	
	# Mock the TextureRect (_texture_rect_background)
	var texture_rect = TextureRect.new()
	texture_rect.name = "TextureRect_Background"
	screen.add_child(texture_rect)
	
	var margin_container = MarginContainer.new()
	margin_container.name = "MarginContainer"
	screen.add_child(margin_container)
	
	var vbox_container = VBoxContainer.new()
	vbox_container.name = "VBoxContainer"
	margin_container.add_child(vbox_container)
	
	# Mock the Label (_heading)
	var heading_label = Label.new()
	heading_label.name = "Label"
	vbox_container.add_child(heading_label)

	# Mock the HBoxContainer (_h_box_container) and its child Button
	var h_box_container = HBoxContainer.new()
	h_box_container.name = "HBoxContainer"
	vbox_container.add_child(h_box_container)
	var button = Button.new()
	h_box_container.add_child(button)
	
	# 5. Assign the script and instantiate it
	screen.set_script(BattleOverScreen)
	
	# 6. CRITICAL DEPENDENCY INJECTION: Inject the mock instance
	# This uses the 'main_service' variable defined in battle_over.gd for DI.
	#screen.main_service = MainMock_Instance
	main._instance = MainMock_Instance

	# 7. Add to scene tree so grab_focus() works, then call _ready()
	add_child_autoqfree(screen)
	screen.call("_ready")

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

func test_10_init_populates_character_result_UI_calls():
	var repr_script = preload("res://Scripts/UI/Post_Battle_UI/character_damage_result.gd")
	var repr1 = double(repr_script).new()
	var repr2 = double(repr_script).new()
	var repr3 = double(repr_script).new()

	# Stub the methods we expect Init to call
	for r in [repr1, repr2, repr3]:
		stub(r, "SetName")
		stub(r, "SetTexture")
		stub(r, "SetDamageDealt")

	# Inject the repr doubles directly
	var typed_result_ui: Array[CharacterDamageResultUI] = []
	typed_result_ui.assign([repr1, repr2, repr3])
	screen._character_result_UI = typed_result_ui

	for character: Character in [mock_char_1, mock_char_2, mock_char_3]:
		character._texture = "res://Assets/Champ_Collector/Creatures/Plague_Doctor/plague_doctor.png"

	# Setup progress mock for the Victory branch (calls MarkDifficultyCompleted)
	var progress_mock = double(preload("res://Scripts/Worldview/progress_handler.gd")).new()
	stub(progress_mock, "MarkDifficultyCompleted")
	MainMock_Instance._progress = progress_mock

	var reward_summary_script = preload("res://Scripts/UI/Post_Battle_UI/reward_summary.gd")
	var reward_summary_mock = double(reward_summary_script).new()
	stub(reward_summary_mock, "SetRewards")
	screen._reward_summary = reward_summary_mock

	# Setup mock context with 3 characters and damage values
	var mock_context = MockContextContainer.new()
	mock_context._arguments["Battle_Result"] = "Victory"
	mock_context._arguments["Difficulty"] = 1
	mock_context._arguments["character_dmg_0"] = 100
	mock_context._arguments["character_dmg_1"] = 200
	mock_context._arguments["character_dmg_2"] = 150
	var typed_chars: Array[Character] = []
	typed_chars.assign([mock_char_1, mock_char_2, mock_char_3])
	mock_context._player_battle_characters = typed_chars
	var battle_ctx = Context_Battle.new()
	battle_ctx._loot_table = LootTable.new()
	mock_context._static_context = battle_ctx

	screen.Init(mock_context)

	# Verify Init populated the UI by calling expected methods
	for r in [repr1, repr2, repr3]:
		assert_call_count(r, "SetName", 1)
		assert_call_count(r, "SetTexture", 1)
		assert_call_count(r, "SetDamageDealt", 1)

	# Verify progress was marked
	assert_call_count(progress_mock, "MarkDifficultyCompleted", 1)

	# Verify the reward summary was populated with the battle's drop result
	assert_call_count(reward_summary_mock, "SetRewards", 1)

# --- Gauntlet ---

func _GauntletContext(p_result: String, p_fight_count: int) -> MockContextContainer:
	for button_name: String in ["_button_end", "_button_keep_fighting", "_button_replay", "_button_edit_team"]:
		var button := Button.new()
		screen.add_child(button)
		screen.set(button_name, button)
	var loss_background := TextureRect.new()
	screen.add_child(loss_background)
	screen._texture_rect_loss_background = loss_background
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
