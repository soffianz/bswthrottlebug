class_name Track
extends RefCounted
## The player's drawing: a list of strokes in world metres, with undo and redo.

var strokes: Array[PackedVector2Array] = []
var _undo: Array = []
var _redo: Array = []


## Call once before a change (a new line, or one eraser drag).
func checkpoint() -> void:
	_undo.append(strokes.duplicate())
	if _undo.size() > Config.UNDO_LIMIT:
		_undo.pop_front()
	_redo.clear()


func undo() -> bool:
	if _undo.is_empty():
		return false
	_redo.append(strokes.duplicate())
	strokes.assign(_undo.pop_back())
	return true


func redo() -> bool:
	if _redo.is_empty():
		return false
	_undo.append(strokes.duplicate())
	strokes.assign(_redo.pop_back())
	return true


func clear() -> void:
	if strokes.is_empty():
		return
	checkpoint()
	strokes.clear()


## Smooths (pencil only), snaps both ends and stores a new line.
func add_line(points: PackedVector2Array, smooth: bool, snap_distance: float) -> bool:
	if points.size() < 2:
		return false
	var line := points.duplicate()
	if smooth:
		for _pass in Config.SMOOTH_PASSES:
			var before := line.duplicate()
			for i in range(1, line.size() - 1):
				line[i] = (before[i - 1] + before[i] * 2.0 + before[i + 1]) / 4.0
	line[0] = snap(line[0], snap_distance)
	line[line.size() - 1] = snap(line[line.size() - 1], snap_distance)
	checkpoint()
	strokes.append(subdivide(line))
	return true


## The nearest existing line end within reach, else the point itself.
func snap(point: Vector2, distance: float) -> Vector2:
	var best := point
	var best_distance := distance
	for stroke in strokes:
		for end in [stroke[0], stroke[stroke.size() - 1]]:
			if point.distance_to(end) <= best_distance:
				best = end
				best_distance = point.distance_to(end)
	return best


static func subdivide(points: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array([points[0]])
	for i in range(1, points.size()):
		var pieces := maxi(1, ceili(points[i - 1].distance_to(points[i]) / Config.SEGMENT_MAX))
		for n in range(1, pieces + 1):
			out.append(points[i - 1].lerp(points[i], float(n) / pieces))
	return out


## Removes points within the radius, splitting lines where needed.
func erase(centre: Vector2, radius: float) -> bool:
	var result: Array[PackedVector2Array] = []
	var changed := false
	for stroke in strokes:
		var piece := PackedVector2Array()
		for point in stroke:
			if point.distance_to(centre) <= radius:
				changed = true
				if piece.size() > 1:
					result.append(piece)
				piece = PackedVector2Array()
			else:
				piece.append(point)
		if piece.size() > 1:
			result.append(piece)
	if changed:
		strokes = result
	return changed


## Closest point on any line, or null when nothing is within reach.
func nearest_point(point: Vector2, reach: float) -> Variant:
	var best: Variant = null
	for stroke in strokes:
		for i in range(1, stroke.size()):
			var close := Geometry2D.get_closest_point_to_segment(point, stroke[i - 1], stroke[i])
			if point.distance_to(close) <= reach:
				reach = point.distance_to(close)
				best = close
	return best


func save(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file:
		file.store_var(strokes)


func restore(path: String) -> void:
	if not FileAccess.file_exists(path):
		return
	var data: Variant = FileAccess.open(path, FileAccess.READ).get_var()
	if data is Array:
		strokes.clear()
		for stroke in data:
			if stroke is PackedVector2Array and stroke.size() > 1:
				strokes.append(stroke)
