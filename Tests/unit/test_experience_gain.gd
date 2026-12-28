extends GutTest

func test_a_gain_fills_every_level_it_passes_through() -> void:
	var gain := ExperienceGain.new()
	gain.from_level = 1
	gain.from_experience = int(LevelSystem.GetExperienceRequirement(1) * 0.5)
	gain.to_level = 3
	gain.to_experience = 0

	assert_almost_eq(gain.FillAt(1), Vector2(0.5, 1.0), Vector2(0.05, 0.001), "Starts where the champion stood.")
	assert_eq(gain.FillAt(2), Vector2(0.0, 1.0), "A level passed on the way fills whole.")
	assert_eq(gain.FillAt(3), Vector2(0.0, 0.0), "Ends where the champion stands now.")
