extends SceneTree
## Headless tests: godot --headless --path . -s test/run_tests.gd

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var screen: Control = load("res://scenes/title.tscn").instantiate()
	root.add_child(screen)
	await process_frame
	_check(screen.get_node("Box/Title").text == "Throttle Bug", "title text")
	_check(screen.get_node("Box/Build").text == "Build %d" % BuildInfo.NUMBER, "build number text")
	_check(ProjectSettings.get_setting("display/window/size/viewport_width") == 1080, "base width")
	_check(ProjectSettings.get_setting("display/window/size/viewport_height") == 2340, "base height")
	_check(ProjectSettings.get_setting("display/window/handheld/orientation") == 1, "portrait")
	print("FAILED: %d" % _failures if _failures else "ALL PASSED")
	quit(1 if _failures else 0)


func _check(ok: bool, label: String) -> void:
	print(("ok   " if ok else "FAIL ") + label)
	if not ok:
		_failures += 1
