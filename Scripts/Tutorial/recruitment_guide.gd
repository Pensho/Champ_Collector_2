## Spotlights the next click on the way to the tutorial's recruits, while the tutorial is at its
## recruitment stage. The spotlight blocks every other click.
class_name RecruitmentGuide extends Node

@export var _overlay: SpotlightOverlay
## Spotlit when the scene opens.
@export var _first_target: Control

var _request: int = 0


func _ready() -> void:
	PointAt(_first_target)


## In the recruitment menu, _first_target is the Bone Favor: Recruit once a Favor is selected,
## nothing from the click on it until the reveal closes. Connect after the menu's own Recruit
## handler, which hides the button.
func FollowRecruitment(p_recruit: Button, p_reveal: FortunesFavorReveal) -> void:
	p_recruit.visibility_changed.connect(func() -> void:
		if(p_recruit.visible):
			PointAt(p_recruit))
	p_recruit.pressed.connect(HideSpotlight)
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
