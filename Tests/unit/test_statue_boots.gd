extends GutTest

const STATUE_BOOTS = preload("res://Data/Character_Enemy_Variants/Statue_Boots.tres")

# Battle.SelectEnemySkillID reverse-iterates the skill list for the first entry off
# cooldown and falls back to index 0, so the statue only alternates correctly while the
# cooldown-gated skill sits last and an uncooled basic sits first.
func test_variant_skill_order_drives_the_alternation() -> void:
	var skills: Array[Skill] = STATUE_BOOTS._skills
	assert_eq(skills.size(), 2, "The statue should carry exactly the basic and the tempo skill")
	assert_eq(skills[0].cooldown, 0, "Index 0 is the fallback and must never be on cooldown")
	assert_gt(skills[-1].cooldown, 0, "The cooldown-gated skill must sort last to be preferred")
