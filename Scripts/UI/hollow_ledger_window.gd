class_name HollowLedgerWindow extends Control

const BONE_TIER: FortuneFavorTier = preload("res://Data/Recruitment/Bone_Tier.tres")
const BRASS_TIER: FortuneFavorTier = preload("res://Data/Recruitment/Brass_Tier.tres")
const PARCHMENT_TIER: FortuneFavorTier = preload("res://Data/Recruitment/Parchment_Tier.tres")

const NATURE_PRESETS: Array[AttributeWeightPreset] = [
	preload("res://Data/Attribute_Weights/Arcane.tres"),
	preload("res://Data/Attribute_Weights/Calculating.tres"),
	preload("res://Data/Attribute_Weights/Conjurer.tres"),
	preload("res://Data/Attribute_Weights/Dexterous.tres"),
	preload("res://Data/Attribute_Weights/Fierce.tres"),
	preload("res://Data/Attribute_Weights/Gluttonous.tres"),
	preload("res://Data/Attribute_Weights/Learned.tres"),
	preload("res://Data/Attribute_Weights/Marksman.tres"),
	preload("res://Data/Attribute_Weights/Reckless.tres"),
	preload("res://Data/Attribute_Weights/Resilient.tres"),
	preload("res://Data/Attribute_Weights/Sturdy.tres"),
]

@export var _tier_list: VBoxContainer
@export var _background: ColorRect
@export var _nature_option_button: OptionButton
@export var _nature_attribute_list: VBoxContainer
@export var _glossary_list: VBoxContainer
@export var _pity_row_bone: Label
@export var _pity_row_brass: Label
@export var _pity_row_parchment: Label

func GetSize() -> Vector2:
	return Vector2(_background.get_rect().size.x, _background.get_rect().size.y)

func Init() -> void:
	for child in _tier_list.get_children():
		child.queue_free()

	for tier in [BONE_TIER, BRASS_TIER, PARCHMENT_TIER]:
		_tier_list.add_child(BuildTierSection(tier))

	_nature_option_button.clear()
	for preset in NATURE_PRESETS:
		_nature_option_button.add_item(preset._name)

	BuildNatureList(NATURE_PRESETS[0])
	BuildGlossary()
	RefreshPity()

func BuildTierSection(p_tier: FortuneFavorTier) -> VBoxContainer:
	var section: VBoxContainer = VBoxContainer.new()

	var champion_chance: float = (
			(1.0 - pow(1.0 - RecruitmentManager.CHAMPION_CHANCE_PER_REWARD, p_tier.reward_count)) * 100.0)

	var header: Label = Label.new()
	header.text = tr("{tier} Fortune's Favor - {chance}%").format(
			{"tier": FortuneFavorTier.TierName(p_tier.tier_type), "chance": Types.DecimalText(champion_chance)})
	header.add_theme_font_size_override("font_size", 18)
	section.add_child(header)

	var grouped: Dictionary[Types.Rarity, Array] = RecruitmentManager.GroupByRarity(p_tier.RecruitableChampions())
	var rarity_rates: Dictionary[Types.Rarity, float] = LootManager.GetRarityRates(grouped)
	for rarity in rarity_rates.keys():
		var row: Label = Label.new()
		row.text = "    " + tr("{rarity}: {chance}%").format(
				{"rarity": Types.RarityName(rarity), "chance": Types.DecimalText(rarity_rates[rarity])})
		row.add_theme_color_override("font_color", RarityColors.TEXT[rarity])
		section.add_child(row)

	return section

func RefreshPity() -> void:
	var owned_names: Dictionary = main.GetInstance()._character_collection.GetOwnedChampionNames()
	var pity_rows: Dictionary[FortuneFavorTier.TierType, Label] = {
		FortuneFavorTier.TierType.BONE: _pity_row_bone,
		FortuneFavorTier.TierType.BRASS: _pity_row_brass,
		FortuneFavorTier.TierType.PARCHMENT: _pity_row_parchment,
	}

	for tier in [BONE_TIER, BRASS_TIER, PARCHMENT_TIER]:
		var counter: int = main.GetInstance()._resources.GetFortunesFavorPity(tier.tier_type)
		var bonus: float = RecruitmentManager.PityBonus(counter)
		var unowned_count: int = RecruitmentManager.UnownedPresets(tier.RecruitableChampions(), owned_names).size()

		pity_rows[tier.tier_type].text = PityRowText(
				FortuneFavorTier.TierName(tier.tier_type), counter, bonus, unowned_count)

static func PityRowText(p_tier_name: String, p_counter: int, p_bonus: float, p_unowned_count: int) -> String:
	if p_unowned_count == 0:
		return Types.tr("{tier} - {count} duplicates in a row (all Champions owned)").format(
				{"tier": p_tier_name, "count": p_counter})
	return Types.tr(
			"{tier} - {count} duplicates in a row, +{bonus}% bonus, {unowned} unowned").format(
					{"tier": p_tier_name, "count": p_counter, "bonus": "%.0f" % (p_bonus * 100.0),
					"unowned": p_unowned_count})

