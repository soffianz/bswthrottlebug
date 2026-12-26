extends Control
## Draw screen and ride screen.

enum Tool { PENCIL, LINE, ERASER, TEST }
enum Mode { DRAW, RIDE }

var track := Track.new()
var tool := Tool.PENCIL
var mode := Mode.DRAW
var ride: Ride
var save_path := Config.SAVE_PATH
var map_path := Config.MAP_PATH
var map: MapData
var profile: Profile
var _banked := true
var _trail := PackedVector2Array()
var _backdrop: Control

var _camera := Config.LAUNCH_POINT + Config.DRAW_OFFSET
var _zoom := Config.DRAW_ZOOM
var _draw_view := [Config.LAUNCH_POINT + Config.DRAW_OFFSET, Config.DRAW_ZOOM]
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
var _new_map: Button
var _hangar: Button
var _results: PanelContainer
var _results_text: Label


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = UI.theme()
	Sound.ensure()
	profile = Profile.load_profile()
	track.restore(save_path)
	_load_map()
	if Config.USE_ART:
		_backdrop = load("res://scripts/backdrop.gd").new()
		add_child(_backdrop)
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
	_hangar = _button(top, "Hangar", _to_hangar)
	_hangar.size_flags_stretch_ratio = 0.35
	UI.paint(_hangar, Config.GOLD)
	_new_map = _button(top, "New map", _on_new_map)
	_new_map.size_flags_stretch_ratio = 0.35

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
	UI.paint(_button(actions, "LAUNCH", launch), Config.MINT)

	_ride_bar = _bottom_box()
	var row := _row(_ride_bar)
	_button(row, "Edit drawing", edit)
	_button(row, "Retry", _retry)
	_button(row, "End run", end_run)
	_ride_bar.hide()

	var centre := CenterContainer.new()
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(centre)
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_results = PanelContainer.new()
	_results.custom_minimum_size.x = 900
	var back := UI.box(Config.MINT)
	back.bg_color = Config.PANEL_COLOUR
	back.set_content_margin_all(30)
	_results.add_theme_stylebox_override("panel", back)
	centre.add_child(_results)
	var column := VBoxContainer.new()
	_results.add_child(column)
	_results_text = Label.new()
	_results_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_results_text.add_theme_font_size_override("font_size", Config.UI_FONT_SIZE)
	column.add_child(_results_text)
	UI.paint(_button(column, "Retry this map", _retry), Config.MINT)
	_button(column, "Edit drawing", edit)
	_button(column, "New map", new_map)
	_results.hide()


# --- Map ---

func _load_map() -> void:
	var file := FileAccess.open(map_path, FileAccess.READ) if FileAccess.file_exists(map_path) else null
	if file:
		map = MapData.generate(file.get_64())
	else:
		_set_map(randi())


func _set_map(number: int) -> void:
	map = MapData.generate(number)
	var file := FileAccess.open(map_path, FileAccess.WRITE)
	if file:
		file.store_64(number)


func _on_new_map() -> void:
	if _new_map.text == "New map":
		_new_map.text = "Sure?"
		return
	new_map()


## Rolls a fresh layout. The old drawing is cleared, and Undo brings it back.
func new_map() -> void:
	_bank()
	_set_map(randi())
	track.clear()
	_changed()
	if mode == Mode.RIDE:
		edit()
	_new_map.text = "New map"
	_camera = Config.LAUNCH_POINT + Config.DRAW_OFFSET
	_zoom = Config.DRAW_ZOOM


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
		UI.paint(_tool_buttons[key], Config.MINT if key == tool else Config.GREY,
			Config.MINT if key == tool else Config.TEXT_COLOUR)
	_status.text = "Tap the track to preview" if tool == Tool.TEST else "Draw your track"
	_clear.text = "Clear"
	_new_map.text = "New map"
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


func _to_hangar() -> void:
	_bank()
	Hangar.return_scene = "res://scenes/game.tscn"
	get_tree().change_scene_to_file("res://scenes/hangar.tscn")


