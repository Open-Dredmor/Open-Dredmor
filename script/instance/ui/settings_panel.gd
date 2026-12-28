extends PanelContainer

class_name SettingsPanel

const UiHelpers = preload("res://script/instance/ui/ui_helpers.gd")
const SettingsStyleScript = preload("res://script/instance/ui/settings_style.gd")
const SettingsControlsTabScript = preload("res://script/instance/ui/settings_controls_tab.gd")

const TAB_DEFINITIONS = [
	{ identifier = "audio", label = "Audio" },
	{ identifier = "display", label = "Display" },
	{ identifier = "controls", label = "Controls" },
	{ identifier = "general", label = "General" }
]

var _callbacks = {}
var _show_title = false
var _active_tab = "audio"
var _built = false

var _font_resource = null
var _blank_button_textures = null
var _scroll_container = null
var _controls_tab = null
var _tab_buttons = {}
var _tab_indicators = {}
var _tab_pages = {}
var _tab_focus_targets = {}

var _fullscreen_checkbox = null
var _graphical_cursor_checkbox = null
var _skip_intro_checkbox = null
var _installation_directory_label = null
var _volume_sliders = {}
var _volume_labels = {}

func init(options = {}):
	_callbacks = options if typeof(options) == TYPE_DICTIONARY else {}
	_show_title = bool(_callbacks.get("show_title", false))
	var requested_tab = str(_callbacks.get("initial_tab", "audio"))
	if _is_valid_tab(requested_tab):
		_active_tab = requested_tab
	return self

func _ready():
	_build_ui()

func _exit_tree():
	if _controls_tab != null and is_instance_valid(_controls_tab):
		_controls_tab.cancel_listening()
	if OD != null and OD.Audio != null and OD.Settings != null:
		OD.Audio.apply_volume_settings()

func _is_valid_tab(tab_identifier):
	for tab_entry in TAB_DEFINITIONS:
		if tab_entry.identifier == tab_identifier:
			return true
	return false

func get_tab_identifiers():
	var identifiers = []
	for tab_entry in TAB_DEFINITIONS:
		identifiers.append(tab_entry.identifier)
	return identifiers

func get_active_tab():
	return _active_tab

func is_listening():
	return _controls_tab != null and is_instance_valid(_controls_tab) and _controls_tab.is_listening()

func _resolve_assets():
	var dialog_assets = OD.Assets.dialog() if OD != null and OD.Assets != null else null
	var load_assets = OD.Assets.load_game_menu() if OD != null and OD.Assets != null else null
	if dialog_assets != null and dialog_assets.has("font") and dialog_assets.font != null:
		_font_resource = dialog_assets.font
	elif load_assets != null and load_assets.has("fonts") and load_assets.fonts.has("default"):
		_font_resource = load_assets.fonts.default
	if dialog_assets != null and dialog_assets.has("textures") and dialog_assets.textures.has("blank"):
		_blank_button_textures = dialog_assets.textures.blank
	if dialog_assets != null and dialog_assets.has("textures") and dialog_assets.textures.has("alert_bigger"):
		return dialog_assets.textures.alert_bigger
	return null

func _build_ui():
	if _built:
		return
	_built = true
	var parchment_texture = _resolve_assets()
	add_theme_stylebox_override("panel", SettingsStyleScript.create_parchment_style(parchment_texture))

	var root_vertical_box = VBoxContainer.new()
	root_vertical_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vertical_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vertical_box.add_theme_constant_override("separation", 12)
	add_child(root_vertical_box)

	if _show_title:
		var title_label = Label.new()
		title_label.text = "Settings"
		title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		SettingsStyleScript.style_label(title_label, _font_resource, 28, SettingsStyleScript.HEADER_INK)
		root_vertical_box.add_child(title_label)

	_build_tab_bar(root_vertical_box)
	root_vertical_box.add_child(SettingsStyleScript.make_divider())

	_scroll_container = ScrollContainer.new()
	_scroll_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll_container.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_vertical_box.add_child(_scroll_container)

	var pages_container = VBoxContainer.new()
	pages_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pages_container.add_theme_constant_override("separation", 12)
	_scroll_container.add_child(pages_container)

	_build_audio_tab(pages_container)
	_build_display_tab(pages_container)
	_build_controls_tab(pages_container)
	_build_general_tab(pages_container)

	root_vertical_box.add_child(SettingsStyleScript.make_divider())
	_build_footer(root_vertical_box)

	select_tab(_active_tab)
	focus_active_tab_content()

