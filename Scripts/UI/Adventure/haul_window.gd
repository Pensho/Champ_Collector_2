## Lists a haul: Silver on top, then gear, Fortune's Favor and reagents in a scrollable grid.
## Serves both the backpack view during a run, shown at once, and the payout when the run ends,
## brought in item by item before Silver counts up.
class_name HaulWindow extends Control

signal closed

const SLOT_SCENE: PackedScene = preload("res://Scenes/ui/Post_Battle_Menu/Reward_Item_Slot.tscn")

@export var _label_title: Label
@export var _label_silver: Label
@export var _label_empty: Label
@export var _grid: GridContainer
@export var _button_close: Button
@export var _close_on_outside_click: bool = false
@export var _scroll: ScrollContainer
@export var _silver_particles: Node2D
@export_group("Payout")
## Seconds the items take to pop in, however many there are, until the cap below slows them.
@export var _reveal_seconds: float = 0.0
@export var _maximum_item_interval: float = 0.0
@export var _pop_seconds: float = 0.0
@export var _item_tick_cue: SoundCue
@export var _tick_pitch_minimum: float = 0.0
@export var _tick_pitch_maximum: float = 0.0
@export var _silver_count_seconds: float = 0.0
## The Silver line's scale when the count reaches its value, before it snaps back.
@export var _silver_peak_scale: float = 0.0
@export var _silver_snap_seconds: float = 0.0
@export var _payout_chime_cue: SoundCue

var _payout_tween: Tween

func _ready() -> void:
	_button_close.pressed.connect(Close)

func Show(p_contents: LootTable.DropResult, p_title: String, p_close_text: String) -> void:
	_StopPayout()
	_label_title.text = p_title
	_button_close.text = p_close_text
	_label_silver.text = tr("Silver: {amount}").format({"amount": p_contents._silver})
	var slot_index: int = 0
	for equipment: EquipmentPreset in p_contents._equipment:
		_Slot(slot_index).ShowEquipment(equipment)
		slot_index += 1
	for tier: FortuneFavorTier.TierType in p_contents._fortunes_favor:
		if 0 < p_contents._fortunes_favor[tier]:
			_Slot(slot_index).ShowFortunesFavor(tier, p_contents._fortunes_favor[tier])
			slot_index += 1
	var reagent_counts: Dictionary[String, int] = {}
	for reagent_key: String in p_contents._reagents:
		reagent_counts[reagent_key] = reagent_counts.get(reagent_key, 0) + 1
	for reagent_key: String in reagent_counts:
		_Slot(slot_index).ShowReagent(reagent_key, reagent_counts[reagent_key])
		slot_index += 1
	for index: int in range(_grid.get_child_count()):
		(_grid.get_child(index) as Control).visible = index < slot_index
	_label_empty.visible = 0 == slot_index and 0 == p_contents._silver
	show()

## Shows p_contents like Show, then brings it in: items pop in one by one with a rising tick, then
## Silver counts up from 0, snaps back, bursts and chimes.
func ShowPayout(p_contents: LootTable.DropResult, p_title: String, p_close_text: String) -> void:
	Show(p_contents, p_title, p_close_text)
	var slots: Array[Control] = []
	for child: Node in _grid.get_children():
		if (child as Control).visible:
			slots.append(child as Control)
			(child as Control).modulate.a = 0.0
	var silver: int = p_contents._silver
	_label_silver.text = tr("Silver: {amount}").format({"amount": 0})
	_payout_tween = create_tween()
	var interval: float = HaulPayoutPacing.ItemInterval(slots.size(), _reveal_seconds, _maximum_item_interval)
	for index: int in slots.size():
		_payout_tween.tween_interval(interval)
		_payout_tween.tween_callback(_PopSlot.bind(slots[index], HaulPayoutPacing.TickPitch(
				index, slots.size(), _tick_pitch_minimum, _tick_pitch_maximum)))
	_payout_tween.tween_interval(_pop_seconds)
	if 0 >= silver:
		return
	_payout_tween.tween_callback(func() -> void: _label_silver.pivot_offset = _label_silver.size * 0.5)
	_payout_tween.tween_method(_ShowSilverCount.bind(silver), 0.0, 1.0, _silver_count_seconds) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_payout_tween.tween_callback(_BurstSilver)
	_payout_tween.tween_property(_label_silver, "scale", Vector2.ONE, _silver_snap_seconds) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func Close() -> void:
	_StopPayout()
	hide()
	closed.emit()

## The grid holds a preallocated pool; a haul larger than the pool grows it, since a haul has no cap.
func _Slot(p_index: int) -> RewardItemSlotUI:
	while _grid.get_child_count() <= p_index:
		_grid.add_child(SLOT_SCENE.instantiate())
	return _grid.get_child(p_index) as RewardItemSlotUI

func _PopSlot(p_slot: Control, p_pitch: float) -> void:
	_scroll.ensure_control_visible(p_slot)
	p_slot.pivot_offset = p_slot.size * 0.5
	p_slot.scale = Vector2.ONE * 0.6
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(p_slot, "modulate:a", 1.0, _pop_seconds)
	tween.tween_property(p_slot, "scale", Vector2.ONE, _pop_seconds) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Audio_Handler.Play(_item_tick_cue, p_pitch)

func _ShowSilverCount(p_progress: float, p_silver: int) -> void:
	_label_silver.text = tr("Silver: {amount}").format({"amount": roundi(p_silver * p_progress)})
	_label_silver.scale = Vector2.ONE * lerpf(1.0, _silver_peak_scale, p_progress)

func _BurstSilver() -> void:
	_silver_particles.position = _label_silver.size * 0.5
	for emitter: Node in _silver_particles.find_children("*", "CPUParticles2D"):
		(emitter as CPUParticles2D).restart()
	Audio_Handler.Play(_payout_chime_cue)

## Ends a payout in progress with everything shown, since its items are already paid.
func _StopPayout() -> void:
	if _payout_tween != null:
		_payout_tween.kill()
		_payout_tween = null
	_label_silver.scale = Vector2.ONE
	for child: Node in _grid.get_children():
		(child as Control).modulate.a = 1.0
		(child as Control).scale = Vector2.ONE

func _on_backdrop_gui_input(p_event: InputEvent) -> void:
	var click: InputEventMouseButton = p_event as InputEventMouseButton
	if _close_on_outside_click and click != null and click.pressed:
		Close()
