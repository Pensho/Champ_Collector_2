class_name ResourceBar extends Control

@export var _fortunes_favor_UI: FortunesFavorUISlot
@export var _silver_UI: ResourceUISlot
@export var _supplies_UI: ResourceUISlot
@export var _tallies_UI: ResourceUISlot

func _ready() -> void:
	Refresh()
	main.GetInstance()._resources.resources_changed.connect(Refresh)

func Refresh() -> void:
	var resources: ResourceHandler = main.GetInstance()._resources

	_silver_UI.SetText(str(resources._silver))
	_silver_UI.SetTexture(resources.SILVER_COIN_SMALL_TEXTURE)
	_silver_UI.SetToolTip(DropPreview.ResourceTitle(LootManager.LootType.Silver),
			DropPreview.ResourceDescription(LootManager.LootType.Silver))

	_supplies_UI.SetText(str(resources._supplies))
	_supplies_UI.SetTexture(resources.SUPPLIES_SMALL_TEXTURE)
	_supplies_UI.SetToolTip(DropPreview.ResourceTitle(LootManager.LootType.Supplies),
			DropPreview.ResourceDescription(LootManager.LootType.Supplies))

	_tallies_UI.SetText(str(resources.GetTallies()))
	_tallies_UI.SetTexture(resources.TALLY_TEXTURE)
	_tallies_UI.SetToolTip(tr("Tallies"), tr("Earned by releasing champions. Spent at the Tally Board."))

	var total_fortunes_favor: int = (
			resources.GetFortunesFavor(FortuneFavorTier.TierType.BONE)
			+ resources.GetFortunesFavor(FortuneFavorTier.TierType.BRASS)
			+ resources.GetFortunesFavor(FortuneFavorTier.TierType.PARCHMENT))
	var favor_description: String = DropPreview.ResourceDescription(LootManager.LootType.Fortunes_Favor)
	_fortunes_favor_UI.SetMainSlot(
			str(total_fortunes_favor), resources.FORTUNES_FAVOR_BONE_1,
			DropPreview.ResourceTitle(LootManager.LootType.Fortunes_Favor), favor_description)

	_fortunes_favor_UI.SetTierSlot(
			FortuneFavorTier.TierType.BONE,
			str(resources.GetFortunesFavor(FortuneFavorTier.TierType.BONE)),
			resources.FORTUNES_FAVOR_BONE_1,
			_TierTitle(FortuneFavorTier.TierType.BONE), favor_description)
	_fortunes_favor_UI.SetTierSlot(
			FortuneFavorTier.TierType.BRASS,
			str(resources.GetFortunesFavor(FortuneFavorTier.TierType.BRASS)),
			resources.FORTUNES_FAVOR_BRASS_1,
			_TierTitle(FortuneFavorTier.TierType.BRASS), favor_description)
	_fortunes_favor_UI.SetTierSlot(
			FortuneFavorTier.TierType.PARCHMENT,
			str(resources.GetFortunesFavor(FortuneFavorTier.TierType.PARCHMENT)),
			resources.FORTUNES_FAVOR_PARCHMENT_1,
			_TierTitle(FortuneFavorTier.TierType.PARCHMENT), favor_description)

func _TierTitle(p_tier: FortuneFavorTier.TierType) -> String:
	return tr("{tier} Fortune's Favor").format({"tier": FortuneFavorTier.TierName(p_tier)})
