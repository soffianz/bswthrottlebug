class_name Score
extends RefCounted
## Turns what happened in a run into points and credits.


static func faded(base: float, count: int) -> float:
	var total := 0.0
	for i in count:
		total += base * pow(Config.REPEAT_FADE, i)
	return total


static func tally(distance: float, moving_seconds: float, finished: bool, airs: Array, flips: int, near: int, shards: int) -> Dictionary:
	var distance_points := roundf(minf(distance, Config.DISTANCE_FULL) + maxf(0.0, distance - Config.DISTANCE_FULL) * Config.DISTANCE_AFTER)
	var time_points := roundf(moving_seconds * Config.POINTS_PER_SECOND)
	var finish := Config.FINISH_BONUS if finished else 0.0
	var air := 0.0
	for i in airs.size():
		air += airs[i] * Config.BIG_AIR_PER_SECOND * pow(Config.REPEAT_FADE, i)
	var flip := faded(Config.FLIP_POINTS, flips)
	var miss := faded(Config.NEAR_MISS_POINTS, near)
	var shard := Config.SHARD_POINTS * shards
	var types := int(air > 0) + int(flips > 0) + int(near > 0) + int(shards > 0)
	var multiplier: float = Config.VARIETY[types]
	var total := roundi(distance_points + time_points + finish + (air + flip + miss + shard) * multiplier)
	return {
		"distance": distance_points, "time": time_points, "finish": finish,
		"air": air, "flips": flip, "near": miss, "shards": shard,
		"multiplier": multiplier, "total": total,
		"credits": total / Config.POINTS_PER_CREDIT,
	}