func _build_tab_bar(parent_container):
	var tab_bar = HBoxContainer.new()
	tab_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	tab_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab_bar.add_theme_constant_override("separation", 10)
	parent_container.add_child(tab_bar)

	var ordered_buttons = []
	for tab_entry in TAB_DEFINITIONS:
		var tab_identifier = tab_entry.identifier
		var tab_button = SettingsStyleScript.make_button(
			tab_entry.label,
			_font_resource,
			_blank_button_textures,
			18,
			Vector2(124, 38)
		)
		tab_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab_button.pressed.connect(select_tab.bind(tab_identifier))
		tab_bar.add_child(tab_button)

		var indicator = ColorRect.new()
		indicator.color = SettingsStyleScript.ACTIVE_TAB_INDICATOR_COLOR
		indicator.mouse_filter = Control.MOUSE_FILTER_IGNORE
		indicator.anchor_left = 0.08
		indicator.anchor_right = 0.92
		indicator.anchor_top = 1.0
		indicator.anchor_bottom = 1.0
		indicator.offset_top = -4
		indicator.offset_bottom = -1
		indicator.visible = false
		tab_button.add_child(indicator)

		_tab_buttons[tab_identifier] = tab_button
		_tab_indicators[tab_identifier] = indicator
		ordered_buttons.append(tab_button)

	for ii in range(ordered_buttons.size()):
		var current_button = ordered_buttons[ii]
		var previous_button = ordered_buttons[(ii - 1 + ordered_buttons.size()) % ordered_buttons.size()]
		var next_button = ordered_buttons[(ii + 1) % ordered_buttons.size()]
		current_button.focus_neighbor_left = current_button.get_path_to(previous_button)
		current_button.focus_neighbor_right = current_button.get_path_to(next_button)

func _create_tab_page(parent_container, tab_identifier):
	var page_container = VBoxContainer.new()
	page_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page_container.add_theme_constant_override("separation", 14)
	page_container.visible = false
	parent_container.add_child(page_container)
	_tab_pages[tab_identifier] = page_container
	return page_container

func _build_audio_tab(parent_container):
	var audio_page = _create_tab_page(parent_container, "audio")
	var audio_header = Label.new()
	audio_header.text = "Audio Volumes"
	SettingsStyleScript.style_label(audio_header, _font_resource, 22, SettingsStyleScript.HEADER_INK)
	audio_page.add_child(audio_header)

	var master_initial = OD.Settings.master_volume_percent() if OD != null and OD.Settings != null else 100
	var music_initial = OD.Settings.music_volume_percent() if OD != null and OD.Settings != null else 100
	var sound_initial = OD.Settings.sfx_volume_percent() if OD != null and OD.Settings != null else 100
	var dialogue_initial = OD.Settings.dialogue_volume_percent() if OD != null and OD.Settings != null else 100

	_add_volume_slider(audio_page, "master", "Master Volume", master_initial)
	_add_volume_slider(audio_page, "music", "Music Volume", music_initial)
	_add_volume_slider(audio_page, "sound_effects", "Sound (SFX) Volume", sound_initial)
	_add_volume_slider(audio_page, "dialogue", "Dialogue Volume", dialogue_initial)
	_tab_focus_targets["audio"] = _volume_sliders["master"]

func _build_display_tab(parent_container):
	var display_page = _create_tab_page(parent_container, "display")
	var display_header = Label.new()
	display_header.text = "Display Options"
	SettingsStyleScript.style_label(display_header, _font_resource, 22, SettingsStyleScript.HEADER_INK)
	display_page.add_child(display_header)

	_fullscreen_checkbox = CheckBox.new()
	_fullscreen_checkbox.text = "Fullscreen"
	_fullscreen_checkbox.button_pressed = OD.Settings.fullscreen_enabled() if OD != null and OD.Settings != null else false
	SettingsStyleScript.style_checkbox(_fullscreen_checkbox, _font_resource)
	display_page.add_child(_fullscreen_checkbox)

	_graphical_cursor_checkbox = CheckBox.new()
	_graphical_cursor_checkbox.text = "Use Graphical Cursor"
	_graphical_cursor_checkbox.button_pressed = OD.Settings.graphical_cursor_enabled() if OD != null and OD.Settings != null else true
	SettingsStyleScript.style_checkbox(_graphical_cursor_checkbox, _font_resource)
	display_page.add_child(_graphical_cursor_checkbox)
	_tab_focus_targets["display"] = _fullscreen_checkbox

func _build_controls_tab(parent_container):
	_controls_tab = SettingsControlsTabScript.new().init(_font_resource, _blank_button_textures)
	_controls_tab.visible = false
	parent_container.add_child(_controls_tab)
	_tab_pages["controls"] = _controls_tab
	if _controls_tab.get_first_focus_target() != null:
		_tab_focus_targets["controls"] = _controls_tab.get_first_focus_target()

