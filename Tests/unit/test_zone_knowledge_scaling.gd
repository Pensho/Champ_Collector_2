extends GutTest

# --- Skills.ZoneMagnitude ---

func test_ally_zone_magnitude_zero_knowledge_returns_base() -> void:
	var magnitude: float = Skills.ZoneMagnitude(0.15, 0)
	assert_eq(magnitude, 0.15, "Zero Knowledge should not change the base magnitude")

func test_ally_zone_magnitude_scales_linearly_with_knowledge() -> void:
	var base: float = 0.15
	var magnitude_at_100: float = Skills.ZoneMagnitude(base, 100)
	var expected: float = base * (1.0 + 100 * Game_Balance.ZONE_KNOWLEDGE_SCALING)
	assert_almost_eq(magnitude_at_100, expected, 0.0001,
		"Magnitude should scale by 1.0 + knowledge * ZONE_KNOWLEDGE_SCALING")

# --- Zone.CreateNew ---

func test_create_new_stores_owner_knowledge() -> void:
	var zone: Zone = Zone.new()
	zone.CreateNew(3, 0, Types.Skill_Target.ZoneAlly, {Types.Attribute.Knowledge: 42})
	assert_eq(zone._owner_knowledge, 42, "Zone should snapshot the owner's Knowledge at placement")
	zone.free()

func test_create_new_stores_source_name() -> void:
	var zone: Zone = Zone.new()
	zone.CreateNew(3, 0, Types.Skill_Target.ZoneAlly, {}, [], null, "Unstable Rift")
	assert_eq(zone._source_name, "Unstable Rift", "Zone should store the placing skill/graft/trait's name")
	zone.free()