func _to_menu() -> void:
	_bank()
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
	for area in map.bounds():
		box = box.merge(area)
	for shard in map.shards:
		box = box.expand(shard)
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
		if track.add_line(_inside_map(_stroke), tool == Tool.PENCIL, Config.SNAP_PX / _zoom):
			Sound.play("draw")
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
	_bank()
	if mode == Mode.DRAW:
		_draw_view = [_camera, _zoom]
	mode = Mode.RIDE
	_preview = preview
	ride = Ride.new(track.strokes, start, map, profile.stats())
	_banked = preview
	Sound.play("launch")
	_trail.clear()
	_hangar.hide()
	_results.hide()
	_new_map.hide()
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
		_show_results()


func edit() -> void:
	_bank()
	mode = Mode.DRAW
	_camera = _draw_view[0]
	_zoom = _draw_view[1]
	_fingers.clear()
	_gesture = false
	_ride_bar.hide()
	_results.hide()
	_new_map.show()
	_hangar.show()
	_draw_bar.show()
	_set_tool(Tool.PENCIL)


func _process(delta: float) -> void:
	if mode != Mode.RIDE:
		if profile.equipped.glow == "heartbeat":
			queue_redraw()
		return
	# Frame time only decides how many fixed steps to run, never their size.
	_clock = minf(_clock + delta, 0.25)
	while _clock >= Ride.DT:
		_step_with_sound()
		_clock -= Ride.DT
		if ride.finished:
			_show_results()
	if not ride.finished:
		var speed := ride.velocity.length() / Config.TOP_SPEED
		var height := 0.0 if ride.grounded() else clampf((Config.LAUNCH_POINT.y - ride.position.y) / Config.ZOOM_HEIGHT, 0.3, 1.0)
		var wanted := lerpf(Config.RIDE_ZOOM, Config.RIDE_ZOOM_FAR, clampf(maxf(speed, height), 0.0, 1.0))
		_zoom = lerpf(_zoom, wanted * _pinch, minf(1.0, delta * Config.ZOOM_EASE))
		_camera = ride.position
		_trail.append(ride.position - Vector2(Config.SHIP_LENGTH / 2.0, 0).rotated(ride.angle))
		if _trail.size() > Config.TRAIL_POINTS:
			_trail.remove_at(0)
	var title := "Preview" if _preview else "Ride"
	if ride.finished:
		title = ride.reason
	_status.text = "%s  %.1f s" % [title, ride.time()]
	if not _preview and not ride.finished:
		_status.text += "  %d pts" % ride.score().total
	queue_redraw()


## One physics step, with a sound for whatever it caused. The simulation itself
## knows nothing about sound.
func _step_with_sound() -> void:
	if ride.finished:
		return
	var air := ride._air_steps * Ride.DT
	var flips := ride.flips
	var near := ride.near_misses
	var shards := ride.collected.size()
	ride.step()
	if ride.crashed:
		Sound.play("crash")
		return
	if ride._air_steps == 0 and air > Config.LAND_SOUND_AIR_SECONDS:
		Sound.play("land")
	if ride.flips > flips:
		Sound.play("flip")
	if ride.near_misses > near:
		Sound.play("near_miss")
	if ride.collected.size() > shards:
		Sound.play("shard")


## Pays out a run once, however it was left. Previews never pay.
func _bank() -> void:
	if _banked or not ride:
		return
	_banked = true
	profile.earn(ride.score().credits)


func _show_results() -> void:
	if _preview or _banked:
		return
	_bank()
	var s := ride.score()
	var lines := [ride.reason, "",
		"Distance (%d m)  %d" % [ride.distance, s.distance],
		"Time survived  %d" % s.time,
		"30 second bonus  %d" % s.finish,
		"Big air (%d)  %d" % [ride.airs.size(), s.air],
		"Flips (%d)  %d" % [ride.flips, s.flips],
		"Near misses (%d)  %d" % [ride.near_misses, s.near],
		"Data shards (%d)  %d" % [ride.collected.size(), s.shards],
		"Trick multiplier  x%s" % str(s.multiplier),
		"", "TOTAL  %d" % s.total, "Credits earned  %d" % s.credits, "Balance  %d" % profile.credits, ""]
	_results_text.text = "\n".join(lines)
	_results.show()


# --- Drawing the world ---

