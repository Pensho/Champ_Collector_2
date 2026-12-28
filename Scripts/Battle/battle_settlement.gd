## Settles a finished battle: rolls a victory's rewards and resets the fielded team.
class_name BattleSettlement

static func RollVictoryRewards(
		p_loot_table: LootTable, p_difficulty: int, p_team: Array[Character], p_context: ContextContainer) -> void:
	var gauntlet_run: GauntletRun = GauntletRun.Of(p_context)
	var budget_scale: float = gauntlet_run.BudgetScale() if gauntlet_run != null else 1.0
	p_loot_table._budget = int(LootManager.CalculateBudget(p_difficulty) * budget_scale)
	LootManager.DistributeRewards(p_loot_table, p_difficulty, p_team)
	# An adventure's gear waits in its haul, added by the post-battle menu.
	if p_context._adventure_state == null:
		for equipment in p_loot_table._drop_result._equipment:
			main.GetInstance()._item_collection.AddPreset(equipment)

## Clears the team's battle state and restores full Health. A gauntlet records the Health each
## champion carries on and holds the experience until its last fight.
static func ResetTeam(
		p_team: Array[Character], p_is_victory: bool, p_experience: int, p_context: ContextContainer) -> void:
	var gauntlet_run: GauntletRun = GauntletRun.Of(p_context)
	var gains: Dictionary[Character, ExperienceGain] = {}
	for character: Character in p_team:
		character._active_buffs.clear()
		character._active_debuffs.clear()
		for skill in character._skills:
			skill.cooldown_left = 0
		if gauntlet_run != null:
			gauntlet_run.RecordHealth(character)
		elif p_is_victory and character.IsInRoster():
			gains[character] = ExperienceGain.Grant(character, p_experience)
		character._current_health = (character.GetTotalAttribute(Types.Attribute.Health) *
			Game_Balance.ATTRIBUTE_HEALTH_MULTIPLIER)
	p_context._arguments[ExperienceGain.ARGUMENT_KEY] = gains
