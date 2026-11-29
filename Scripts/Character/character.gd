class_name Character extends RefCounted

# Preset Data
var _name: String = ""
var _texture: String = ""
var _headshot_region: Rect2 = Rect2(0.0, 0.0, 1.0, 1.0)
var _normal_map: String = ""
@warning_ignore_start("unused_private_class_variable")
var _hurt_cue: SoundCue = null
var _death_cue: SoundCue = null
var _vocal_pitch: float = 1.0
@warning_ignore_restore("unused_private_class_variable")

var _rarity: Types.Rarity
var _faction: Types.Faction
var _role: Types.Role

var _instance_ID : int = 0
@warning_ignore_start("unused_private_class_variable")
var _experience : int = 0
var _level: int = 1
@warning_ignore_restore("unused_private_class_variable")

var _skills: Array[Skill] = []

var _attributes: Dictionary[Types.Attribute, int] = {
	Types.Attribute.Health: 0,
	Types.Attribute.Speed: 0,
	Types.Attribute.Attack: 0,
	Types.Attribute.Defence: 0,
	Types.Attribute.Accuracy: 0,
	Types.Attribute.Resistance: 0,
	Types.Attribute.Mysticism: 0,
	Types.Attribute.Knowledge: 0,
	Types.Attribute.CritChance: 0,
	Types.Attribute.CritDamage: 0,
}

var _renown: Dictionary[Types.Attribute, int] = {}

# Dictionary of [Slot type, item instance ID]
var _held_items: Dictionary[Types.Slot, int]

var _current_health: int = 0
var _attributes_weights: AttributeWeightPreset

var _trait: CharacterTrait

## The effect this character offers to a Symbiote that grafts onto it (enemies only).
var _graft_effect: GraftEffect = null

var _phase_two_skills: Array[Skill] = []
var _phase_two_trait: CharacterTrait = null
var _phase_two_text: String = ""
var _in_phase_two: bool = false

## The effect this character has received by grafting onto something else (Symbiotes only).
var _graft: GraftEffect = null
var _graft_UID: String = ""

@warning_ignore_start("unused_private_class_variable")
var _active_buffs: Array[StatusEffects.Buff] = []
var _active_debuffs: Array[StatusEffects.Debuff] = []
@warning_ignore_restore("unused_private_class_variable")

var _preset_path: String = ""

func InstantiateNew(p_preset: CharacterPreset, p_instance_ID: int) -> void:
	_instance_ID = p_instance_ID
	_preset_path = p_preset._preset_path
	
	_name = p_preset._name
	_texture = p_preset._texture
	_headshot_region = p_preset._headshot_region
	_normal_map = p_preset._normal_map
	_hurt_cue = p_preset._hurt_cue
	_death_cue = p_preset._death_cue
	_vocal_pitch = p_preset._vocal_pitch
	_rarity = p_preset._rarity
	_faction = p_preset._faction
	_role = p_preset._role
	_graft_effect = p_preset._graft_effect
	# Deep-duplicate each skill so every Character owns its own Skill instances.
	# Sharing the preset's skills by reference leaks mutable state (cooldown_left)
	# between enemies of the same variant and across battles in the same session.
	_skills = []
	for skill: Skill in p_preset._skills:
		_skills.append(skill.duplicate(true))
	if(!p_preset._attribute_weight_types_available.is_empty()):
		var weight_index: int = randi_range(0, p_preset._attribute_weight_types_available.size() - 1)
		_attributes_weights = p_preset._attribute_weight_types_available[weight_index].duplicate(true)
	
	_attributes[Types.Attribute.Health] = p_preset._health
	_attributes[Types.Attribute.Speed] = p_preset._speed
	_attributes[Types.Attribute.Attack] = p_preset._attack
	_attributes[Types.Attribute.Defence] = p_preset._defence
	_attributes[Types.Attribute.Accuracy] = p_preset._accuracy
	_attributes[Types.Attribute.Resistance] = p_preset._resistance
	_attributes[Types.Attribute.Mysticism] = p_preset._mysticism
	_attributes[Types.Attribute.Knowledge] = p_preset._knowledge
	_attributes[Types.Attribute.CritChance] = p_preset._critical_chance
	_attributes[Types.Attribute.CritDamage] = p_preset._critical_damage

	_current_health = GetTotalAttribute(Types.Attribute.Health) * Game_Balance.ATTRIBUTE_HEALTH_MULTIPLIER
	
	if(null != p_preset._trait):
		_trait = p_preset._trait.duplicate(true)
		_trait.Init(_rarity)

	_phase_two_skills = []
	for skill: Skill in p_preset._phase_two_skills:
		_phase_two_skills.append(skill.duplicate(true))
	_phase_two_trait = p_preset._phase_two_trait
	_phase_two_text = p_preset._phase_two_text

## False for opponents and guest champions, which are built with instance ID -1.
func IsInRoster() -> bool:
	return _instance_ID >= 0

func HasPhaseTwo() -> bool:
	return not _phase_two_skills.is_empty() or null != _phase_two_trait

