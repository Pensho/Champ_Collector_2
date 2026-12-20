extends GutTest

func test_the_outline_encloses_every_centre() -> void:
	var centres: Array[Vector2] = [Vector2(100, 100), Vector2(330, 140), Vector2(200, 330), Vector2(520, 360)]
	for seed_value: int in 10:
		var outline: PackedVector2Array = ModifierZoneOutline.Build(centres, 70.0, 0.3, seed_value)
		for centre: Vector2 in centres:
			assert_true(Geometry2D.is_point_in_polygon(centre, outline), "%s lies inside" % centre)

func test_scattered_points_lie_inside_the_outline() -> void:
	var outline: PackedVector2Array = ModifierZoneOutline.Build([Vector2(0, 0), Vector2(250, 60)] as Array[Vector2], 70.0, 0.3, 1)
	var points: PackedVector2Array = ModifierZoneOutline.ScatterInside(outline, 30, 1)
	assert_eq(points.size(), 30)
	for point: Vector2 in points:
		assert_true(Geometry2D.is_point_in_polygon(point, outline))
