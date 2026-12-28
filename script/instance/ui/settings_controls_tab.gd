extends VBoxContainer

class_name SettingsControlsTab

const SettingsStyleScript = preload("res://script/instance/ui/settings_style.gd")

var _font_resource = null
var _blank_button_textures = null
var _keybind_buttons = {}
var _gamepad_buttons = {}
var _pending_keybinds = {}
var _pending_gamepad_binds = {}
var _listening_action = null
var _listening_mode = ""
var _first_focus_target = null

func init(font_resource, blank_button_textures):
	_font_resource = font_resource
	_blank_button_textures = blank_button_textures
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 14)
	_build_ui()
	return self

func is_listening():
	return _listening_action != null

func get_first_focus_target():
	return _first_focus_target

func _build_ui():
	var controls_header = Label.new()
	controls_header.text = "Keybinds (click to rebind)"
	SettingsStyleScript.style_label(controls_header, _font_resource, 22, SettingsStyleScript.HEADER_INK)
	add_child(controls_header)

	_pending_keybinds = OD.Settings.get_keybinds() if OD != null and OD.Settings != null else {}
	_pending_gamepad_binds = OD.Settings.get_gamepad_binds() if OD != null and OD.Settings != null else {}

	var keybind_grid = GridContainer.new()
	keybind_grid.columns = 3
	keybind_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	keybind_grid.add_theme_constant_override("h_separation", 18)
	keybind_grid.add_theme_constant_override("v_separation", 8)
	add_child(keybind_grid)

	for column_title in ["Action", "Keyboard", "Gamepad"]:
		var header_label = Label.new()
		header_label.text = column_title
		SettingsStyleScript.style_label(header_label, _font_resource, 20, SettingsStyleScript.HEADER_INK)
		keybind_grid.add_child(header_label)

	var action_names = _pending_keybinds.keys()
	action_names.sort()
	for action_name in action_names:
		var action_label = Label.new()
		action_label.text = action_name.replace("_", " ").capitalize()
		action_label.custom_minimum_size = Vector2(180, 0)
		action_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		SettingsStyleScript.style_label(action_label, _font_resource, 19)
		keybind_grid.add_child(action_label)

		var keyboard_button = SettingsStyleScript.make_button(
			OS.get_keycode_string(_pending_keybinds[action_name]),
			_font_resource,
			_blank_button_textures,
			18,
			Vector2(170, 34)
		)
		keyboard_button.pressed.connect(_on_keybind_button_pressed.bind(action_name, "keyboard"))
		keybind_grid.add_child(keyboard_button)
		_keybind_buttons[action_name] = keyboard_button
		if _first_focus_target == null:
			_first_focus_target = keyboard_button

		var gamepad_code = _pending_gamepad_binds.get(action_name, -1)
		var gamepad_text = OD.Settings.gamepad_bind_name(gamepad_code) if OD != null and OD.Settings != null else "Unbound"
		var gamepad_button = SettingsStyleScript.make_button(
			gamepad_text,
			_font_resource,
			_blank_button_textures,
			18,
			Vector2(170, 34)
		)
		gamepad_button.disabled = OD == null or OD.Settings == null or not OD.Settings.is_gamepad_bind_valid(gamepad_code)
		gamepad_button.pressed.connect(_on_keybind_button_pressed.bind(action_name, "gamepad"))
		keybind_grid.add_child(gamepad_button)
		_gamepad_buttons[action_name] = gamepad_button

func _restore_listening_button_text():
	if _listening_action == null:
		return
	if _listening_mode == "gamepad" and _gamepad_buttons.has(_listening_action):
		_gamepad_buttons[_listening_action].text = OD.Settings.gamepad_bind_name(_pending_gamepad_binds[_listening_action])
	elif _keybind_buttons.has(_listening_action):
		_keybind_buttons[_listening_action].text = OS.get_keycode_string(_pending_keybinds[_listening_action])

func cancel_listening():
	if _listening_action == null:
		return
	_restore_listening_button_text()
	_listening_action = null
	_listening_mode = ""

func _on_keybind_button_pressed(action_name, mode = "keyboard"):
	cancel_listening()
	_listening_action = action_name
	_listening_mode = mode
	if mode == "gamepad":
		_gamepad_buttons[action_name].text = "Press button/stick..."
	else:
		_keybind_buttons[action_name].text = "Press a key..."

func handle_input(event):
	if _listening_action == null:
		return false
	if _listening_mode == "gamepad":
		if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
			cancel_listening()
			return true
		if event is InputEventJoypadButton and event.pressed:
			_pending_gamepad_binds[_listening_action] = event.button_index
			cancel_listening()
			return true
		if event is InputEventJoypadMotion:
			if abs(event.axis_value) >= 0.5:
				_pending_gamepad_binds[_listening_action] = OD.Settings.encode_gamepad_axis_bind(event.axis, event.axis_value)
				cancel_listening()
			return true
		return false
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode != KEY_ESCAPE:
			_pending_keybinds[_listening_action] = event.keycode
		cancel_listening()
		return true
	return false

func persist_to_settings():
	if OD == null or OD.Settings == null:
		return
	for action_name in _pending_keybinds.keys():
		OD.Settings.change("controls", action_name, int(_pending_keybinds[action_name]))
	for action_name in _pending_gamepad_binds.keys():
		var gamepad_value = _pending_gamepad_binds[action_name]
		if gamepad_value is String:
			OD.Settings.change("gamepad_controls", action_name, gamepad_value)
		else:
			OD.Settings.change("gamepad_controls", action_name, int(gamepad_value))
