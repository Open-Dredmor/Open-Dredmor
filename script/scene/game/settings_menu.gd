extends Control

const SettingsPanelScript = preload("res://script/instance/ui/settings_panel.gd")

static func init_container():
	return Control.new()

var _header_background = null
var _settings_panel = null

func _ready():
	call_deferred("_build_gui")

func _build_gui():
	var load_assets = OD.Assets.load_game_menu()
	var dialog_assets = OD.Assets.dialog()
	var font_resource = dialog_assets.font if dialog_assets != null and dialog_assets.font != null else load_assets.fonts.default

	var settings_menu = get_node("/root/Container")
	settings_menu.set_size(OD.Settings.display_size())

	if OD.Load.exists("ui/menus/bg_stonetile.png"):
		var background_tile = TextureRect.new()
		background_tile.texture = OD.Load.image("ui/menus/bg_stonetile.png")
		background_tile.stretch_mode = TextureRect.STRETCH_TILE
		background_tile.set_anchors_preset(Control.PRESET_FULL_RECT)
		background_tile.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		settings_menu.add_child(background_tile)

	_header_background = TextureRect.new()
	_header_background.texture = load_assets.textures.header_background
	_header_background.stretch_mode = TextureRect.STRETCH_TILE
	_header_background.size = Vector2(OD.Settings.display_size().x, _header_background.texture.get_height())
	settings_menu.add_child(_header_background)

	var back_button = OD.Chrome.button(load_assets.textures.back_button)
	back_button.anchor_left = 0
	back_button.anchor_top = 0
	back_button.offset_left = 0
	back_button.offset_top = 0
	back_button.pressed.connect(_on_cancel_button_pressed)
	settings_menu.add_child(back_button)

	var header_title = Label.new()
	header_title.text = "Settings"
	header_title.anchor_left = 0.5
	header_title.offset_left = -160
	header_title.offset_top = 12
	header_title.custom_minimum_size = Vector2(320, 48)
	header_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if font_resource != null:
		header_title.add_theme_font_override("font", font_resource)
	header_title.add_theme_font_size_override("font_size", 34)
	header_title.add_theme_color_override("font_color", Color(0.95, 0.90, 0.80))
	header_title.add_theme_constant_override("outline_size", 3)
	header_title.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.03))
	settings_menu.add_child(header_title)

	var done_button = OD.Chrome.button(load_assets.textures.done_button)
	done_button.anchor_left = 1
	done_button.anchor_top = 0
	done_button.offset_left = -done_button.texture_normal.get_width()
	done_button.offset_top = 0
	done_button.pressed.connect(_on_save_button_pressed)
	settings_menu.add_child(done_button)

	_settings_panel = SettingsPanelScript.new().init({
		show_title = false,
		on_saved = _return_to_main_menu,
		on_cancelled = _return_to_main_menu
	})
	_settings_panel.anchor_left = 0.14
	_settings_panel.anchor_top = 0.13
	_settings_panel.anchor_right = 0.86
	_settings_panel.anchor_bottom = 0.94
	settings_menu.add_child(_settings_panel)

	var viewport = get_viewport()
	if viewport != null and not viewport.size_changed.is_connected(_update_layout):
		viewport.size_changed.connect(_update_layout)

func _update_layout():
	var display_size = OD.Settings.display_size()
	set_size(display_size)
	if _header_background != null and is_instance_valid(_header_background) and _header_background.texture != null:
		_header_background.size = Vector2(display_size.x, _header_background.texture.get_height())

func _return_to_main_menu():
	OD.Scenes.goto(OD.Scenes.MAIN_MENU)

func _on_save_button_pressed():
	if _settings_panel != null and is_instance_valid(_settings_panel):
		_settings_panel.save()
		return
	_return_to_main_menu()

func _on_cancel_button_pressed():
	if _settings_panel != null and is_instance_valid(_settings_panel):
		_settings_panel.cancel()
		return
	_return_to_main_menu()
