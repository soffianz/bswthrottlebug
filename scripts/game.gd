extends Control
## Draw screen and ride screen.

enum Tool { PENCIL, LINE, ERASER, TEST }
enum Mode { DRAW, RIDE }

var track := Track.new()
var tool := Tool.PENCIL
var mode := Mode.DRAW
var ride: Ride
var save_path := Config.SAVE_PATH

var _camera := Config.LAUNCH_POINT
var _zoom := Config.DRAW_ZOOM
var _draw_view := [Config.LAUNCH_POINT, Config.DRAW_ZOOM]
var _fingers := {}
var _stroke := PackedVector2Array()
var _drawing := false
var _erasing := false
var _gesture := false
var _pinch := 1.0
var _clock := 0.0
var _preview := false

var _tool_buttons := {}
var _draw_bar: Control
var _ride_bar: Control
var _status: Label
var _clear: Button


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	track.restore(save_path)
	_build_ui()
	_set_tool(Tool.PENCIL)


# --- UI ---

func _build_ui() -> void:
	var top := _row(self)
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_top = Config.TOP_MARGIN
	_button(top, "Menu", _to_menu).size_flags_stretch_ratio = 0.35
	_status = Label.new()
	_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.add_theme_font_size_override("font_size", Config.UI_FONT_SIZE)
	top.add_child(_status)

	_draw_bar = _bottom_box()
	var tools := _row(_draw_bar)
	_tool_buttons[Tool.PENCIL] = _button(tools, "Pencil", _set_tool.bind(Tool.PENCIL))
	_tool_buttons[Tool.LINE] = _button(tools, "Line", _set_tool.bind(Tool.LINE))
	_tool_buttons[Tool.ERASER] = _button(tools, "Erase", _set_tool.bind(Tool.ERASER))
	_button(tools, "Undo", _undo)
	_button(tools, "Redo", _redo)
	var actions := _row(_draw_bar)
	_clear = _button(actions, "Clear", _on_clear)
	_button(actions, "Fit map", fit_map)
	_tool_buttons[Tool.TEST] = _button(actions, "Test here", _set_tool.bind(Tool.TEST))
	_button(actions, "LAUNCH", launch)

	_ride_bar = _bottom_box()
	var row := _row(_ride_bar)
	_button(row, "Edit drawing", edit)
	_button(row, "Retry", _retry)
	_button(row, "End run", end_run)
	_ride_bar.hide()


func _bottom_box() -> VBoxContainer:
	var box := VBoxContainer.new()
	add_child(box)
	box.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	box.offset_bottom = -Config.BOTTOM_MARGIN
	box.offset_top = box.offset_bottom
	return box


func _row(parent: Node) -> HBoxContainer:
	var row := HBoxContainer.new()
	parent.add_child(row)
	return row


