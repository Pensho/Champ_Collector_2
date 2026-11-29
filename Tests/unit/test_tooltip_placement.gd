extends GutTest

const VIEWPORT_SIZE: Vector2 = Vector2(1000, 800)
const PANEL_SIZE: Vector2 = Vector2(250, 200)

func test_panel_opens_below_right_of_pointer() -> void:
	var mouse: Vector2 = Vector2(100, 100)
	assert_eq(ToolTip.PanelPosition(mouse, PANEL_SIZE, VIEWPORT_SIZE), mouse + ToolTip.CURSOR_OFFSET)

func test_panel_flips_left_near_right_edge() -> void:
	var position: Vector2 = ToolTip.PanelPosition(Vector2(900, 100), PANEL_SIZE, VIEWPORT_SIZE)
	assert_eq(position.x, 900 - ToolTip.CURSOR_OFFSET.x - PANEL_SIZE.x)
	assert_eq(position.y, 100 + ToolTip.CURSOR_OFFSET.y)

func test_panel_flips_up_near_bottom_edge() -> void:
	var position: Vector2 = ToolTip.PanelPosition(Vector2(100, 750), PANEL_SIZE, VIEWPORT_SIZE)
	assert_eq(position.y, 750 - ToolTip.CURSOR_OFFSET.y - PANEL_SIZE.y)

func test_panel_never_leaves_top_left() -> void:
	var tall_panel: Vector2 = Vector2(250, 790)
	var position: Vector2 = ToolTip.PanelPosition(Vector2(10, 400), tall_panel, VIEWPORT_SIZE)
	assert_eq(position.y, 0.0, "A panel too tall for either side should pin to the top edge.")
