class_name Config
## Every tuning value lives in this file.

const TITLE := "Throttle Bug"
const TITLE_FONT_SIZE := 130
const BUILD_FONT_SIZE := 56
const TITLE_COLOUR := Color("5cf0ff")
const BUILD_COLOUR := Color("e8fffb")
const SPACING := 48

# --- Physics (metres, seconds; y points down) ---
const STEPS_PER_SECOND := 120
# Runs have no time limit. Still moving at this time earns the bonus once.
const BONUS_SECONDS := 30.0
# A ship that stays within this radius for this long has stopped.
const STUCK_RADIUS := 2.0
const STUCK_SECONDS := 3.0
const GRAVITY := 20.0
const TOP_SPEED := 40.0
const AIR_SPEED_FACTOR := 1.5
const LAUNCH_SPEED := 20.0
const ROLL_FRICTION := 0.8
const SHIP_RADIUS := 1.5
const SHIP_LENGTH := 5.0
const GROUND_GRACE_STEPS := 4
const TILT_RESPONSE := 0.25
const SPIN_RESPONSE := 0.05
const GRID_CELL := 10.0

# --- Map ---
const LAUNCH_POINT := Vector2(0, -100)
const MAP_MIN := Vector2(-60, -300)
const FLOOR_Y := 300.0
const MAP_MAX_X := 1500.0

# --- Drawing ---
const POINT_SPACING_PX := 10.0
const POINT_SPACING_MIN := 0.4
const SEGMENT_MAX := 2.0
const SMOOTH_PASSES := 2
const SNAP_PX := 45.0
const ERASE_PX := 45.0
const UNDO_LIMIT := 100
const SAVE_PATH := "user://drawing.dat"

# --- Camera (zoom is screen pixels per metre) ---
const DRAW_ZOOM := 8.0
const DRAW_OFFSET := Vector2(40, 15)
const MIN_ZOOM := 0.6
const MAX_ZOOM := 40.0
const RIDE_ZOOM := 14.0
const RIDE_ZOOM_FAR := 6.0
const RIDE_ANCHOR := Vector2(0.3, 0.33)
const ZOOM_HEIGHT := 60.0
const ZOOM_EASE := 2.5

# --- Look ---
const PANEL_COLOUR := Color("24104af2")
const UI_FONT_SIZE := 40
const BUTTON_HEIGHT := 130.0
const TOP_MARGIN := 90.0
const BOTTOM_MARGIN := 50.0
const TRACK_WIDTH_PX := 7.0
const GLOW_WIDTH_PX := 26.0
const TRACK_COLOUR := Color("5cf0ff")
const SHIP_COLOUR := Color(1.0, 0.35, 0.8)
const GRID_COLOUR := Color(0.6, 0.7, 1.0, 0.07)
const FLOOR_COLOUR := Color(1.0, 0.25, 0.3)
const GRID_SPACING := 20.0

# --- Crashes ---
const HULL_NOSE := Vector2(2.0, -0.2)
const HULL_COCKPIT := Vector2(0.5, -0.9)
const LANDING_MAX_ANGLE := 1.22 # radians away from the track, about 70 degrees
const HIT_RADIUS := 1.2

# --- Map objects ---
const SAFE_RADIUS := 30.0
const OBSTACLE_GAP := 10.0
const OBSTACLE_EVERY := 70.0
const OBSTACLE_SPREAD := 70.0
const EASY_SLOPE := 0.18
const EASY_BAND := 40.0
const SHARD_COUNT := 36
const SHARD_HARD := 14
const SHARD_RADIUS := 2.0
const EMP_DRAG := 1.0
const MAP_END_X := 1450.0

# --- Scoring ---
const DISTANCE_FULL := 500.0
const DISTANCE_AFTER := 0.25
const POINTS_PER_SECOND := 10.0
const MOVING_SPEED := 1.0
const FINISH_BONUS := 200.0
const BIG_AIR_SECONDS := 1.0
const BIG_AIR_PER_SECOND := 20.0
const FLIP_POINTS := 100.0
const FLIP_TURN := 5.76 # 330 degrees counts as a full flip
const NEAR_MISS_POINTS := 25.0
const NEAR_MISS_MARGIN := 3.0
const SHARD_POINTS := 50.0
const REPEAT_FADE := 0.8
const VARIETY := [1.0, 1.0, 1.25, 1.5, 2.0] # by number of trick types
const POINTS_PER_CREDIT := 10

const MAP_PATH := "user://map.dat"
const WALL_COLOUR := Color(1.0, 0.45, 0.15)
const DRONE_COLOUR := Color(1.0, 0.2, 0.3)
const CLOUD_COLOUR := Color(0.6, 0.45, 1.0, 0.22)
const SHARD_COLOUR := Color(1.0, 0.9, 0.3)

# --- Hangar ---
const PROFILE_PATH := "user://profile.dat"
const SLOTS := ["thrusters", "body", "wings", "vehicle", "colour", "trail", "glow"]
const SLOT_NAMES := {"thrusters": "Thrusters", "body": "Body", "wings": "Wings",
	"vehicle": "Vehicles", "colour": "Trail colours", "trail": "Engine trails", "glow": "Track glow"}
