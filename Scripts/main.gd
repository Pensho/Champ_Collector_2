extends Node

const DEBUG_OVERLAY_SCENE_PATH: String = "res://Scenes/debug/debug_overlay.tscn"

var _instance: Main_Instance = null

func _ready() -> void:
	_instance = Main_Instance.new()
	_instance.Init()
	self.add_child(_instance)
	if(OS.has_feature("editor")):
		add_child((load(DEBUG_OVERLAY_SCENE_PATH) as PackedScene).instantiate())

func GetInstance() -> Main_Instance:
	if(null == _instance):
		_instance = Main_Instance.new()
		_instance.Init()
		self.add_child(_instance)
	return _instance
