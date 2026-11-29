extends GutTest

# Plays the two tutorial fights turn by turn through BattleResolver with the real presets,
# so retuning their numbers cannot silently break the lesson each fight teaches.

const TestFactory = preload("res://Tests/unit/helpers/test_factory.gd")
const PLAGUE_DOCTOR: CharacterPreset = preload("res://Data/Character_Player_Variants/Plague_Doctor.tres")
const MATRON_FIGHT: Context_Battle = preload("res://Data/Tutorial/Battle_Tutorial_Sporeback_Matron.tres")
const HOUND_FIGHT: Context_Battle = preload("res://Data/Tutorial/Battle_Tutorial_Spore_Hounds.tres")

const SEPTIC_LANCE: int = 0
const OUTBREAK: int = 1
const MIASMA: int = 2
const MEND: int = 1
const PLAGUE_DOCTOR_ID: int = 0
const BRAWLER_ID: int = 1
const FIRST_OPPONENT_ID: int = 3
const OPPONENT_LEVEL: int = 1
const SEEDS: int = 20
const MAX_TURNS: int = 40

const MATRON_EARLIEST_DEATH_TURN: int = 4
const MATRON_LATEST_DEATH_TURN: int = 6
const HOUND_FIGHT_MAX_ROUNDS: int = 4

var _characters: Dictionary[int, Character]
var _sides: CombatSides
var _resolver: BattleResolver
var _turn_bar: Dictionary[int, float]
var _log: Array[String]


func _Setup(p_champions: Array[Character], p_opponents: Array[CharacterPreset], p_seed: int) -> void:
	_characters = {}
	_log = []
	var player_IDs: Array[int] = []
	for i in p_champions.size():
		_characters[i] = p_champions[i]
		player_IDs.append(i)
	var opponent_IDs: Array[int] = []
	for i in p_opponents.size():
		var opponent: Character = Character.new()
		opponent.InstantiateNew(p_opponents[i], -1)
		LevelSystem.SetOpponentLevel(opponent, OPPONENT_LEVEL)
		opponent._current_health = (opponent.GetTotalAttribute(Types.Attribute.Health)
				* Game_Balance.ATTRIBUTE_HEALTH_MULTIPLIER)
		_characters[FIRST_OPPONENT_ID + i] = opponent
		opponent_IDs.append(FIRST_OPPONENT_ID + i)
	_sides = CombatSides.new(player_IDs, opponent_IDs)
	var positions: TestFactory.FakeTurnPositions = TestFactory.FakeTurnPositions.new()
	positions.characters_in_zones = true
	_resolver = TestFactory.make_resolver(_characters, _sides, positions, p_seed)
	_turn_bar = {}
	for id: int in _characters:
		_turn_bar[id] = 0.0
		for source: CharacterTrait in _characters[id].HookSources():
			source.ResetForBattle()
		for active_trait: CharacterTrait in Skills.ActiveHooks(_characters[id], Types.Combat_Event.Start_Combat):
			active_trait.StartOfBattle(id, _resolver)


func _Champion(p_preset: CharacterPreset) -> Character:
	var champion: Character = Character.new()
	champion.InstantiateNew(p_preset, -1)
	return champion


func _IsAlive(p_ID: int) -> bool:
	return _characters[p_ID]._current_health > 0


func _MaxHealth(p_ID: int) -> int:
	return _resolver.GetMaxHealth(p_ID)


## The next living character to act: whoever fills the turn bar first at its current Speed.
func _NextActor() -> int:
	var next_ID: int = -1
	var best_time: float = INF
	for id: int in _characters:
		if(not _IsAlive(id)):
			continue
		var speed: float = maxf(1.0, _resolver.GetEffectiveAttributes(id)[Types.Attribute.Speed])
		var time: float = (1.0 - _turn_bar[id]) / speed
		if(time < best_time):
			best_time = time
			next_ID = id
	for id: int in _characters:
		if(_IsAlive(id)):
			_turn_bar[id] += best_time * maxf(1.0, _resolver.GetEffectiveAttributes(id)[Types.Attribute.Speed])
	_turn_bar[next_ID] = 0.0
	return next_ID


## Mirrors battle.gd's opponent AI: the highest-slot skill off cooldown, aimed at the first
## character in targeting-priority order that the skill can legally target.
func _AutomaticTurn(p_caster_ID: int) -> int:
	var skills: Array[Skill] = _characters[p_caster_ID]._skills
	var skill_ID: int = 0
	for i in range(skills.size() - 1, -1, -1):
		if(skills[i].cooldown_left <= 0):
			skill_ID = i
			break
	var order: Array[int] = _characters.keys()
	order.sort_custom(func(a: int, b: int) -> bool:
		return Skills.TargetingPriority(_characters[a]) > Skills.TargetingPriority(_characters[b]))
	for id in order:
		if(not _IsAlive(id)):
			continue
		var targets: Array[int] = _resolver.FindSkillTargets(id, p_caster_ID, skills[skill_ID].target)
		if(targets.is_empty()):
			continue
		_Resolve(p_caster_ID, targets, skill_ID)
		return skill_ID
	return -1


func _FirstLivingOpponent() -> int:
	var alive: Array[int] = _sides.enemy.AliveMembers(_characters)
	return -1 if alive.is_empty() else alive.min()


func _Resolve(p_caster_ID: int, p_targets: Array[int], p_skill_ID: int) -> void:
	_resolver.ResolveSkill(p_caster_ID, p_targets, p_skill_ID)
	_log.append("%s uses %s on %s | %s" % [
		_characters[p_caster_ID]._name, _characters[p_caster_ID]._skills[p_skill_ID].name, p_targets, _HealthLine()])


