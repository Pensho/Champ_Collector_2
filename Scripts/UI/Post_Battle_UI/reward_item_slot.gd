class_name RewardItemSlotUI extends Control

const FORTUNES_FAVOR_ICONS: Dictionary[FortuneFavorTier.TierType, Texture2D] = {
	FortuneFavorTier.TierType.BONE: ResourceHandler.FORTUNES_FAVOR_BONE_1,
	FortuneFavorTier.TierType.BRASS: ResourceHandler.FORTUNES_FAVOR_BRASS_1,
	FortuneFavorTier.TierType.PARCHMENT: ResourceHandler.FORTUNES_FAVOR_PARCHMENT_1,
}

@export var _rarity_frame: RarityFrame
@export var _label_count: Label
@export var _tooltip: ToolTip

func SetTexture(p_texture: Texture) -> void:
	_rarity_frame.SetPicture(p_texture)

func SetRarity(p_rarity: Types.Rarity) -> void:
	_rarity_frame.SetRarity(p_rarity)

func ClearRarity() -> void:
	_rarity_frame.ClearRarity()

func SetCount(p_text: String) -> void:
	_label_count.visible = not p_text.is_empty()
	_label_count.text = p_text

func SetToolTip(p_title: String, p_description: String) -> void:
	_tooltip.title_text = p_title
	_tooltip.description_text = p_description

func SetItemToolTip(p_title: String, p_item_text: ItemText) -> void:
	_tooltip.SetItemText(p_title, p_item_text)

func ShowEquipment(p_equipment: EquipmentPreset) -> void:
	SetTexture(TextureCache.Get(p_equipment._texture_path))
	SetRarity(p_equipment._rarity)
	SetCount("")
	SetItemToolTip(
			tr("{item} ({rarity})").format(
					{"item": tr(p_equipment._name), "rarity": Types.RarityName(p_equipment._rarity)}),
			ItemText.ForPreset(p_equipment, p_equipment._item_type, p_equipment._rarity, p_equipment._attributes))

func ShowReagent(p_reagent_key: String, p_count: int) -> void:
	var reagent: ReagentData = ReagentRegistry.Get(p_reagent_key)
	SetTexture(reagent.icon)
	SetRarity(reagent.rarity)
	SetCount(str(p_count))
	SetToolTip(reagent.display_name, reagent.description)

func ShowFortunesFavor(p_tier: FortuneFavorTier.TierType, p_count: int) -> void:
	SetTexture(FORTUNES_FAVOR_ICONS[p_tier])
	ClearRarity()
	SetCount(str(p_count))
	SetToolTip(FortuneFavorTier.TierName(p_tier), tr("Used to recruit new champions."))
