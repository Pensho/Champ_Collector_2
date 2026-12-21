class_name DropPreview extends RefCounted

static func Entries(p_loot_table: LootTable, p_difficulty: int) -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	if null == p_loot_table:
		return entries

	var budget: int = LootManager.CalculateBudget(p_difficulty)
	var seen: Dictionary[LootManager.LootType, bool] = {}
	for type in p_loot_table._primary_loot.keys():
		entries.append(_BuildEntry(type, true, p_loot_table, budget))
		seen[type] = true
	for type in p_loot_table._secondary_loot.keys():
		if seen.has(type):
			continue
		entries.append(_BuildEntry(type, false, p_loot_table, budget))
		seen[type] = true
	if p_loot_table._equipment_chance > 0.0 and not seen.has(LootManager.LootType.Equipment):
		entries.append(_BuildEntry(LootManager.LootType.Equipment, false, p_loot_table, budget))
	return entries

static func _BuildEntry(
		p_type: LootManager.LootType, p_guaranteed: bool, p_loot_table: LootTable, p_budget: int) -> Dictionary:
	return {
		"type": p_type,
		"guaranteed": p_guaranteed,
		"rarity": _BestRarity(p_type, p_loot_table, p_budget),
	}

static func _BestRarity(p_type: LootManager.LootType, p_loot_table: LootTable, p_budget: int) -> int:
	match p_type:
		LootManager.LootType.Equipment:
			return LootManager.GetBestRarityForItem(p_budget)
		LootManager.LootType.Reagent:
			return mini(LootManager.GetBestRarityForReagent(p_budget), p_loot_table._reagent_max_rarity as int)
		LootManager.LootType.Fortunes_Favor:
			return LootManager.GetBestFortuneFavorTier(p_budget)
		_:
			return -1

## A gear drop's tooltip before it is rolled: its slot line and its implicit at p_rarity, no attributes.
static func GearItemText(p_preset: EquipmentPreset, p_rarity: Types.Rarity) -> ItemText:
	var no_attributes: Dictionary[Types.Attribute, int] = {}
	return ItemText.Build(p_preset._slot, p_preset._item_type, p_rarity, no_attributes, null, p_preset._sub_type)

## Empty for a loot type with no resource tooltip.
static func ResourceTitle(p_type: LootManager.LootType) -> String:
	match p_type:
		LootManager.LootType.Silver:
			return ResourceBar.SILVER_TITLE
		LootManager.LootType.Supplies:
			return ResourceBar.SUPPLIES_TITLE
		LootManager.LootType.Fortunes_Favor:
			return ResourceBar.FORTUNES_FAVOR_TITLE
		_:
			return ""

static func ResourceDescription(p_type: LootManager.LootType) -> String:
	match p_type:
		LootManager.LootType.Silver:
			return ResourceBar.SILVER_DESCRIPTION
		LootManager.LootType.Supplies:
			return ResourceBar.SUPPLIES_DESCRIPTION
		LootManager.LootType.Fortunes_Favor:
			return ResourceBar.FORTUNES_FAVOR_DESCRIPTION
		_:
			return ""

static func TypeLabel(p_type: LootManager.LootType) -> String:
	match p_type:
		LootManager.LootType.Experience:
			return TranslationServer.translate("Experience")
		LootManager.LootType.Silver:
			return TranslationServer.translate("Silver")
		LootManager.LootType.Equipment:
			return TranslationServer.translate("Equipment")
		LootManager.LootType.Fortunes_Favor:
			return TranslationServer.translate("Fortune's Favor")
		LootManager.LootType.Supplies:
			return TranslationServer.translate("Supplies")
	return TranslationServer.translate("Reagent")

static func BandLabel(p_entry: Dictionary) -> String:
	match p_entry["type"]:
		LootManager.LootType.Equipment, LootManager.LootType.Reagent:
			return Types.RarityName(p_entry["rarity"] as Types.Rarity)
		LootManager.LootType.Fortunes_Favor:
			return FortuneFavorTier.TierName(p_entry["rarity"] as FortuneFavorTier.TierType)
		_:
			return ""
