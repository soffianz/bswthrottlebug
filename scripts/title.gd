extends Control


func _ready() -> void:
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
	$Box.add_child(play)
	var hangar := play.duplicate(0) as Button
	hangar.name = "Hangar"
	hangar.text = "Hangar"
	hangar.pressed.connect(func() -> void:
		Hangar.return_scene = "res://scenes/title.tscn"
		get_tree().change_scene_to_file("res://scenes/hangar.tscn"))
	$Box.add_child(hangar)


func _style(label: Label, text: String, size: int, colour: Color) -> void:
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", colour)
