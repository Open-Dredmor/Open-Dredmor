extends Control

signal confirmed
signal canceled

const UiHelpers = preload("res://script/instance/ui/ui_helpers.gd")
const INK_COLOR = Color(0.18, 0.12, 0.08)

var _title: Label
var _message: Label
var _confirm_button: Button
var _cancel_button: Button
var _previous_focus: Control

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hide()
	var overlay = UiHelpers.create_modal_overlay(self, 0.55)
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.backdrop.add_child(center)

	var dialog_assets = OD.Assets.dialog()
	var panel = PanelContainer.new()
	panel.custom_minimum_size.x = 520
	panel.add_theme_stylebox_override("panel", UiHelpers.create_panel_style(
		dialog_assets.textures.alert_bigger, 44, 40,
		Color(0.86, 0.79, 0.67), Color(0.45, 0.34, 0.24)
	))
	center.add_child(panel)

	var content = VBoxContainer.new()
	content.add_theme_constant_override("separation", 16)
	panel.add_child(content)

	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiHelpers.style_label(_title, 26, INK_COLOR, dialog_assets.font)
	content.add_child(_title)

	_message = Label.new()
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiHelpers.style_label(_message, 20, INK_COLOR, dialog_assets.font)
	content.add_child(_message)

	var buttons = HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 16)
	content.add_child(buttons)

	_cancel_button = OD.Chrome.parchment_button("Cancel", dialog_assets.font, INK_COLOR, dialog_assets.textures.blank)
	_cancel_button.pressed.connect(_cancel)
	buttons.add_child(_cancel_button)
	_confirm_button = OD.Chrome.parchment_button("", dialog_assets.font, INK_COLOR, dialog_assets.textures.blank)
	_confirm_button.pressed.connect(_confirm)
	buttons.add_child(_confirm_button)

	for button in [_cancel_button, _confirm_button]:
		var other = _confirm_button if button == _cancel_button else _cancel_button
		var other_path = button.get_path_to(other)
		button.focus_neighbor_left = other_path
		button.focus_neighbor_right = other_path
		button.focus_neighbor_top = NodePath(".")
		button.focus_neighbor_bottom = NodePath(".")
		button.focus_next = other_path
		button.focus_previous = other_path

func show_prompt(title_text: String, message_text: String, confirm_text: String):
	if visible:
		return
	_previous_focus = get_viewport().gui_get_focus_owner()
	_title.text = title_text
	_message.text = message_text
	_confirm_button.text = confirm_text
	show()
	_cancel_button.grab_focus()

func _unhandled_input(event):
	if visible and (event.is_action_pressed("ui_cancel") or UiHelpers.is_gamepad_cancel(event)):
		get_viewport().set_input_as_handled()
		_cancel()

func _close():
	hide()
	if is_instance_valid(_previous_focus) and _previous_focus.is_visible_in_tree():
		_previous_focus.grab_focus()
	_previous_focus = null

func _cancel():
	_close()
	canceled.emit()

func _confirm():
	_close()
	confirmed.emit()
