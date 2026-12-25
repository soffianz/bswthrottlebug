extends Control
## Three background layers. Each is scaled evenly (never stretched) and every
## other copy is mirrored, so the sides always meet.

var scroll := Vector2.ZERO: # metres the camera is from the launch point
	set(value):
		if value != scroll:
			scroll = value
			queue_redraw()

var city_bottom := 0.0 # overrides where the middle layer sits, if set
var _textures: Array[Texture2D] = []


func _ready() -> void:
	show_behind_parent = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for layer in Config.BACKGROUNDS:
		_textures.append(load(layer.file))


func _draw() -> void:
	for i in _textures.size():
		var layer: Dictionary = Config.BACKGROUNDS[i]
		var texture := _textures[i]
		# Scale 0 means: just tall enough to fill the screen.
		var factor: float = layer.scale if layer.scale > 0.0 else size.y / texture.get_height()
		var area := texture.get_size() * factor
		var base: float = layer.get("content_bottom", texture.get_height()) * factor
		var drift := clampf(-scroll.y * Config.BACKGROUND_PX_PER_M * layer.scroll * 0.2, -layer.up, layer.down)
		var bottom: float = city_bottom if city_bottom > 0.0 and layer.has("content_bottom") else layer.bottom
		var y: float = size.y * bottom - base + drift
		var x := -fposmod(scroll.x * Config.BACKGROUND_PX_PER_M * layer.scroll, area.x * 2.0)
		var copy := 0
		while x < size.x:
			if x + area.x > 0.0:
				var mirrored := copy % 2 == 1
				draw_set_transform(Vector2(x + area.x if mirrored else x, y), 0.0, Vector2(-1 if mirrored else 1, 1))
				_layer(texture, layer, area, factor)
			x += area.x
			copy += 1


## The whole picture, or for a layer with a fade, its top part and then thin
## strips that get fainter. The source file is not changed.
func _layer(texture: Texture2D, layer: Dictionary, area: Vector2, factor: float) -> void:
	if not layer.has("fade_from"):
		draw_texture_rect(texture, Rect2(Vector2.ZERO, area), false, Config.BACKGROUND_DIM)
		return
	var width := float(texture.get_width())
	var from: float = layer.fade_from
	var step: float = (layer.fade_to - from) / 16.0
	draw_texture_rect_region(texture, Rect2(0, 0, area.x, from * factor), Rect2(0, 0, width, from), Config.BACKGROUND_DIM)
	for i in 16:
		var top := from + i * step
		var tint := Config.BACKGROUND_DIM
		tint.a = 1.0 - (i + 1) / 17.0
		draw_texture_rect_region(texture, Rect2(0, top * factor, area.x, step * factor), Rect2(0, top, width, step), tint)
