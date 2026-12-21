class_name GraviticRotGraft extends GraftEffect

const TURN_BAR_DRAIN_PER_RARITY: Dictionary[Types.Rarity, float] = {
	Types.Rarity.Uncommon: 0.05,
	Types.Rarity.Rare: 0.06,
	Types.Rarity.Epic: 0.07,
	Types.Rarity.Legendary: 0.08,
}

const REAR_PROXIMITY: float = 0.20
const SPEED_DRAWBACK: float = -0.10

var _drain: float = 0.0

func Init(p_rarity: Types.Rarity) -> void:
	super.Init(p_rarity)
	_drain = TURN_BAR_DRAIN_PER_RARITY.get(p_rarity, 0.0)
	# Placeholder until Gravitic Rot has its own turn bar art.
	_turn_bar_reach = TurnBarReach.new(REAR_PROXIMITY, load(
			"res://Assets/Champ_Collector/Icons/Abilities/Passives/Plan_Trait/Plan_Trait_Turnbar_Texture_2.jpg"))
	_title = "Gravitic Rot"
	_body = ("At the start of its turn, every enemy within {proximity}% behind on the turn bar loses "
			+ "{drain}% turn bar. Losing {speed}% [keyword]Speed[/keyword].")
	_body_values = {"proximity": roundi(REAR_PROXIMITY * 100), "drain": roundi(_drain * 100),
			"speed": roundi(-SPEED_DRAWBACK * 100)}
	_execution_steps[Types.Combat_Event.Start_Turn] = Callable(self, "StartOfTurn")

func StartOfTurn(p_owner_ID: int, p_resolver: BattleResolver) -> void:
	var behind: Array[int] = p_resolver.GetTurnPositions().GetCharactersBehindBy(
			p_owner_ID, REAR_PROXIMITY)
	for id in behind:
		var targets: Array[int] = p_resolver.FindSkillTargets(
				id, p_owner_ID, Types.Skill_Target.Single_Enemy)
		if(targets.has(id)):
			p_resolver.BumpTurnBar(id, -_drain, p_owner_ID)

func _Drawback() -> Dictionary[Types.Attribute, float]:
	return {Types.Attribute.Speed: SPEED_DRAWBACK}
