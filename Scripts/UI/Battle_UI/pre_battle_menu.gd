class_name PreBattleMenu extends Control

enum Part
{
	Opponents,
	Team,
}

## The adventure map, kept in the context's arguments so that every return to this screen shows it.
const MAP_PICTURE_KEY: String = "Map_Picture"
const MENU_ITEM_SLOT = preload("res://Scenes/ui/Menu_Item_Slot_Small.tscn")
const DROP_PREVIEW_SLOT_SCENE = preload("res://Scenes/ui/Battle_UI/Drop_Preview_Slot.tscn")

const NR_OF_CHARACTERS_IN_BATTLE: int = 3
const CHARACTER_CHOSEN_COLOR: Color = Color(0.4, 0.4, 0.4)
const CHARACTER_AVAILABLE_COLOR: Color = Color(1,1,1)
const NR_OF_REAGENTS_IN_BATTLE: int = 3

@export var _chosen_champion_panels: Array[ChosenChampionPanel]
@export var _chosen_reagent_slots: Array[MenuItemSlot]
@export var _grid_container_characters: GridContainer
@export var _grid_container_reagents: GridContainer
@export var _opponent_slots: Array[OpponentPreview]
@export var _guaranteed_drops_group: Control
@export var _guaranteed_drops_row: HBoxContainer
@export var _possible_drops_group: Control
@export var _possible_drops_row: HBoxContainer

@export var _part_opponents: Control
@export var _part_team: Control
@export var _map_picture: TextureRect
@export var _tab_bar: TabBar
@export var _scroll_characters: ScrollContainer
@export var _scroll_reagents: ScrollContainer
@export var _chosen_reagents_group: Control
@export var _battle_start_cue: SoundCue

var _chosen_characters: Dictionary[int, Character]
var _character_collection: Array[Character]
var _available_character_slots: Array[MenuItemSlot]
var _character_collection_size: int
var _guest_slots: Array[int] = []

# Reagent selection: chosen slot index -> reagent registry key.
var _chosen_reagents: Dictionary[int, String]
var _available_reagent_slots: Array[MenuItemSlot]
var _displayed_reagent_keys: Array[String]
var _reagent_collection: ReagentCollection

var _self_context: ContextContainer

func Init(p_context_container: ContextContainer) -> void:
	if(null == p_context_container._static_context):
		print("There is no static context to infer what battle has been chosen.")
		return
	_self_context = p_context_container

	_character_collection_size = main.GetInstance()._character_collection.Size()
	_character_collection = main.GetInstance()._character_collection.GetAllCharacters().values()
	_BuildCharacterGrid()

	for panel: ChosenChampionPanel in _chosen_champion_panels:
		panel.pressed.connect(_on_champion_panel_pressed)
	_PlaceGuests()
	for index: int in RestorableTeam(
			main.GetInstance()._progress.GetLastTeam(), _character_collection, _chosen_characters):
		_PlaceCharacter(index)

	_reagent_collection = main.GetInstance()._reagent_collection
	for i in _chosen_reagent_slots.size():
		_chosen_reagent_slots[i]._ID = i
		_chosen_reagent_slots[i].ConnectButton(_on_remove_reagent_pressed)
	RefreshAvailableReagents()

	_map_picture.texture = _self_context._arguments.get(MAP_PICTURE_KEY) as Texture2D
	_ShowOpponents()
	_ShowDrops()
	_ShowPart(Part.Opponents)

func _PlaceGuests() -> void:
	var battle_context: Context_Battle = _self_context._static_context as Context_Battle
	if(null == battle_context):
		return
	var guests: Array[Character] = []
	for preset: CharacterPreset in battle_context._guest_champions:
		var guest: Character = Character.new()
		guest.InstantiateNew(preset, -1)
		guests.append(guest)
	_guest_slots = PlaceGuests(_chosen_characters, guests, NR_OF_CHARACTERS_IN_BATTLE)
	for slot: int in _guest_slots:
		_chosen_champion_panels[slot].ShowChampion(_chosen_characters[slot])

