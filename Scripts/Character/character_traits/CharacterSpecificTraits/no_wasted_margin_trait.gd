class_name NoWastedMarginTrait extends CharacterTrait

## For every point of Critical Chance an ally has above 100, that ally's Critical Damage
## gains this many points instead of the excess being discarded.
const OVERFLOW_RATE: Dictionary[Types.Rarity, float] = {
	Types.Rarity.Uncommon: 2.0,
	Types.Rarity.Rare: 3.0,
	Types.Rarity.Epic: 4.0,
	Types.Rarity.Legendary: 5.0,
}

func Init(p_rarity: Types.Rarity) -> void:
	super.Init(p_rarity)
	_trait_texture = load(
			"res://Assets/Champ_Collector/Icons/Abilities/Passives/No_Wasted_Margin_Trait/" +
			"no_wasted_margin_trait_1.png")
	_title = "No Wasted Margin"
	_body = ("For every point of an ally's own [keyword]Critical[/keyword] Chance above 100%, that ally "
			+ "gains {rate} [keyword]Critical[/keyword] Damage per % point instead.")
	_body_values = {"rate": int(OVERFLOW_RATE.get(p_rarity, 0.0))}

func GetCritChanceOverflowRate() -> float:
	return OVERFLOW_RATE.get(_owner_rarity, 0.0)
