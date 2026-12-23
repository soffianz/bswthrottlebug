class_name Config
## Every tuning value lives in this file.

const TITLE := "Throttle Bug"
const TITLE_FONT_SIZE := 130
const BUILD_FONT_SIZE := 56
const TITLE_COLOUR := Color(0.2, 0.95, 1.0)
const BUILD_COLOUR := Color(1.0, 0.35, 0.8)
const SPACING := 48

# --- Physics (metres, seconds; y points down) ---
const STEPS_PER_SECOND := 120
const RUN_SECONDS := 30.0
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
const LAUNCH_POINT := Vector2(0, 0)
const MAP_MIN := Vector2(-60, -200)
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
const PANEL_COLOUR := Color(0.08, 0.05, 0.16, 0.95)
const UI_FONT_SIZE := 40
const BUTTON_HEIGHT := 130.0
const TOP_MARGIN := 90.0
const BOTTOM_MARGIN := 50.0
const TRACK_WIDTH_PX := 7.0
const GLOW_WIDTH_PX := 26.0
const TRACK_COLOUR := Color(0.2, 0.95, 1.0)
const SHIP_COLOUR := Color(1.0, 0.35, 0.8)
const GRID_COLOUR := Color(0.5, 0.4, 1.0, 0.16)
const FLOOR_COLOUR := Color(1.0, 0.25, 0.3)
const GRID_SPACING := 20.0

# --- Crashes ---
const HULL_NOSE := Vector2(2.0, -0.2)
const HULL_COCKPIT := Vector2(0.5, -0.9)
const LANDING_MAX_ANGLE := 1.22 # radians away from the track, about 70 degrees
const LANDING_STRENGTH := 25.0 # m/s straight into the track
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