## Puts each guest in the lowest free chosen slot; returns the slots they took.
static func PlaceGuests(
		p_chosen: Dictionary[int, Character], p_guests: Array[Character], p_slot_count: int) -> Array[int]:
	var taken: Array[int] = []
	for guest: Character in p_guests:
		for slot in p_slot_count:
			if(not p_chosen.has(slot)):
				p_chosen[slot] = guest
				taken.append(slot)
				break
	return taken

## Indexes in p_collection of last battle's champions that can join p_chosen, in their old order.
static func RestorableTeam(
		p_last_team: Array[int], p_collection: Array[Character],
		p_chosen: Dictionary[int, Character]) -> Array[int]:
	var team: Dictionary[int, Character] = p_chosen.duplicate()
	var indexes: Array[int] = []
	for instance_ID: int in p_last_team:
		var index: int = p_collection.find_custom(
				func(p_character: Character) -> bool: return p_character._instance_ID == instance_ID)
		if index < 0 or team.size() >= NR_OF_CHARACTERS_IN_BATTLE or RoleAlreadyChosen(team, p_collection[index]):
			continue
		for slot in NR_OF_CHARACTERS_IN_BATTLE:
			if not team.has(slot):
				team[slot] = p_collection[index]
				break
		indexes.append(index)
	return indexes

func _ShowOpponents() -> void:
	var battle_context: Context_Battle = _self_context._static_context as Context_Battle
	if(null == battle_context):
		return
	for i in _opponent_slots.size():
		if(i < battle_context._enemies_wave_1.size()):
			_opponent_slots[i].Setup(battle_context._enemies_wave_1[i])
		else:
			_opponent_slots[i].visible = false

func _ShowDrops() -> void:
	var battle_context: Context_Battle = _self_context._static_context as Context_Battle
	if(null != battle_context and null != battle_context._loot_table):
		var difficulty: int = int(_self_context._arguments.get("Difficulty", 1))
		for entry in DropPreview.Entries(battle_context._loot_table, difficulty):
			if(LootManager.LootType.Experience == entry["type"]):
				continue
			if(LootManager.LootType.Equipment == entry["type"]):
				for preset in battle_context._loot_table._gear_pool:
					_AddDropPreviewSlot(entry, TextureCache.Get(preset._texture_path), preset)
			else:
				_AddDropPreviewSlot(entry, _IconForEntry(entry))
	_guaranteed_drops_group.visible = _guaranteed_drops_row.get_child_count() > 0
	_possible_drops_group.visible = _possible_drops_row.get_child_count() > 0

func _AddDropPreviewSlot(p_entry: Dictionary, p_icon: Texture, p_gear: EquipmentPreset = null) -> void:
	var slot: DropPreviewSlot = DROP_PREVIEW_SLOT_SCENE.instantiate()
	(_guaranteed_drops_row if p_entry["guaranteed"] else _possible_drops_row).add_child(slot)
	slot.Setup(p_entry, p_icon, p_gear)

func _IconForEntry(p_entry: Dictionary) -> Texture:
	match p_entry["type"]:
		LootManager.LootType.Silver:
			return ResourceHandler.SILVER_COIN_TEXTURE
		LootManager.LootType.Supplies:
			return ResourceHandler.SUPPLIES_TEXTURE
		LootManager.LootType.Fortunes_Favor:
			return _FortuneFavorIcon(p_entry["rarity"])
		_:
			return null

func _FortuneFavorIcon(p_tier: int) -> Texture:
	match p_tier:
		FortuneFavorTier.TierType.BONE:
			return ResourceHandler.FORTUNES_FAVOR_BONE_1
		FortuneFavorTier.TierType.BRASS:
			return ResourceHandler.FORTUNES_FAVOR_BRASS_1
		FortuneFavorTier.TierType.PARCHMENT:
			return ResourceHandler.FORTUNES_FAVOR_PARCHMENT_1
		_:
			return null

func _BuildCharacterGrid() -> void:
	for i in _character_collection_size:
		var slot: MenuItemSlot = MENU_ITEM_SLOT.instantiate()
		_grid_container_characters.add_child(slot)
		slot._ID = i
		slot.ConnectButton(_on_add_char_pressed)
		slot.SetHeldObjectTexture(
				main.GetInstance()._character_collection.GetCharacterHeadshotTexture(
					_character_collection[i]._name))
		slot.SetRarityBackdrop(_character_collection[i]._rarity)
		slot.level.text = str(_character_collection[i]._level)
		slot.SetRenownRank(_character_collection[i].GetRenownRank())
		_available_character_slots.append(slot)

