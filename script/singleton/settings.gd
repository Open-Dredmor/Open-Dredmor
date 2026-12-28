extends Node

var _settings = null;

var settings_path = "user://open-dredmor-settings.ini"

const DEFAULT_KEYBINDS = {
	"move_up": KEY_W,
	"move_down": KEY_S,
	"move_left": KEY_A,
	"move_right": KEY_D,
	"wait": KEY_SPACE,
	"interact": KEY_E,
	"cancel": KEY_BACKSPACE,
	"menu": KEY_M,
	"inventory": KEY_I,
	"character": KEY_C,
	"skills": KEY_K,
	"crafting": KEY_R
}

const DEFAULT_GAMEPAD_BINDS = {
	"move_up": JOY_BUTTON_DPAD_UP,
	"move_down": JOY_BUTTON_DPAD_DOWN,
	"move_left": JOY_BUTTON_DPAD_LEFT,
	"move_right": JOY_BUTTON_DPAD_RIGHT,
	"wait": JOY_BUTTON_X,
	"interact": JOY_BUTTON_A,
	"cancel": JOY_BUTTON_B,
	"menu": JOY_BUTTON_START,
	"inventory": JOY_BUTTON_Y,
	"character": JOY_BUTTON_BACK,
	"skills": JOY_BUTTON_LEFT_SHOULDER,
	"crafting": JOY_BUTTON_RIGHT_SHOULDER
}

const GAMEPAD_BUTTON_NAMES = {
	JOY_BUTTON_A: "A / Cross",
	JOY_BUTTON_B: "B / Circle",
	JOY_BUTTON_X: "X / Square",
	JOY_BUTTON_Y: "Y / Triangle",
	JOY_BUTTON_BACK: "Back / Select",
	JOY_BUTTON_GUIDE: "Guide",
	JOY_BUTTON_START: "Start / Menu",
	JOY_BUTTON_LEFT_STICK: "L3",
	JOY_BUTTON_RIGHT_STICK: "R3",
	JOY_BUTTON_LEFT_SHOULDER: "LB / L1",
	JOY_BUTTON_RIGHT_SHOULDER: "RB / R1",
	JOY_BUTTON_DPAD_UP: "D-Pad Up",
	JOY_BUTTON_DPAD_DOWN: "D-Pad Down",
	JOY_BUTTON_DPAD_LEFT: "D-Pad Left",
	JOY_BUTTON_DPAD_RIGHT: "D-Pad Right"
}

func load():
	var config = ConfigFile.new()
	var error = config.load(settings_path)
	if error == OK or error == ERR_FILE_NOT_FOUND:
		if not config.has_section_key("open_dredmor", "dredmor_install_directory"):
			config.set_value("open_dredmor", "dredmor_install_directory", null)
		if not config.has_section_key("game", "audio_enabled"):
			config.set_value("game", "audio_enabled", true)
		if not config.has_section_key("game", "audio_volume_master_percent"):
			config.set_value("game", "audio_volume_master_percent", 100)
		if not config.has_section_key("game", "audio_volume_music_percent"):
			config.set_value("game", "audio_volume_music_percent", 100)
		if not config.has_section_key("game", "audio_volume_sfx_percent"):
			config.set_value("game", "audio_volume_sfx_percent", 100)
		if not config.has_section_key("game", "audio_volume_dialogue_percent"):
			config.set_value("game", "audio_volume_dialogue_percent", 100)
		if not config.has_section_key("game", "game_speed"):
			config.set_value("game", "game_speed", 1.0)
		if not config.has_section_key("game", "skip_intro"):
			config.set_value("game", "skip_intro", false)
		if not config.has_section_key("display", "fullscreen"):
			config.set_value("display", "fullscreen", false)
		if not config.has_section_key("display", "graphical_cursor"):
			config.set_value("display", "graphical_cursor", true)
		for action_name in DEFAULT_KEYBINDS.keys():
			if not config.has_section_key("controls", action_name):
				config.set_value("controls", action_name, DEFAULT_KEYBINDS[action_name])
		for action_name in DEFAULT_GAMEPAD_BINDS.keys():
			if not config.has_section_key("gamepad_controls", action_name):
				config.set_value("gamepad_controls", action_name, DEFAULT_GAMEPAD_BINDS[action_name])
		config.save(settings_path)
	_settings = config
	apply_display_settings()
	apply_keybinds()