func _build_general_tab(parent_container):
	var general_page = _create_tab_page(parent_container, "general")
	var gameplay_header = Label.new()
	gameplay_header.text = "Gameplay"
	SettingsStyleScript.style_label(gameplay_header, _font_resource, 22, SettingsStyleScript.HEADER_INK)
	general_page.add_child(gameplay_header)

	_skip_intro_checkbox = CheckBox.new()
	_skip_intro_checkbox.text = "Skip Intro Story Screens"
	_skip_intro_checkbox.button_pressed = OD.Settings.skip_intro_enabled() if OD != null and OD.Settings != null else false
	SettingsStyleScript.style_checkbox(_skip_intro_checkbox, _font_resource)
	general_page.add_child(_skip_intro_checkbox)

	var installation_header = Label.new()
	installation_header.text = "Installation"
	SettingsStyleScript.style_label(installation_header, _font_resource, 22, SettingsStyleScript.HEADER_INK)
	general_page.add_child(installation_header)

	var current_directory = ""
	if OD != null and OD.Settings != null and OD.Settings._settings != null:
		var resolved_directory = OD.Settings.dredmor_install_dir()
		if resolved_directory != null:
			current_directory = str(resolved_directory)
	_installation_directory_label = Label.new()
	_installation_directory_label.text = "Retail Directory: " + (current_directory if current_directory != "" else "Not configured")
	_installation_directory_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	SettingsStyleScript.style_label(_installation_directory_label, _font_resource, 17, SettingsStyleScript.MUTED_INK)
	general_page.add_child(_installation_directory_label)

	var forget_button = SettingsStyleScript.make_button(
		"Forget Installation Directory",
		_font_resource,
		_blank_button_textures,
		18,
		Vector2(280, 40)
	)
	forget_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	forget_button.pressed.connect(_on_forget_installation_directory_pressed)
	general_page.add_child(forget_button)
	_tab_focus_targets["general"] = _skip_intro_checkbox

func _build_footer(parent_container):
	var footer_container = HBoxContainer.new()
	footer_container.alignment = BoxContainer.ALIGNMENT_CENTER
	footer_container.add_theme_constant_override("separation", 16)
	parent_container.add_child(footer_container)

	var cancel_button = SettingsStyleScript.make_button("Cancel", _font_resource, _blank_button_textures, 18, Vector2(150, 40))
	cancel_button.pressed.connect(cancel)
	footer_container.add_child(cancel_button)

	var save_button = SettingsStyleScript.make_button("Save", _font_resource, _blank_button_textures, 18, Vector2(150, 40))
	save_button.pressed.connect(save)
	footer_container.add_child(save_button)

func select_tab(tab_identifier):
	if not _is_valid_tab(tab_identifier):
		return
	if _controls_tab != null and is_instance_valid(_controls_tab):
		_controls_tab.cancel_listening()
	_active_tab = tab_identifier
	for current_identifier in _tab_pages.keys():
		var is_selected = current_identifier == _active_tab
		_tab_pages[current_identifier].visible = is_selected
		if _tab_buttons.has(current_identifier):
			var tab_button = _tab_buttons[current_identifier]
			tab_button.modulate = Color.WHITE if is_selected else SettingsStyleScript.INACTIVE_TAB_MODULATE
			var text_color = SettingsStyleScript.HEADER_INK if is_selected else SettingsStyleScript.INK_COLOR
			tab_button.add_theme_color_override("font_color", text_color)
			tab_button.add_theme_color_override("font_hover_color", text_color)
			tab_button.add_theme_color_override("font_pressed_color", text_color)
			tab_button.add_theme_color_override("font_focus_color", text_color)
		if _tab_indicators.has(current_identifier):
			_tab_indicators[current_identifier].visible = is_selected
	if _scroll_container != null and is_instance_valid(_scroll_container):
		_scroll_container.scroll_vertical = 0

func cycle_tab(step):
	var identifiers = get_tab_identifiers()
	if identifiers.is_empty():
		return
	var current_index = identifiers.find(_active_tab)
	if current_index < 0:
		current_index = 0
	var next_index = (current_index + int(step) + identifiers.size()) % identifiers.size()
	var next_identifier = identifiers[next_index]
	select_tab(next_identifier)
	if _tab_buttons.has(next_identifier) and is_instance_valid(_tab_buttons[next_identifier]):
		_tab_buttons[next_identifier].call_deferred("grab_focus")

func focus_active_tab_content():
	var target = _tab_focus_targets.get(_active_tab, null)
	if target != null and is_instance_valid(target) and target.visible:
		target.call_deferred("grab_focus")
	elif _tab_buttons.has(_active_tab) and is_instance_valid(_tab_buttons[_active_tab]):
		_tab_buttons[_active_tab].call_deferred("grab_focus")

