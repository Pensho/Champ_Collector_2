class_name AdventureInteractionPanel extends Control

signal resolved

@export var _label_type: Label
@export var _label_description: Label
@export var _buttons: BoxContainer
@export var _button_primary: Button
@export var _button_secondary: Button
@export var _button_tertiary: Button

var _node_data: NodeData
var _state: AdventureState

func Show(p_node: NodeData, p_state: AdventureState) -> void:
	_node_data = p_node
	_state = p_state
	_button_primary.hide()
	_button_secondary.hide()
	_button_tertiary.hide()
	_DisconnectAll(_button_primary.pressed)
	_DisconnectAll(_button_secondary.pressed)
	_DisconnectAll(_button_tertiary.pressed)

	match p_node.node_type:
		NodeData.Node_Type.REST_STOP:
			_ShowRestStop(p_node.scene_context as ContextRestStop)
		NodeData.Node_Type.GAMBLE:
			_ShowGamble(p_node.scene_context as ContextGamble)
		NodeData.Node_Type.ESCALATE:
			_ShowEscalate(p_node.scene_context as ContextEscalate)
		NodeData.Node_Type.UNIQUE:
			_ShowUnique(p_node.scene_context as ContextUnique)
		NodeData.Node_Type.QUIET:
			_ShowQuiet()
	_buttons.vertical = _button_tertiary.visible
	visible = true

func _DisconnectAll(p_signal: Signal) -> void:
	for connection in p_signal.get_connections():
		p_signal.disconnect(connection["callable"])

func _ShowRestStop(p_context: ContextRestStop) -> void:
	_label_type.text = "Rest Stop"
	var buff_name: String = Types.BuffName(p_context.granted_buff)
	_label_description.text = tr("Choose how long to receive {status}.").format({"status": buff_name})

	_button_primary.text = tr("{status} for next combat ({cost} Supplies)").format(
			{"status": buff_name, "cost": GameBalance.ADVENTURE_REST_STOP_TIER_1_COST})
	_button_primary.disabled = false
	_button_primary.show()
	_button_primary.pressed.connect(
			_on_rest_stop_tier_chosen.bind(
					p_context, GameBalance.ADVENTURE_REST_STOP_TIER_1_COST, GameBalance.ADVENTURE_REST_STOP_TIER_1_COMBATS),
			CONNECT_ONE_SHOT)

	_button_secondary.text = (
			tr("{status} for next 3 combats ({cost} Supplies)").format(
					{"status": buff_name, "cost": GameBalance.ADVENTURE_REST_STOP_TIER_2_COST}))
	_button_secondary.disabled = not _CanAfford(GameBalance.ADVENTURE_REST_STOP_TIER_2_COST)
	_button_secondary.show()
	_button_secondary.pressed.connect(
			_on_rest_stop_tier_chosen.bind(
					p_context, GameBalance.ADVENTURE_REST_STOP_TIER_2_COST, GameBalance.ADVENTURE_REST_STOP_TIER_2_COMBATS),
			CONNECT_ONE_SHOT)

	_button_tertiary.text = (
			tr("{status} for rest of adventure ({cost} Supplies)").format(
					{"status": buff_name, "cost": GameBalance.ADVENTURE_REST_STOP_TIER_3_COST}))
	_button_tertiary.disabled = not _CanAfford(GameBalance.ADVENTURE_REST_STOP_TIER_3_COST)
	_button_tertiary.show()
	_button_tertiary.pressed.connect(
			_on_rest_stop_tier_chosen.bind(
					p_context, GameBalance.ADVENTURE_REST_STOP_TIER_3_COST, GameBalance.ADVENTURE_PERMANENT_EFFECT),
			CONNECT_ONE_SHOT)

func _CanAfford(p_cost: int) -> bool:
	return p_cost == 0 or main.GetInstance()._resources._supplies >= p_cost

func _on_rest_stop_tier_chosen(p_context: ContextRestStop, p_cost: int, p_combats: int) -> void:
	if p_cost > 0 and not main.GetInstance()._resources.SpendSupplies(p_cost):
		return
	_state.AddAdventureBuff(p_context.granted_buff, p_combats)
	_CompleteAndRaiseAttention()
	_Resolve()

func _ShowGamble(p_context: ContextGamble) -> void:
	_label_type.text = "Gamble"
	var buff_name: String = Types.BuffName(p_context.win_buff)
	var debuff_name: String = Types.DebuffName(p_context.loss_debuff)
	_label_description.text = tr(
			"50/50: win {buff} for {buff_combats} combats, or lose with {debuff} for {debuff_combats} combats."
	).format({"buff": buff_name, "buff_combats": p_context.buff_combats,
			"debuff": debuff_name, "debuff_combats": p_context.debuff_combats})

	_button_primary.text = "Take the gamble"
	_button_primary.disabled = false
	_button_primary.show()
	_button_primary.pressed.connect(_on_gamble_resolved.bind(p_context), CONNECT_ONE_SHOT)

	_button_secondary.text = "Decline"
	_button_secondary.disabled = false
	_button_secondary.show()
	_button_secondary.pressed.connect(_Resolve, CONNECT_ONE_SHOT)