func _ShowPart(p_part: Part) -> void:
	_part_opponents.visible = (Part.Opponents == p_part)
	_part_team.visible = (Part.Team == p_part)

func _on_choose_team_pressed() -> void:
	_ShowPart(Part.Team)

func _on_back_pressed() -> void:
	_ShowPart(Part.Opponents)

func _on_tab_bar_tab_changed(p_tab: int) -> void:
	_scroll_characters.visible = (0 == p_tab)
	_scroll_reagents.visible = (1 == p_tab)

func _on_exit_pressed() -> void:
	CombatPreparation.RefundIfUnfought(_self_context._arguments, main.GetInstance()._resources)
	_self_context._arguments.erase(CombatPreparation.ARGUMENT_KEY)
	_self_context._scene = _self_context._previous_scene
	main.GetInstance().change_scene(_self_context)

func _on_start_pressed() -> void:
	if (_chosen_characters.size() <= _guest_slots.size()):
		Notification_Handler.Notify(tr("Choose at least one champion"), Types.Notification_Kind.Info)
		return

	_self_context._scene = "uid://cc883blynrgq2"
	_self_context._player_battle_characters = _chosen_characters.values()
	_self_context._battle_reagents.assign(_chosen_reagents.values())
	var gauntlet_run: GauntletRun = GauntletRun.Of(_self_context)
	if gauntlet_run != null:
		gauntlet_run.Start(_self_context._adventure_state, _self_context._player_battle_characters)

	main.GetInstance()._progress.SetLastTeam(_self_context._player_battle_characters)
	main.GetInstance()._save_manager.RequestAutosave()
	Audio_Handler.Play(_battle_start_cue)
	main.GetInstance().change_scene(_self_context)
	hide()

func _on_champion_panel_pressed(p_panel: ChosenChampionPanel) -> void:
	_RemoveCharacter(_chosen_champion_panels.find(p_panel))

func _RemoveCharacter(p_slot: int) -> void:
	if (_guest_slots.has(p_slot)):
		Notification_Handler.Notify(tr("{champion} joins this battle as a guest").format(
				{"champion": tr(_chosen_characters[p_slot]._name)}),
				Types.Notification_Kind.Info)
		return
	if (not _chosen_characters.has(p_slot)):
		return
	var index: int = _character_collection.find(_chosen_characters[p_slot])
	_available_character_slots[index].SetHeldObjectModulate(CHARACTER_AVAILABLE_COLOR)
	_chosen_characters = TeamWithout(_chosen_characters, p_slot)
	for i in NR_OF_CHARACTERS_IN_BATTLE:
		if (_chosen_characters.has(i)):
			_chosen_champion_panels[i].ShowChampion(_chosen_characters[i])
		else:
			_chosen_champion_panels[i].Clear()

## The rest of the team moves up, so the places always show the order of picking, which is the battle order.
static func TeamWithout(p_chosen: Dictionary[int, Character], p_slot: int) -> Dictionary[int, Character]:
	var team: Dictionary[int, Character] = {}
	for slot in NR_OF_CHARACTERS_IN_BATTLE:
		if slot != p_slot and p_chosen.has(slot):
			team[team.size()] = p_chosen[slot]
	return team

static func RoleAlreadyChosen(p_chosen: Dictionary[int, Character], p_candidate: Character) -> bool:
	for chosen: Character in p_chosen.values():
		if (chosen._role == p_candidate._role):
			return true
	return false

## A champion already in the team leaves it.
func _on_add_char_pressed(p_char_slot: int) -> void:
	var character: Character = _character_collection[p_char_slot]
	var chosen_slot: Variant = _chosen_characters.find_key(character)
	if (chosen_slot != null):
		_RemoveCharacter(chosen_slot)
		return
	if (_chosen_characters.size() >= NR_OF_CHARACTERS_IN_BATTLE):
		Notification_Handler.Notify(tr("The team is full"), Types.Notification_Kind.Info)
		return
	if (RoleAlreadyChosen(_chosen_characters, character)):
		Notification_Handler.Notify(
				tr("Only one character of each type per battle"), Types.Notification_Kind.Info)
		return
	_PlaceCharacter(p_char_slot)

