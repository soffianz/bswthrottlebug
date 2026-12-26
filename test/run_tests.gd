extends SceneTree
## Headless tests: godot --headless --path . -s test/run_tests.gd

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	Profile.path = "user://test_profile.dat"
	DirAccess.remove_absolute(Profile.path)
	var screen: Control = load("res://scenes/title.tscn").instantiate()
	root.add_child(screen)
	await process_frame
	_check(screen.get_node("Box/Title").text == "Throttle Bug", "title text")
	_check(screen.get_node("Box/Build").text == "Build %d" % BuildInfo.NUMBER, "build number text")
	_check(ProjectSettings.get_setting("display/window/size/viewport_width") == 1080, "base width")
	_check(ProjectSettings.get_setting("display/window/size/viewport_height") == 2340, "base height")
	_check(ProjectSettings.get_setting("display/window/handheld/orientation") == 1, "portrait")
	_test_track()
	_test_ride()
	_test_maps()
	_test_scoring()
	_test_crashes()
	screen.queue_free()
	await _test_game()
	await _test_hangar()
	_test_art()
	await _test_sound()
	print("FAILED: %d" % _failures if _failures else "ALL PASSED")
	quit(1 if _failures else 0)


func _check(ok: bool, label: String) -> void:
	print(("ok   " if ok else "FAIL ") + label)
	if not ok:
		_failures += 1


func _line(points: Array) -> Array[PackedVector2Array]:
	return [Track.subdivide(PackedVector2Array(points))]


func _run_ride(ride: Ride) -> Ride:
	while not ride.finished and ride.steps < 36000:
		ride.step()
	return ride


func _test_track() -> void:
	var track := Track.new()
	track.add_line(PackedVector2Array([Vector2(0, 0), Vector2(20, 0)]), false, 1.0)
	_check(track.strokes[0].size() == 11, "long lines are subdivided")
	track.add_line(PackedVector2Array([Vector2(20.5, 0.2), Vector2(40, 0)]), false, 1.0)
	_check(track.strokes[1][0] == Vector2(20, 0), "line ends snap together")
	_check(track.undo() and track.strokes.size() == 1, "undo")
	_check(track.redo() and track.strokes.size() == 2, "redo")
	track.checkpoint()
	track.erase(Vector2(10, 0), 1.0)
	_check(track.strokes.size() == 3, "eraser splits a line")
	track.clear()
	_check(track.strokes.is_empty() and track.undo() and track.strokes.size() == 3, "clear can be undone")
	track.save("user://test.dat")
	var loaded := Track.new()
	loaded.restore("user://test.dat")
	_check(loaded.strokes == track.strokes, "saved drawing reloads exactly")


func _test_ride() -> void:
	var wavy := PackedVector2Array()
	for i in 200:
		wavy.append(Vector2(i * 4.0 - 8.0, 3.0 + i * 0.5 + sin(i * 0.3) * 4.0))
	var strokes := _line(Array(wavy))
	var first := _run_ride(Ride.new(strokes, Vector2.ZERO))
	var same := 0
	for i in 100:
		var again := _run_ride(Ride.new(strokes, Vector2.ZERO))
		if again.position == first.position and again.velocity == first.velocity and again.angle == first.angle and again.steps == first.steps and again.distance == first.distance:
			same += 1
	_check(same == 100, "same drawing gives the same result %d/100" % same)
	_check(first.distance > 100.0, "ship travels down a wavy slope (%d m)" % int(first.distance))

	var nothing := _run_ride(Ride.new([], Vector2.ZERO))
	_check(nothing.crashed and nothing.reason == "Fell off the map", "no track means falling off")

	var ramp := Ride.new(_line([Vector2(-5, -1), Vector2(1500, 752)]), Vector2.ZERO)
	var fastest := 0.0
	while not ramp.finished and ramp.position.y < 250.0:
		ramp.step()
		fastest = maxf(fastest, ramp.velocity.length())
	_check(absf(fastest - Config.TOP_SPEED) < 0.01, "ramp reaches top speed and no more (%.2f)" % fastest)

	var flat := Ride.new(_line([Vector2(-5, 1.5), Vector2(1500, 1.5)]), Vector2.ZERO)
	for i in 1200:
		flat.step()
	_check(absf(flat.velocity.x - (Config.LAUNCH_SPEED - Config.ROLL_FRICTION * 10.0)) < 0.2, "slows gradually on flat (%.2f)" % flat.velocity.x)
	_check(flat.grounded() and absf(flat.position.y) < 0.1, "stays on the track")
	_run_ride(flat)
	_check(flat.reason == "Ship stopped", "a stopped ship ends itself (%d steps)" % flat.steps)
	var long := Ride.new(_line([Vector2(-5, 1.5), Vector2(1500, 77)]), Vector2.ZERO)
	for i in 4200:
		long.step()
	_check(not long.finished, "no time limit (%s)" % long.reason)
	_check(long.bonus_earned and long.score().finish == Config.FINISH_BONUS, "30 second bonus is kept")

	var lip := PackedVector2Array([Vector2(-5, 1.5), Vector2(20, 1.5)])
	for i in range(1, 9):
		var a := i * 0.1
		lip.append(Vector2(20 + sin(a) * 15.0, 1.5 - (1.0 - cos(a)) * 15.0))
	var jump := Ride.new(_line(Array(lip)), Vector2.ZERO)
	for i in 240:
		jump.step()
	var angle := jump.angle
	var spin := jump.spin
	jump.step()
	_check(not jump.grounded() and spin < -0.9 and jump.spin == spin and jump.angle < angle, "keeps its spin in the air")