func change(section, key, value):
	_settings.set_value(section, key, value)
	_settings.save(settings_path)
	cached_install_dir = null
	_cached_content_packs = null

func get_game_speed():
	if _settings == null:
		return 1.0
	return clamp(float(_settings.get_value("game", "game_speed", 1.0)), 0.25, 20.0)

func set_game_speed(speed_multiplier):
	var clamped = clamp(float(speed_multiplier), 0.25, 20.0)
	if _settings != null:
		change("game", "game_speed", clamped)
	return clamped

var cached_install_dir = null
var _cached_content_packs = null

const EXPANSION_INFO = {
	"expansion": "Realm of the Diggle Gods",
	"expansion2": "You Have To Name The Expansion Pack",
	"expansion3": "Conquest of the Wizardlands"
}

const REQUIRED_DREDMOR_FILES = [
	"game/itemDB.xml",
	"game/skillDB.xml",
	"game/monDB.xml",
	"game/rooms.xml",
	"game/branchDB.xml",
	"game/craftDB.xml",
	"game/spellDB.xml",
	"game/text.xml"
]

func normalize_dir_path(directory_path):
	if directory_path == null or directory_path == "":
		return ""
	if directory_path[-1] != '/':
		return directory_path + '/'
	return directory_path

func validate_dredmor_dir(directory_path):
	var normalized = normalize_dir_path(directory_path)
	var missing = []
	if normalized == "" or not DirAccess.dir_exists_absolute(normalized):
		return {
			valid = false,
			missing = REQUIRED_DREDMOR_FILES.duplicate()
		}
	for relative_path in REQUIRED_DREDMOR_FILES:
		if not FileAccess.file_exists(normalized + relative_path):
			missing.append(relative_path)
	return {
		valid = missing.is_empty(),
		missing = missing
	}

func detect_default_dredmor_dir():
	var home_dir = OS.get_environment("HOME")
	if home_dir == "":
		return ""
	var normalized_home = normalize_dir_path(home_dir)
	var candidates = [
		normalized_home + ".local/share/Steam/steamapps/common/Dungeons of Dredmor/",
		normalized_home + ".steam/steam/steamapps/common/Dungeons of Dredmor/"
	]
	for candidate in candidates:
		if validate_dredmor_dir(candidate).valid:
			return candidate
	return ""

func dredmor_install_dir():
	if cached_install_dir == null:
		var directory = _settings.get_value("open_dredmor", "dredmor_install_directory")
		if directory != null and directory != "":
			cached_install_dir = normalize_dir_path(directory)
	return cached_install_dir

func _parse_mod_manifest_buffer(xml_bytes, fallback_name):
	var manifest = {
		name = fallback_name,
		author = "",
		description = "",
		revision = "",
		require_expansion = []
	}
	if xml_bytes == null or xml_bytes.is_empty():
		return manifest
	var xml_parser = XMLParser.new()
	if xml_parser.open_buffer(xml_bytes) != OK:
		return manifest
	var current_tag = ""
	while xml_parser.read() == OK:
		var node_type = xml_parser.get_node_type()
		if node_type == XMLParser.NODE_ELEMENT:
			current_tag = xml_parser.get_node_name().to_lower()
			if current_tag == "dredmormod" or current_tag == "mod":
				for attr_index in range(xml_parser.get_attribute_count()):
					var attr_name = xml_parser.get_attribute_name(attr_index).to_lower()
					var attr_value = xml_parser.get_attribute_value(attr_index).strip_edges()
					if attr_name == "name" and attr_value != "":
						manifest.name = attr_value
					elif attr_name == "revision" or attr_name == "version":
						manifest.revision = attr_value
			elif current_tag == "name" or current_tag == "title":
				var attr_text = _get_xml_attr_ci(xml_parser, "text")
				if attr_text != "":
					manifest.name = attr_text
			elif current_tag == "author":
				var attr_text = _get_xml_attr_ci(xml_parser, "text")
				if attr_text != "":
					manifest.author = attr_text
			elif current_tag == "description":
				var attr_text = _get_xml_attr_ci(xml_parser, "text")
				if attr_text != "":
					manifest.description = attr_text
			elif current_tag == "revision" or current_tag == "version":
				var attr_text = _get_xml_attr_ci(xml_parser, "text")
				if attr_text != "":
					manifest.revision = attr_text
			elif current_tag == "requireexpansion":
				for attr_index in range(xml_parser.get_attribute_count()):
					var attr_name = xml_parser.get_attribute_name(attr_index).to_lower()
					if attr_name == "name" or attr_name == "id" or attr_name == "text":
						manifest.require_expansion.append(xml_parser.get_attribute_value(attr_index).strip_edges())
		elif node_type == XMLParser.NODE_TEXT or node_type == XMLParser.NODE_CDATA:
			var text_value = xml_parser.get_node_data().strip_edges()
			if text_value == "":
				continue
			if current_tag == "name" or current_tag == "title":
				manifest.name = text_value
			elif current_tag == "author":
				manifest.author = text_value
			elif current_tag == "description":
				manifest.description = text_value
			elif current_tag == "revision" or current_tag == "version":
				manifest.revision = text_value
		elif node_type == XMLParser.NODE_ELEMENT_END:
			current_tag = ""
	return manifest

