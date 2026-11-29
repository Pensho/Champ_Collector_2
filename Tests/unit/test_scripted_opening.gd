extends GutTest


func test_a_scripted_turn_guides_the_skill_button_then_the_target() -> void:
	var opening: ScriptedOpening = ScriptedOpening.new([1, 2])
	assert_eq(opening.BeginPlayerTurn(), ScriptedOpening.Step.SKILL_BUTTON)
	assert_eq(opening.SkillSelected(0), ScriptedOpening.Step.SKILL_BUTTON, "Another skill should not advance the step.")
	assert_eq(opening.SkillSelected(1), ScriptedOpening.Step.TARGET)
	opening.TurnResolved()
	assert_eq(opening.BeginPlayerTurn(), ScriptedOpening.Step.SKILL_BUTTON)
	assert_eq(opening.RequiredSkill(), 2)


func test_turns_past_the_opening_are_free() -> void:
	var opening: ScriptedOpening = ScriptedOpening.new([1])
	opening.BeginPlayerTurn()
	opening.TurnResolved()
	assert_eq(opening.BeginPlayerTurn(), ScriptedOpening.Step.FREE)
	assert_eq(opening.SkillSelected(1), ScriptedOpening.Step.FREE)


func test_a_battle_without_an_opening_guides_nothing() -> void:
	assert_eq(ScriptedOpening.new().BeginPlayerTurn(), ScriptedOpening.Step.FREE)


func test_the_spotlight_lets_only_clicks_on_its_target_through() -> void:
	var overlay: SpotlightOverlay = SpotlightOverlay.new()
	overlay.material = ShaderMaterial.new()
	overlay.ShowAt(Rect2(100, 100, 50, 50))
	assert_false(overlay._has_point(Vector2(120, 120)), "A click on the target should pass through.")
	assert_true(overlay._has_point(Vector2(10, 10)), "A click elsewhere should be blocked.")
	overlay.free()
