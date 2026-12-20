extends GutTest

func test_glow_resets_at_each_level() -> void:
	assert_almost_eq(AttentionGauge.GlowFraction(50, 100), 0.5, 0.001)
	assert_almost_eq(AttentionGauge.GlowFraction(200, 100), 0.0, 0.001)
	assert_almost_eq(AttentionGauge.GlowFraction(725, 100), 0.25, 0.001)

func test_no_level_step_shows_nothing() -> void:
	assert_almost_eq(AttentionGauge.GlowFraction(500, 0), 0.0, 0.001)

func test_pending_arrivals_skip_markers_removed_before_they_were_shown() -> void:
	var counts: Dictionary[int, int] = {2: 1, 5: 2}
	var newly_marked: Array[int] = [2, 2, 5, 7]
	assert_eq(AttentionGauge.PendingArrivals(newly_marked, counts), [2, 5] as Array[int])

func test_fill_within_a_level_is_one_move() -> void:
	assert_eq(AttentionGauge.FillSegments(20, 60, 100), [Vector2(0.2, 0.6)] as Array[Vector2])

func test_fill_gaining_a_level_runs_to_the_end_and_restarts() -> void:
	assert_eq(AttentionGauge.FillSegments(50, 170, 100),
			[Vector2(0.5, 1.0), Vector2(0.0, 0.7)] as Array[Vector2])

func test_fill_losing_a_level_drains_and_restarts_full() -> void:
	assert_eq(AttentionGauge.FillSegments(170, 50, 100),
			[Vector2(0.7, 0.0), Vector2(1.0, 0.5)] as Array[Vector2])