func _add_volume_slider(parent_container, slider_key, label_text, initial_value):
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	parent_container.add_child(row)

	var label = Label.new()
	label.text = label_text
	label.custom_minimum_size = Vector2(210, 0)
	SettingsStyleScript.style_label(label, _font_resource, 19)
	row.add_child(label)

	var slider = HSlider.new()
	slider.min_value = 0
	slider.max_value = 100
	slider.step = 1
	slider.value = initial_value
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	SettingsStyleScript.style_slider(slider)
	slider.value_changed.connect(_on_volume_slider_changed.bind(slider_key))
	row.add_child(slider)

	var value_label = Label.new()
	value_label.text = str(int(initial_value)) + "%"
	value_label.custom_minimum_size = Vector2(60, 0)
	SettingsStyleScript.style_label(value_label, _font_resource, 19)
	row.add_child(value_label)

	_volume_sliders[slider_key] = slider
	_volume_labels[slider_key] = value_label

func _on_volume_slider_changed(value, slider_key):
	_volume_labels[slider_key].text = str(int(value)) + "%"
	if OD != null and OD.Audio != null:
		OD.Audio.apply_preview_volumes(
			_volume_sliders["master"].value,
			_volume_sliders["music"].value,
			_volume_sliders["sound_effects"].value,
			_volume_sliders["dialogue"].value
		)

func _input(event):
	if not is_visible_in_tree():
		return
	if _controls_tab != null and is_instance_valid(_controls_tab) and _controls_tab.handle_input(event):
		get_viewport().set_input_as_handled()

func _unhandled_input(event):
	if not is_visible_in_tree():
		return
	if is_listening():
		return
	if (event is InputEventKey and event.is_pressed() and not event.echo and event.keycode == KEY_ESCAPE) or event.is_action_pressed("ui_cancel") or event.is_action_pressed("cancel"):
		get_viewport().set_input_as_handled()
		cancel()
	elif event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_START:
		get_viewport().set_input_as_handled()
		save()
	elif UiHelpers.is_gamepad_button(event, JOY_BUTTON_LEFT_SHOULDER):
		get_viewport().set_input_as_handled()
		cycle_tab(-1)
	elif UiHelpers.is_gamepad_button(event, JOY_BUTTON_RIGHT_SHOULDER):
		get_viewport().set_input_as_handled()
		cycle_tab(1)

func _persist_settings():
	if OD == null or OD.Settings == null:
		return
	OD.Settings.change("game", "audio_volume_master_percent", int(_volume_sliders["master"].value))
	OD.Settings.change("game", "audio_volume_music_percent", int(_volume_sliders["music"].value))
	OD.Settings.change("game", "audio_volume_sfx_percent", int(_volume_sliders["sound_effects"].value))
	OD.Settings.change("game", "audio_volume_dialogue_percent", int(_volume_sliders["dialogue"].value))
	OD.Settings.change("display", "fullscreen", _fullscreen_checkbox.is_pressed())
	OD.Settings.change("display", "graphical_cursor", _graphical_cursor_checkbox.is_pressed())
	OD.Settings.change("game", "skip_intro", _skip_intro_checkbox.is_pressed())
	if _controls_tab != null and is_instance_valid(_controls_tab):
		_controls_tab.persist_to_settings()
	OD.Settings.apply_display_settings()
	OD.Settings.apply_keybinds()
	if OD.Audio != null:
		OD.Audio.apply_volume_settings()

func save():
	if _controls_tab != null and is_instance_valid(_controls_tab):
		_controls_tab.cancel_listening()
	_persist_settings()
	UiHelpers.invoke_callback(_callbacks, "on_saved")

func cancel():
	if _controls_tab != null and is_instance_valid(_controls_tab):
		_controls_tab.cancel_listening()
	if OD != null and OD.Audio != null and OD.Settings != null:
		OD.Audio.apply_volume_settings()
	UiHelpers.invoke_callback(_callbacks, "on_cancelled")

func _on_forget_installation_directory_pressed():
	if _controls_tab != null and is_instance_valid(_controls_tab):
		_controls_tab.cancel_listening()
	if _callbacks.has("on_forget_installation_directory") and _callbacks.on_forget_installation_directory is Callable and _callbacks.on_forget_installation_directory.is_valid():
		_callbacks.on_forget_installation_directory.call()
		return
	if OD != null and OD.Settings != null:
		OD.Settings.change("open_dredmor", "dredmor_install_directory", "")
	if OD != null and OD.Load != null:
		OD.Load.clear_cache()
	if OD != null and OD.Scenes != null:
		OD.Scenes.goto(OD.Scenes.BOOTSTRAP)