func _get_xml_attr_ci(xml_parser, target_name):
	for attr_index in range(xml_parser.get_attribute_count()):
		if xml_parser.get_attribute_name(attr_index).to_lower() == target_name:
			return xml_parser.get_attribute_value(attr_index).strip_edges()
	return ""

func _parse_mod_manifest(mod_root, fallback_name):
	var candidate_paths = [mod_root + "mod/mod.xml", mod_root + "mod.xml"]
	var manifest_path = ""
	for candidate in candidate_paths:
		if FileAccess.file_exists(candidate):
			manifest_path = candidate
			break
	if manifest_path == "":
		return _parse_mod_manifest_buffer(PackedByteArray(), fallback_name)
	var file = FileAccess.open(manifest_path, FileAccess.READ)
	if file == null:
		return _parse_mod_manifest_buffer(PackedByteArray(), fallback_name)
	return _parse_mod_manifest_buffer(file.get_as_text().to_utf8_buffer(), fallback_name)

func _scan_mod_archive(archive_path, stem, seen_ids, output_list):
	var pack_id = "mod:" + stem
	if seen_ids.has(pack_id):
		return
	var zip_reader = ZIPReader.new()
	if zip_reader.open(archive_path) != OK:
		return
	var archive_files = zip_reader.get_files()
	var manifest_entry = ""
	var has_mod_dir = false
	var has_game_dir = false
	for raw_entry in archive_files:
		var normalized_entry = str(raw_entry).replace("\\", "/")
		var lower_entry = normalized_entry.to_lower()
		if lower_entry.begins_with("mod/"):
			has_mod_dir = true
		elif lower_entry.begins_with("game/"):
			has_game_dir = true
		if lower_entry == "mod/mod.xml":
			manifest_entry = normalized_entry
		elif lower_entry == "mod.xml" and manifest_entry == "":
			manifest_entry = normalized_entry
	var manifest_bytes = PackedByteArray()
	if manifest_entry != "":
		manifest_bytes = zip_reader.read_file(manifest_entry)
	zip_reader.close()
	seen_ids[pack_id] = true
	var data_subdir = "mod/" if has_mod_dir else ("game/" if has_game_dir else "")
	var manifest = _parse_mod_manifest_buffer(manifest_bytes, stem)
	var cache_root = normalize_dir_path(ProjectSettings.globalize_path("user://workshop_cache/" + stem + "/"))
	output_list.append({
		id = pack_id,
		name = manifest.name,
		prefix = "",
		root_dir = cache_root,
		data_subdir = data_subdir,
		kind = "mod",
		metadata = manifest,
		archive_path = archive_path
	})

