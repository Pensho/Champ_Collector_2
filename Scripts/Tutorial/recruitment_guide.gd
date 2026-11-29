## Spotlights the next click on the way to the tutorial's recruits, while the tutorial is at its
## recruitment stage. The spotlight blocks every other click.
class_name RecruitmentGuide extends Node

@export var _overlay: SpotlightOverlay
## Spotlit when the scene opens.
@export var _first_target: Control

var _request: int = 0


func _ready() -> void:
	PointAt(_first_target)


## In the recruitment menu, _first_target is the Bone Favor: Recruit while the confirm is open,
## nothing while the reveal plays. Connect after the menu's own Recruit handler, which closes the
## confirm and starts the reveal.
func FollowRecruitment(p_confirm: ButtonWithOptions, p_reveal: FortunesFavorReveal) -> void:
	p_confirm.visibility_changed.connect(func() -> void:
		PointAt(p_confirm.button_left if p_confirm.visible else _first_target))
	p_confirm.button_left.pressed.connect(HideSpotlight)
	p_reveal.finished.connect(PointAt.bind(_first_target))


## Waits a frame so the target's containers have laid it out.
func PointAt(p_target: Control) -> void:
	_request += 1
	var request: int = _request
	await get_tree().process_frame
	if(request != _request):
		return
	if(ProgressHandler.Tutorial_Stage.RECRUITMENT != main.GetInstance()._progress.GetTutorialStage()):
		_overlay.HideSpotlight()
		return
	_overlay.ShowAt(SpotlightOverlay.ScreenRectOf(p_target))


func HideSpotlight() -> void:
	_request += 1
	_overlay.HideSpotlight()
