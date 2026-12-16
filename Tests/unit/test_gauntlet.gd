extends GutTest

func _Run(p_fight_count: int, p_budget_growth: float = 0.0) -> GauntletRun:
	var context := ContextGauntlet.new()
	context.budget_growth = p_budget_growth
	for _fight: int in p_fight_count:
		context.fights.append(Context_Battle.new())
	return GauntletRun.new(context)

func _Champion(p_health: int) -> Character:
	var character := Character.new()
	character._current_health = p_health
	return character

func _Drop(p_silver: int, p_experience: int, p_supplies: int) -> LootTable.DropResult:
	var drop := LootTable.DropResult.new()
	drop._silver = p_silver
	drop._experience = p_experience
	drop._supplies = p_supplies
	drop._reagents = ["Sigil_Speed_Uncommon"]
	return drop

func test_health_carries_into_the_next_fight_up_to_full() -> void:
	var gauntlet_run: GauntletRun = _Run(2)
	var champion: Character = _Champion(40)
	assert_eq(gauntlet_run.CarriedHealth(champion, 100), 100, "A champion with no recorded Health starts full.")
	gauntlet_run.RecordHealth(champion)
	assert_eq(gauntlet_run.CarriedHealth(champion, 100), 40, "Recorded Health carries over.")
	assert_eq(gauntlet_run.CarriedHealth(champion, 30), 30, "Carried Health never exceeds full Health.")

func test_a_knocked_out_champion_stays_down() -> void:
	var gauntlet_run: GauntletRun = _Run(3)
	var standing: Character = _Champion(10)
	var knocked_out: Character = _Champion(0)
	var team: Array[Character] = [standing, knocked_out]
	gauntlet_run.Start(AdventureState.new(), team)
	gauntlet_run.RecordHealth(standing)
	gauntlet_run.RecordHealth(knocked_out)
	assert_eq(gauntlet_run.Advance(), [standing] as Array[Character], "Only standing champions fight on.")
	assert_eq(gauntlet_run.fight_index, 1, "Advancing moves to the next fight.")

func test_starting_spends_the_node() -> void:
	var state := AdventureState.new()
	var node := NodeData.new()
	node.index = 4
	state.nodes = [node]
	state.current_node_index = 4
	_Run(2).Start(state, [] as Array[Character])
	assert_true(node.is_complete, "The node is spent once the first fight starts.")

func test_the_last_fight_and_the_growing_budget() -> void:
	var gauntlet_run: GauntletRun = _Run(2, 0.5)
	assert_false(gauntlet_run.IsLastFight(), "The first of two fights is not the last.")
	assert_eq(gauntlet_run.BudgetScale(), 1.0, "The first fight uses the base budget.")
	gauntlet_run.Advance()
	assert_true(gauntlet_run.IsLastFight(), "The second of two fights is the last.")
	assert_eq(gauntlet_run.BudgetScale(), 1.5, "Each later fight adds the budget growth.")

func test_rewards_are_held_until_finish_then_paid_together() -> void:
	var gauntlet_run: GauntletRun = _Run(2)
	var champion: Character = _Champion(10)
	champion._instance_ID = 1
	gauntlet_run.Start(AdventureState.new(), [champion] as Array[Character])
	gauntlet_run.SetAside(_Drop(10, 2, 1))
	gauntlet_run.SetAside(_Drop(5, 3, 2))
	assert_eq(champion._experience, 0, "Experience waits for the last win.")
	var paid: LootTable.DropResult = gauntlet_run.Finish()
	assert_eq(paid._silver, 15, "Silver from every fight is paid together.")
	assert_eq(paid._supplies, 3, "Supplies from every fight are paid together.")
	assert_eq(paid._reagents.size(), 2, "Items from every fight are paid together.")
	assert_eq(champion._experience, 5, "Finishing grants the held experience to the team.")

func test_settlement_records_gauntlet_health_and_holds_experience() -> void:
	var context := ContextContainer.new()
	var gauntlet_run: GauntletRun = _Run(2)
	context._arguments[GauntletRun.ARGUMENT_KEY] = gauntlet_run
	var champion: Character = _Champion(7)
	champion._instance_ID = 1
	BattleSettlement.ResetTeam([champion] as Array[Character], true, 50, context)
	assert_eq(gauntlet_run.CarriedHealth(champion, 1000), 7, "The battle's last Health is recorded.")
	assert_eq(champion._experience, 0, "A gauntlet fight grants no experience on its own.")
	context.free()

func test_gauntlet_nodes_hold_their_fights_from_the_fight_pool() -> void:
	var layout := AdventureLayout.new()
	layout.MIN_DEPTH = 12
	layout.MAX_DEPTH = 15
	layout.branching_paths = AdventureLayout.Mechanic_Frequency.LOW
	layout.gauntlet_nodes = AdventureLayout.Mechanic_Frequency.HIGH
	var adventure := AdventureData.new()
	adventure.layout = layout
	adventure.combat_rewards = LootTable.new()
	adventure.gauntlet = GauntletSettings.new()
	adventure.gauntlet.fight_count = 2
	var first_variant := Context_Battle.new()
	var second_variant := Context_Battle.new()
	adventure.battle_variants = {first_variant: 1, second_variant: 1}
	var gauntlets: Array[NodeData] = AdventureGenerator.GenerateAdventure(adventure).filter(
			func(p_node: NodeData) -> bool: return p_node.node_type == NodeData.Node_Type.GAUNTLET)
	assert_false(gauntlets.is_empty(), "HIGH gauntlet_nodes frequency places a gauntlet.")
	var fights: Array[Context_Battle] = (gauntlets[0].scene_context as ContextGauntlet).fights
	assert_eq(fights.size(), 2, "A gauntlet holds its configured fight count.")
	assert_ne(fights[0]._loot_table, fights[1]._loot_table, "Each fight rolls its own loot.")

func test_no_gauntlet_nodes_without_settings() -> void:
	var layout := AdventureLayout.new()
	layout.MIN_DEPTH = 12
	layout.MAX_DEPTH = 15
	layout.gauntlet_nodes = AdventureLayout.Mechanic_Frequency.HIGH
	var adventure := AdventureData.new()
	adventure.layout = layout
	adventure.battle_variants = {Context_Battle.new(): 1}
	var nodes: Array[NodeData] = AdventureGenerator.GenerateAdventure(adventure)
	assert_false(nodes.any(func(p_node: NodeData) -> bool: return p_node.node_type == NodeData.Node_Type.GAUNTLET),
			"An adventure without gauntlet settings places no gauntlet.")
