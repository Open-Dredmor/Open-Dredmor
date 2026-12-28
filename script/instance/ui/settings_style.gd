extends RefCounted

class_name SettingsStyle

const UiHelpers = preload("res://script/instance/ui/ui_helpers.gd")

const INK_COLOR = Color(0.16, 0.10, 0.06)
const HEADER_INK = Color(0.28, 0.12, 0.05)
const MUTED_INK = Color(0.32, 0.22, 0.14)
const DIVIDER_COLOR = Color(0.45, 0.34, 0.24, 0.45)
const ACTIVE_TAB_INDICATOR_COLOR = Color(0.55, 0.24, 0.08, 0.95)
const INACTIVE_TAB_MODULATE = Color(0.84, 0.79, 0.72, 0.92)

static func create_parchment_style(background_texture):
	return UiHelpers.create_panel_style(
		background_texture,
		32,
		{ left = 36, right = 36, top = 28, bottom = 28 },
		Color(0.86, 0.79, 0.67, 1.0),
		Color(0.45, 0.34, 0.24, 1.0),
		3,
		28
	)

static func style_label(label, font_resource, font_size, color = INK_COLOR):
	if font_resource != null:
		label.add_theme_font_override("font", font_resource)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label

static func style_checkbox(checkbox, font_resource):
	if font_resource != null:
		checkbox.add_theme_font_override("font", font_resource)
	checkbox.add_theme_font_size_override("font_size", 20)
	checkbox.add_theme_color_override("font_color", INK_COLOR)
	checkbox.add_theme_color_override("font_hover_color", INK_COLOR)
	checkbox.add_theme_color_override("font_pressed_color", INK_COLOR)
	checkbox.add_theme_color_override("font_focus_color", INK_COLOR)
	checkbox.add_theme_color_override("font_hover_pressed_color", INK_COLOR)
	var transparent_style = StyleBoxFlat.new()
	transparent_style.bg_color = Color(0, 0, 0, 0)
	checkbox.add_theme_stylebox_override("normal", transparent_style)
	checkbox.add_theme_stylebox_override("hover", transparent_style)
	checkbox.add_theme_stylebox_override("pressed", transparent_style)
	checkbox.add_theme_stylebox_override("focus", transparent_style)
	checkbox.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	UiHelpers.attach_focus_ring(checkbox)

static func style_slider(slider):
	var track_style = StyleBoxFlat.new()
	track_style.bg_color = Color(0.46, 0.36, 0.25, 0.85)
	track_style.border_color = Color(0.28, 0.20, 0.12, 1.0)
	track_style.set_border_width_all(1)
	track_style.content_margin_top = 4
	track_style.content_margin_bottom = 4
	var fill_style = StyleBoxFlat.new()
	fill_style.bg_color = Color(0.68, 0.50, 0.22, 1.0)
	fill_style.content_margin_top = 4
	fill_style.content_margin_bottom = 4
	slider.add_theme_stylebox_override("slider", track_style)
	slider.add_theme_stylebox_override("grabber_area", fill_style)
	slider.add_theme_stylebox_override("grabber_area_highlight", fill_style)
	UiHelpers.attach_focus_ring(slider)

static func make_button(label_text, font_resource, blank_button_textures, font_size = 18, minimum_size = Vector2(150, 40)):
	var button = OD.Chrome.parchment_button(
		label_text,
		font_resource,
		INK_COLOR,
		blank_button_textures,
		font_size
	)
	button.custom_minimum_size = minimum_size
	return button

static func make_divider():
	var divider = ColorRect.new()
	divider.custom_minimum_size = Vector2(0, 2)
	divider.color = DIVIDER_COLOR
	divider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return divider