## Swaps in the phase 2 kit. A phase 2 skill sharing a name with a current skill keeps that
## skill's cooldown. Returns whether the trait was replaced.
func EnterPhaseTwo() -> bool:
	_in_phase_two = true
	if(not _phase_two_skills.is_empty()):
		var cooldowns: Dictionary[String, int] = {}
		for skill: Skill in _skills:
			cooldowns[skill.name] = skill.cooldown_left
		for skill: Skill in _phase_two_skills:
			skill.cooldown_left = cooldowns.get(skill.name, skill.cooldown_left)
		_skills = _phase_two_skills
	if(null == _phase_two_trait):
		return false
	_trait = _phase_two_trait.duplicate(true)
	_trait.Init(_rarity)
	return true

func GetEquipmentBonus(p_attribute: Types.Attribute) -> int:
	var bonus_stat: int = 0
	for i: int in _held_items.values():
		var item: Equipment = main.GetInstance()._item_collection._items[i]
		bonus_stat += item._attributes[p_attribute] + item.GetImplicitBonus(p_attribute)
	return bonus_stat

## This character's own trait, if any, followed by every equipped item's Relic effect —
## every source a combat hook can fire from (Concept_Document.md 3.3.1). This is also the
## precedence order a first-opinion-wins helper (e.g. Skills.AppliedStatusValue) resolves by:
## the trait outranks any Relic, and Relics are ranked by equip-slot dictionary order.
func HookSources() -> Array[CharacterTrait]:
	var sources: Array[CharacterTrait] = []
	if(null != _trait):
		sources.append(_trait)
	for equipment_ID: int in _held_items.values():
		var relic_effect: RelicEffect = main.GetInstance()._item_collection._items[equipment_ID]._relic_effect
		if(null != relic_effect):
			sources.append(relic_effect)
	return sources

func GetBaseAttributes() -> Dictionary[Types.Attribute, int]:
	var attributes: Dictionary[Types.Attribute, int] = _attributes.duplicate(true)
	for attribute: Types.Attribute in _renown.keys():
		attributes[attribute] += GetRenownBonus(attribute, _renown[attribute])
	return attributes

func GetRenownRank() -> int:
	var total: int = 0
	for attribute: Types.Attribute in _renown.keys():
		total += _renown[attribute]
	return total

func GetRenownRankFor(p_attribute: Types.Attribute) -> int:
	return _renown.get(p_attribute, 0)

func GetRenownBonus(p_attribute: Types.Attribute, p_rank: int) -> int:
	return int(_attributes[p_attribute] * p_rank * GetRenownPercentPerRank(p_attribute) / 100.0)

func GetRenownPercentPerRank(p_attribute: Types.Attribute) -> int:
	return (Game_Balance.RENOWN_SPEED_BONUS_PERCENT
			if Types.Attribute.Speed == p_attribute
			else Game_Balance.RENOWN_ATTRIBUTE_BONUS_PERCENT)

func GetRenownPercentBonus(p_attribute: Types.Attribute) -> int:
	return GetRenownRankFor(p_attribute) * GetRenownPercentPerRank(p_attribute)

func CanGainRenown() -> bool:
	return GetRenownRank() < Game_Balance.RENOWN_MAX_RANK

func AddRenown(p_attribute: Types.Attribute) -> void:
	if(not Game_Balance.RENOWN_ATTRIBUTES.has(p_attribute)):
		return
	if(not CanGainRenown()):
		return
	_renown[p_attribute] = _renown.get(p_attribute, 0) + 1

func ApplyEquipmentBonuses(p_attributes: Dictionary[Types.Attribute, int]) -> void:
	for attribute in p_attributes.keys():
		p_attributes[attribute] += GetEquipmentBonus(attribute)

func ApplyTraitAttributeBonus(p_attributes: Dictionary[Types.Attribute, int]) -> void:
	var sources: Array[CharacterTrait] = HookSources()
	for attribute in p_attributes.keys():
		var base_value: int = p_attributes[attribute]
		for source: CharacterTrait in sources:
			p_attributes[attribute] += source.GetAttributeDelta(attribute, base_value)

func GetTotalAttributes() -> Dictionary[Types.Attribute, int]:
	var attributes: Dictionary[Types.Attribute, int] = GetBaseAttributes()
	ApplyEquipmentBonuses(attributes)
	ApplyTraitAttributeBonus(attributes)
	return attributes

func GetTotalAttribute(p_attribute: Types.Attribute) -> int:
	return GetTotalAttributes()[p_attribute]

func ApplyGraft(p_graft_effect: GraftEffect) -> void:
	_graft = p_graft_effect.duplicate(true)
	_graft.Init(_rarity)
	_trait = _graft
	_graft_UID = p_graft_effect.resource_path

func EquipItem(p_equipment_ID: int) -> void:
	if(not _held_items.has(main.GetInstance()._item_collection._items[p_equipment_ID]._slot)):
		_held_items[main.GetInstance()._item_collection._items[p_equipment_ID]._slot] = p_equipment_ID
	else:
		print(_name + " already has equipment for ", main.GetInstance()._item_collection._items[p_equipment_ID]._slot)

func UnequipItem(p_slot: Types.Slot) -> void:
	_held_items.erase(p_slot)
