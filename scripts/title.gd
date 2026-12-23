extends Control


func _ready() -> void:
	_style($Box/Title, Config.TITLE, Config.TITLE_FONT_SIZE, Config.TITLE_COLOUR)
	_style($Box/Build, "Build %d" % BuildInfo.NUMBER, Config.BUILD_FONT_SIZE, Config.BUILD_COLOUR)
	$Box.add_theme_constant_override("separation", Config.SPACING)


func _style(label: Label, text: String, size: int, colour: Color) -> void:
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", colour)
