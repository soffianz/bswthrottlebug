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
	profile = Profile.load_profile()
	var column := VBoxContainer.new()
	add_child(column)
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.offset_top = Config.TOP_MARGIN
	column.offset_bottom = -Config.BOTTOM_MARGIN

	var top := HBoxContainer.new()
	column.add_child(top)
	var back := _button(top, "Back", _back)
	back.custom_minimum_size.x = 220
	_credits = _label(top, "")
	_credits.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.scroll_deadzone = 30
	column.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	for slot in Config.SLOTS:
		_label(list, Config.SLOT_NAMES[slot]).add_theme_color_override("font_color", Config.TITLE_COLOUR)
		for entry in Config.ITEMS:
			if entry.slot == slot:
				var button := _button(list, "", _choose.bind(entry.id))
				button.mouse_filter = Control.MOUSE_FILTER_PASS
				_buttons[entry.id] = button
	_refresh()


func _label(parent: Node, text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", Config.BUILD_FONT_SIZE)
	parent.add_child(label)
	return label


func _button(parent: Node, text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size.y = Config.BUTTON_HEIGHT * 1.2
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
		profile.buy(id)
		_asking = ""
	elif profile.credits >= Profile.item(id).price:
		_asking = id
	_refresh()


func _refresh() -> void:
	_credits.text = "%d credits" % profile.credits
	for id in _buttons:
		var entry := Profile.item(id)
		var button: Button = _buttons[id]
		var state := "%d credits" % entry.price
		if profile.equipped[entry.slot] == id:
			state = "EQUIPPED"
		elif profile.owned.has(id):
			state = "Tap to equip"
		elif _asking == id:
			state = "Tap again to buy"
		elif profile.credits < entry.price:
			state = "%d credits (need %d more)" % [entry.price, entry.price - profile.credits]
		var lines: Array = [entry.name]
		if entry.has("note"):
			lines.append(entry.note)
		lines.append(state)
		button.text = "\n".join(lines)
		var tint: Color = entry.get("colour", Color.WHITE)
		if profile.equipped[entry.slot] == id and not entry.has("colour"):
			tint = Config.SHIP_COLOUR
		button.add_theme_color_override("font_color", tint)
		button.add_theme_color_override("font_hover_color", tint)


func _back() -> void:
	get_tree().change_scene_to_file(return_scene)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_back()