func _draw() -> void:
	if _backdrop:
		_backdrop.scroll = _camera - Config.LAUNCH_POINT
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

	_objects(px)
	for stroke in track.strokes:
		_neon(stroke, px)
	if _drawing and _stroke.size() > 1:
		_neon(_stroke, px)

	draw_circle(Config.LAUNCH_POINT, 0.6, Color.WHITE)
	var at: Vector2 = ride.position if mode == Mode.RIDE else Config.LAUNCH_POINT
	if mode == Mode.RIDE:
		_engine_trail(px)
	_ship(at, ride.angle if mode == Mode.RIDE else 0.0)


func _objects(px: float) -> void:
	var time := ride.time() if mode == Mode.RIDE else 0.0
	if Config.USE_ART:
		for cloud in map.clouds:
			_sprite("cloud", Vector2(cloud.x, cloud.y), cloud.z * 2.0, Config.CLOUD_ALPHA)
		for wall in map.walls:
			_firewall(wall)
		for drone in map.drones:
			draw_dashed_line(drone.a, drone.b, Color(Config.DRONE_COLOUR, 0.5), 3.0 * px, 12.0 * px)
			_sprite("drone", MapData.drone_position(drone, time), maxf(Config.DRONE_WIDTH_M, Config.DRONE_MIN_PX * px))
		var tall := maxf(Config.SHARD_HEIGHT_M, Config.SHARD_MIN_PX * px)
		var share := ShipArt.used_share(Config.OBJECT_ART.shard)
		for i in map.shards.size():
			if mode != Mode.RIDE or not ride.collected.has(i):
				_sprite("shard", map.shards[i], tall * share.size.x / share.size.y)
		return
	for cloud in map.clouds:
		draw_circle(Vector2(cloud.x, cloud.y), cloud.z, Config.CLOUD_COLOUR)
	for wall in map.walls:
		draw_rect(wall, Color(Config.WALL_COLOUR, 0.45))
		draw_rect(wall, Config.WALL_COLOUR, false, 3.0 * px)
	for drone in map.drones:
		draw_dashed_line(drone.a, drone.b, Color(Config.DRONE_COLOUR, 0.5), 3.0 * px, 12.0 * px)
		draw_circle(MapData.drone_position(drone, time), maxf(Config.HIT_RADIUS * 1.4, 6.0 * px), Config.DRONE_COLOUR)
	var size_m := maxf(Config.SHARD_RADIUS, 8.0 * px)
	for i in map.shards.size():
		if mode == Mode.RIDE and ride.collected.has(i):
			continue
		var at := map.shards[i]
		draw_colored_polygon(PackedVector2Array([at + Vector2(0, -size_m), at + Vector2(size_m * 0.7, 0),
			at + Vector2(0, size_m), at + Vector2(-size_m * 0.7, 0)]), Config.SHARD_COLOUR)


## Draws a picture's visible part, centred, at this width without stretching.
func _sprite(kind: String, at: Vector2, width: float, alpha := 1.0) -> void:
	var path: String = Config.OBJECT_ART[kind]
	var texture := ShipArt.texture_of(path)
	var share := ShipArt.used_share(path)
	var source := Rect2(share.position * texture.get_size(), share.size * texture.get_size())
	var size := Vector2(width, width * source.size.y / source.size.x)
	draw_texture_rect_region(texture, Rect2(at - size / 2.0, size), source, Color(1, 1, 1, alpha))


## Fills a wall of any height evenly: the picture's top and bottom caps, with its
## middle repeated in between.
func _firewall(wall: Rect2) -> void:
	var texture := ShipArt.texture_of(Config.OBJECT_ART.firewall)
	var source := texture.get_size()
	var scale_by := wall.size.x / source.x
	var cap := minf(wall.size.y / 2.0, source.y * 0.3 * scale_by)
	_strip(texture, wall, 0.0, cap, 0.0, scale_by)
	_strip(texture, wall, wall.size.y - cap, cap, source.y - cap / scale_by, scale_by)
	var y := cap
	while y < wall.size.y - cap - 0.001:
		var h := minf(source.y * 0.4 * scale_by, wall.size.y - cap - y)
		_strip(texture, wall, y, h, source.y * 0.3, scale_by)
		y += h


