extends GutTest

func test_entries_list_buffs_before_debuffs_with_combats_remaining() -> void:
	var state: AdventureState = AdventureState.new()
	state.AddAdventureDebuff(Types.Debuff_Type.Burning, 2)
	state.AddAdventureBuff(Types.Buff_Type.Empower, 3)
	var entries: Array[AdventureStatusPanel.Entry] = AdventureStatusPanel.Entries(state)
	assert_eq(entries.size(), 2)
	assert_eq(entries[0].display_name, Types.BuffName(Types.Buff_Type.Empower))
	assert_eq(entries[0].combats, 3)
	assert_eq(entries[0].data, StatusEffectRegistry.BuffData(Types.Buff_Type.Empower))
	assert_eq(entries[1].display_name, Types.DebuffName(Types.Debuff_Type.Burning))
	assert_eq(entries[1].combats, 2)

func test_permanent_from_the_sentinel_up() -> void:
	assert_false(AdventureStatusPanel.IsPermanent(GameBalance.ADVENTURE_PERMANENT_EFFECT - 1))
	assert_true(AdventureStatusPanel.IsPermanent(GameBalance.ADVENTURE_PERMANENT_EFFECT))
	assert_true(AdventureStatusPanel.IsPermanent(GameBalance.ADVENTURE_PERMANENT_EFFECT + 1))
