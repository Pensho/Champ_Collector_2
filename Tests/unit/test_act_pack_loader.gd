extends GutTest

const TEST_UID: String = "uid://bactpacktest1"
const TEST_PATH: String = "res://Act_Packs/test_asset.tres"

func after_each() -> void:
	var id: int = ResourceUID.text_to_id(TEST_UID)
	if ResourceUID.has_id(id):
		ResourceUID.remove_id(id)

func _MakeAct(p_pack_folders: Array[String]) -> ActData:
	var act: ActData = ActData.new()
	act.resource_path = "res://Data/Adventure_Data/Acts/act_test_spire.tres"
	act.pack_folders = p_pack_folders
	return act

func test_pack_file_name_carries_the_act_and_version() -> void:
	assert_eq(ActPackLoader.PackFileName(_MakeAct([]), "0.0.18"), "act_test_spire_0.0.18.pck")

func test_only_other_versions_are_stale() -> void:
	assert_false(ActPackLoader.IsStale("act_test_spire_0.0.18.pck", "0.0.18"))
	assert_true(ActPackLoader.IsStale("act_test_spire_0.0.17.pck", "0.0.18"))

func test_registered_uids_resolve_to_their_paths() -> void:
	var count: int = ActPackLoader.RegisterUids(JSON.stringify({TEST_UID: TEST_PATH}))

	assert_eq(count, 1)
	assert_eq(ResourceUID.ensure_path(TEST_UID), TEST_PATH)

func test_acts_count_as_mounted_outside_the_web() -> void:
	var loader: ActPackLoader = autofree(ActPackLoader.new())
	assert_true(loader.IsMounted(_MakeAct(["res://Scenes/Hubs/Iron_Ledger"])),
		"Desktop, Android and the editor keep every act in the base pack")
