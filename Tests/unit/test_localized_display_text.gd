extends GutTest

# An enum key reaching the screen bypasses translation, so the view scripts name
# enum values through the display-name helpers only.

const SCANNED_FOLDERS: Array[String] = ["res://Scripts/UI/", "res://Scripts/Gear/"]
const TEST_LOCALE: String = "eo"

var _previous_locale: String = ""
var _translation: Translation = null

func before_each() -> void:
	_previous_locale = TranslationServer.get_locale()
	_translation = Translation.new()
	_translation.locale = TEST_LOCALE
	TranslationServer.add_translation(_translation)
	TranslationServer.set_locale(TEST_LOCALE)

func after_each() -> void:
	TranslationServer.remove_translation(_translation)
	TranslationServer.set_locale(_previous_locale)

func test_view_scripts_never_display_raw_enum_keys() -> void:
	var files: Array[String] = []
	for folder in SCANNED_FOLDERS:
		files.append_array(_gd_files(folder))
	assert_gt(files.size(), 0, "The scan should find the view scripts")
	var enum_key_lookup: RegEx = RegEx.create_from_string("\\b[A-Z]\\w*\\.keys\\(\\)\\[")
	var offenders: Array[String] = []
	for path in files:
		if null != enum_key_lookup.search(FileAccess.get_file_as_string(path)):
			offenders.append(path)
	assert_eq(offenders, [] as Array[String], "Raw enum keys displayed in: " + str(offenders))

func test_attribute_names_are_written_out_and_translated() -> void:
	_translation.add_message("Critical Chance", "Kritika Ŝanco")
	_translation.add_message("Defence", "Defendo")
	assert_eq(Types.AttributeName(Types.Attribute.CritChance), "Kritika Ŝanco")
	assert_eq(Types.AttributeName(Types.Attribute.Defence), "Defendo")

func test_slot_names_are_written_out_and_translated() -> void:
	_translation.add_message("Off-Hand", "Krommano")
	assert_eq(Types.SlotName(Types.Slot.OffHand), "Krommano")

func test_status_and_rarity_names_are_translated() -> void:
	_translation.add_message("Mirror Coat", "Spegula Mantelo")
	_translation.add_message("Legendary", "Legenda")
	assert_eq(Types.BuffName(Types.Buff_Type.Mirror_Coat), "Spegula Mantelo")
	assert_eq(Types.RarityName(Types.Rarity.Legendary), "Legenda")

func test_static_helpers_translate_outside_the_scene_tree() -> void:
	_translation.add_message("Bone", "Osto")
	_translation.add_message("Golden", "Ora")
	_translation.add_message("Fortune's Favor", "Favoro de Fortuno")
	assert_eq(FortuneFavorTier.TierName(FortuneFavorTier.TierType.BONE), "Osto")
	assert_eq(WeftAndWarpTrait.ThreadName(WeftAndWarpTrait.Thread_Type.Golden), "Ora")
	assert_eq(DropPreview.TypeLabel(LootManager.LootType.Fortunes_Favor), "Favoro de Fortuno")

func test_item_text_fills_translated_templates_with_translated_names() -> void:
	_translation.add_message("Relic {slot}", "{slot} (Relikvo)")
	_translation.add_message("Weapon", "Armilo")
	_translation.add_message("{attribute} {value}", "{value} {attribute}")
	_translation.add_message("Speed", "Rapido")
	var attributes: Dictionary[Types.Attribute, int] = {Types.Attribute.Speed: 4}
	var item_text: ItemText = ItemText.Build(Types.Slot.Weapon, Types.Item_Type.Relic, Types.Rarity.Common, attributes)
	assert_eq(item_text.subtitle, "Armilo (Relikvo)")
	assert_eq(item_text.body, "+4 [keyword=Speed]Rapido[/keyword]")

func test_decimals_use_the_translated_separator() -> void:
	_translation.add_message(".", ",", "decimal separator")
	assert_eq(Types.DecimalText(12.345), "12,3")
	var relic: TheClosedWoundRelic = TheClosedWoundRelic.new()
	relic._body = "{rate}% and {count}"
	relic._body_values = {"rate": 1.5, "count": 3}
	assert_eq(relic.Body(), "1,5% and 3")

func _gd_files(p_folder: String) -> Array[String]:
	var found: Array[String] = []
	for file_name in DirAccess.get_files_at(p_folder):
		if file_name.ends_with(".gd"):
			found.append(p_folder.path_join(file_name))
	for folder_name in DirAccess.get_directories_at(p_folder):
		found.append_array(_gd_files(p_folder.path_join(folder_name)))
	return found
