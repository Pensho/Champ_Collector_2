class_name TheLongFurrowRelic extends RelicEffect

const CHARGE_SKILL_NAME: String = "Rending Charge"
const _CASCADE_MECHANIC_KEY: StringName = &"TheLongFurrowRelic"
const _MINIMUM_CHARGE_SPAN: int = 4

var _charge_span: int = 0

func Init(p_rarity: Types.Rarity) -> void:
	super.Init(p_rarity)
	_magnitude_by_rarity = [0.25, 0.30, 0.35, 0.45, 0.55]
	_body = ("Rending [keyword]Charge[/keyword] Echoes once if the distance to the target is at least {span} or "
			+ "more sections of turn-bar, at {magnitude}% strength.\n"
			+ "Rending [keyword]Charge[/keyword] can never critically hit.")
	_body_values = {"span": _MINIMUM_CHARGE_SPAN, "magnitude": roundi(Magnitude() * 100)}
	_execution_steps[Types.Combat_Event.Start_Combat] = Callable(self, "StartOfBattle")
	_execution_steps[Types.Combat_Event.Skill_Cast] = Callable(self, "OnSkillCast")

func ResetForBattle() -> void:
	_charge_span = 0

func StartOfBattle(p_owner_ID: int, p_resolver: BattleResolver) -> void:
	p_resolver.GetCascadeResolver().SubscribeCascadeContributor(
			func(p_event: CascadeEvent) -> CascadeContribution:
				if(p_event.subject_ID != p_owner_ID or _charge_span < _MINIMUM_CHARGE_SPAN):
					return null
				return CascadeContribution.new(
						_CASCADE_MECHANIC_KEY, 1, CascadeContribution.Kind.Base, Magnitude()),
			Types.Cascade_Trigger.Skill_Resolved)

func OnSkillCast(
		p_owner_ID: int,
		p_target_IDs: Array[int],
		p_skill_name: String,
		_p_caster_attributes: Dictionary[Types.Attribute, int],
		p_resolver: BattleResolver) -> TraitSkillResult:
	_charge_span = 0
	if(CHARGE_SKILL_NAME == p_skill_name and not p_target_IDs.is_empty()):
		var turn_positions: TurnPositions = p_resolver.GetTurnPositions()
		var owner_section: int = turn_positions.GetSectionIndex(p_owner_ID)
		var target_section: int = turn_positions.GetSectionIndex(p_target_IDs[0])
		if(owner_section >= 0 and target_section >= 0):
			var span: int = absi(owner_section - target_section) + 1
			if(_MINIMUM_CHARGE_SPAN <= span):
				_charge_span = span
	return TraitSkillResult.new()

func SuppressesOwnCriticalHit(_p_owner_ID: int, p_skill_name: String) -> bool:
	return CHARGE_SKILL_NAME == p_skill_name