func _on_gamble_resolved(p_context: ContextGamble) -> void:
	if p_context.RollWin():
		_state.AddAdventureBuff(p_context.win_buff, p_context.buff_combats)
		_label_description.text = tr_n(
				"You won! Gained {status} for {count} combat.", "You won! Gained {status} for {count} combats.",
				p_context.buff_combats).format({"status": Types.BuffName(p_context.win_buff), "count": p_context.buff_combats})
	else:
		_state.AddAdventureDebuff(p_context.loss_debuff, p_context.debuff_combats)
		_label_description.text = tr_n(
				"You lost! Afflicted with {status} for {count} combat.",
				"You lost! Afflicted with {status} for {count} combats.", p_context.debuff_combats).format(
						{"status": Types.DebuffName(p_context.loss_debuff), "count": p_context.debuff_combats})
	# Complete before saving, so a restart cannot reopen the node and roll again.
	_CompleteAndRaiseAttention()
	main.GetInstance()._save_manager.RequestAutosave()
	_button_primary.hide()
	_button_secondary.text = "Continue"
	_button_secondary.disabled = false
	_button_secondary.show()
	_button_secondary.pressed.connect(_Resolve, CONNECT_ONE_SHOT)

func _ShowEscalate(p_context: ContextEscalate) -> void:
	_label_type.text = "Escalate Challenge"
	var reward_silver: int = p_context._loot_table._drop_result._silver if p_context._loot_table != null else 0
	var reward_supplies: int = p_context._loot_table._drop_result._supplies if p_context._loot_table != null else 0
	_label_description.text = tr(
			"Gain {silver} Silver, {supplies} Supplies, and a Reagent, but the rest of this adventure becomes"
			+ " permanently harder (+{difficulty} difficulty).").format(
					{"silver": reward_silver, "supplies": reward_supplies, "difficulty": p_context.difficulty_increase})

	_button_primary.text = "Accept"
	_button_primary.disabled = false
	_button_primary.show()
	_button_primary.pressed.connect(_on_escalate_accepted.bind(p_context), CONNECT_ONE_SHOT)

	_button_secondary.text = "Decline"
	_button_secondary.disabled = false
	_button_secondary.show()
	_button_secondary.pressed.connect(_Resolve, CONNECT_ONE_SHOT)

func _on_escalate_accepted(p_context: ContextEscalate) -> void:
	_state.difficulty += p_context.difficulty_increase
	_CompleteAndRaiseAttention()
	if p_context._loot_table != null:
		main.GetInstance()._resources.AddSupplies(p_context._loot_table._drop_result._supplies)
		_state.haul.Add(p_context._loot_table._drop_result)
	_Resolve()

func _ShowUnique(p_context: ContextUnique) -> void:
	_label_type.text = p_context.display_name
	_label_description.text = p_context.description

	_button_primary.text = "Continue"
	_button_primary.disabled = false
	_button_primary.show()
	_button_primary.pressed.connect(_on_unique_acknowledged.bind(p_context), CONNECT_ONE_SHOT)

func _on_unique_acknowledged(p_context: ContextUnique) -> void:
	main.GetInstance()._progress.RecordUniqueNodeCompleted(p_context)
	_Resolve()

func _ShowQuiet() -> void:
	_label_type.text = "Quiet"
	_label_description.text = (
			"A sheltered hollow, well off the trail. Nothing to gain here, but lying low for a while"
			+ " lets the attention on you fade.")

	_button_primary.text = "Lie low"
	_button_primary.disabled = false
	_button_primary.show()
	_button_primary.pressed.connect(_on_quiet_accepted, CONNECT_ONE_SHOT)

	_button_secondary.text = "Move on"
	_button_secondary.disabled = false
	_button_secondary.show()
	_button_secondary.pressed.connect(_Resolve, CONNECT_ONE_SHOT)

func _on_quiet_accepted() -> void:
	_CompleteAndRaiseAttention()
	_Resolve()

## Completing first keeps new danger markers off the branches this node locks.
func _CompleteAndRaiseAttention() -> void:
	_state.MarkCurrentNodeComplete()
	_state.RaiseAttentionFor(_node_data.node_type)

func _Resolve() -> void:
	visible = false
	resolved.emit()
