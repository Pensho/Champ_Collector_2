extends GutTest

## Every runtime file load in Scripts/, per file. A load outside the asset load points is a
## deliberate choice: a new call fails until it is listed here, and a removed call is unlisted.
const KNOWN_LOAD_CALLS: Dictionary[String, int] = {
	"res://Scripts/Adventure_Scripts/adventure_state.gd": 1,
	"res://Scripts/Battle/battle.gd": 2,
	"res://Scripts/Character/character_collection.gd": 3,
	"res://Scripts/Character/character_traits/CharacterSpecificTraits/ash_offering_trait.gd": 1,
	"res://Scripts/Character/character_traits/CharacterSpecificTraits/between_the_plates_trait.gd": 1,
	"res://Scripts/Character/character_traits/CharacterSpecificTraits/calibration_trait.gd": 1,
	"res://Scripts/Character/character_traits/CharacterSpecificTraits/chosen_vessel_trait.gd": 1,
	"res://Scripts/Character/character_traits/CharacterSpecificTraits/comorbidity_trait.gd": 1,
	"res://Scripts/Character/character_traits/CharacterSpecificTraits/double_the_fun_trait.gd": 1,
	"res://Scripts/Character/character_traits/CharacterSpecificTraits/field_of_study_trait.gd": 1,
	"res://Scripts/Character/character_traits/CharacterSpecificTraits/foresight_trait.gd": 2,
	"res://Scripts/Character/character_traits/CharacterSpecificTraits/fresh_batch_trait.gd": 1,
	"res://Scripts/Character/character_traits/CharacterSpecificTraits/hemoclarity_trait.gd": 1,
	"res://Scripts/Character/character_traits/CharacterSpecificTraits/lancer_trait.gd": 1,
	"res://Scripts/Character/character_traits/CharacterSpecificTraits/lien_trait.gd": 1,
	"res://Scripts/Character/character_traits/CharacterSpecificTraits/no_wasted_margin_trait.gd": 1,
	"res://Scripts/Character/character_traits/CharacterSpecificTraits/on_the_house_trait.gd": 1,
	"res://Scripts/Character/character_traits/CharacterSpecificTraits/plan_trait.gd": 2,
	"res://Scripts/Character/character_traits/CharacterSpecificTraits/shield_wall_trait.gd": 2,
	"res://Scripts/Character/character_traits/CharacterSpecificTraits/sorcerer_trait.gd": 1,
	"res://Scripts/Character/character_traits/CharacterSpecificTraits/standing_record_trait.gd": 1,
	"res://Scripts/Character/character_traits/CharacterSpecificTraits/symbiote_trait.gd": 1,
	"res://Scripts/Character/character_traits/CharacterSpecificTraits/tidal_corsair_trait.gd": 2,
	"res://Scripts/Character/character_traits/CharacterSpecificTraits/time_tithe_trait.gd": 1,
	"res://Scripts/Character/character_traits/CharacterSpecificTraits/wardens_failsafe_trait.gd": 1,
	"res://Scripts/Character/character_traits/CharacterSpecificTraits/weft_and_warp_trait.gd": 1,
	"res://Scripts/Character/character_traits/Grafts/contagion_bond_graft.gd": 1,
	"res://Scripts/Character/character_traits/Grafts/gravitic_rot_graft.gd": 1,
	"res://Scripts/Character/character_traits/Relics/relic_effect.gd": 1,
	"res://Scripts/Character/character_traits/graft_effect.gd": 1,
	"res://Scripts/Debug/adventure_background_preview.gd": 1,
	"res://Scripts/Gear/item_collection.gd": 2,
	"res://Scripts/UI/Battle_UI/battle_ui.gd": 1,
	"res://Scripts/UI/Battle_UI/post_battle_menu.gd": 1,
	"res://Scripts/UI/Battle_UI/pre_battle_menu.gd": 1,
	"res://Scripts/UI/Battle_UI/turn_bar.gd": 1,
	"res://Scripts/UI/Post_Battle_UI/reward_summary.gd": 1,
	"res://Scripts/UI/adventurers_guild_menu.gd": 1,
	"res://Scripts/UI/fortunes_favor_reveal.gd": 1,
	"res://Scripts/UI/region_map_menu.gd": 1,
	"res://Scripts/UI/shop_menu.gd": 1,
	"res://Scripts/UI/shop_slot.gd": 1,
	"res://Scripts/UI/skill_list_row.gd": 1,
	"res://Scripts/UI/tally_board_slot.gd": 1,
	"res://Scripts/Worldview/asset_cache.gd": 1,
	"res://Scripts/Worldview/progress_handler.gd": 1,
	"res://Scripts/Worldview/tally_board_handler.gd": 1,
	"res://Scripts/main.gd": 1,
	"res://Scripts/main_instance.gd": 1,
	"res://Scripts/texture_cache.gd": 1,
}
const SCRIPTS_FOLDER: String = "res://Scripts"
const LOAD_CALL_PATTERN: String = "(?<![\\w.])load\\(|ResourceLoader\\.load\\("

func test_load_calls_match_the_known_list() -> void:
	var found: Dictionary[String, int] = {}
	var pattern: RegEx = RegEx.create_from_string(LOAD_CALL_PATTERN)
	_CountLoadCalls(SCRIPTS_FOLDER, pattern, found)

	for path: String in found.keys():
		assert_eq(found[path], KNOWN_LOAD_CALLS.get(path, 0),
			"%s: runtime load calls changed; load through a load point or update the known list" % path)
	for path: String in KNOWN_LOAD_CALLS.keys():
		assert_true(found.has(path), "%s no longer loads anything; remove it from the known list" % path)

func _CountLoadCalls(p_folder: String, p_pattern: RegEx, p_found: Dictionary[String, int]) -> void:
	for subfolder: String in DirAccess.get_directories_at(p_folder):
		_CountLoadCalls(p_folder.path_join(subfolder), p_pattern, p_found)
	for file_name: String in DirAccess.get_files_at(p_folder):
		if file_name.get_extension() != "gd":
			continue
		var path: String = p_folder.path_join(file_name)
		var count: int = 0
		for line: String in FileAccess.get_file_as_string(path).split("\n"):
			if not line.strip_edges().begins_with("#"):
				count += p_pattern.search_all(line).size()
		if count > 0:
			p_found[path] = count
