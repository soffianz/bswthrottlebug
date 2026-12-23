class_name Ride
extends RefCounted
## Deterministic ride simulation. One call to step() is 1/120 s. No frame time,
## no randomness and no engine physics, so equal input gives an equal result.

const DT := 1.0 / Config.STEPS_PER_SECOND

var position := Config.LAUNCH_POINT
var velocity := Vector2(Config.LAUNCH_SPEED, 0)
var angle := 0.0
var spin := 0.0
var steps := 0
var distance := 0.0
var finished := false
var reason := ""

var _air_steps := Config.GROUND_GRACE_STEPS
var _a := PackedVector2Array()
var _b := PackedVector2Array()
var _grid := {}
var _ends := {}


func _init(strokes: Array[PackedVector2Array], start := Config.LAUNCH_POINT) -> void:
	position = start
	for stroke in strokes:
		_ends[stroke[0]] = true
		_ends[stroke[stroke.size() - 1]] = true
		for i in range(1, stroke.size()):
			_add_segment(stroke[i - 1], stroke[i])


func _add_segment(a: Vector2, b: Vector2) -> void:
	var index := _a.size()
	_a.append(a)
	_b.append(b)
	var reach := Vector2(Config.SHIP_RADIUS, Config.SHIP_RADIUS)
	var low := ((a.min(b) - reach) / Config.GRID_CELL).floor()
	var high := ((a.max(b) + reach) / Config.GRID_CELL).floor()
	for x in range(int(low.x), int(high.x) + 1):
		for y in range(int(low.y), int(high.y) + 1):
			var key := Vector2i(x, y)
			if not _grid.has(key):
				_grid[key] = []
			_grid[key].append(index)


func grounded() -> bool:
	return _air_steps < Config.GROUND_GRACE_STEPS


func time() -> float:
	return steps * DT


func step() -> void:
	if finished:
		return
	var before := position
	velocity.y += Config.GRAVITY * DT
	position += velocity * DT

	var normal := Vector2.ZERO
	var cell := Vector2i((position / Config.GRID_CELL).floor())
	for index in _grid.get(cell, []):
		var close := Geometry2D.get_closest_point_to_segment(position, _a[index], _b[index])
		var offset := position - close
		var gap := offset.length()
		if gap >= Config.SHIP_RADIUS or gap < 0.0001:
			continue
		var n := offset / gap
		position = close + n * Config.SHIP_RADIUS
		var into := velocity.dot(n)
		if into < 0.0:
			velocity -= n * into
		# Rolling off the tip of a line still bumps the ship but must not
		# change its tilt, or a curved lip could never make it flip.
		if not _ends.has(close):
			normal += n

	if normal != Vector2.ZERO:
		normal = normal.normalized()
		_air_steps = 0
		var speed := maxf(0.0, velocity.length() - Config.ROLL_FRICTION * DT)
		velocity = velocity.normalized() * minf(speed, Config.TOP_SPEED)
		var target := Vector2(-normal.y, normal.x).angle()
		var turn := angle_difference(angle, target) * Config.TILT_RESPONSE
		angle += turn
		spin = lerpf(spin, turn / DT, Config.SPIN_RESPONSE)
	else:
		_air_steps += 1
		velocity = velocity.limit_length(Config.TOP_SPEED * Config.AIR_SPEED_FACTOR)
		angle += spin * DT

	steps += 1
	distance += maxf(0.0, position.x - before.x)
	if position.y > Config.FLOOR_Y:
		_finish("Fell off the map")
	elif steps >= int(Config.RUN_SECONDS * Config.STEPS_PER_SECOND):
		_finish("Full 30 seconds")


func _finish(why: String) -> void:
	finished = true
	reason = why