func _HealthLine() -> String:
	var parts: Array[String] = []
	for id: int in _characters:
		parts.append("%d:%d/%d" % [id, _characters[id]._current_health, _MaxHealth(id)])
	return " ".join(parts)


func _HasDebuff(p_ID: int, p_type: Types.Debuff_Type) -> bool:
	return _characters[p_ID]._active_debuffs.any(
			func(debuff: StatusEffects.Debuff) -> bool: return debuff.type == p_type)


## Plays the zone fight: Outbreak, then Miasma, then Septic Lance until the Matron falls.
func _PlayMatronFight(p_seed: int) -> Dictionary:
	_Setup([_Champion(PLAGUE_DOCTOR)], MATRON_FIGHT._enemies_wave_1, p_seed)
	var matron_ID: int = FIRST_OPPONENT_ID
	var report: Dictionary = {
		"plague_doctor_turns": 0, "mend_turns": [], "blighted_alive_after_miasma": false,
		"death_turn": -1, "lowest_plague_doctor_health": _MaxHealth(PLAGUE_DOCTOR_ID)}
	var matron_turns: int = 0
	for turn in MAX_TURNS:
		var actor: int = _NextActor()
		_resolver.BeginTurn(actor)
		if(_IsAlive(actor)):
			if(actor == PLAGUE_DOCTOR_ID):
				report["plague_doctor_turns"] += 1
				match report["plague_doctor_turns"]:
					1:
						_Resolve(actor, [matron_ID], OUTBREAK)
					2:
						_resolver.SetPendingZoneSection(0)
						_Resolve(actor, [], MIASMA)
						report["blighted_alive_after_miasma"] = (
								_IsAlive(matron_ID) and _HasDebuff(matron_ID, Types.Debuff_Type.Blight))
					_:
						_Resolve(actor, [matron_ID], SEPTIC_LANCE)
			else:
				matron_turns += 1
				if(_AutomaticTurn(actor) == MEND):
					report["mend_turns"].append(matron_turns)
		report["lowest_plague_doctor_health"] = mini(
				report["lowest_plague_doctor_health"], _characters[PLAGUE_DOCTOR_ID]._current_health)
		if(not _IsAlive(matron_ID)):
			report["death_turn"] = report["plague_doctor_turns"]
			break
	return report


## Plays the targeting fight: the Plague Doctor uses Septic Lance, the guest acts on its own.
func _PlayHoundFight(p_seed: int) -> Dictionary:
	_Setup([_Champion(PLAGUE_DOCTOR), _Champion(HOUND_FIGHT._guest_champions[0])],
			HOUND_FIGHT._enemies_wave_1, p_seed)
	var report: Dictionary = {"rounds": 0.0, "plague_doctor_hit": false, "brawler_alive": true, "won": false}
	var champion_turns: int = 0
	for turn in MAX_TURNS:
		var actor: int = _NextActor()
		var plague_doctor_health: int = _characters[PLAGUE_DOCTOR_ID]._current_health
		_resolver.BeginTurn(actor)
		if(_IsAlive(actor)):
			if(actor == PLAGUE_DOCTOR_ID):
				champion_turns += 1
				_Resolve(actor, [_FirstLivingOpponent()], SEPTIC_LANCE)
			else:
				if(actor == BRAWLER_ID):
					champion_turns += 1
				_AutomaticTurn(actor)
		if(_characters[PLAGUE_DOCTOR_ID]._current_health < plague_doctor_health):
			report["plague_doctor_hit"] = true
		report["brawler_alive"] = report["brawler_alive"] and _IsAlive(BRAWLER_ID)
		if(_FirstLivingOpponent() == -1 or not _IsAlive(BRAWLER_ID)):
			break
	report["won"] = _FirstLivingOpponent() == -1
	report["rounds"] = champion_turns / 2.0
	return report


func test_matron_fight_follows_the_zone_lesson() -> void:
	for fight_seed in SEEDS:
		var report: Dictionary = _PlayMatronFight(fight_seed)
		var context: String = "seed %d:\n%s" % [fight_seed, "\n".join(_log)]
		assert_eq(report["mend_turns"], [1], "The Matron should Mend on her first turn only. " + context)
		assert_true(report["blighted_alive_after_miasma"],
			"The Matron should be alive and Blighted after Miasma. " + context)
		assert_between(report["death_turn"], MATRON_EARLIEST_DEATH_TURN, MATRON_LATEST_DEATH_TURN,
			"The Matron should fall a few turns after Miasma. " + context)
		assert_gt(report["lowest_plague_doctor_health"], _MaxHealth(PLAGUE_DOCTOR_ID) / 2,
			"The Matron should never threaten the Plague Doctor. " + context)


func test_hound_fight_shows_the_brawler_drawing_every_attack() -> void:
	for fight_seed in SEEDS:
		var report: Dictionary = _PlayHoundFight(fight_seed)
		var context: String = "seed %d:\n%s" % [fight_seed, "\n".join(_log)]
		assert_true(report["won"], "The champions should win. " + context)
		assert_false(report["plague_doctor_hit"], "The Hounds should only attack the Brawler. " + context)
		assert_true(report["brawler_alive"], "The Brawler should survive. " + context)
		assert_lte(report["rounds"], float(HOUND_FIGHT_MAX_ROUNDS), "The fight should end at Fodder length. " + context)
