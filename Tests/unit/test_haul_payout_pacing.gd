extends GutTest

func test_items_share_the_total_time_up_to_the_cap() -> void:
	assert_almost_eq(HaulPayoutPacing.ItemInterval(10, 2.0, 0.5), 0.2, 0.0001)
	assert_almost_eq(HaulPayoutPacing.ItemInterval(2, 2.0, 0.5), 0.5, 0.0001)
	assert_eq(HaulPayoutPacing.ItemInterval(0, 2.0, 0.5), 0.0)

func test_tick_pitch_rises_to_the_maximum_on_the_last_item() -> void:
	assert_almost_eq(HaulPayoutPacing.TickPitch(0, 5, 0.8, 1.6), 0.8, 0.0001)
	assert_almost_eq(HaulPayoutPacing.TickPitch(2, 5, 0.8, 1.6), 1.2, 0.0001)
	assert_almost_eq(HaulPayoutPacing.TickPitch(29, 30, 0.8, 1.6), 1.6, 0.0001)
	assert_almost_eq(HaulPayoutPacing.TickPitch(0, 1, 0.8, 1.6), 1.6, 0.0001)