func ensure_pack_extracted(pack_info):
	var archive_path = str(pack_info.get("archive_path", ""))
	if archive_path == "":
		return true
	var target_root = normalize_dir_path(pack_info.get("root_dir", ""))
	if target_root == "":
		return false
	var stamp_path = target_root + ".extract_stamp"
	var expected_stamp = archive_path + "|" + str(FileAccess.get_modified_time(archive_path))
	if FileAccess.file_exists(stamp_path):
		var stamp_file = FileAccess.open(stamp_path, FileAccess.READ)
		if stamp_file != null and stamp_file.get_as_text().strip_edges() == expected_stamp:
			return true
	var zip_reader = ZIPReader.new()
	if zip_reader.open(archive_path) != OK:
		return false
	DirAccess.make_dir_recursive_absolute(target_root)
	for raw_entry in zip_reader.get_files():
		var normalized_entry = str(raw_entry).replace("\\", "/")
		if normalized_entry.ends_with("/") or normalized_entry.begins_with("/") or normalized_entry.find("..") != -1:
			continue
		var output_path = target_root + normalized_entry
		DirAccess.make_dir_recursive_absolute(output_path.get_base_dir())
		var output_file = FileAccess.open(output_path, FileAccess.WRITE)
		if output_file != null:
			output_file.store_buffer(zip_reader.read_file(raw_entry))
	zip_reader.close()
	var new_stamp_file = FileAccess.open(stamp_path, FileAccess.WRITE)
	if new_stamp_file != null:
		new_stamp_file.store_string(expected_stamp)
	return true

func _scan_mods_directory(mods_root, relative_prefix_base, seen_ids, output_list):
	if not DirAccess.dir_exists_absolute(mods_root):
		return
	var directory_access = DirAccess.open(mods_root)
	if directory_access == null:
		return
	var dir_names = []
	var archive_names = []
	directory_access.list_dir_begin()
	var entry = directory_access.get_next()
	while entry != "":
		if not entry.begins_with("."):
			if directory_access.current_is_dir():
				dir_names.append(entry)
			else:
				var lower_entry = entry.to_lower()
				if lower_entry.ends_with(".dat") or lower_entry.ends_with(".zip"):
					archive_names.append(entry)
		entry = directory_access.get_next()
	directory_access.list_dir_end()
	dir_names.sort()
	archive_names.sort()
	for entry_name in dir_names:
		var pack_id = "mod:" + entry_name
		if seen_ids.has(pack_id):
			continue
		seen_ids[pack_id] = true
		var root_dir = normalize_dir_path(mods_root + entry_name)
		var data_subdir = "mod/" if DirAccess.dir_exists_absolute(root_dir + "mod") else ("game/" if DirAccess.dir_exists_absolute(root_dir + "game") else "")
		var manifest = _parse_mod_manifest(root_dir, entry_name)
		output_list.append({
			id = pack_id,
			name = manifest.name,
			prefix = relative_prefix_base + entry_name + "/",
			root_dir = root_dir,
			data_subdir = data_subdir,
			kind = "mod",
			metadata = manifest,
			archive_path = ""
		})
	for archive_name in archive_names:
		_scan_mod_archive(mods_root + archive_name, archive_name.get_basename(), seen_ids, output_list)

func _append_gaslamp_mod_subdirs(base_dir, seen_dirs, output_dirs):
	var normalized_base = normalize_dir_path(base_dir)
	if normalized_base == "":
		return
	for subdir in ["mods/", "steam_workshop/subscribed/"]:
		var full_dir = normalized_base + subdir
		if not seen_dirs.has(full_dir):
			seen_dirs[full_dir] = true
			output_dirs.append({ path = full_dir, prefix_base = "" })

