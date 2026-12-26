class_name Sound
extends Node
## Music and effects, with a saved on/off switch for each. One copy lives under
## the root so the music carries on between screens.

static var path := Config.SETTINGS_PATH
static var music_on := true
static var effects_on := true
static var played := {} # effect name -> times asked for, used by the tests
static var _node: Sound

var _music: AudioStreamPlayer
var _voices: Array[AudioStreamPlayer] = []
var _next := 0


## Call from any screen's _ready. Safe to call repeatedly.
static func ensure() -> void:
	if is_instance_valid(_node):
		return
	load_settings()
	_node = Sound.new()
	_node.name = "Sound"
	(Engine.get_main_loop() as SceneTree).root.add_child.call_deferred(_node)


static func load_settings() -> void:
	var data: Variant = null
	if FileAccess.file_exists(path):
		data = FileAccess.open(path, FileAccess.READ).get_var()
	if data is Dictionary:
		music_on = data.get("music", true)
		effects_on = data.get("effects", true)


static func set_switches(music: bool, effects: bool) -> void:
	music_on = music
	effects_on = effects
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file:
		file.store_var({"music": music, "effects": effects})
	if is_instance_valid(_node) and _node.is_inside_tree():
		_node._apply_music()


static func play(effect: String) -> void:
	if not effects_on:
		return
	played[effect] = played.get(effect, 0) + 1
	if is_instance_valid(_node) and _node.is_inside_tree():
		var voice := _node._voices[_node._next]
		_node._next = (_node._next + 1) % _node._voices.size()
		voice.stream = load("res://audio/%s.wav" % effect)
		voice.play()


static func music_playing() -> bool:
	return is_instance_valid(_node) and _node.is_inside_tree() and _node._music.playing


func _ready() -> void:
	_music = AudioStreamPlayer.new()
	_music.stream = load("res://audio/music.wav")
	_music.volume_db = Config.MUSIC_DB
	add_child(_music)
	for i in Config.EFFECT_VOICES:
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		_voices.append(voice)
	_apply_music()


func _apply_music() -> void:
	if not music_on:
		_music.stop()
	elif not _music.playing:
		_music.play()
