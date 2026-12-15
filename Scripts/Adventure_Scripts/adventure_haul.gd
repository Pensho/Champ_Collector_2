## The rewards a run holds until it ends: Silver, gear, reagents and Fortune's Favor.
class_name AdventureHaul extends RefCounted

var contents: LootTable.DropResult = LootTable.DropResult.new()

## Takes the haul's share of a drop; experience and Supplies are paid elsewhere.
func Add(p_drop: LootTable.DropResult) -> void:
	contents._silver += p_drop._silver
	contents._equipment.append_array(p_drop._equipment)
	contents._reagents.append_array(p_drop._reagents)
	for tier: FortuneFavorTier.TierType in p_drop._fortunes_favor:
		contents._fortunes_favor[tier] = contents._fortunes_favor.get(tier, 0) + p_drop._fortunes_favor[tier]

func ItemCount() -> int:
	var count: int = contents._equipment.size() + ReagentCounts().size()
	for tier: FortuneFavorTier.TierType in contents._fortunes_favor:
		if 0 < contents._fortunes_favor[tier]:
			count += 1
	return count

func ReagentCounts() -> Dictionary[String, int]:
	var counts: Dictionary[String, int] = {}
	for reagent_key: String in contents._reagents:
		counts[reagent_key] = counts.get(reagent_key, 0) + 1
	return counts

## Removes and returns a share of the Silver and of the items, picked at random; both round down.
## Each gear piece, reagent and Fortune's Favor counts as one item.
func TakeShare(p_share: float) -> LootTable.DropResult:
	var taken: LootTable.DropResult = LootTable.DropResult.new()
	taken._silver = _ShareOf(contents._silver, p_share)
	contents._silver -= taken._silver
	var items: Array = []
	items.append_array(contents._equipment)
	items.append_array(contents._reagents)
	for tier: FortuneFavorTier.TierType in contents._fortunes_favor:
		for _unit: int in contents._fortunes_favor[tier]:
			items.append(tier)
	items.shuffle()
	for item: Variant in items.slice(0, _ShareOf(items.size(), p_share)):
		if item is EquipmentPreset:
			contents._equipment.erase(item)
			taken._equipment.append(item)
		elif item is String:
			contents._reagents.erase(item)
			taken._reagents.append(item)
		else:
			var tier: FortuneFavorTier.TierType = item
			contents._fortunes_favor[tier] -= 1
			if 0 >= contents._fortunes_favor[tier]:
				contents._fortunes_favor.erase(tier)
			taken._fortunes_favor[tier] = taken._fortunes_favor.get(tier, 0) + 1
	return taken

## Moves everything into the player's holdings, empties the haul and returns what was paid.
func PayOut(p_resources: ResourceHandler, p_items: ItemCollection, p_reagents: ReagentCollection
		) -> LootTable.DropResult:
	var paid: LootTable.DropResult = contents
	contents = LootTable.DropResult.new()
	p_resources.AddSilver(paid._silver)
	for tier: FortuneFavorTier.TierType in paid._fortunes_favor:
		p_resources.AddFortunesFavor(tier, paid._fortunes_favor[tier])
	for equipment: EquipmentPreset in paid._equipment:
		p_items.AddPreset(equipment)
	for reagent_key: String in paid._reagents:
		p_reagents.Add(reagent_key)
	return paid

func Serialize() -> Dictionary:
	var equipment_data: Array = []
	for equipment: EquipmentPreset in contents._equipment:
		equipment_data.append({
			"preset_path": equipment._preset_path,
			"rarity": equipment._rarity,
			"attributes": equipment._attributes.duplicate(),
		})
	return {
		"silver": contents._silver,
		"equipment": equipment_data,
		"reagents": contents._reagents.duplicate(),
		"fortunes_favor": contents._fortunes_favor.duplicate(),
	}

func Deserialize(p_data: Dictionary) -> void:
	contents = LootTable.DropResult.new()
	contents._silver = p_data.get("silver", 0)
	for reagent_key in p_data.get("reagents", []):
		contents._reagents.append(str(reagent_key))
	var favors: Dictionary = p_data.get("fortunes_favor", {})
	for tier in favors:
		contents._fortunes_favor[int(tier) as FortuneFavorTier.TierType] = int(favors[tier])
	for item_data: Dictionary in p_data.get("equipment", []):
		var preset_path: String = item_data.get("preset_path", "")
		if preset_path.is_empty() or not ResourceLoader.exists(preset_path):
			push_error("Skipping haul gear with unresolvable preset_path '%s'" % preset_path)
			continue
		var preset: EquipmentPreset = (load(preset_path) as EquipmentPreset).duplicate(true)
		preset._rarity = int(item_data.get("rarity", preset._rarity)) as Types.Rarity
		var attributes: Dictionary = item_data.get("attributes", {})
		for attribute in attributes:
			preset._attributes[int(attribute) as Types.Attribute] = int(attributes[attribute])
		contents._equipment.append(preset)

## The small epsilon keeps a product like 0.3 * 10 from flooring to 2.
static func _ShareOf(p_amount: int, p_share: float) -> int:
	return floori(p_amount * p_share + 0.000001)