func get_mod_search_dirs(install_directory = ""):
	var search_dirs = []
	var seen_dirs = {}
	var normalized_install = normalize_dir_path(install_directory)
	if normalized_install != "":
		var install_mods = normalized_install + "mods/"
		seen_dirs[install_mods] = true
		search_dirs.append({ path = install_mods, prefix_base = "mods/" })
		var steamapps_marker = "steamapps/common/"
		var marker_index = normalized_install.to_lower().find(steamapps_marker)
		if marker_index != -1:
			var steamapps_root = normalized_install.substr(0, marker_index + "steamapps/".length())
			_append_gaslamp_mod_subdirs(steamapps_root + "compatdata/98800/pfx/drive_c/users/steamuser/Documents/Gaslamp Games/Dungeons of Dredmor", seen_dirs, search_dirs)
	var user_mods_dir = normalize_dir_path(ProjectSettings.globalize_path("user://mods/"))
	if user_mods_dir != "" and not seen_dirs.has(user_mods_dir):
		seen_dirs[user_mods_dir] = true
		search_dirs.append({ path = user_mods_dir, prefix_base = "" })
	var docs_dir = OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS)
	if docs_dir != "":
		_append_gaslamp_mod_subdirs(normalize_dir_path(docs_dir) + "Gaslamp Games/Dungeons of Dredmor", seen_dirs, search_dirs)
	var home_dir = OS.get_environment("HOME")
	if home_dir != "":
		var normalized_home = normalize_dir_path(home_dir)
		_append_gaslamp_mod_subdirs(normalized_home + "Documents/Gaslamp Games/Dungeons of Dredmor", seen_dirs, search_dirs)
		_append_gaslamp_mod_subdirs(normalized_home + ".local/share/Gaslamp Games/Dungeons of Dredmor", seen_dirs, search_dirs)
		_append_gaslamp_mod_subdirs(normalized_home + ".local/share/Steam/steamapps/compatdata/98800/pfx/drive_c/users/steamuser/Documents/Gaslamp Games/Dungeons of Dredmor", seen_dirs, search_dirs)
		_append_gaslamp_mod_subdirs(normalized_home + ".steam/steam/steamapps/compatdata/98800/pfx/drive_c/users/steamuser/Documents/Gaslamp Games/Dungeons of Dredmor", seen_dirs, search_dirs)
	return search_dirs

func get_available_content_packs():
	if _cached_content_packs != null:
		return _cached_content_packs
	_cached_content_packs = []
	var install_directory = dredmor_install_dir()
	if install_directory == null or install_directory == "":
		return _cached_content_packs
	for expansion_id in EXPANSION_INFO.keys():
		var root_dir = install_directory + expansion_id + "/"
		if DirAccess.dir_exists_absolute(root_dir + "game"):
			_cached_content_packs.append({
				id = expansion_id,
				name = EXPANSION_INFO[expansion_id],
				prefix = expansion_id + "/",
				root_dir = root_dir,
				data_subdir = "game/",
				kind = "expansion",
				metadata = {
					name = EXPANSION_INFO[expansion_id],
					author = "Gaslamp Games",
					description = "",
					revision = "",
					require_expansion = []
				}
			})
	var seen_mod_ids = {}
	for search_entry in get_mod_search_dirs(install_directory):
		_scan_mods_directory(search_entry.path, search_entry.prefix_base, seen_mod_ids, _cached_content_packs)
	return _cached_content_packs
	
func audio_enabled():
	if _settings == null:
		return true
	var result = _settings.get_value("game","audio_enabled")
	if result == null:
		return true
	return result

func master_volume_percent():
	if _settings == null:
		return 100
	var result = _settings.get_value("game", "audio_volume_master_percent")
	if result == null:
		return 100
	return clamp(int(result), 0, 100)

func sfx_volume_percent():
	if _settings == null:
		return 100
	var result = _settings.get_value("game", "audio_volume_sfx_percent")
	if result == null:
		return 100
	return clamp(int(result), 0, 100)

func music_volume_percent():
	if _settings == null:
		return 100
	var result = _settings.get_value("game", "audio_volume_music_percent")
	if result == null:
		return 100
	return clamp(int(result), 0, 100)

func dialogue_volume_percent():
	if _settings == null:
		return 100
	var result = _settings.get_value("game", "audio_volume_dialogue_percent")
	if result == null:
		return 100
	return clamp(int(result), 0, 100)

func skip_intro_enabled():
	if _settings == null:
		return false
	var result = _settings.get_value("game", "skip_intro", false)
	if result == null:
		return false
	return bool(result)

func fullscreen_enabled():
	if _settings == null:
		return false
	var result = _settings.get_value("display", "fullscreen", false)
	if result == null:
		return false
	return bool(result)

func graphical_cursor_enabled():
	if _settings == null:
		return true
	var result = _settings.get_value("display", "graphical_cursor", true)
	if result == null:
		return true
	return bool(result)

const CURSOR_SHAPES = [
	Input.CURSOR_ARROW,
	Input.CURSOR_IBEAM,
	Input.CURSOR_POINTING_HAND,
	Input.CURSOR_CROSS,
	Input.CURSOR_WAIT,
	Input.CURSOR_BUSY,
	Input.CURSOR_DRAG,
	Input.CURSOR_CAN_DROP,
	Input.CURSOR_FORBIDDEN
]

