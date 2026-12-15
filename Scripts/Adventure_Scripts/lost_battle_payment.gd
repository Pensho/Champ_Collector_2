## What a lost adventure battle costs: Supplies, and a share of the haul for the part left unpaid.
class_name LostBattlePayment extends Resource

@export var supplies: int = 0
## The haul share lost when no Supplies are paid; a partial payment loses that share in part.
@export_range(0.0, 1.0) var max_haul_share: float = 0.0

## Returns what was taken: the Supplies paid in _supplies, the haul's losses in the rest.
func Take(p_resources: ResourceHandler, p_haul: AdventureHaul) -> LootTable.DropResult:
	var paid: int = mini(supplies, p_resources.GetSupplies())
	p_resources.SpendSupplies(paid)
	var unpaid_share: float = float(supplies - paid) / float(supplies) if 0 < supplies else 0.0
	var taken: LootTable.DropResult = p_haul.TakeShare(max_haul_share * unpaid_share)
	taken._supplies = paid
	return taken
