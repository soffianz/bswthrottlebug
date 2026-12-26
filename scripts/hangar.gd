class_name Hangar
extends Control
## Buy and equip parts, vehicles and cosmetics.

static var return_scene := "res://scenes/title.tscn"

var profile: Profile
var _credits: Label
var _buttons := {} # item id -> Button
var _asking := ""


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = UI.theme()
	Sound.ensure()
	profile = Profile.load_profile()
	var column := VBoxContainer.new()
	add_child(column)
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.offset_left = 30
	column.offset_right = -30
	column.offset_top = Config.TOP_MARGIN
	column.offset_bottom = -Config.BOTTOM_MARGIN
	column.add_theme_constant_override("separation", 20)

	var top := HBoxContainer.new()
	column.add_child(top)
	var balance := VBoxContainer.new()
	balance.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(balance)
	_label(balance, "◆  CREDITS", Config.UI_FONT_SIZE, Config.GOLD)
	_credits = _label(balance, "", Config.BALANCE_FONT_SIZE, Config.TEXT_COLOUR)
	var back := _button(top, "Back", _back)
	back.custom_minimum_size.x = 220
	back.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.scroll_deadzone = 30
	column.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 18)
	scroll.add_child(list)
	for i in Config.SLOTS.size():
		var slot: String = Config.SLOTS[i]
		var accent: Color = Config.MINT if i % 2 == 0 else Config.BLUE
		_label(list, Config.SLOT_NAMES[slot].to_upper(), Config.UI_FONT_SIZE, Config.MUTED_COLOUR)
		for entry in Config.ITEMS:
			if entry.slot == slot:
				_card(list, entry, accent)
	_refresh()


func _draw() -> void:
	UI.grid(self)


## Name and effect on the left, price or state on the right.
func _card(parent: Node, entry: Dictionary, accent: Color) -> void:
	var card := PanelContainer.new()
	card.mouse_filter = Control.MOUSE_FILTER_PASS
	var style := UI.box(accent)
	style.bg_color = Config.CARD_COLOUR
	style.border_color = Color(accent, 0.3)
	style.border_width_left = 10
	style.set_content_margin_all(24)
	card.add_theme_stylebox_override("panel", style)
	parent.add_child(card)
	var row := HBoxContainer.new()
	card.add_child(row)
	var art := ""
	if Config.USE_ART:
		for set_of_art: Dictionary in [Config.ICON_ART, Config.VEHICLE_ART, Config.BODY_ART]:
			art = set_of_art.get(entry.id, art)
	if art:
		var picture := TextureRect.new()
		picture.texture = load(art)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2(190, 150)
		row.add_child(picture)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(words)
	_label(words, entry.name, Config.BUILD_FONT_SIZE, entry.get("colour", accent))
	if entry.has("note"):
		var note := _label(words, entry.note, 32, Config.MUTED_COLOUR)
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var button := _button(row, "", _choose.bind(entry.id))
	button.custom_minimum_size.x = 300
	button.mouse_filter = Control.MOUSE_FILTER_PASS
	_buttons[entry.id] = button


func _label(parent: Node, text: String, font_size: int, colour: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", colour)
	parent.add_child(label)
	return label


func _button(parent: Node, text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size.y = Config.BUTTON_HEIGHT
	button.add_theme_font_size_override("font_size", Config.UI_FONT_SIZE)
	button.pressed.connect(action)
	parent.add_child(button)
	return button


## Equips an owned item. Buying takes a second tap to confirm.
func _choose(id: String) -> void:
	if profile.owned.has(id):
		profile.equip(id)
		_asking = ""
	elif _asking == id:
		if profile.buy(id):
			Sound.play("unlock")
		_asking = ""
	elif profile.credits >= Profile.item(id).price:
		_asking = id
	_refresh()


func _refresh() -> void:
	_credits.text = str(profile.credits)
	for id in _buttons:
		var entry := Profile.item(id)
		var button: Button = _buttons[id]
		var accent := Config.ROSE
		var state := "BUY\n%d" % entry.price
		if profile.equipped[entry.slot] == id:
			state = "EQUIPPED"
			accent = Config.MINT
		elif profile.owned.has(id):
			state = "EQUIP"
			accent = Config.BLUE
		elif _asking == id:
			state = "CONFIRM\n%d" % entry.price
			accent = Config.GOLD
		elif profile.credits < entry.price:
			state = "%d\nneed %d" % [entry.price, entry.price - profile.credits]
			accent = Config.GREY
		button.text = state
		UI.paint(button, accent, Config.MUTED_COLOUR if accent == Config.GREY else Color.TRANSPARENT)


func _back() -> void:
	get_tree().change_scene_to_file(return_scene)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_back()