func _strip(texture: Texture2D, wall: Rect2, y: float, height: float, from: float, scale_by: float) -> void:
	draw_texture_rect_region(texture, Rect2(wall.position + Vector2(0, y), Vector2(wall.size.x, height)),
		Rect2(0, from, texture.get_width(), height / scale_by))


func _neon(points: PackedVector2Array, px: float) -> void:
	var colour := Config.TRACK_COLOUR
	var glow := Config.GLOW_WIDTH_PX
	match profile.equipped.glow:
		"plasma":
			draw_polyline(points, Color(colour, 0.12), glow * 2.2 * px)
		"heartbeat":
			glow *= 1.0 + 0.6 * absf(sin(Time.get_ticks_msec() / 300.0))
	draw_polyline(points, Color(colour, 0.22), glow * px)
	draw_polyline(points, colour, Config.TRACK_WIDTH_PX * px)
	if profile.equipped.glow == "rails":
		draw_polyline(points, Color(0.04, 0.03, 0.09), Config.TRACK_WIDTH_PX * 0.45 * px)


func _engine_trail(px: float) -> void:
	var colour := profile.colour()
	for i in range(1, _trail.size()):
		var age := float(i) / _trail.size() # 0 is oldest
		var faded := Color(colour, age * 0.8)
		match profile.equipped.trail:
			"ribbon":
				draw_line(_trail[i - 1], _trail[i], faded, 16.0 * age * px)
			"sparks":
				draw_circle(_trail[i] + Vector2(sin(i * 7.3), cos(i * 4.1)) * 1.2, 4.0 * px, faded)
			"pixels":
				if i % 2 == 0:
					draw_rect(Rect2(_trail[i] - Vector2(0.5, 0.5), Vector2.ONE * age * 1.4), faded)
			"rings":
				if i % 4 == 0:
					draw_arc(_trail[i], 0.4 + (1.0 - age) * 1.6, 0.0, TAU, 16, faded, 3.0 * px)


func _ship(at: Vector2, angle: float) -> void:
	if Config.USE_ART:
		# Never shrinks below a size you can see when zoomed out.
		var width := maxf(Config.SPRITE_WIDTH_M, Config.SPRITE_MIN_PX / _zoom)
		draw_set_transform(_anchor() + (at - _camera) * _zoom, angle, Vector2(_zoom, _zoom))
		ShipArt.draw(self, profile.equipped.vehicle, profile.equipped.body, width)
		draw_set_transform(_anchor() - _camera * _zoom, 0.0, Vector2(_zoom, _zoom))
		return
	var half := Config.SHIP_LENGTH / 2.0
	var r := Config.SHIP_RADIUS
	var shape := PackedVector2Array()
	for point in Config.SHAPES[profile.equipped.vehicle]:
		shape.append(at + Vector2(point.x * half, point.y * r).rotated(angle))
	draw_colored_polygon(shape, profile.colour())
	_body(at, angle, half, r)
	draw_circle(at + Vector2(half * 0.2, -r * 0.1).rotated(angle), r * 0.3, Color.WHITE)


## Body cosmetics. Placeholder shapes until the artwork arrives.
func _body(at: Vector2, angle: float, half: float, r: float) -> void:
	var move := Transform2D(angle, at)
	var px := 1.0 / _zoom
	match profile.equipped.body:
		"stripes":
			for x in [-0.45, -0.2]:
				draw_line(move * Vector2(half * x, -r * 0.3), move * Vector2(half * (x + 0.15), r * 0.6), Color.WHITE, 4.0 * px)
		"antennae":
			for x in [0.35, 0.6]:
				var tip := move * Vector2(half * (x + 0.2), -r * 1.5)
				draw_line(move * Vector2(half * x, -r * 0.2), tip, Color.WHITE, 3.0 * px)
				draw_circle(tip, r * 0.18, Config.GOLD)
		"spoiler":
			draw_colored_polygon(move * PackedVector2Array([Vector2(-half * 0.7, -r * 0.3),
				Vector2(-half * 1.2, -r * 1.3), Vector2(-half * 0.7, -r * 1.3)]), Color.WHITE)
		"halo":
			draw_arc(move * Vector2(half * 0.2, -r * 1.5), r * 0.55, 0.0, TAU, 20, Config.GOLD, 4.0 * px)