const DEFAULT_STATS := {"top_speed": TOP_SPEED, "launch_speed": LAUNCH_SPEED, "air_gravity": 1.0, "speed_factor": 1.0}
## The first item in each slot is free and equipped from the start.
const ITEMS := [
	{"id": "stock", "slot": "thrusters", "name": "Stock", "price": 0, "note": "Top speed 40 m/s"},
	{"id": "pulse", "slot": "thrusters", "name": "Pulse Core", "price": 300, "note": "Top speed 44, faster launch",
		"stats": {"top_speed": 44.0, "launch_speed": 24.0}},
	{"id": "ion", "slot": "thrusters", "name": "Ion Reactor", "price": 900, "note": "Top speed 48, fastest launch",
		"stats": {"top_speed": 48.0, "launch_speed": 28.0}},
	{"id": "plain", "slot": "body", "name": "Plain", "price": 0},
	{"id": "stripes", "slot": "body", "name": "Racing stripes", "price": 300},
	{"id": "antennae", "slot": "body", "name": "Antennae", "price": 300},
	{"id": "spoiler", "slot": "body", "name": "Spoiler", "price": 300},
	{"id": "halo", "slot": "body", "name": "Halo", "price": 300},
	{"id": "nowings", "slot": "wings", "name": "None", "price": 0, "note": "No change"},
	{"id": "stub", "slot": "wings", "name": "Stub", "price": 300, "note": "-10% air gravity, -3% top speed",
		"stats": {"air_gravity": 0.9, "speed_factor": 0.97}},
	{"id": "glider", "slot": "wings", "name": "Energy Glider", "price": 900, "note": "-20% air gravity, -6% top speed",
		"stats": {"air_gravity": 0.8, "speed_factor": 0.94}},
	{"id": "beetle", "slot": "vehicle", "name": "Aero Beetle", "price": 0},
	{"id": "hoverbike", "slot": "vehicle", "name": "Pulse Rider", "price": 1500},
	{"id": "hauler", "slot": "vehicle", "name": "Cargo Hauler", "price": 2500},
	{"id": "scout", "slot": "vehicle", "name": "Aero Explorer", "price": 4000},
	{"id": "pink", "slot": "colour", "name": "Pink", "price": 0, "colour": Color(1.0, 0.35, 0.8)},
	{"id": "lime", "slot": "colour", "name": "Lime", "price": 150, "colour": Color(0.6, 1.0, 0.2)},
	{"id": "amber", "slot": "colour", "name": "Amber", "price": 150, "colour": Color(1.0, 0.7, 0.1)},
	{"id": "red", "slot": "colour", "name": "Red", "price": 150, "colour": Color(1.0, 0.25, 0.25)},
	{"id": "violet", "slot": "colour", "name": "Violet", "price": 150, "colour": Color(0.65, 0.4, 1.0)},
	{"id": "ice", "slot": "colour", "name": "Ice", "price": 150, "colour": Color(0.75, 0.95, 1.0)},
	{"id": "gold", "slot": "colour", "name": "Gold", "price": 150, "colour": Color(1.0, 0.85, 0.35)},
	{"id": "notrail", "slot": "trail", "name": "None", "price": 0},
	{"id": "ribbon", "slot": "trail", "name": "Ribbon", "price": 300},
	{"id": "sparks", "slot": "trail", "name": "Sparks", "price": 300},
	{"id": "pixels", "slot": "trail", "name": "Pixels", "price": 300},
	{"id": "rings", "slot": "trail", "name": "Rings", "price": 300},
	{"id": "classic", "slot": "glow", "name": "Classic", "price": 0},
	{"id": "plasma", "slot": "glow", "name": "Plasma", "price": 400},
	{"id": "rails", "slot": "glow", "name": "Twin rails", "price": 400},
	{"id": "heartbeat", "slot": "glow", "name": "Heartbeat", "price": 400},
]
## Vehicle outlines in half-lengths (x) and ship radii (y). Looks only.
const SHAPES := {
	"scout": [Vector2(1, 0.4), Vector2(-1, 0.9), Vector2(-0.6, 0), Vector2(-1, -0.8)],
	"hoverbike": [Vector2(1, 0), Vector2(0.5, 0.7), Vector2(-1, 0.7), Vector2(-0.8, 0.1), Vector2(-0.1, 0.1), Vector2(0.3, -0.8), Vector2(0.5, -0.1)],
	"hauler": [Vector2(1, 0), Vector2(1, 0.8), Vector2(-1, 0.8), Vector2(-1, -0.9), Vector2(0.3, -0.9), Vector2(0.5, 0)],
	"beetle": [Vector2(1, 0.2), Vector2(0.8, 0.7), Vector2(-0.9, 0.7), Vector2(-1, 0.1), Vector2(-0.6, -0.6), Vector2(-0.1, -1.0), Vector2(0.4, -0.7), Vector2(0.6, -0.1)],
}
const TRAIL_POINTS := 24
## Removed parts and what they cost, so old saves get their credits back.
const RETIRED := {"light": 300, "heavy": 900}

