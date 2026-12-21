class_name SunderplateNailRelic extends RelicEffect

const HEALTH_COST_FRACTION: float = 0.10

func Init(p_rarity: Types.Rarity) -> void:
	super.Init(p_rarity)
	_magnitude_by_rarity = [0.18, 0.20, 0.23, 0.27, 0.32]
	_body = ("The wearer's damaging skills treat the target's [keyword]Defence[/keyword] as {magnitude}% lower.\n"
			+ "The wearer loses 10% of their max [keyword]Health[/keyword] whenever they gain a buff.")
	_body_values = {"magnitude": roundi(Magnitude() * 100)}
	_execution_steps[Types.Combat_Event.Buff_Applied] = Callable(self, "OnBuffGained")

func GetOutgoingDefenceIgnoreFactor(
		_p_owner_ID: int, _p_target_ID: int, _p_resolver: BattleResolver) -> float:
	return 1.0 - Magnitude()

func OnBuffGained(p_owner_ID: int, _p_buff: StatusEffects.Buff, p_resolver: BattleResolver) -> void:
	var owner: Character = p_resolver.GetCharacters()[p_owner_ID]
	var cost: int = roundi(p_resolver.GetMaxHealth(p_owner_ID) * HEALTH_COST_FRACTION)
	p_resolver.SetCurrentHealth(p_owner_ID, owner._current_health - cost)
