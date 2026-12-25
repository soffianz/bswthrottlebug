class_name UI
extends RefCounted
## Shared look: dark teal, thin glowing borders, one accent colour per thing.


static func box(accent: Color, fill := 0.08) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Config.BG_COLOUR.lerp(accent, fill)
	style.border_color = Color(accent, 0.65)
	style.set_border_width_all(Config.BORDER)
	style.set_corner_radius_all(Config.CORNER)
	style.set_content_margin_all(14)
	return style


static func paint(button: Button, accent: Color, text := Color.TRANSPARENT) -> void:
	var ink := accent if text == Color.TRANSPARENT else text
	button.add_theme_stylebox_override("normal", box(accent))
	button.add_theme_stylebox_override("hover", box(accent))
	button.add_theme_stylebox_override("pressed", box(accent, 0.3))
	for state in ["font_color", "font_hover_color", "font_pressed_color"]:
		button.add_theme_color_override(state, ink)


static func theme() -> Theme:
	var out := Theme.new()
	for state in ["normal", "hover"]:
		out.set_stylebox(state, "Button", box(Config.GREY))
	out.set_stylebox("pressed", "Button", box(Config.MINT, 0.3))
	out.set_color("font_color", "Button", Config.TEXT_COLOUR)
	out.set_color("font_hover_color", "Button", Config.TEXT_COLOUR)
	out.set_color("font_color", "Label", Config.TEXT_COLOUR)
	return out


static func grid(canvas: Control) -> void:
	var gap := 108.0
	for i in int(canvas.size.x / gap) + 1:
		canvas.draw_line(Vector2(i * gap, 0), Vector2(i * gap, canvas.size.y), Config.GRID_COLOUR, 2.0)
	for i in int(canvas.size.y / gap) + 1:
		canvas.draw_line(Vector2(0, i * gap), Vector2(canvas.size.x, i * gap), Config.GRID_COLOUR, 2.0)
