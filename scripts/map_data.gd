class_name MapData
extends RefCounted
## Obstacles and pickups, built only from the seed number.

var seed_number := 0
var walls: Array[Rect2] = []
var drones: Array[Dictionary] = [] # {a, b, period}
var clouds: Array[Vector3] = [] # x, y, radius
var shards := PackedVector2Array()


static func easy_y(x: float) -> float:
	return x * Config.EASY_SLOPE


static func generate(number: int) -> MapData:
	var map := MapData.new()
	map.seed_number = number
	var rng := RandomNumberGenerator.new()
	rng.seed = number
	var x := Config.SAFE_RADIUS + 20.0
	while x < Config.MAP_END_X:
		map._add_obstacle(rng, x)
		x += Config.OBSTACLE_EVERY * rng.randf_range(0.7, 1.1)
	map._add_shards(rng, Config.SHARD_HARD, true)
	map._add_shards(rng, Config.SHARD_COUNT - Config.SHARD_HARD, false)
	return map


func _add_obstacle(rng: RandomNumberGenerator, x: float) -> void:
	for _attempt in 10:
		var at := Vector2(x + rng.randf_range(-20, 20), easy_y(x) + rng.randf_range(-Config.OBSTACLE_SPREAD, 30))
		var kind := rng.randf()
		var half := Vector2(rng.randf_range(2, 5), rng.randf_range(4, 10))
		var travel := Vector2(0, rng.randf_range(10, 25))
		var period := rng.randf_range(2.5, 5.0)
		var radius := rng.randf_range(10, 18)
		var box: Rect2
		if kind < 0.45:
			box = Rect2(at - half, half * 2.0)
		elif kind < 0.75:
			box = Rect2(at - travel, travel * 2.0).grow(Config.HIT_RADIUS * 2.0)
		else:
			box = Rect2(at, Vector2.ZERO).grow(radius)
		if not _fits(box):
			continue
		if kind < 0.45:
			walls.append(box)
		elif kind < 0.75:
			drones.append({"a": at - travel, "b": at + travel, "period": period})
		else:
			clouds.append(Vector3(at.x, at.y, radius))
		return


## Every obstacle keeps a clear gap to the others and to the launch point.
func _fits(box: Rect2) -> bool:
	if Config.LAUNCH_POINT.distance_to(Config.LAUNCH_POINT.clamp(box.position, box.end)) <= Config.SAFE_RADIUS:
		return false
	for other in bounds():
		if other.grow(Config.OBSTACLE_GAP).intersects(box):
			return false
	return true


## The space each obstacle can ever occupy.
func bounds() -> Array[Rect2]:
	var out: Array[Rect2] = walls.duplicate()
	for drone in drones:
		var a: Vector2 = drone.a
		out.append(Rect2(a, drone.b - a).grow(Config.HIT_RADIUS * 2.0))
	for cloud in clouds:
		out.append(Rect2(Vector2(cloud.x, cloud.y), Vector2.ZERO).grow(cloud.z))
	return out


## Hard shards sit well above the easy route; the rest sit close to it.
func _add_shards(rng: RandomNumberGenerator, count: int, hard: bool) -> void:
	var added := 0
	while added < count:
		var x := rng.randf_range(Config.SAFE_RADIUS + 5.0, Config.MAP_END_X)
		var off := rng.randf_range(-110, -Config.EASY_BAND - 5.0) if hard else rng.randf_range(-15, 10)
		var at := Vector2(x, easy_y(x) + off)
		var clear := true
		for wall in walls:
			if wall.grow(Config.SHARD_RADIUS).has_point(at):
				clear = false
		if clear:
			shards.append(at)
			added += 1


static func drone_position(drone: Dictionary, time: float) -> Vector2:
	var phase := fposmod(time / float(drone.period), 1.0)
	var a: Vector2 = drone.a
	return a.lerp(drone.b, 1.0 - absf(phase * 2.0 - 1.0))
