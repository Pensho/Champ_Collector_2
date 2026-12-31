## The slate board where an adventure's difficulty is chosen: one emblem per AdventureDifficulty.
class_name DifficultyBoard extends PanelContainer

signal pressed(p_difficulty: int)

@export var _emblems: Array[DifficultyEmblem] = []
@export var _label_name: Label

var _chosen: int = AdventureDifficulty.EASIEST

func _ready() -> void:
	for index: int in _emblems.size():
		var difficulty: int = index + 1
		_emblems[index].pressed.connect(pressed.emit.bind(difficulty))
		_emblems[index].mouse_entered.connect(_ShowName.bind(difficulty))
		_emblems[index].mouse_exited.connect(func() -> void: _ShowName(_chosen))

func Show(p_chosen: int, p_unlocked: int) -> void:
	_chosen = p_chosen
	for index: int in _emblems.size():
		var difficulty: int = index + 1
		var state: DifficultyEmblem.State = DifficultyEmblem.State.AVAILABLE
		if difficulty == p_chosen:
			state = DifficultyEmblem.State.CHOSEN
		elif difficulty > p_unlocked:
			state = DifficultyEmblem.State.LOCKED
		_emblems[index].SetState(state)
	_ShowName(p_chosen)

func _ShowName(p_difficulty: int) -> void:
	_label_name.text = AdventureDifficulty.DisplayName(p_difficulty)