## Puts a champion from the collection in the first free place.
func _PlaceCharacter(p_index: int) -> void:
	for i in NR_OF_CHARACTERS_IN_BATTLE:
		if (!_chosen_characters.has(i)):
			_chosen_characters[i] = _character_collection[p_index]
			_chosen_champion_panels[i].ShowChampion(_character_collection[p_index])
			_available_character_slots[p_index].SetHeldObjectModulate(CHARACTER_CHOSEN_COLOR)
			return

func RefreshAvailableReagents() -> void:
	for slot in _available_reagent_slots:
		slot.queue_free()
	_available_reagent_slots.clear()
	_displayed_reagent_keys.clear()

	var owned: Dictionary[String, int] = _reagent_collection.GetAllOwned()
	_tab_bar.visible = not owned.is_empty()
	_chosen_reagents_group.visible = not owned.is_empty()
	for reagent_key in owned.keys():
		var reagent_data: ReagentData = ReagentRegistry.Get(reagent_key)
		var slot: MenuItemSlot = MENU_ITEM_SLOT.instantiate()
		_grid_container_reagents.add_child(slot)
		slot._ID = _displayed_reagent_keys.size()
		slot.ConnectButton(_on_add_reagent_pressed)
		slot.SetHeldObjectTexture(reagent_data.icon)
		slot.SetRarityBackdrop(reagent_data.rarity)
		slot.SetToolTip(reagent_data.display_name, reagent_data.description)
		slot.level.text = str(owned[reagent_key])
		_available_reagent_slots.append(slot)
		_displayed_reagent_keys.append(reagent_key)

func RemainingAvailableCount(p_reagent_key: String) -> int:
	var chosen_count: int = 0
	for key in _chosen_reagents.values():
		if (key == p_reagent_key):
			chosen_count += 1
	return _reagent_collection.GetCount(p_reagent_key) - chosen_count

func _on_add_reagent_pressed(p_reagent_slot: int) -> void:
	if (_chosen_reagents.size() >= NR_OF_REAGENTS_IN_BATTLE):
		Notification_Handler.Notify(tr("Only three reagents per battle"), Types.Notification_Kind.Info)
		return
	if (_displayed_reagent_keys.size() <= p_reagent_slot):
		print("Trying to add a reagent from an empty slot.")
		return
	var reagent_key: String = _displayed_reagent_keys[p_reagent_slot]
	if (RemainingAvailableCount(reagent_key) <= 0):
		print("Trying to add more of a reagent than is owned.")
		return
	var reagent_data: ReagentData = ReagentRegistry.Get(reagent_key)
	for i in NR_OF_REAGENTS_IN_BATTLE:
		if (!_chosen_reagents.has(i)):
			_chosen_reagents[i] = reagent_key
			_chosen_reagent_slots[i].SetHeldObjectTexture(reagent_data.icon)
			_chosen_reagent_slots[i].SetRarityBackdrop(reagent_data.rarity)
			_chosen_reagent_slots[i].SetToolTip(reagent_data.display_name, reagent_data.description)
			if (RemainingAvailableCount(reagent_key) <= 0):
				_available_reagent_slots[p_reagent_slot].SetHeldObjectModulate(CHARACTER_CHOSEN_COLOR)
			return

func _on_remove_reagent_pressed(p_reagent_slot: int) -> void:
	if (!_chosen_reagents.has(p_reagent_slot)):
		print("trying to remove a reagent from an empty slot nr: ", p_reagent_slot)
		return
	var reagent_key: String = _chosen_reagents[p_reagent_slot]
	_chosen_reagents.erase(p_reagent_slot)
	_chosen_reagent_slots[p_reagent_slot].SetHeldObjectTexture(null)
	_chosen_reagent_slots[p_reagent_slot].ClearRarityBackdrop()
	_chosen_reagent_slots[p_reagent_slot].ClearToolTip()
	for i in _displayed_reagent_keys.size():
		if (_displayed_reagent_keys[i] == reagent_key):
			_available_reagent_slots[i].SetHeldObjectModulate(CHARACTER_AVAILABLE_COLOR)
			break
