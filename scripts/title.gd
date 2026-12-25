extends Control


func _ready() -> void:
	theme = UI.theme()
	if Config.USE_ART:
		var backdrop: Control = load("res://scripts/backdrop.gd").new()
		backdrop.city_bottom = Config.TITLE_CITY_BOTTOM
		add_child(backdrop)
		move_child(backdrop, 0)
		_use_art_layout()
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


## The mock-up's header picture on top, with live buttons underneath.
func _use_art_layout() -> void:
	var header := TextureRect.new()
	header.name = "Header"
	header.texture = load(Config.HEADER_ART)
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	header.stretch_mode = TextureRect.STRETCH_SCALE
	add_child(header)
	move_child(header, 1) # above the background, below the buttons
	var width := get_viewport_rect().size.x
	header.size = Vector2(width, width * header.texture.get_height() / header.texture.get_width())
	$Box.anchor_top = Config.TITLE_BOX_TOP
	$Box.alignment = BoxContainer.ALIGNMENT_BEGIN
	$Box/Title.hide() # the lettering is in the header picture


func _style(label: Label, text: String, size: int, colour: Color) -> void:
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", colour)
	label.add_theme_color_override("font_outline_color", Config.BG_COLOUR)
	label.add_theme_constant_override("outline_size", 20)


func _draw() -> void:
	if not Config.USE_ART:
		UI.grid(self)
