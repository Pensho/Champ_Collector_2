extends GutTest

func test_first_stake_stands_at_the_top() -> void:
	var offset: Vector2 = MarkerStakeRing.Offset(0, 3, Vector2(40, 30))
	assert_almost_eq(offset.x, 0.0, 0.001)
	assert_almost_eq(offset.y, -30.0, 0.001)

func test_stakes_are_spaced_evenly() -> void:
	var radius := Vector2(40, 40)
	var first: Vector2 = MarkerStakeRing.Offset(0, 4, radius)
	var second: Vector2 = MarkerStakeRing.Offset(1, 4, radius)
	var third: Vector2 = MarkerStakeRing.Offset(2, 4, radius)
	assert_almost_eq(first.angle_to(second), PI * 0.5, 0.001)
	assert_almost_eq(second.angle_to(third), PI * 0.5, 0.001)

func test_removed_counts_only_nodes_that_lost_stakes() -> void:
	var before: Dictionary[int, int] = {1: 3, 2: 1, 4: 2}
	var after: Dictionary[int, int] = {1: 1, 2: 2, 5: 1}
	assert_eq(MarkerStakeRing.Removed(before, after), {1: 2, 4: 2} as Dictionary[int, int])