func _test_game() -> void:
	var game: Control = load("res://scenes/game.tscn").instantiate()
	game.save_path = "user://test_game.dat"
	game.map_path = "user://test_map.dat"
	DirAccess.remove_absolute(game.save_path)
	root.add_child(game)
	await process_frame
	var mid: Vector2 = game.canvas_rect().get_center()
	game.touch_down(0, mid)
	for i in 10:
		game.touch_move(0, mid + Vector2(i * 30, i * 5))
	game.touch_up(0)
	_check(game.track.strokes.size() == 1, "one finger draws a line")
	game.touch_down(0, mid)
	game.touch_move(0, mid + Vector2(100, 0))
	game.touch_down(1, mid + Vector2(0, 200))
	var zoom: float = game._zoom
	game.touch_move(1, mid + Vector2(0, 400))
	game.touch_up(1)
	game.touch_move(0, mid + Vector2(200, 0))
	game.touch_up(0)
	_check(game.track.strokes.size() == 1, "two fingers leave no stray mark")
	_check(game._zoom > zoom, "pinch zooms")
	game.fit_map()
	game.launch()
	for i in 5:
		await process_frame
	game.end_run()
	_check(game.ride.reason == "Run ended", "End run button works")
	game.edit()
	_check(game.track.strokes.size() == 1, "drawing is kept after a run")
	var number: int = game.map.seed_number
	game.launch()
	game.end_run()
	_check(game._results.visible and game.map.seed_number == number, "results show and retry keeps the map")
	game.new_map()
	_check(game.map.seed_number != number and game.track.strokes.is_empty(), "new map clears the drawing")
	_check(game.track.undo() and game.track.strokes.size() == 1, "undo brings the drawing back")
	var balance: int = game.profile.credits
	game.launch()
	for i in 600:
		game.ride.step()
	var earned: int = game.ride.score().credits
	game.end_run()
	for i in 5:
		await process_frame
	game.edit()
	_check(earned > 0 and game.profile.credits == balance + earned, "a run pays out exactly once (%d)" % earned)
	balance = game.profile.credits
	game.launch(Vector2.ZERO, true)
	for i in 600:
		game.ride.step()
	game.edit()
	_check(game.profile.credits == balance, "previews pay nothing")


func _test_maps() -> void:
	var a := MapData.generate(1234)
	var b := MapData.generate(1234)
	_check(a.walls == b.walls and a.shards == b.shards and a.drones == b.drones and a.clouds == b.clouds, "a seed always gives the same map")
	var safe := true
	var gaps := true
	var hard := true
	for number in 200:
		var map := MapData.generate(number)
		var boxes := map.bounds()
		for i in boxes.size():
			if Config.LAUNCH_POINT.distance_to(Config.LAUNCH_POINT.clamp(boxes[i].position, boxes[i].end)) <= Config.SAFE_RADIUS:
				safe = false
			for j in range(i + 1, boxes.size()):
				if boxes[i].grow(Config.OBSTACLE_GAP - 0.01).intersects(boxes[j]):
					gaps = false
		var off := 0
		for shard in map.shards:
			if shard.x < Config.SAFE_RADIUS:
				safe = false
			if absf(shard.y - MapData.easy_y(shard.x)) > Config.EASY_BAND:
				off += 1
		if off * 3 < map.shards.size():
			hard = false
	_check(safe, "nothing spawns within 30 m of launch")
	_check(gaps, "obstacles always leave a gap")
	_check(hard, "a third of shards are off the easy route")


func _test_scoring() -> void:
	var example := Score.tally(600, 30, true, [3.0, 2.0], 2, 1, 3)
	_check(example.total == 1919 and example.credits == 191, "worked example scores 1919 (%d)" % example.total)
	var ramp := Score.tally(1200, 30, true, [], 0, 0, 0)
	_check(ramp.total == 1175, "plain ramp scores 1175 (%d)" % ramp.total)
	_check(example.total > ramp.total, "a varied run beats a plain ramp")


