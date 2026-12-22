extends Node

enum Rarity
{
	Common = 1,
	Uncommon = 2,
	Rare = 3,
	Epic = 4,
	Legendary = 5,
}

enum Item_Type
{
	Standard,
	Relic,
}

enum Faction
{
	Kingdom1,
	The_Iron_Ledger,
	Renegades,
	Outcasts,
	Generic_Enemy,
	Centaur_Great_Caravan,
	Centaur_Regimes,
	Centaur_Rootless_Tribes,
}

enum Role
{
	Emissary = 0,
	Thief = 2,
	Lancer = 3,
	Alchemist = 4,
	Sorcerer = 5,
	Scholar = 6,
	Diviner = 7,
	Appraiser = 8,
	Tactician = 9,
	Symbiote = 10,
	Jester = 11,
	Cultist = 12,
	Generic_Enemy = 13,
	Bar_Brawler = 14,
	Bloodmage = 15,
	Herald_Of_The_Loom = 16,
	Chronophage = 17,
	Architect = 18,
	Tidal_Corsair = 19,
	Plague_Doctor = 20,
	Warlord = 21,
}

enum Slot
{
	Helmet,
	Weapon,
	OffHand,
	Chest,
	Pants,
	Boots,
	Gloves,
	Ring,
	Amulet,
	Trinket,
}

enum Category
{
	Gear,
	Reagent,
	Supplies,
	FortunesFavor,
}

enum Skill_Target
{
	Single_Enemy,
	All_Enemies,
	Random_Enemy,
	
	Single_Ally,
	All_Allies,
	Random_Ally,
	
	ZoneAll,
	ZoneAlly,
	ZoneEnemy,
	
	Ally_Not_Self,
	Random_One,
	All,
	All_Other_Allies,
	Self,
	Most_Injured_Ally,
	Left_Most_Enemy,
	Right_Most_Enemy,
	Most_Injured_Enemy,
	Most_Buffed_Ally,
	Skill_Default,
	Lowest_Priority_Enemy,
}

enum Attribute
{
	Health,
	Speed,
	Attack,
	Defence,
	Accuracy,
	Resistance,
	Mysticism,
	Knowledge,
	CritChance,
	CritDamage,
}

enum Buff_Type
{
	Invalid,
	Empower,
	Fortify,
	Daunting_Strength,
	Phalanx_Guard,
	Attune,
	Haste,
	True_Aim,
	Clarity,
	Insight,
	Vigor,
	Keen_Edge,
	Lethal_Precision,
	Frenzy,
	Opportunist,
	Regeneration,
	Exert,
	Premonition,
	Deathward,
	Aegis,
	Mirror_Coat,
	Barrier,
	Luck,
	Rehearsed,
	Overflow,
	Wanderlust,
	Steadfast,
	Slipstream,
	Resonance,
	Battle_Orders,
	Rush,
	Spotlight,
	Catalyst,
	Volatile_Mixture,
	Sanguine_Pact,
	Borrowed_Time,
	Sea_Legs,
	Momentum,
}

enum Debuff_Type
{
	Burning,
	Enfeeble,
	Expose_Weakness,
	Suppress,
	Slow,
	Blind,
	Unravel,
	Confound,
	Exposed_Facet,
	Cracked_Facet,
	Sequence_Lock,
	Bleed,
	Plague,
	Blight,
	Temporal_Leak,
	Mana_Burn,
	Hexed,
	Dead_Weight,
	Stun,
	Fatigue,
	Refracted,
	Warped,
	Signed_Writ,
	Severance,
	Sanction,
	Anchor,
	Hemorrhage,
	Consigned,
	Spotted,
	Invalid,
}

enum Combat_Event
{
	Start_Combat,
	Start_Turn,
	End_Turn,
	Skill_Cast,
	Damage_Taken,
	On_Death,
	Defend,
	Reagent_Consumed,
	Critical_Hit,
	Ally_Death,
	Other_Ally_Damage_Taken,
	Ally_Reagent_Consumed,
	Other_Ally_Critical_Hit,
	Buff_Applied,
	Debuff_Applied,
	Debuff_Received,
	Enemy_Turn_Bar_Reduced,
	Ally_Turn_Bar_Increased,
	Zone_Used,
	Zone_Constructed,
	Damage_Dealt,
	On_Kill,
	Zone_Affected,
	Resource_Depleted,
	Skill_Effects_Resolved,
	Ally_Attack_Landed,
	Other_Ally_Skill_Cast,
	Other_Ally_Debuff_Landed,
	Free_Basic_Resolved,
}

