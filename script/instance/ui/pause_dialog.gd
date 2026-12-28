extends CanvasLayer

class_name PauseDialog

const UiHelpers = preload("res://script/instance/ui/ui_helpers.gd")
const SettingsPanelScript = preload("res://script/instance/ui/settings_panel.gd")

var _callbacks = {}
var _showing_settings = false
var _center_container = null
var _panel = null
var _content_box = null
var _settings_panel = null
var _settings_button = null

func init(callbacks = {}):
	_callbacks = callbacks
	layer = 14
	_build_ui()
	_connect_signals()
	_build_main_menu_view()
	return self

func _connect_signals():
	var viewport = get_viewport()
	if viewport != null and not viewport.size_changed.is_connected(_update_panel_bounds):
		viewport.size_changed.connect(_update_panel_bounds)

func _create_panel_style():
	var dialog_assets = OD.Assets.dialog() if OD.Assets != null else null
	var background_texture = dialog_assets.textures.alert_bigger if dialog_assets != null and dialog_assets.has("textures") and dialog_assets.textures.has("alert_bigger") else null
	return UiHelpers.create_panel_style(
		background_texture,
		44,
		{ left = 36, right = 36, top = 30, bottom = 32 },
		Color(0.14, 0.11, 0.09, 0.95),
		Color(0.6, 0.48, 0.3, 0.95),
		2,
		24
	)

func _build_ui():
	var overlay = UiHelpers.create_modal_overlay(self, 0.55)

	_center_container = CenterContainer.new()
	_center_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.backdrop.add_child(_center_container)

	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", _create_panel_style())
	_center_container.add_child(_panel)
	_update_panel_bounds()

	_content_box = VBoxContainer.new()
	_content_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_content_box.add_theme_constant_override("separation", 12)
	_panel.add_child(_content_box)

func _update_panel_bounds():
	var current_viewport_size = UiHelpers.viewport_size(self)
	if _panel != null and is_instance_valid(_panel):
		var panel_width = clamp(current_viewport_size.x * 0.34, 340.0, 480.0)
		var panel_height = clamp(current_viewport_size.y * 0.44, 280.0, 420.0)
		_panel.custom_minimum_size = Vector2(panel_width, panel_height)
	if _settings_panel != null and is_instance_valid(_settings_panel):
		var settings_width = clamp(current_viewport_size.x * 0.72, 680.0, 960.0)
		var settings_height = clamp(current_viewport_size.y * 0.80, 480.0, 680.0)
		_settings_panel.custom_minimum_size = Vector2(settings_width, settings_height)

func _unhandled_input(event):
	if _showing_settings:
		return
	if (event is InputEventKey and event.is_pressed() and not event.echo and event.keycode == KEY_ESCAPE) or UiHelpers.is_gamepad_cancel(event) or UiHelpers.is_gamepad_button(event, JOY_BUTTON_START):
		dismiss()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.is_pressed() and not event.echo and event.keycode == KEY_M:
		dismiss()
		get_viewport().set_input_as_handled()

func dismiss():
	_destroy_settings_panel()
	UiHelpers.invoke_callback(_callbacks, "on_close")
	queue_free()

func is_showing_settings():
	return _showing_settings

func get_settings_panel():
	return _settings_panel

func _build_main_menu_view():
	if _content_box == null or not is_instance_valid(_content_box):
		return
	UiHelpers.clear_children(_content_box)

	var title = Label.new()
	title.text = "Game Menu"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiHelpers.style_label(title, 26, Color(0.22, 0.14, 0.08))
	_content_box.add_child(title)

	var dialog_assets = OD.Assets.dialog() if OD.Assets != null else null
	var blank_texture = dialog_assets.textures.blank if dialog_assets != null and dialog_assets.has("textures") and dialog_assets.textures.has("blank") else null
	var ink_color = Color(0.18, 0.12, 0.08)
	var font = UiHelpers.dialog_font()

	var resume_button = OD.Chrome.parchment_button("Resume", font, ink_color, blank_texture, 18)
	resume_button.pressed.connect(dismiss)
	_content_box.add_child(resume_button)

	var save_button = OD.Chrome.parchment_button("Save Game", font, ink_color, blank_texture, 18)
	save_button.pressed.connect(_on_save_pressed)
	_content_box.add_child(save_button)

	var save_quit_button = OD.Chrome.parchment_button("Save & Quit", font, ink_color, blank_texture, 18)
	save_quit_button.pressed.connect(_on_save_and_quit_pressed)
	_content_box.add_child(save_quit_button)

	_settings_button = OD.Chrome.parchment_button("Settings", font, ink_color, blank_texture, 18)
	_settings_button.pressed.connect(open_settings)
	_content_box.add_child(_settings_button)

	var main_button = OD.Chrome.parchment_button("Main Menu", font, ink_color, blank_texture, 18)
	main_button.pressed.connect(func():
		dismiss()
		OD.Scenes.goto(OD.Scenes.MAIN_MENU)
	)
	_content_box.add_child(main_button)

	var quit_button = OD.Chrome.parchment_button("Quit", font, ink_color, blank_texture, 18)
	quit_button.pressed.connect(func(): OD.Scenes.quit())
	_content_box.add_child(quit_button)
	resume_button.call_deferred("grab_focus")

func open_settings():
	if _showing_settings:
		return
	_showing_settings = true
	if _panel != null and is_instance_valid(_panel):
		_panel.visible = false
	_settings_panel = SettingsPanelScript.new().init({
		show_title = true,
		on_saved = _on_settings_saved,
		on_cancelled = _on_settings_cancelled,
		on_forget_installation_directory = _on_forget_installation_directory
	})
	_center_container.add_child(_settings_panel)
	_update_panel_bounds()

func _destroy_settings_panel():
	if _settings_panel != null and is_instance_valid(_settings_panel):
		if _settings_panel.get_parent() != null:
			_settings_panel.get_parent().remove_child(_settings_panel)
		_settings_panel.queue_free()
	_settings_panel = null
	_showing_settings = false

func _close_settings():
	_destroy_settings_panel()
	if _panel != null and is_instance_valid(_panel):
		_panel.visible = true
	if _settings_button != null and is_instance_valid(_settings_button):
		_settings_button.call_deferred("grab_focus")

func _on_settings_saved():
	UiHelpers.invoke_callback(_callbacks, "on_settings_saved")
	_close_settings()

func _on_settings_cancelled():
	_close_settings()

func _on_forget_installation_directory():
	if OD != null and OD.Settings != null:
		OD.Settings.change("open_dredmor", "dredmor_install_directory", "")
	if OD != null and OD.Load != null:
		OD.Load.clear_cache()
	dismiss()
	if OD != null and OD.Scenes != null:
		OD.Scenes.goto(OD.Scenes.BOOTSTRAP)

func _on_save_pressed():
	if _callbacks.has("on_save") and _callbacks.on_save.is_valid():
		var result = _callbacks.on_save.call()
		if typeof(result) == TYPE_DICTIONARY and result.get("ok", false):
			dismiss()
		return
	if OD.EventLog != null:
		OD.EventLog.notify("Save/Load is unavailable in this scene.")

func _on_save_and_quit_pressed():
	if _callbacks.has("on_save_and_quit") and _callbacks.on_save_and_quit.is_valid():
		_callbacks.on_save_and_quit.call()
		return
	dismiss()
	OD.Scenes.goto(OD.Scenes.MAIN_MENU)