func _exit_tree():
	clear_cursor_settings()

func _load_cursor_image(relative_path):
	if OD.Load == null or not OD.Load.exists(relative_path):
		return null
	return OD.Load.sprite_first_image(relative_path)

func clear_cursor_settings():
	if DisplayServer.get_name() == "headless":
		return
	for shape in CURSOR_SHAPES:
		Input.set_custom_mouse_cursor(null, shape)

func apply_cursor_settings():
	if DisplayServer.get_name() == "headless":
		return
	if not graphical_cursor_enabled():
		clear_cursor_settings()
		return
	var install_directory = dredmor_install_dir()
	if install_directory == null or install_directory == "":
		return
	var arrow_image = _load_cursor_image("ui/cursor.spr")
	if arrow_image == null:
		return
	var hand_image = _load_cursor_image("ui/cursor_shiny.spr")
	if hand_image == null:
		hand_image = arrow_image
	for shape in CURSOR_SHAPES:
		var shape_image = hand_image if shape == Input.CURSOR_POINTING_HAND else arrow_image
		Input.set_custom_mouse_cursor(shape_image, shape, Vector2.ZERO)

func apply_display_settings():
	if DisplayServer.get_name() == "headless":
		return
	var mode = DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen_enabled() else DisplayServer.WINDOW_MODE_WINDOWED
	DisplayServer.window_set_mode(mode)
	apply_cursor_settings()

func get_keybinds():
	var binds = {}
	for action_name in DEFAULT_KEYBINDS.keys():
		var code = DEFAULT_KEYBINDS[action_name]
		if _settings != null:
			code = int(_settings.get_value("controls", action_name, code))
		binds[action_name] = code
	return binds

const GAMEPAD_AXIS_PREFIX = "axis:"

const GAMEPAD_AXIS_NAMES = {
	JOY_AXIS_LEFT_X: ["Left Stick Left", "Left Stick Right"],
	JOY_AXIS_LEFT_Y: ["Left Stick Up", "Left Stick Down"],
	JOY_AXIS_RIGHT_X: ["Right Stick Left", "Right Stick Right"],
	JOY_AXIS_RIGHT_Y: ["Right Stick Up", "Right Stick Down"],
	JOY_AXIS_TRIGGER_LEFT: ["LT / L2", "LT / L2"],
	JOY_AXIS_TRIGGER_RIGHT: ["RT / R2", "RT / R2"]
}

func is_gamepad_bind_valid(bind_value):
	if bind_value is String:
		return parse_gamepad_axis_bind(bind_value) != null
	if bind_value is int or bind_value is float:
		return int(bind_value) >= 0
	return false

func encode_gamepad_axis_bind(axis, axis_value):
	var direction = 1 if float(axis_value) >= 0.0 else -1
	return GAMEPAD_AXIS_PREFIX + str(int(axis)) + ":" + str(direction)

func parse_gamepad_axis_bind(bind_value):
	if not (bind_value is String):
		return null
	if not bind_value.begins_with(GAMEPAD_AXIS_PREFIX):
		return null
	var parts = bind_value.split(":")
	if parts.size() != 3:
		return null
	if not parts[1].is_valid_int():
		return null
	var direction_text = parts[2]
	if direction_text != "1" and direction_text != "-1":
		return null
	return {
		"axis": int(parts[1]),
		"direction": int(direction_text)
	}

func get_gamepad_binds():
	var binds = {}
	for action_name in DEFAULT_GAMEPAD_BINDS.keys():
		var raw_value = DEFAULT_GAMEPAD_BINDS[action_name]
		if _settings != null:
			raw_value = _settings.get_value("gamepad_controls", action_name, raw_value)
		if raw_value is String and parse_gamepad_axis_bind(raw_value) != null:
			binds[action_name] = raw_value
		else:
			binds[action_name] = int(raw_value)
	return binds

