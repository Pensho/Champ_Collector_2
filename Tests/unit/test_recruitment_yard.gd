extends GutTest


func test_waiting_leaves_out_champions_already_standing() -> void:
	var standing_champion: CharacterPreset = CharacterPreset.new()
	var waiting_champion: CharacterPreset = CharacterPreset.new()
	var pool: Array[CharacterPreset] = [standing_champion, waiting_champion]
	var standing: Array[CharacterPreset] = [standing_champion, null]

	assert_eq(RecruitmentYard.Waiting(pool, standing), [waiting_champion] as Array[CharacterPreset])