func _button(parent: Node, text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size.y = Config.BUTTON_HEIGHT
	button.add_theme_font_size_override("font_size", Config.UI_FONT_SIZE)
	button.pressed.connect(action)
	parent.add_child(button)
	return button


## The part of the screen not covered by buttons.
func canvas_rect() -> Rect2:
	var top := Config.TOP_MARGIN + Config.BUTTON_HEIGHT
	var rows := 2 if mode == Mode.DRAW else 1
	var bottom := Config.BOTTOM_MARGIN + rows * (Config.BUTTON_HEIGHT + 8.0)
	return Rect2(0, top, size.x, size.y - top - bottom)


func _set_tool(value: Tool) -> void:
	tool = value
	for key in _tool_buttons:
		_tool_buttons[key].modulate = Config.SHIP_COLOUR if key == tool else Color.WHITE
	_status.text = "Tap the track to preview" if tool == Tool.TEST else "Draw your track"
	_clear.text = "Clear"
	queue_redraw()


func _on_clear() -> void:
	if _clear.text == "Clear":
		_clear.text = "Sure?"
		return
	_clear.text = "Clear"
	track.clear()
	_changed()


func _undo() -> void:
	if track.undo():
		_changed()


func _redo() -> void:
	if track.redo():
		_changed()


func _changed() -> void:
	track.save(save_path)
	queue_redraw()


func _to_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/title.tscn")


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_to_menu()


# --- Camera ---

func _anchor() -> Vector2:
	return size * (Config.RIDE_ANCHOR if mode == Mode.RIDE else Vector2(0.5, 0.5))


func to_world(screen: Vector2) -> Vector2:
	return _camera + (screen - _anchor()) / _zoom


func to_screen(world: Vector2) -> Vector2:
	return _anchor() + (world - _camera) * _zoom


## Frames the launch point and everything drawn.
func fit_map() -> void:
	var box := Rect2(Config.LAUNCH_POINT, Vector2.ZERO)
	for stroke in track.strokes:
		for point in stroke:
			box = box.expand(point)
	box = box.grow(20.0)
	var view := canvas_rect()
	_zoom = clampf(minf(view.size.x / box.size.x, view.size.y / box.size.y), Config.MIN_ZOOM, Config.MAX_ZOOM)
	_camera = box.get_center() - (view.get_center() - _anchor()) / _zoom
	queue_redraw()


# --- Touch ---

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if canvas_rect().has_point(event.position):
				touch_down(event.index, event.position)
		else:
			touch_up(event.index, event.canceled)
	elif event is InputEventScreenDrag and _fingers.has(event.index):
		touch_move(event.index, event.position)


func touch_down(index: int, at: Vector2) -> void:
	_fingers[index] = at
	_clear.text = "Clear"
	if _fingers.size() > 1:
		# A second finger cancels the line in progress.
		_gesture = true
		_drawing = false
		_stroke.clear()
		_erasing = false
		queue_redraw()
		return
	if _gesture or mode != Mode.DRAW:
		return
	var world := to_world(at)
	match tool:
		Tool.PENCIL, Tool.LINE:
			_drawing = true
			_stroke = PackedVector2Array([world])
		Tool.ERASER:
			_erasing = true
			track.checkpoint()
			track.erase(world, Config.ERASE_PX / _zoom)
		Tool.TEST:
			var point: Variant = track.nearest_point(world, Config.SNAP_PX / _zoom)
			if point != null:
				launch(point + Vector2(0, -Config.SHIP_RADIUS), true)
	queue_redraw()


func touch_move(index: int, at: Vector2) -> void:
	var old: Vector2 = _fingers[index]
	if _fingers.size() > 1:
		_two_finger(index, old, at)
		return
	_fingers[index] = at
	var world := to_world(at)
	if _drawing:
		if tool == Tool.LINE:
			_stroke = PackedVector2Array([_stroke[0], world])
		else:
			var spacing := maxf(Config.POINT_SPACING_MIN, Config.POINT_SPACING_PX / _zoom)
			if world.distance_to(_stroke[_stroke.size() - 1]) >= spacing:
				_stroke.append(world)
	elif _erasing:
		track.erase(world, Config.ERASE_PX / _zoom)
	queue_redraw()


func _two_finger(index: int, old: Vector2, at: Vector2) -> void:
	var keys := _fingers.keys()
	var other: Vector2 = _fingers[keys[1] if keys[0] == index else keys[0]]
	var ratio := 1.0
	if old.distance_to(other) > 1.0:
		ratio = at.distance_to(other) / old.distance_to(other)
	_fingers[index] = at
	if mode == Mode.RIDE:
		_pinch = clampf(_pinch * ratio, 0.2, 4.0)
		return
	var held := to_world((old + other) / 2.0)
	_zoom = clampf(_zoom * ratio, Config.MIN_ZOOM, Config.MAX_ZOOM)
	_camera = held - ((at + other) / 2.0 - _anchor()) / _zoom
	queue_redraw()


func touch_up(index: int, canceled := false) -> void:
	if not _fingers.erase(index):
		return
	if not _fingers.is_empty():
		return
	if _drawing and not canceled:
		track.add_line(_inside_map(_stroke), tool == Tool.PENCIL, Config.SNAP_PX / _zoom)
		_changed()
	elif _erasing:
		_changed()
	_drawing = false
	_erasing = false
	_gesture = false
	_stroke.clear()
	queue_redraw()


## Keeps a drawn line inside the map.
func _inside_map(points: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for point in points:
		out.append(point.clamp(Config.MAP_MIN, Vector2(Config.MAP_MAX_X, Config.FLOOR_Y)))
	return out


# --- Ride ---

func launch(start := Config.LAUNCH_POINT, preview := false) -> void:
	if mode == Mode.DRAW:
		_draw_view = [_camera, _zoom]
	mode = Mode.RIDE
	_preview = preview
	ride = Ride.new(track.strokes, start)
	_fingers.clear()
	_drawing = false
	_erasing = false
	_gesture = false
	_pinch = 1.0
	_clock = 0.0
	_camera = ride.position
	_zoom = Config.RIDE_ZOOM
	_draw_bar.hide()
	_ride_bar.show()


func _retry() -> void:
	launch()


func end_run() -> void:
	if ride and not ride.finished:
		ride.finished = true
		ride.reason = "Run ended"


func edit() -> void:
	mode = Mode.DRAW
	_camera = _draw_view[0]
	_zoom = _draw_view[1]
	_fingers.clear()
	_gesture = false
	_ride_bar.hide()
	_draw_bar.show()
	_set_tool(Tool.PENCIL)


func _process(delta: float) -> void:
	if mode != Mode.RIDE:
		return
	# Frame time only decides how many fixed steps to run, never their size.
	_clock = minf(_clock + delta, 0.25)
	while _clock >= Ride.DT:
		ride.step()
		_clock -= Ride.DT
	if not ride.finished:
		var speed := ride.velocity.length() / Config.TOP_SPEED
		var height := 0.0 if ride.grounded() else clampf((Config.LAUNCH_POINT.y - ride.position.y) / Config.ZOOM_HEIGHT, 0.3, 1.0)
		var wanted := lerpf(Config.RIDE_ZOOM, Config.RIDE_ZOOM_FAR, clampf(maxf(speed, height), 0.0, 1.0))
		_zoom = lerpf(_zoom, wanted * _pinch, minf(1.0, delta * Config.ZOOM_EASE))
		_camera = ride.position
	var title := "Preview" if _preview else "Ride"
	if ride.finished:
		title = ride.reason
	_status.text = "%s  %.1f s  %d m" % [title, ride.time(), int(ride.distance)]
	queue_redraw()


# --- Drawing the world ---

func _draw() -> void:
	draw_set_transform(_anchor() - _camera * _zoom, 0.0, Vector2(_zoom, _zoom))
	var px := 1.0 / _zoom
	var low := to_world(Vector2.ZERO)
	var high := to_world(size)
	var gap := Config.GRID_SPACING
	while gap * _zoom < 60.0:
		gap *= 2.0
	var x := floorf(low.x / gap) * gap
	while x <= high.x:
		draw_line(Vector2(x, low.y), Vector2(x, high.y), Config.GRID_COLOUR, 2.0 * px)
		x += gap
	var y := floorf(low.y / gap) * gap
	while y <= high.y:
		draw_line(Vector2(low.x, y), Vector2(high.x, y), Config.GRID_COLOUR, 2.0 * px)
		y += gap
	draw_line(Vector2(low.x, Config.FLOOR_Y), Vector2(high.x, Config.FLOOR_Y), Config.FLOOR_COLOUR, 6.0 * px)

	for stroke in track.strokes:
		_neon(stroke, px)
	if _drawing and _stroke.size() > 1:
		_neon(_stroke, px)

	draw_circle(Config.LAUNCH_POINT, 0.6, Color.WHITE)
	var at: Vector2 = ride.position if mode == Mode.RIDE else Config.LAUNCH_POINT
	_ship(at, ride.angle if mode == Mode.RIDE else 0.0)


func _neon(points: PackedVector2Array, px: float) -> void:
	draw_polyline(points, Color(Config.TRACK_COLOUR, 0.22), Config.GLOW_WIDTH_PX * px)
	draw_polyline(points, Config.TRACK_COLOUR, Config.TRACK_WIDTH_PX * px)


func _ship(at: Vector2, angle: float) -> void:
	var half := Config.SHIP_LENGTH / 2.0
	var r := Config.SHIP_RADIUS
	var shape := Transform2D(angle, at) * PackedVector2Array([
		Vector2(half, r * 0.4), Vector2(-half, r * 0.9), Vector2(-half * 0.6, 0), Vector2(-half, -r * 0.8)])
	draw_colored_polygon(shape, Config.SHIP_COLOUR)
	draw_circle(at + Vector2(half * 0.2, -r * 0.1).rotated(angle), r * 0.3, Color.WHITE)