# --- Interface palette ---
const BG_COLOUR := Color("150a33")
const CARD_COLOUR := Color("2b1459ee")
const TEXT_COLOUR := Color("fff4fd")
const MUTED_COLOUR := Color("b9a6e0")
const MINT := Color("5cf0ff")
const BLUE := Color("ff4fc3")
const GOLD := Color("ffcc33")
const ROSE := Color("ff4fc3")
const GREY := Color("7a63ad")
const CORNER := 18
const BORDER := 3
const BALANCE_FONT_SIZE := 90

# --- Artwork ---
const USE_ART := true # false brings back the plain placeholder shapes
const VEHICLE_ART := {
	"beetle": "res://art/vehicles/aero_beetle.png",
	"scout": "res://art/vehicles/aero_explorer.png",
	"hoverbike": "res://art/vehicles/pulse_rider.png",
	"hauler": "res://art/vehicles/cargo_hauler.png",
}
const BODY_ART := {
	"stripes": "res://art/body/body_stripes.png",
	"antennae": "res://art/body/body_antennae.png",
	"spoiler": "res://art/body/body_spoiler.png",
	"halo": "res://art/body/body_halo.png",
}
## Keyed by item id.
const ICON_ART := {
	"pulse": "res://art/icons/icon_pulse.png",
	"ion": "res://art/icons/icon_ion.png",
	"stub": "res://art/icons/icon_stub.png",
	"glider": "res://art/icons/icon_glider.png",
}
## Sprite size. Looks only: the hitbox does not change.
const SPRITE_WIDTH_M := 9.0 # the whole 1024 px canvas, engine flame included
const SPRITE_MIN_PX := 160.0
const SPRITE_PIVOT_X := 590.0 # canvas pixel that sits on the ship's centre
## Where each overlay goes, in vehicle canvas pixels: x, y, width. Stripes and
## halo are centred there; antennae and spoiler stand on it.
const BODY_ANCHORS := {
	"beetle": {"stripes": Vector3(520, 265, 170), "antennae": Vector3(720, 215, 200), "spoiler": Vector3(330, 310, 260), "halo": Vector3(790, 75, 250)},
	"scout": {"stripes": Vector3(440, 390, 150), "antennae": Vector3(690, 165, 190), "spoiler": Vector3(230, 260, 250), "halo": Vector3(800, 85, 250)},
	"hoverbike": {"stripes": Vector3(480, 315, 130), "antennae": Vector3(650, 210, 180), "spoiler": Vector3(180, 185, 240), "halo": Vector3(780, 55, 240)},
	"hauler": {"stripes": Vector3(390, 250, 200), "antennae": Vector3(790, 150, 190), "spoiler": Vector3(230, 135, 260), "halo": Vector3(830, 70, 250)},
}
## Background layers: file, even scale, scroll speed, where its bottom sits
## (share of screen height), and how far it may drift up or down in pixels.
const BACKGROUNDS := [
	{"file": "res://art/background/bg_far.png", "scroll": 0.2, "scale": 0.0, "bottom": 1.0, "up": 0.0, "down": 0.0},
	{"file": "res://art/background/bg_middle.png", "scroll": 0.5, "scale": 1.5, "content_bottom": 835.0, "bottom": 0.74,
		# The file has a checkerboard painted under the city; fade out above it.
		"fade_from": 680.0, "fade_to": 728.0, "up": 90.0, "down": 90.0},
	{"file": "res://art/background/bg_near.png", "scroll": 1.0, "scale": 1.4, "bottom": 1.0, "up": 0.0, "down": 220.0},
]
const BACKGROUND_PX_PER_M := 8.0
const BACKGROUND_DIM := Color(0.72, 0.72, 0.78)
const OBJECT_ART := {
	"firewall": "res://art/objects/firewall.png",
	"drone": "res://art/objects/drone.png",
	"cloud": "res://art/objects/emp_cloud.png",
	"shard": "res://art/objects/data_shard.png",
}
## Sizes are looks only; hit areas stay as they were.
const DRONE_WIDTH_M := 6.0
const DRONE_MIN_PX := 64.0
const SHARD_HEIGHT_M := 5.2
const SHARD_MIN_PX := 34.0
const CLOUD_ALPHA := 0.8

# --- Title screen (shares of screen height, taken from the mock-up) ---
const HEADER_ART := "res://art/menu/header.png"
const TITLE_BOX_TOP := 0.66
const TITLE_CITY_BOTTOM := 0.84

# --- Sound ---
const SETTINGS_PATH := "user://settings.dat"
const EFFECTS := ["draw", "launch", "land", "flip", "shard", "near_miss", "crash", "unlock"]
const MUSIC_DB := -8.0
const EFFECT_VOICES := 6
const LAND_SOUND_AIR_SECONDS := 0.25
