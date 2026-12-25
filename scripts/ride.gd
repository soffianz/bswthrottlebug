class_name Ride
extends RefCounted
## Deterministic ride simulation. One call to step() is 1/120 s. No frame time,
## no randomness and no engine physics, so equal input gives an equal result.

const DT := 1.0 / Config.STEPS_PER_SECOND

var position := Config.LAUNCH_POINT
var stats := Config.DEFAULT_STATS
var velocity := Vector2(Config.LAUNCH_SPEED, 0)
var angle := 0.0
var spin := 0.0
var steps := 0
var distance := 0.0
var finished := false
var reason := ""
var crashed := false

var map: MapData
var airs: Array[float] = [] # seconds, big air that landed safely
var flips := 0
var near_misses := 0
var collected := {} # shard index -> true
var moving_steps := 0
var bonus_earned := false
var _anchor := Vector2.ZERO
var _anchor_step := 0
var _start_x := 0.0
var _air_turn := 0.0
var _close := {} # hazard id -> true while inside the near-miss margin
var _missed := {}

var _air_steps := Config.GROUND_GRACE_STEPS
var _a := PackedVector2Array()
var _b := PackedVector2Array()
var _grid := {}
var _ends := {}


func _init(strokes: Array[PackedVector2Array], start := Config.LAUNCH_POINT, layout: MapData = null, perks := Config.DEFAULT_STATS) -> void:
	stats = perks
	velocity = Vector2(stats.launch_speed, 0)
	position = start
	_anchor = start
	_start_x = start.x
	map = layout if layout else MapData.new()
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


func top_speed() -> float:
	return stats.top_speed * stats.speed_factor


func grounded() -> bool:
	return _air_steps < Config.GROUND_GRACE_STEPS


func time() -> float:
	return steps * DT


func step() -> void:
	if finished:
		return
	# Wings only soften gravity in the air.
	velocity.y += Config.GRAVITY * DT * (1.0 if grounded() else stats.air_gravity)
	for cloud in map.clouds:
		if position.distance_to(Vector2(cloud.x, cloud.y)) < cloud.z:
			velocity *= 1.0 - Config.EMP_DRAG * DT
			break
	position += velocity * DT

	var normal := Vector2.ZERO
	var cell := Vector2i((position / Config.GRID_CELL).floor())
	var nearby: Array = _grid.get(cell, [])
	# Nearest piece of track first: where two pieces join, taking them in list
	# order could push at a slant, softening the impact and adding speed.
	for _contact in 3:
		var close := Vector2.ZERO
		var gap := Config.SHIP_RADIUS - 0.0001
		for index in nearby:
			var point := Geometry2D.get_closest_point_to_segment(position, _a[index], _b[index])
			var d := position.distance_to(point)
			if d < gap and d >= 0.0001:
				gap = d
				close = point
		if gap >= Config.SHIP_RADIUS - 0.0001:
			break
		var n := (position - close) / gap
		position = close + n * Config.SHIP_RADIUS
		var into := velocity.dot(n)
		if into < 0.0:
			velocity -= n * into
		# Rolling off the tip of a line still bumps the ship but must not
		# change its tilt, or a curved lip could never make it flip.
		if not _ends.has(close):
			normal += n

	steps += 1
	if normal != Vector2.ZERO:
		normal = normal.normalized()
		var target := Vector2(-normal.y, normal.x).angle()
		if not grounded() and not _land(angle_difference(angle, target)):
			return
		_air_steps = 0
		_air_turn = 0.0
		var speed := maxf(0.0, velocity.length() - Config.ROLL_FRICTION * DT)
		velocity = velocity.normalized() * minf(speed, top_speed())
		var turn := angle_difference(angle, target) * Config.TILT_RESPONSE
		angle += turn
		spin = lerpf(spin, turn / DT, Config.SPIN_RESPONSE)
	else:
		_air_steps += 1
		velocity = velocity.limit_length(top_speed() * Config.AIR_SPEED_FACTOR)
		angle += spin * DT
		_air_turn += spin * DT

	if velocity.length() > Config.MOVING_SPEED:
		moving_steps += 1
	distance = maxf(distance, position.x - _start_x)
	_collect()
	if _hull_hits(nearby):
		_crash("Nose hit the track")
	elif _hazards_hit():
		return
	elif position.y > Config.FLOOR_Y:
		_crash("Fell off the map")
	else:
		_check_bonus_and_stuck()


func _check_bonus_and_stuck() -> void:
	if steps == int(Config.BONUS_SECONDS * Config.STEPS_PER_SECOND):
		bonus_earned = velocity.length() > Config.MOVING_SPEED
	if position.distance_to(_anchor) > Config.STUCK_RADIUS:
		_anchor = position
		_anchor_step = steps
	elif steps - _anchor_step >= int(Config.STUCK_SECONDS * Config.STEPS_PER_SECOND):
		_finish("Ship stopped")


## Judges a touchdown. Air tricks only count if the ship survives it.
func _land(tilt: float) -> bool:
	if absf(tilt) > Config.LANDING_MAX_ANGLE:
		_crash("Landed on your nose or cockpit")
		return false
	var seconds := _air_steps * DT
	if seconds > Config.BIG_AIR_SECONDS:
		airs.append(seconds)
	flips += int(absf(_air_turn) / Config.FLIP_TURN)
	return true


func _hull_hits(nearby: Array) -> bool:
	for point in [Config.HULL_NOSE, Config.HULL_COCKPIT]:
		var tip: Vector2 = position + (point as Vector2).rotated(angle)
		for index in nearby:
			if Geometry2D.segment_intersects_segment(position, tip, _a[index], _b[index]) != null:
				return true
	return false


func _collect() -> void:
	for i in map.shards.size():
		if not collected.has(i) and position.distance_to(map.shards[i]) < Config.SHIP_RADIUS + Config.SHARD_RADIUS:
			collected[i] = true


func _hazards_hit() -> bool:
	for i in map.walls.size():
		var wall := map.walls[i]
		if _pass_hazard(i, position.distance_to(position.clamp(wall.position, wall.end))):
			_crash("Hit a firewall")
			return true
	for i in map.drones.size():
		var at := MapData.drone_position(map.drones[i], time())
		if _pass_hazard(-1 - i, position.distance_to(at) - Config.HIT_RADIUS):
			_crash("Hit a patrol drone")
			return true
	return false


## True on contact. Otherwise counts one near miss per hazard once clear of it.
func _pass_hazard(id: int, gap: float) -> bool:
	if gap < Config.HIT_RADIUS:
		return true
	if gap < Config.NEAR_MISS_MARGIN + Config.HIT_RADIUS:
		_close[id] = true
	elif _close.erase(id) and not _missed.has(id):
		_missed[id] = true
		near_misses += 1
	return false


func score() -> Dictionary:
	return Score.tally(distance, moving_steps * DT, bonus_earned, airs, flips, near_misses, collected.size())


func _crash(why: String) -> void:
	crashed = true
	_finish(why)


func _finish(why: String) -> void:
	finished = true
	reason = why