func _test_crashes() -> void:
	var wall := MapData.new()
	wall.walls.append(Rect2(40, -5, 4, 10))
	var hit := _run_ride(Ride.new(_line([Vector2(-5, 1.5), Vector2(300, 1.5)]), Vector2.ZERO, wall))
	_check(hit.crashed and hit.reason == "Hit a firewall", "firewall crashes")

	var near := MapData.new()
	near.walls.append(Rect2(40, -12, 4, 8.5))
	near.shards.append(Vector2(80, 0))
	var pass_by := Ride.new(_line([Vector2(-5, 1.5), Vector2(900, 1.5)]), Vector2.ZERO, near)
	for i in 800:
		pass_by.step()
	_check(pass_by.near_misses == 1 and pass_by.collected.size() == 1, "near miss and shard count once")

	var cloud := MapData.new()
	cloud.clouds.append(Vector3(30, 0, 15))
	var strokes := _line([Vector2(-5, 1.5), Vector2(900, 1.5)])
	var slow := Ride.new(strokes, Vector2.ZERO, cloud)
	var clean := Ride.new(strokes, Vector2.ZERO)
	for i in 600:
		slow.step()
		clean.step()
	_check(slow.velocity.x < clean.velocity.x - 3.0, "EMP cloud slows the ship")

	var drop := _run_ride(Ride.new(_line([Vector2(-5, 60), Vector2(300, 60)]), Vector2.ZERO))
	_check(drop.reason != "Landed too hard" and not drop.crashed, "no fall damage (%s)" % drop.reason)

	var nose := _run_ride(Ride.new(_line([Vector2(-5, 1.5), Vector2(30, 1.5)]) + _line([Vector2(30, 1.5), Vector2(30, -20)]), Vector2.ZERO))
	_check(nose.reason == "Nose hit the track", "driving into a wall of track crashes (%s)" % nose.reason)

	var flipped := Ride.new(_line([Vector2(-5, 4), Vector2(300, 4)]), Vector2.ZERO)
	flipped.angle = PI
	_run_ride(flipped)
	_check(flipped.reason == "Landed on your nose or cockpit", "upside-down landing crashes (%s)" % flipped.reason)

	var kink := Ride.new(_line([Vector2(-5, 1.5), Vector2(30, 1.5), Vector2(60, -15.8)]), Vector2.ZERO)
	for i in 300:
		kink.step()
	_check(not kink.crashed, "a 30 degree kink is rideable (%s)" % kink.reason)

	var fall := sqrt(2.0 * 13.5 / Config.GRAVITY)
	var spinner := Ride.new(_line([Vector2(-5, 15), Vector2(900, 15)]), Vector2.ZERO)
	spinner.spin = TAU / fall
	for i in 300:
		spinner.step()
	_check(not spinner.crashed and spinner.flips == 1 and spinner.airs.size() == 1, "landed flip and big air both count (%d, %d, %s)" % [spinner.flips, spinner.airs.size(), spinner.reason])


func _test_hangar() -> void:
	DirAccess.remove_absolute(Profile.path)
	var total := 0
	for entry in Config.ITEMS:
		total += entry.price
	_check(total == 14900, "unlocking everything costs 14,900 (%d)" % total)
	var profile := Profile.load_profile()
	_check(profile.equipped.size() == Config.SLOTS.size() and profile.stats() == Config.DEFAULT_STATS, "new player has stock parts")
	_check(not profile.buy("pulse"), "cannot buy without credits")
	profile.earn(1500)
	_check(profile.buy("pulse") and profile.buy("glider") and not profile.buy("pulse"), "buys once and equips")
	var again := Profile.load_profile()
	_check(again.credits == 300 and again.equipped.thrusters == "pulse" and again.equipped.wings == "glider", "unlocks survive a restart")
	var stats := again.stats()
	_check(is_equal_approx(stats.top_speed, 44.0) and is_equal_approx(stats.air_gravity, 0.8), "perks change the ride")

	var flat := _line([Vector2(-5, 1.5), Vector2(900, 1.5)])
	var drift := 0.0
	for i in 20:
		var shifted := Ride.new(_line([Vector2(-5.0 - i * 0.1, 13), Vector2(900, 13)]), Vector2.ZERO)
		for n in 200:
			shifted.step()
		drift = maxf(drift, absf(shifted.velocity.x - Config.LAUNCH_SPEED))
	_check(drift < 1.0, "landing on a join adds no speed (%.2f)" % drift)
	var file := FileAccess.open(Profile.path, FileAccess.WRITE)
	file.store_var({"credits": 10, "owned": ["heavy", "light", "lime"], "equipped": {"armour": "heavy"}})
	file.close()
	var old := Profile.load_profile()
	_check(old.credits == 1210 and old.equipped.body == "plain" and not old.equipped.has("armour"), "armour is refunded")
	old.save()
	_check(Profile.load_profile().credits == 1210, "refunded only once")
	DirAccess.remove_absolute(Profile.path)
	Profile.load_profile().earn(300)
	_check(Ride.new(flat, Vector2.ZERO, null, stats).velocity.x == 24.0, "faster launch")

	var hangar: Control = load("res://scenes/hangar.tscn").instantiate()
	root.add_child(hangar)
	await process_frame
	hangar._choose("lime")
	_check(not hangar.profile.owned.has("lime"), "first tap only asks")
	hangar._choose("lime")
	_check(hangar.profile.equipped.colour == "lime" and hangar.profile.credits == 150, "second tap buys")