func gamepad_bind_name(bind_value):
	var axis_info = parse_gamepad_axis_bind(bind_value)
	if axis_info != null:
		var axis_index = axis_info.axis
		var direction = axis_info.direction
		if GAMEPAD_AXIS_NAMES.has(axis_index):
			var labels = GAMEPAD_AXIS_NAMES[axis_index]
			return labels[1] if direction > 0 else labels[0]
		var suffix = " +" if direction > 0 else " -"
		return "Axis " + str(axis_index) + suffix
	if bind_value is int or bind_value is float:
		var button_index = int(bind_value)
		if button_index < 0:
			return "Unbound"
		if GAMEPAD_BUTTON_NAMES.has(button_index):
			return GAMEPAD_BUTTON_NAMES[button_index]
		return "Button " + str(button_index)
	return "Unbound"

func gamepad_button_name(button_index):
	return gamepad_bind_name(button_index)

func _create_gamepad_input_event(bind_value):
	var axis_info = parse_gamepad_axis_bind(bind_value)
	if axis_info != null:
		var motion_event = InputEventJoypadMotion.new()
		motion_event.axis = axis_info.axis
		motion_event.axis_value = float(axis_info.direction)
		return motion_event
	if (bind_value is int or bind_value is float) and int(bind_value) >= 0:
		var joy_event = InputEventJoypadButton.new()
		joy_event.button_index = int(bind_value)
		return joy_event
	return null

func _sync_ui_action(action_name, keyboard_code, gamepad_bind_value, fallback_button_index):
	if not InputMap.has_action(action_name):
		return
	var existing_events = InputMap.action_get_events(action_name)
	for existing_event in existing_events:
		if existing_event is InputEventJoypadButton or existing_event is InputEventJoypadMotion:
			InputMap.action_erase_event(action_name, existing_event)
		elif action_name == "ui_cancel" and existing_event is InputEventKey and existing_event.keycode != KEY_ESCAPE:
			InputMap.action_erase_event(action_name, existing_event)
	if keyboard_code != null and int(keyboard_code) > 0:
		var key_event = InputEventKey.new()
		key_event.keycode = int(keyboard_code)
		InputMap.action_add_event(action_name, key_event)
	var joy_event = _create_gamepad_input_event(gamepad_bind_value)
	if joy_event == null and fallback_button_index >= 0:
		joy_event = _create_gamepad_input_event(fallback_button_index)
	if joy_event != null:
		InputMap.action_add_event(action_name, joy_event)

func apply_keybinds():
	var binds = get_keybinds()
	var gamepad_binds = get_gamepad_binds()
	for action_name in binds.keys():
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		InputMap.action_erase_events(action_name)
		var key_event = InputEventKey.new()
		key_event.keycode = binds[action_name]
		InputMap.action_add_event(action_name, key_event)
		if gamepad_binds.has(action_name):
			var joy_event = _create_gamepad_input_event(gamepad_binds[action_name])
			if joy_event != null:
				InputMap.action_add_event(action_name, joy_event)
	_sync_ui_action("ui_accept", null, gamepad_binds.get("interact", JOY_BUTTON_A), JOY_BUTTON_A)
	_sync_ui_action("ui_cancel", binds.get("cancel", KEY_BACKSPACE), gamepad_binds.get("cancel", JOY_BUTTON_B), JOY_BUTTON_B)

func last_selected_skill_ids():
	if _settings == null:
		return []
	var result = _settings.get_value("game", "last_selected_skill_ids", [])
	if typeof(result) != TYPE_ARRAY:
		return []
	return result

func set_last_selected_skill_ids(skill_ids):
	change("game", "last_selected_skill_ids", skill_ids.duplicate())

func has_saved_active_packs():
	return _settings != null and _settings.has_section_key("game", "last_active_packs")

func last_active_packs():
	if _settings == null:
		return []
	var result = _settings.get_value("game", "last_active_packs", [])
	if typeof(result) != TYPE_ARRAY:
		return []
	return result.duplicate()

func set_last_active_packs(pack_ids):
	if _settings != null:
		change("game", "last_active_packs", pack_ids.duplicate())

func last_pack_order():
	if _settings == null:
		return []
	var result = _settings.get_value("game", "last_pack_order", [])
	if typeof(result) != TYPE_ARRAY:
		return []
	return result.duplicate()

func set_last_pack_order(pack_ids):
	if _settings != null:
		change("game", "last_pack_order", pack_ids.duplicate())
	
func display_size():
	# ProjectOD.Settings.get_setting("display/window/size/viewport_width"))
	return get_viewport().get_visible_rect().size