func BuildNatureList(p_preset: AttributeWeightPreset) -> void:
	for child in _nature_attribute_list.get_children():
		child.queue_free()

	var weights: Dictionary = p_preset._weights
	var nonzero_values: Array[int] = []
	for weight in weights.values():
		if weight != 0:
			nonzero_values.append(weight)

	var min_nonzero: int = 0
	var max_nonzero: int = 0
	if not nonzero_values.is_empty():
		min_nonzero = nonzero_values.min()
		max_nonzero = nonzero_values.max()

	var attribute_names: Array = Types.Attribute.keys()
	for attribute_index in weights.keys():
		if attribute_index >= attribute_names.size():
			continue
		var weight: int = weights[attribute_index]
		var descriptor: String = DescribeWeight(weight, min_nonzero, max_nonzero)
		var attribute_name: String = attribute_names[attribute_index]
		var display_name: String = Types.AttributeName(attribute_index)

		var row: HBoxContainer = HBoxContainer.new()

		var name_label: Label = Label.new()
		name_label.text = display_name
		name_label.custom_minimum_size.x = 140
		if KeyWordColors.KEYWORDS.has(attribute_name):
			name_label.add_theme_color_override("font_color", KeyWordColors.KEYWORDS[attribute_name])
		row.add_child(name_label)

		var value_label: Label = Label.new()
		value_label.text = descriptor
		row.add_child(value_label)

		_nature_attribute_list.add_child(row)

static func DescribeWeight(p_weight: int, p_min: int, p_max: int) -> String:
	if p_weight == 0:
		return Types.tr("None", "attribute weight")
	var weight_range: int = p_max - p_min
	if weight_range == 0:
		return Types.tr("Medium", "attribute weight")
	if p_weight <= p_min + int(0.25 * weight_range):
		return Types.tr("Low", "attribute weight")
	if p_weight >= p_max - int(0.25 * weight_range):
		return Types.tr("High", "attribute weight")
	return Types.tr("Medium", "attribute weight")

func BuildGlossary() -> void:
	for child in _glossary_list.get_children():
		child.queue_free()

	var content_pool: ContentPool = GameModeRegistry.Active()
	_glossary_list.add_child(BuildGlossaryHeader(tr("Buffs")))
	for buff_name in Types.Buff_Type.keys():
		var buff_type: Types.Buff_Type = Types.Buff_Type[buff_name]
		if(not content_pool.AllowsBuff(buff_type)):
			continue
		_glossary_list.add_child(BuildGlossaryRow(
				StatusEffectRegistry.BuffData(buff_type), Types.BuffName(buff_type)))

	_glossary_list.add_child(BuildGlossaryHeader(tr("Debuffs")))
	for debuff_name in Types.Debuff_Type.keys():
		var debuff_type: Types.Debuff_Type = Types.Debuff_Type[debuff_name]
		if(not content_pool.AllowsDebuff(debuff_type)):
			continue
		_glossary_list.add_child(BuildGlossaryRow(
				StatusEffectRegistry.DebuffData(debuff_type), Types.DebuffName(debuff_type)))

func BuildGlossaryHeader(p_text: String) -> Label:
	var header: Label = Label.new()
	header.text = p_text
	header.add_theme_font_size_override("font_size", 18)
	return header

func BuildGlossaryRow(p_data: StatusEffectData, p_display_name: String) -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()

	var icon: TextureRect = TextureRect.new()
	icon.texture = p_data.icon
	icon.custom_minimum_size = Vector2(48, 48)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(icon)

	var text_column: VBoxContainer = VBoxContainer.new()
	text_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var name_label: Label = Label.new()
	name_label.text = p_display_name
	if KeyWordColors.KEYWORDS.has(p_data.display_name):
		name_label.add_theme_color_override("font_color", KeyWordColors.KEYWORDS[p_data.display_name])
	text_column.add_child(name_label)

	var description_label: Label = Label.new()
	description_label.text = KeyWordColors.Strip(GlossaryDescription(p_data))
	description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_column.add_child(description_label)

	row.add_child(text_column)
	return row

static func GlossaryDescription(p_data: StatusEffectData) -> String:
	var description: String = Types.tr(p_data.description)
	if 0.0 != p_data.magnitude:
		var no_riders: Dictionary[StringName, Variant] = {}
		var fraction: float = Skills.DisplayedAttributeModifierFraction(p_data, 0.0, no_riders)
		description = description.replace("{percent}", str(roundi(fraction * 100.0))) \
				.replace("{percent_decimal}", Types.DecimalText(fraction * 100.0))
	var parenthetical_token: RegEx = RegEx.create_from_string(
			"\\s*\\([^()]*\\{(value|percent|percent_decimal|attribute_percent|attacker_damage_percent)\\}[^()]*\\)")
	description = parenthetical_token.sub(description, "", true)
	var bare_token: RegEx = RegEx.create_from_string(
			"\\+?\\{(value|percent|percent_decimal|attribute_percent|attacker_damage_percent)\\}"
			+ "(?:[ \\x{00A0}\\x{202F}]?%)?")
	return bare_token.sub(description, Types.tr("a variable amount"), true)

func _on_nature_selected(p_index: int) -> void:
	BuildNatureList(NATURE_PRESETS[p_index])

func _on_close_pressed() -> void:
	self.hide()