func _test_art() -> void:
	DirAccess.remove_absolute(Profile.path)
	_check(Profile.load_profile().equipped.vehicle == "beetle", "Aero Beetle is the default")
	var missing := 0
	for set_of_art: Dictionary in [Config.VEHICLE_ART, Config.BODY_ART, Config.ICON_ART, Config.OBJECT_ART]:
		for path in set_of_art.values():
			if load(path) == null:
				missing += 1
	for layer in Config.BACKGROUNDS:
		if load(layer.file) == null:
			missing += 1
	_check(missing == 0, "every listed picture loads")
	for entry in Config.ITEMS:
		if entry.slot == "vehicle":
			_check(Config.VEHICLE_ART.has(entry.id) and Config.BODY_ANCHORS[entry.id].size() == Config.BODY_ART.size(), "%s has art and anchors" % entry.name)
	var file := FileAccess.open(Profile.path, FileAccess.WRITE)
	file.store_var({"credits": 5, "owned": ["scout", "beetle"], "equipped": {"vehicle": "scout"}})
	file.close()
	var old := Profile.load_profile()
	_check(old.equipped.vehicle == "beetle" and old.owned.has("scout"), "a bought beetle carries over")
	file = FileAccess.open(Profile.path, FileAccess.WRITE)
	file.store_var({"credits": 5, "owned": ["scout"], "equipped": {"vehicle": "scout"}})
	file.close()
	var starter := Profile.load_profile()
	_check(starter.equipped.vehicle == "beetle" and not starter.owned.has("scout"), "old starter is not a free Explorer")


func _test_sound() -> void:
	Sound.path = "user://test_settings.dat"
	DirAccess.remove_absolute(Sound.path)
	var missing := 0
	for effect in Config.EFFECTS + ["music"]:
		if load("res://audio/%s.wav" % effect) == null:
			missing += 1
	_check(missing == 0, "all sounds load")
	_check((load("res://audio/music.wav") as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD, "music loops")
	Sound.set_switches(true, true)
	var title: Control = load("res://scenes/title.tscn").instantiate()
	root.add_child(title)
	await process_frame
	await process_frame
	_check(Sound.music_playing(), "music starts")
	var panel: Control = title.get_node("SettingsPanel")
	title.get_node("Box/Settings").pressed.emit()
	var music: Button = panel.find_child("Music", true, false)
	music.pressed.emit()
	_check(panel.visible and not Sound.music_playing() and Sound.effects_on, "music switch works on its own")
	Sound.music_on = true
	Sound.load_settings()
	_check(not Sound.music_on, "switches are saved")
	music.pressed.emit()
	panel.find_child("Effects", true, false).pressed.emit()
	Sound.played.clear()
	Sound.play("crash")
	_check(Sound.music_playing() and Sound.played.is_empty(), "effects switch works on its own")
	Sound.set_switches(true, true)
	title.queue_free()

	var game: Control = load("res://scenes/game.tscn").instantiate()
	game.save_path = "user://test_sound.dat"
	game.map_path = "user://test_map.dat"
	root.add_child(game)
	await process_frame
	Sound.played.clear()
	game.map = MapData.new()
	game.map.shards.append(Vector2(30, -100))
	game.map.walls.append(Rect2(70, -110, 4, 20))
	game.track.strokes.clear()
	game.track.add_line(PackedVector2Array([Vector2(-5, -98.5), Vector2(200, -98.5)]), false, 0.0)
	game.launch()
	for i in 600:
		game._step_with_sound()
	_check(Sound.played.get("launch") == 1 and Sound.played.get("shard") == 1 and Sound.played.get("crash") == 1, "ride makes launch, shard and crash sounds once %s" % Sound.played)
	game.queue_free()
