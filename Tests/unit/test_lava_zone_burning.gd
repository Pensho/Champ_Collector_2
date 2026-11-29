extends GutTest

const TestFactory = preload("res://Tests/unit/helpers/test_factory.gd")

# Coverage for Lava zone Burning through the resolver: Burning stacks by design
# (Concept_Document.md 3.2.3.2), so each zone trigger adds another independent
# Burning debuff up to the status-effect cap. Zone occupancy comes from the
# TurnPositions stub, so the tests run fully headless.

var _roster: Dictionary[int, Character] = {}
var _positions: TestFactory.FakeTurnPositions = null
var _resolver: BattleResolver = null

func before_each() -> void:
	_roster.assign(TestFactory.make_full_roster())
	_positions = TestFactory.FakeTurnPositions.new()
	_positions.characters_in_zones = true
	_resolver = TestFactory.make_resolver(_roster, TestFactory.make_full_sides(), _positions)
	# Only the zone owner (0) and one victim (3) participate; everyone else is dead so
	# the single trigger-per-round lands on the victim deterministically.
	for id in [1, 2, 4, 5]:
		_roster[id]._current_health = 0

func after_each() -> void:
	for zone in _resolver.GetZoneResolver().GetZones().values():
		zone.free()

func _place_lava_zone() -> void:
	var results: Array[CombatResult] = TestFactory.place_zone(
			_resolver, 0, 0, TestFactory.make_lava_zone_effect(), Types.Skill_Target.ZoneAll)
	assert_eq(results.size(), 1, "Placing a lava zone should report Zone_Placed")

# Once-per-visit (Concept_Document.md 3.2.4.1) means a character standing still in a
# zone is only affected once; simulate the victim leaving and re-entering the section
# so the next TriggerZones call produces a fresh trigger.
func _reenter_zone(p_zone_ID: int, p_character_ID: int) -> void:
	_positions.occupants_by_zone[p_zone_ID] = []
	_resolver.GetZoneResolver().TriggerZones(0)
	_positions.occupants_by_zone[p_zone_ID] = [p_character_ID]

func test_lava_zone_stacks_burning() -> void:
	_place_lava_zone()
	_positions.occupants_by_zone[0] = [3]

	_resolver.GetZoneResolver().TriggerZones(0)
	_reenter_zone(0, 3)
	_resolver.GetZoneResolver().TriggerZones(0)

	assert_eq(_roster[3]._active_debuffs.size(), 2,
		"Each Lava-zone visit should add another stacking Burning debuff")
	for debuff in _roster[3]._active_debuffs:
		assert_eq(debuff.type, Types.Debuff_Type.Burning, "Every stack should be a Burning debuff")
