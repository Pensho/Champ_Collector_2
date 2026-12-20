extends GutTest

func test_shadow_falls_the_same_way_on_screen_however_the_stake_turns() -> void:
	var screen_offset := Vector2(2, 2)
	for rotation: float in [0.0, PI * 0.5, PI, -2.0]:
		var local: Vector2 = DangerMarkerLook.ShadowPosition(screen_offset, rotation)
		var on_screen: Vector2 = local.rotated(rotation)
		assert_almost_eq(on_screen.x, screen_offset.x, 0.001)
		assert_almost_eq(on_screen.y, screen_offset.y, 0.001)
