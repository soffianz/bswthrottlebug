class_name ShipArt
extends RefCounted
## Draws the vehicle sprite with its body overlay. Looks only.

static var _used := {} # texture path -> opaque area as shares of the canvas
static var _textures := {} # kept, so a sprite is not freed before it is drawn


static func texture_of(path: String) -> Texture2D:
	if not _textures.has(path):
		_textures[path] = load(path)
	return _textures[path]


static func used_share(path: String) -> Rect2:
	if not _used.has(path):
		var image: Image = texture_of(path).get_image()
		var rect := Rect2(image.get_used_rect())
		_used[path] = Rect2(rect.position / Vector2(image.get_size()), rect.size / Vector2(image.get_size()))
	return _used[path]


## Draws around the ship's centre in the canvas's current transform.
## width is the size of the vehicle's full canvas in those units.
static func draw(canvas: CanvasItem, vehicle: String, body: String, width: float) -> void:
	var path: String = Config.VEHICLE_ART[vehicle]
	var texture := texture_of(path)
	var unit := width / 1024.0 # one source pixel
	var height := width * texture.get_height() / texture.get_width()
	# The lowest opaque pixel rests on the track, one ship radius down.
	var radius := width * Config.SHIP_RADIUS / Config.SPRITE_WIDTH_M
	var corner := Vector2(-Config.SPRITE_PIVOT_X * unit, radius - used_share(path).end.y * height)
	canvas.draw_texture_rect(texture, Rect2(corner, Vector2(width, height)), false)
	if not Config.BODY_ART.has(body):
		return
	var extra_path: String = Config.BODY_ART[body]
	var extra := texture_of(extra_path)
	var share := used_share(extra_path)
	var source := Rect2(share.position * extra.get_size(), share.size * extra.get_size())
	var anchor: Vector3 = Config.BODY_ANCHORS[vehicle][body]
	var size := Vector2(anchor.z, anchor.z * source.size.y / source.size.x) * unit
	var stands := body == "antennae" or body == "spoiler"
	var at := corner + Vector2(anchor.x, anchor.y) * unit - Vector2(size.x / 2.0, size.y if stands else size.y / 2.0)
	canvas.draw_texture_rect_region(extra, Rect2(at, size), source)
