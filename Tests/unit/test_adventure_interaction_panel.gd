extends GutTest

func test_escalate_accepted_routes_loot_to_the_haul_and_supplies_at_once() -> void:
	var panel := AdventureInteractionPanel.new()
	panel._state = AdventureState.new()
	panel._node_data = NodeData.new()
	panel._node_data.node_type = NodeData.Node_Type.ESCALATE

	var context := ContextEscalate.new()
	context._loot_table = LootTable.new()
	context._loot_table._drop_result._reagents = ["Sigil_Speed_Uncommon", "Sigil_Speed_Rare"]
	context._loot_table._drop_result._silver = 12
	context._loot_table._drop_result._supplies = 2

	var resources: ResourceHandler = main.GetInstance()._resources
	var reagent_collection: ReagentCollection = main.GetInstance()._reagent_collection
	var uncommon_before: int = reagent_collection.GetCount("Sigil_Speed_Uncommon")
	var silver_before: int = resources._silver
	var supplies_before: int = resources.GetSupplies()

	panel._on_escalate_accepted(context)

	assert_eq(panel._state.haul.contents._reagents.size(), 2, "Both reagents go to the haul.")
	assert_eq(panel._state.haul.contents._silver, 12, "Silver goes to the haul.")
	assert_eq(reagent_collection.GetCount("Sigil_Speed_Uncommon"), uncommon_before, "The collection waits for the payout.")
	assert_eq(resources._silver, silver_before, "Silver waits for the payout.")
	assert_eq(resources.GetSupplies(), supplies_before + 2, "Supplies pay at once.")
	resources.SpendSupplies(2)
	panel.free()

func _QuietPanel(p_attention: int) -> AdventureInteractionPanel:
	var panel := AdventureInteractionPanel.new()
	panel._state = AdventureState.new()
	panel._state.adventure = AdventureData.new()
	panel._state.adventure.attention = AttentionSettings.new()
	panel._state.adventure.attention.node_gains = {NodeData.Node_Type.QUIET: -30}
	panel._state.adventure.attention.level_step = 50
	panel._state.attention = p_attention
	panel._node_data = NodeData.new()
	panel._node_data.node_type = NodeData.Node_Type.QUIET
	return panel

func test_lying_low_at_a_quiet_node_lowers_attention_to_no_less_than_zero() -> void:
	var panel: AdventureInteractionPanel = _QuietPanel(45)
	panel._on_quiet_accepted()
	assert_eq(panel._state.attention, 15, "Lying low lowers Attention by its configured amount.")
	panel._on_quiet_accepted()
	assert_eq(panel._state.attention, 0, "Attention stops at zero.")
	panel.free()

func test_moving_on_from_a_quiet_node_leaves_attention() -> void:
	var panel: AdventureInteractionPanel = _QuietPanel(45)
	panel._Resolve()
	assert_eq(panel._state.attention, 45, "Moving on keeps Attention as it was.")
	panel.free()
