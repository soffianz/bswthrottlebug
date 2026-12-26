extends Control


func _ready() -> void:
	theme = UI.theme()
	Sound.ensure()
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
	_build_settings()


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


## A small gear under Hangar that opens the two sound switches.
func _build_settings() -> void:
	var gear := Button.new()
	gear.name = "Settings"
	gear.custom_minimum_size = Vector2(130, 110)
	gear.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	gear.focus_mode = Control.FOCUS_NONE
	UI.paint(gear, Config.MINT)
	gear.draw.connect(func() -> void:
		var middle := gear.size / 2.0
		for i in 8:
			var out := Vector2.from_angle(i * TAU / 8.0)
			gear.draw_line(middle + out * 20.0, middle + out * 36.0, Config.TEXT_COLOUR, 13.0, true)
		gear.draw_arc(middle, 20.0, 0.0, TAU, 32, Config.TEXT_COLOUR, 13.0, true))
	$Box.add_child(gear)

	var centre := CenterContainer.new()
	centre.name = "SettingsPanel"
	add_child(centre)
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = 800
	var back := UI.box(Config.MINT)
	back.bg_color = Config.PANEL_COLOUR
	back.set_content_margin_all(40)
	panel.add_theme_stylebox_override("panel", back)
	centre.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 24)
	panel.add_child(column)
	var music := _panel_button(column, "Music")
	var effects := _panel_button(column, "Effects")
	var close := _panel_button(column, "Close")
	var show_state := func() -> void:
		music.text = "Music: %s" % ("On" if Sound.music_on else "Off")
		effects.text = "Effects: %s" % ("On" if Sound.effects_on else "Off")
	Sound.load_settings()
	show_state.call()
	music.pressed.connect(func() -> void:
		Sound.set_switches(not Sound.music_on, Sound.effects_on)
		show_state.call())
	effects.pressed.connect(func() -> void:
		Sound.set_switches(Sound.music_on, not Sound.effects_on)
		show_state.call())
	close.pressed.connect(centre.hide)
	gear.pressed.connect(centre.show)
	centre.hide()


func _panel_button(parent: Node, label: String) -> Button:
	var button := Button.new()
	button.name = label
	button.text = label
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size.y = Config.BUTTON_HEIGHT
	button.add_theme_font_size_override("font_size", Config.BUILD_FONT_SIZE)
	parent.add_child(button)
	return button


func _style(label: Label, text: String, size: int, colour: Color) -> void:
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", colour)
	label.add_theme_color_override("font_outline_color", Config.BG_COLOUR)
	label.add_theme_constant_override("outline_size", 20)


func _draw() -> void:
	if not Config.USE_ART:
		UI.grid(self)
