extends GutTest

var _payment: LostBattlePayment
var _resources: ResourceHandler
var _haul: AdventureHaul

func before_each() -> void:
	_payment = LostBattlePayment.new()
	_payment.supplies = 10
	_payment.max_haul_share = 0.5
	_resources = ResourceHandler.new()
	_haul = AdventureHaul.new()

func after_each() -> void:
	_resources.free()

## 100 Silver and 10 items: 4 gear, 4 reagents, 2 Bone Favors.
func _FillHaul() -> void:
	_haul.contents._silver = 100
	for index: int in 4:
		_haul.contents._equipment.append(EquipmentPreset.new())
		_haul.contents._reagents.append("Sigil_Speed_Uncommon")
	_haul.contents._fortunes_favor[FortuneFavorTier.TierType.BONE] = 2

func _ItemCount(p_drop: LootTable.DropResult) -> int:
	return p_drop._equipment.size() + p_drop._reagents.size() + p_drop._fortunes_favor.get(FortuneFavorTier.TierType.BONE, 0)

func test_full_payment_leaves_the_haul_untouched() -> void:
	_FillHaul()
	_resources.AddSupplies(12)

	var taken: LootTable.DropResult = _payment.Take(_resources, _haul)

	assert_eq(taken._supplies, 10)
	assert_eq(_resources.GetSupplies(), 2)
	assert_eq(_haul.contents._silver, 100)
	assert_eq(_ItemCount(_haul.contents), 10)
	assert_eq(_ItemCount(taken), 0)

func test_partial_payment_loses_the_unpaid_share_of_half_the_haul() -> void:
	_FillHaul()
	_resources.AddSupplies(4)

	var taken: LootTable.DropResult = _payment.Take(_resources, _haul)

	assert_eq(taken._supplies, 4, "Everything held is paid.")
	assert_eq(_resources.GetSupplies(), 0)
	assert_eq(taken._silver, 30, "6 of 10 unpaid loses 30%.")
	assert_eq(_haul.contents._silver, 70)
	assert_eq(_ItemCount(taken), 3)
	assert_eq(_ItemCount(_haul.contents), 7, "Taken items leave the haul.")

func test_no_supplies_loses_half_of_the_haul() -> void:
	_FillHaul()

	var taken: LootTable.DropResult = _payment.Take(_resources, _haul)

	assert_eq(taken._supplies, 0)
	assert_eq(taken._silver, 50)
	assert_eq(_ItemCount(taken), 5)

func test_losses_round_down() -> void:
	_haul.contents._silver = 9
	_haul.contents._reagents.assign(["Sigil_Speed_Uncommon", "Sigil_Speed_Uncommon", "Sigil_Speed_Uncommon"])
	_resources.AddSupplies(4)

	var taken: LootTable.DropResult = _payment.Take(_resources, _haul)

	assert_eq(taken._silver, 2, "30% of 9 Silver is 2.7.")
	assert_eq(_ItemCount(taken), 0, "30% of 3 items is 0.9.")
	assert_eq(_haul.contents._reagents.size(), 3)

func test_an_empty_haul_only_takes_supplies() -> void:
	_resources.AddSupplies(3)

	var taken: LootTable.DropResult = _payment.Take(_resources, _haul)

	assert_eq(taken._supplies, 3)
	assert_eq(taken._silver, 0)
	assert_eq(_ItemCount(taken), 0)