## Source a DamageEffect's bonus_per fraction, or a SkillEffect's condition, scales
## against. Trait_Counter_On_Target is rate-multiplied; Trait_Counter_Raw_On_Target is
## the same counter un-multiplied.
enum Trait_Count_Source
{
	Buffs_On_Caster,
	Buffs_Consumed,
	Uses_This_Battle,
	Trait_Condition,
	Trait_Counter_On_Target,
	Trait_Counter_Raw_On_Target,
	Zones_On_Turn_Bar,
	Target_Debuff_Count,
	Wounded_Allies,
	Turn_Bar_Section_Span,
}

## Always reads as the raw (un-multiplied) Trait_Count_Source, even where the member
## name matches a rate-multiplied one, so a threshold is always a plain count.
enum Skill_Condition
{
	None,
	Trait_Condition,
	Trait_Counter_Raw_On_Target,
}

enum Condition_Test
{
	At_Least,
	Below,
}

enum Cascade_Trigger
{
	Status_Expired,
	Status_Landed,
	Skill_Resolved,
	Debuff_Ticked,
	Zone_Triggered,
	Debuff_Tick_Forced,
}

enum Notification_Kind
{
	Info,
	Failure,
}

## Each language's .po file sets its decimal separator as the translation of ".".
func DecimalText(p_value: float, p_digits: int = 1) -> String:
	return ("%.*f" % [p_digits, p_value]).replace(".", tr(".", "decimal separator"))

func RarityName(p_rarity: Types.Rarity) -> String:
	var display_name: String = tr("Legendary")
	match p_rarity:
		Types.Rarity.Common:
			display_name = tr("Common")
		Types.Rarity.Uncommon:
			display_name = tr("Uncommon")
		Types.Rarity.Rare:
			display_name = tr("Rare")
		Types.Rarity.Epic:
			display_name = tr("Epic")
	return display_name

func BuffName(p_type: Types.Buff_Type) -> String:
	var data: StatusEffectData = StatusEffectRegistry.BuffData(p_type)
	return tr(data.display_name) if null != data else ""

func DebuffName(p_type: Types.Debuff_Type) -> String:
	var data: StatusEffectData = StatusEffectRegistry.DebuffData(p_type)
	return tr(data.display_name) if null != data else ""

func AttributeName(p_attribute: Types.Attribute) -> String:
	var display_name: String = tr("Critical Damage")
	match p_attribute:
		Types.Attribute.Health:
			display_name = tr("Health")
		Types.Attribute.Speed:
			display_name = tr("Speed")
		Types.Attribute.Attack:
			display_name = tr("Attack")
		Types.Attribute.Defence:
			display_name = tr("Defence")
		Types.Attribute.Accuracy:
			display_name = tr("Accuracy")
		Types.Attribute.Resistance:
			display_name = tr("Resistance")
		Types.Attribute.Mysticism:
			display_name = tr("Mysticism")
		Types.Attribute.Knowledge:
			display_name = tr("Knowledge")
		Types.Attribute.CritChance:
			display_name = tr("Critical Chance")
	return display_name

## The KeyWordColors entry that colours an attribute's name.
func AttributeKeyword(p_attribute: Types.Attribute) -> String:
	if Types.Attribute.CritChance == p_attribute or Types.Attribute.CritDamage == p_attribute:
		return "Critical"
	return Types.Attribute.keys()[p_attribute]

func SlotName(p_slot: Types.Slot) -> String:
	var display_name: String = tr("Trinket")
	match p_slot:
		Types.Slot.Helmet:
			display_name = tr("Helmet")
		Types.Slot.Weapon:
			display_name = tr("Weapon")
		Types.Slot.OffHand:
			display_name = tr("Off-Hand")
		Types.Slot.Chest:
			display_name = tr("Chest")
		Types.Slot.Pants:
			display_name = tr("Pants")
		Types.Slot.Boots:
			display_name = tr("Boots")
		Types.Slot.Gloves:
			display_name = tr("Gloves")
		Types.Slot.Ring:
			display_name = tr("Ring")
		Types.Slot.Amulet:
			display_name = tr("Amulet")
	return display_name
