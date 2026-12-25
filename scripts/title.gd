extends Control


func _ready() -> void:
	theme = UI.theme()
	if Config.USE_ART:
		var backdrop: Control = load("res://scripts/backdrop.gd").new()
		add_child(backdrop)
		move_child(backdrop, 0)
	var orbit: Control = load("res://scripts/orbit.gd").new()
	add_child(orbit)
	orbit.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	orbit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	move_child(orbit, 0)
	# Sit the words and buttons below the rings.
	$Box.anchor_top = 0.42
	_style($Box/Title, Config.TITLE, Config.TITLE_FONT_SIZE, Config.TITLE_COLOUR)
	_style($Box/Build, "Build %d" % BuildInfo.NUMBER, Config.BUILD_FONT_SIZE, Config.BUILD_COLOUR)
	$Box.add_theme_constant_override("separation", Config.SPACING)
	var play := Button.new()
	play.name = "Play"
	play.text = "Play"
	play.custom_minimum_size = Vector2(500, Config.BUTTON_HEIGHT * 1.4)
	play.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	play.add_theme_font_size_override("font_size", Config.BUILD_FONT_SIZE)
	play.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/game.tscn"))
	UI.paint(play, Config.MINT)
	$Box.add_child(play)
	var hangar := play.duplicate(0) as Button
	hangar.name = "Hangar"
	hangar.text = "Hangar"
	hangar.pressed.connect(func() -> void:
		Hangar.return_scene = "res://scenes/title.tscn"
		get_tree().change_scene_to_file("res://scenes/hangar.tscn"))
	UI.paint(hangar, Config.GOLD)
	$Box.add_child(hangar)


func _style(label: Label, text: String, size: int, colour: Color) -> void:
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", colour)
	label.add_theme_color_override("font_outline_color", Config.BG_COLOUR)
	label.add_theme_constant_override("outline_size", 20)


func _draw() -> void:
	if not Config.USE_ART:
		UI.grid(self)
