extends RefCounted
class_name MenuAssetGenerator

const GENERATOR_VERSION = 4
const CACHE_DIR = "user://generated_assets/menu"
const MANIFEST_PATH = "user://generated_assets/manifest.json"
const RETAIL_BUTTON_PREFIX = "ui/menus/main_newgame"
const BUTTON_FONT_PATH = "res://asset/font/Bluebeard.ttf"

const BUTTON_DEFINITIONS = [
	{ key = "new_game", label = "New Game" },
	{ key = "load_game", label = "Load Game" },
	{ key = "high_scores", label = "High Scores" },
	{ key = "import_saves", label = "Import Saves" },
	{ key = "settings", label = "Settings" },
	{ key = "quit", label = "Quit" },
]

const STATE_COLORS = [
	Color(0.10, 0.07, 0.05, 1.0),
	Color(0.28, 0.12, 0.05, 1.0),
	Color(0.05, 0.03, 0.02, 1.0),
]

static func generated_path(filename):
	return CACHE_DIR + "/" + filename

static func invalidate_cache():
	if FileAccess.file_exists(MANIFEST_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(MANIFEST_PATH))

static func _is_cache_valid():
	if not FileAccess.file_exists(MANIFEST_PATH):
		return false
	var manifest_file = FileAccess.open(MANIFEST_PATH, FileAccess.READ)
	if manifest_file == null:
		return false
	var parsed = JSON.parse_string(manifest_file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	if int(parsed.get("version", -1)) != GENERATOR_VERSION:
		return false
	for state_index in range(3):
		if not FileAccess.file_exists(generated_path("main_blank%d.png" % state_index)):
			return false
		for button_def in BUTTON_DEFINITIONS:
			var filename = "main_%s%d.png" % [button_def.key, state_index]
			if not FileAccess.file_exists(generated_path(filename)):
				return false
	return true

static func _write_manifest():
	var manifest_data = {
		version = GENERATOR_VERSION,
		font = BUTTON_FONT_PATH,
		source = RETAIL_BUTTON_PREFIX,
	}
	var manifest_file = FileAccess.open(MANIFEST_PATH, FileAccess.WRITE)
	if manifest_file != null:
		manifest_file.store_string(JSON.stringify(manifest_data, "\t"))

static func _create_blank_image(source_image):
	var blank_image = source_image.duplicate()
	var width = blank_image.get_width()
	var height = blank_image.get_height()
	var sample_x = 12
	var fill_start_x = 16
	var fill_end_x = width - 16
	if width > 32:
		for yy in range(height):
			var sample_color = blank_image.get_pixel(sample_x, yy)
			for xx in range(fill_start_x, fill_end_x):
				blank_image.set_pixel(xx, yy, sample_color)
	return blank_image

static func _render_button_image(blank_image, label_text, font_resource, text_color):
	if DisplayServer.get_name() == "headless":
		return blank_image.duplicate()
	var width = blank_image.get_width()
	var height = blank_image.get_height()
	var viewport = SubViewport.new()
	viewport.size = Vector2i(width, height)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	viewport.gui_disable_input = true

	var background_rect = TextureRect.new()
	background_rect.texture = ImageTexture.create_from_image(blank_image)
	background_rect.size = Vector2(width, height)
	viewport.add_child(background_rect)

	var label = Label.new()
	label.text = label_text
	label.size = Vector2(width, height)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", font_resource)
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", text_color)
	viewport.add_child(label)

	var scene_tree = Engine.get_main_loop() as SceneTree
	if scene_tree == null or scene_tree.root == null:
		viewport.free()
		return blank_image.duplicate()
	scene_tree.root.add_child(viewport)
	await scene_tree.process_frame
	await scene_tree.process_frame
	var rendered_image = viewport.get_texture().get_image()
	viewport.queue_free()
	if rendered_image == null:
		return blank_image.duplicate()
	return rendered_image

static func ensure_generated(force_regen = false):
	if not force_regen and _is_cache_valid():
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(CACHE_DIR))
	var font_resource = ResourceLoader.load(BUTTON_FONT_PATH)
	for state_index in range(3):
		var retail_relative = "%s%d.png" % [RETAIL_BUTTON_PREFIX, state_index]
		var retail_absolute = OD.Load.resolve(retail_relative)
		var source_image = Image.load_from_file(retail_absolute)
		if source_image == null:
			continue
		var blank_image = _create_blank_image(source_image)
		blank_image.save_png(ProjectSettings.globalize_path(generated_path("main_blank%d.png" % state_index)))
		for button_def in BUTTON_DEFINITIONS:
			var button_image = await _render_button_image(
				blank_image,
				button_def.label,
				font_resource,
				STATE_COLORS[state_index]
			)
			var out_path = generated_path("main_%s%d.png" % [button_def.key, state_index])
			button_image.save_png(ProjectSettings.globalize_path(out_path))
	_write_manifest()
