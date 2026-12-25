class_name Profile
extends RefCounted
## Credits, unlocks and what is equipped. Saved on the device only.

static var path := Config.PROFILE_PATH

var credits := 0
var owned := {} # item id -> true
var equipped := {} # slot -> item id


static func item(id: String) -> Dictionary:
	for entry in Config.ITEMS:
		if entry.id == id:
			return entry
	return {}


static func load_profile() -> Profile:
	var profile := Profile.new()
	for entry in Config.ITEMS:
		if entry.price == 0:
			profile.owned[entry.id] = true
			profile.equipped[entry.slot] = entry.id
	var data: Variant = null
	if FileAccess.file_exists(path):
		data = FileAccess.open(path, FileAccess.READ).get_var()
	if data is Dictionary:
		profile.credits = int(data.get("credits", 0))
		var old := int(data.get("version", 1)) < 2
		var had: Array = data.get("owned", [])
		for id in had:
			# The free starter changed from scout to beetle. A beetle that was
			# paid for becomes the vehicle now at its price.
			if old and id == "scout":
				continue
			if old and id == "beetle":
				profile.owned["scout"] = true
			if not item(id).is_empty():
				profile.owned[id] = true
			# Refund parts that no longer exist. The next save drops them.
			profile.credits += Config.RETIRED.get(id, 0)
		var saved: Dictionary = data.get("equipped", {})
		if old and saved.get("vehicle") == "scout":
			saved.erase("vehicle") # the old starter; the beetle takes over
		for slot in saved:
			if profile.owned.has(saved[slot]) and item(saved[slot]).get("slot") == slot:
				profile.equipped[slot] = saved[slot]
	return profile


## Written to a second file first, so closing the app mid-save loses nothing.
func save() -> void:
	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if not file:
		return
	file.store_var({"version": 2, "credits": credits, "owned": owned.keys(), "equipped": equipped})
	file.close()
	DirAccess.rename_absolute(path + ".tmp", path)


func buy(id: String) -> bool:
	var entry := item(id)
	if entry.is_empty() or owned.has(id) or credits < entry.price:
		return false
	credits -= entry.price
	owned[id] = true
	equipped[entry.slot] = id
	save()
	return true


func equip(id: String) -> bool:
	if not owned.has(id):
		return false
	equipped[item(id).slot] = id
	save()
	return true


func earn(amount: int) -> void:
	credits += amount
	save()


## How the equipped perks change the ride.
func stats() -> Dictionary:
	var out := Config.DEFAULT_STATS.duplicate()
	for slot in equipped:
		out.merge(item(equipped[slot]).get("stats", {}), true)
	return out


func colour() -> Color:
	return item(equipped.colour).colour
