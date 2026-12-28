## Silhouettes of champions a Favor can win, trading places now and then.
class_name RecruitmentYard extends Control

## Filled in this order when there are fewer champions than places.
@export var _places: Array[YardChampion]
@export var _change_timer: Timer

var _pool: Array[CharacterPreset] = []
var _edge_color: Color


func _ready() -> void:
	_change_timer.timeout.connect(_on_change_timer_timeout)


func ShowPool(p_pool: Array[CharacterPreset], p_edge_color: Color) -> void:
	_pool = p_pool.duplicate()
	_pool.shuffle()
	_edge_color = p_edge_color
	for index: int in _places.size():
		_places[index].StandIn(_pool[index] if index < _pool.size() else null, p_edge_color)
	_change_timer.start()


func Clear() -> void:
	ShowPool([], _edge_color)
	_change_timer.stop()


## Champions of p_pool that have no place yet.
static func Waiting(p_pool: Array[CharacterPreset], p_standing: Array[CharacterPreset]) -> Array[CharacterPreset]:
	return p_pool.filter(func(p_champion: CharacterPreset) -> bool: return not p_standing.has(p_champion))


func _on_change_timer_timeout() -> void:
	var standing: Array[CharacterPreset] = []
	for place: YardChampion in _places:
		standing.append(place.champion)
	var waiting: Array[CharacterPreset] = Waiting(_pool, standing)
	if(waiting.is_empty()):
		return
	var place: YardChampion = _places.pick_random()
	place.StandIn(waiting.pick_random(), _edge_color)
