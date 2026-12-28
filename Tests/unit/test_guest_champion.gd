extends GutTest

const TestFactory = preload("res://Tests/unit/helpers/test_factory.gd")


func _Character(p_role: Types.Role, p_instance_ID: int) -> Character:
	var character: Character = TestFactory.make_character()
	character._role = p_role
	character._instance_ID = p_instance_ID
	return character


func test_guests_take_the_lowest_free_slots() -> void:
	var champion: Character = _Character(Types.Role.Plague_Doctor, 0)
	var chosen: Dictionary[int, Character] = {0: champion}
	var guest: Character = _Character(Types.Role.Bar_Brawler, -1)
	var taken: Array[int] = PreBattleMenu.PlaceGuests(chosen, [guest], PreBattleMenu.NR_OF_CHARACTERS_IN_BATTLE)
	assert_eq(taken, [1] as Array[int])
	assert_eq(chosen[0], champion, "A guest should not displace a chosen champion.")
	assert_eq(chosen[1], guest)


func test_a_guest_blocks_a_roster_champion_of_its_role() -> void:
	var chosen: Dictionary[int, Character] = {}
	PreBattleMenu.PlaceGuests(chosen, [_Character(Types.Role.Bar_Brawler, -1)], PreBattleMenu.NR_OF_CHARACTERS_IN_BATTLE)
	assert_true(PreBattleMenu.RoleAlreadyChosen(chosen, _Character(Types.Role.Bar_Brawler, 4)))


func test_only_roster_champions_are_player_controlled() -> void:
	var characters: Dictionary[int, Character] = {
		0: _Character(Types.Role.Plague_Doctor, 0),
		1: _Character(Types.Role.Bar_Brawler, -1),
		3: _Character(Types.Role.Thief, -1),
	}
	var sides: CombatSides = CombatSides.new([0, 1], [3])
	assert_true(sides.IsPlayerControlled(0, characters))
	assert_false(sides.IsPlayerControlled(1, characters), "A guest acts on its own.")
	assert_false(sides.IsPlayerControlled(3, characters))
	assert_false(characters[1].IsInRoster(), "Roster write-back must skip a guest.")


## A guest's turn walks the whole targeting order the way an opponent's does; its single-enemy
## skill must land on the opponent side even when an ally outranks every opponent.
func test_a_guest_turn_targets_an_opponent() -> void:
	var characters: Dictionary[int, Character] = {
		0: _Character(Types.Role.Plague_Doctor, 0),
		1: _Character(Types.Role.Bar_Brawler, -1),
		3: _Character(Types.Role.Thief, -1),
	}
	characters[0]._attributes[Types.Attribute.Health] = 9999
	for id: int in characters:
		characters[id]._current_health = 100
	var resolver: BattleResolver = TestFactory.make_resolver(characters, CombatSides.new([0, 1], [3]))
	var order: Array[int] = characters.keys()
	order.sort_custom(func(a: int, b: int) -> bool:
		return Skills.TargetingPriority(characters[a]) > Skills.TargetingPriority(characters[b]))
	var first_targets: Array[int] = []
	for id in order:
		first_targets = resolver.FindSkillTargets(id, 1, Types.Skill_Target.Single_Enemy)
		if(not first_targets.is_empty()):
			break
	assert_eq(order[0], 0, "Sanity check: the ally should lead the targeting order.")
	assert_eq(first_targets, [3] as Array[int])


func test_the_last_team_returns_without_released_champions_or_the_roles_of_guests() -> void:
	var collection: Array[Character] = [
		_Character(Types.Role.Thief, 3), _Character(Types.Role.Bar_Brawler, 5), _Character(Types.Role.Lancer, 8)]
	var chosen: Dictionary[int, Character] = {0: _Character(Types.Role.Bar_Brawler, -1)}
	assert_eq(PreBattleMenu.RestorableTeam([8, 4, 5, 3], collection, chosen), [2, 0] as Array[int])
	assert_eq(chosen.size(), 1, "Working out the team should not change it.")


func test_the_last_team_survives_a_save_without_its_guests() -> void:
	var progress: ProgressHandler = autofree(ProgressHandler.new())
	progress.SetLastTeam([
		_Character(Types.Role.Lancer, 8), _Character(Types.Role.Bar_Brawler, -1), _Character(Types.Role.Thief, 3)])
	var restored: ProgressHandler = autofree(ProgressHandler.new())
	restored.Deserialize(JSON.parse_string(JSON.stringify(progress.Serialize())))
	assert_eq(restored.GetLastTeam(), [8, 3] as Array[int])


func test_the_team_moves_up_when_a_champion_leaves() -> void:
	var first: Character = _Character(Types.Role.Thief, 3)
	var second: Character = _Character(Types.Role.Lancer, 8)
	var third: Character = _Character(Types.Role.Diviner, 9)
	var team: Dictionary[int, Character] = PreBattleMenu.TeamWithout({0: first, 1: second, 2: third}, 0)
	assert_eq(team.keys(), [0, 1])
	assert_eq(team.values(), [second, third], "The battle order should match the places on screen.")
