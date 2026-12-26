extends GutTest

func _MakeEntry(p_texture_count: int, p_tint: Color) -> StageClutterEntry:
	var entry := StageClutterEntry.new()
	for i in p_texture_count:
		entry.textures.append(PlaceholderTexture2D.new())
	entry.tint = p_tint
	return entry

func test_every_stage_prop_is_dealt_before_one_repeats() -> void:
	var entries: Array[StageClutterEntry] = [_MakeEntry(3, Color.RED), _MakeEntry(2, Color.BLUE)]
	var picks: Array[TurnBarPath.PropPick] = TurnBarPath.PickProps(entries, 7, RandomNumberGenerator.new())

	assert_eq(picks.size(), 7, "Every prop slot is filled")
	var first_round: Dictionary[Texture2D, bool] = {}
	for i in 5:
		first_round[picks[i].texture] = true
		var expected_tint: Color = Color.RED if entries[0].textures.has(picks[i].texture) else Color.BLUE
		assert_eq(picks[i].tint, expected_tint, "A prop keeps its entry's tint")
	assert_eq(first_round.size(), 5, "The first five picks are the five different props")

func test_a_stage_without_props_deals_none() -> void:
	assert_true(TurnBarPath.PickProps([], 4, RandomNumberGenerator.new()).is_empty())
