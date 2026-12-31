extends GutTest

func _make_panel() -> ProfileDetailsPanel:
	var panel: ProfileDetailsPanel = ProfileDetailsPanel.new()
	panel._empty_label = Label.new()
	panel._stats_container = Control.new()
	panel._highest_difficulty_label = Label.new()
	panel._highest_character_level_label = Label.new()
	panel._character_count_label = Label.new()
	panel._unique_characters_label = Label.new()
	panel._silver_label = Label.new()
	panel._supplies_label = Label.new()
	add_child_autoqfree(panel)
	return panel

func test_set_profile_with_missing_keys_renders_dash() -> void:
	var panel: ProfileDetailsPanel = _make_panel()
	# Pre-rework saves only carry profile_name/saved_at, none of the newer stat keys.
	panel.SetProfile({"profile_name": "Old Save", "saved_at": "2026-01-01T00:00:00"})

	assert_eq(panel._highest_difficulty_label.text, "—")
	assert_eq(panel._highest_character_level_label.text, "—")
	assert_eq(panel._character_count_label.text, "—")
	assert_eq(panel._unique_characters_label.text, "—")
	assert_eq(panel._silver_label.text, "—")
	assert_eq(panel._supplies_label.text, "—")

func test_highest_difficulty_shows_its_name_for_new_and_older_saves() -> void:
	var panel: ProfileDetailsPanel = _make_panel()
	panel.SetProfile({"unlocked_difficulty": 2})
	assert_eq(panel._highest_difficulty_label.text, "Hard")
	panel.SetProfile({"highest_difficulty": 12})
	assert_eq(panel._highest_difficulty_label.text, "Brutal")
