extends GutTest

const BATTLE_UI_SCENE = preload("res://Scenes/ui/Battle_UI/battle_ui.tscn")
const TARGET_ID: int = 3

var _battle: Battle

func before_each() -> void:
	_battle = partial_double(Battle).new()
	stub(_battle, "_RefreshTargetingHelp").to_do_nothing()
	_battle._battle_ui = add_child_autofree(BATTLE_UI_SCENE.instantiate())
	_battle._turn_character_ID = 0
	_battle._state = Battle.BattleState.Selecting_Graft_Target
	var target := Character.new()
	target._current_health = 10
	_battle._characters[TARGET_ID] = target

func after_each() -> void:
	_battle.free()

func test_choosing_a_character_without_a_graft_stops_the_targeting() -> void:
	_battle._on_character_battle_target_selected(TARGET_ID)
	assert_eq(_battle._state, Battle.BattleState.Awaiting_Player_Input)

func test_choosing_the_graft_button_again_stops_the_targeting() -> void:
	_battle._on_battle_ui_battle_graft_selected()
	assert_eq(_battle._state, Battle.BattleState.Awaiting_Player_Input)
