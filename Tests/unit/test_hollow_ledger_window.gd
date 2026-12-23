extends GutTest

func test_describe_weight_bands() -> void:
	var cases: Array[Array] = [
		# [weight, min, max, expected]
		[0, 10, 35, "None"],
		[10, 10, 10, "Medium"],
		[20, 10, 30, "Medium"],
		[15, 10, 30, "Low"],
		[25, 10, 30, "High"],
	]
	for test_case: Array in cases:
		assert_eq(HollowLedgerWindow.DescribeWeight(test_case[0], test_case[1], test_case[2]), test_case[3],
				"DescribeWeight(%d, %d, %d)" % [test_case[0], test_case[1], test_case[2]])

func _StatusData(p_kind: StatusEffectData.MagnitudeKind, p_magnitude: float, p_description: String) -> StatusEffectData:
	var data: StatusEffectData = StatusEffectData.new()
	data.magnitude_kind = p_kind
	data.magnitude = p_magnitude
	data.attribute_modifiers = {Types.Attribute.Attack: 1.0}
	data.description = p_description
	return data

func test_glossary_description_fills_percent_with_default_magnitude() -> void:
	var data: StatusEffectData = _StatusData(StatusEffectData.MagnitudeKind.AttributePercent, 0.3,
			"Up by {percent}%, down by {percent}%.")
	assert_eq(HollowLedgerWindow.GlossaryDescription(data), "Up by 30%, down by 30%.")

func test_glossary_description_shows_damage_multiplier_as_bonus_fraction() -> void:
	var data: StatusEffectData = _StatusData(StatusEffectData.MagnitudeKind.DamageMultiplier, 1.2,
			"Deals +{percent}% damage.")
	assert_eq(HollowLedgerWindow.GlossaryDescription(data), "Deals +20% damage.")

func test_glossary_description_drops_parenthetical_value_token() -> void:
	var data: StatusEffectData = _StatusData(StatusEffectData.MagnitudeKind.AttributePercentagePointAdd, 1.0,
			"Increases Critical Chance by the applier's own ({value} percentage points).")
	assert_eq(HollowLedgerWindow.GlossaryDescription(data), "Increases Critical Chance by the applier's own.")

func test_glossary_description_without_default_reads_variable_amount() -> void:
	var data: StatusEffectData = _StatusData(StatusEffectData.MagnitudeKind.HighestBasePrimaryAttributePercent,
			0.0, "Boosts an attribute by {percent_decimal}%. Stacks.")
	assert_eq(HollowLedgerWindow.GlossaryDescription(data), "Boosts an attribute by a variable amount. Stacks.")
	var other_tokens: StatusEffectData = _StatusData(StatusEffectData.MagnitudeKind.AttributePercent, 0.0,
			"Deals {attacker_damage_percent}% more, reduced by {attribute_percent}%.")
	assert_eq(HollowLedgerWindow.GlossaryDescription(other_tokens),
			"Deals a variable amount more, reduced by a variable amount.")

func test_glossary_description_drops_a_spaced_percent_sign_with_its_token() -> void:
	var data: StatusEffectData = _StatusData(StatusEffectData.MagnitudeKind.AttributePercent, 0.0,
			"Deals {attacker_damage_percent} % more, reduced by {attribute_percent}\u00a0%.")
	assert_eq(HollowLedgerWindow.GlossaryDescription(data),
			"Deals a variable amount more, reduced by a variable amount.")
