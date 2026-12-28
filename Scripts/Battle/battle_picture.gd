## A still of the scene being left, shown behind the next screen: the battlefield after a battle, the adventure map
## before one.
class_name BattlePicture

const ARGUMENT_KEY: String = "Battle_Picture"
## Layers drawn over every screen, such as the frame counter. They stay out of the picture.
const OVERLAY_GROUP: StringName = &"screen_overlay"

## Hides the interface and waits for a frame drawn without it. The image keeps the viewport's linear colors, which a
## floating-point texture shows unchanged. Returns null when nothing is drawn, as in headless runs.
static func Take(
		p_viewport: Viewport, p_characters: Array[CharacterRepresentation],
		p_interface: Array[CanvasItem]) -> Texture2D:
	if DisplayServer.get_name() == "headless":
		return null
	for item: CanvasItem in p_interface:
		item.hide()
	for character: CharacterRepresentation in p_characters:
		character.HideInterface()
	var overlays: Array[Node] = p_viewport.get_tree().get_nodes_in_group(OVERLAY_GROUP).filter(
			func(p_overlay: CanvasLayer) -> bool: return p_overlay.visible)
	for overlay: CanvasLayer in overlays:
		overlay.hide()
	await RenderingServer.frame_post_draw
	for overlay: CanvasLayer in overlays:
		overlay.show()
	var image: Image = p_viewport.get_texture().get_image()
	if image == null or image.is_empty():
		return null
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)
