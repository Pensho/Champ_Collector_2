class_name StealBuffEffect extends SkillEffect

## Steals count buffs from each of the effect's target group and re-applies them to a
## single recipient rolled once from the "to" group.

@export var count: int = 1
@export var to: Types.Skill_Target = Types.Skill_Target.Self
## -1 keeps each stolen buff's own remaining duration.
@export var duration_override: int = -1
@export var duration_bonus: int = 0

func Resolve(p_context: SkillCastContext) -> void:
	var resolver: BattleResolver = p_context.resolver
	var status_resolver: StatusEffectResolver = resolver.GetStatusResolver()
	var recipients: Array[int] = p_context.TargetsForGroup(to)
	if(recipients.is_empty()):
		return
	var recipient_ID: int = recipients[resolver.GetRandom().randi_range(0, recipients.size() - 1)]
	for target_ID in _StealTargets(p_context):
		for i in count:
			status_resolver.StealBuff(target_ID, recipient_ID, duration_override, duration_bonus)

## Includes the cast's own targets that an earlier effect of the skill killed.
func _StealTargets(p_context: SkillCastContext) -> Array[int]:
	var targets: Array[int] = p_context.TargetsFor(self)
	if(Types.Skill_Target.Skill_Default == target and not p_context.is_zone_trigger):
		var characters: Dictionary[int, Character] = p_context.resolver.GetCharacters()
		for target_ID in p_context.target_IDs:
			if(characters.has(target_ID) and characters[target_ID]._current_health <= 0):
				targets.append(target_ID)
	return targets
