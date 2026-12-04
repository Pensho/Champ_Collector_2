class_name LoadingScreen extends CanvasLayer

@export var _progress_bar: ProgressBar

func ShowProgress(p_progress: float) -> void:
	visible = true
	_progress_bar.value = p_progress

func Close() -> void:
	visible = false
