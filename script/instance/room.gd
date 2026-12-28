extends Node2D

class_name Room

var collision_rect = OD.Rect.new()
var grid_width
var grid_height
var layer_lookup = {}

# Still need pedestal, script, trap, custombreakable

var layer_names = [
	"customblocker",
	"custombreakable",
	"trap",
	"pedestal",
	"customengraving",
	"element",
	"loot",
	"monster",
	"horde"
]

var entity_grid
var _definition
var _doors = {
	left = [],
	right = [],
	up = [],
	down = []
}

var tilesets
var name_details
var debug_button = null

func get_debug_button():
	if debug_button == null:
		debug_button = OD.Chrome.invisible_button()
		var hover_button_style = StyleBoxFlat.new()
		hover_button_style.bg_color = Color(.5,.5,0,.3)
		debug_button.add_theme_stylebox_override("hover",hover_button_style)
		debug_button.size = Vector2((grid_width + 1) * OD.Assets.CELL_PIXEL_WIDTH, (grid_height + 1) * OD.Assets.CELL_PIXEL_HEIGHT)
		debug_button.pressed.connect(debug_info)
	return debug_button

func debug_info():
	print("Clicked room id " + name_details.database_id + " with name " + name_details.name)
	print("Bounded by (" + str(collision_rect.x1) + ', ' + str(collision_rect.y1) + ") -> (" + str(collision_rect.x2)+", " + str(collision_rect.y2) + ")")
	z_index += 100

func init(room_database_name, target_floor_level = 1):
	entity_grid = EntityGrid.new()
	entity_grid.init()
	entity_grid.floor_level = max(1, int(target_floor_level))
	add_child(entity_grid)
	
	_definition = room_database_name if typeof(room_database_name) == TYPE_DICTIONARY else OD.Database.get_room(room_database_name)
	var room_name_text = _definition.name if _definition != null and _definition.has("name") else str(room_database_name)
	# Rough passage 3 in game/rooms.xml has a width/height that doesn't match the data
	# Count the strings lengths instead of trusting the reported values
	grid_width = _definition.row[0].text.length()
	grid_height = _definition.row.size()

	var room_name_result = OD.Database.create_room_name()
	if typeof(room_name_result) == TYPE_DICTIONARY:
		name_details = room_name_result
	else:
		name_details = {
			name = str(room_name_result),
			database_id = "",
			flooring = null,
			painting = null,
			statue = null
		}
	name_details.database_id = room_name_text
	var resolved_name = str(name_details.name) if name_details.get("name") != null and str(name_details.name) != "" else room_name_text
	entity_grid.room_name = resolved_name
	#print("Generating room id " + room_database_name + " with name " + name_details.name)
	for layer_name in layer_names:
		layer_lookup[layer_name] = prep_tile_data(layer_name)
	var script_location = {
		_coordinate = {}
	}
	if _definition.has('script'):
		var scripts = OD.DataStructure.arrayify(_definition.script)
		for script in scripts:
			if script.has('condition'):
				var conditions = OD.DataStructure.arrayify(script.condition)
				for condition in conditions:
					if 'at' in condition:
						script_location[condition.at] = condition
					if 'x' in condition:
						if not script_location._coordinate.has(int(condition.x)):
							script_location._coordinate[int(condition.x)] = {}
						script_location._coordinate[int(condition.x)][int(condition.y)] = condition
			if script.has('action'):
				var actions = OD.DataStructure.arrayify(script.action)
				for action in actions:
					if 'at' in action:
						script_location[action.at] = action
					if 'x' in action:
						if not script_location._coordinate.has(int(action.x)):
							script_location._coordinate[int(action.x)] = {}
						script_location._coordinate[int(action.x)][int(action.y)] = action				
			
	var at_positions = {}
	var brax_home = Vector2i(-1, -1)
	var brax_shop = Vector2i(-1, -1)
	var shop_pedestal_cells = []
	for ii in range(grid_height):
		var row = _definition.row[ii].text
		for jj in range(grid_width):
			var tile_character = row[jj]
			at_positions[tile_character] = Vector2i(jj, ii)
			var added_tile = false
			for layer_name in layer_names:
				added_tile = added_tile || add_tile_if_match(jj, ii, tile_character, layer_name)			
			var has_floor = false
			var has_wall = false
			var sprite_path = null
			var	entity_name = null
			if script_location._coordinate.has(jj) and script_location._coordinate[jj].has(ii):
				added_tile = true
				has_floor = true
			if script_location.has(tile_character):
				added_tile = true
				has_floor = true
			match tile_character:
				".":			
					has_floor = true
				"#":
					has_wall = true
				"!": # Destrucible wall
					has_wall = true
					entity_name = "wall_decoration"
					sprite_path = "dungeon/zelda_crack.png"
					entity_grid.mark_destructible(jj, ii)
				# Doors between rooms are usually joined by either 3x2 or 2x3 floor tiles
				"d": # TODO L/R door sprite
					if jj < grid_width / 2:
						_doors.left.append({
							x = jj,
							y = ii,
							kind = 'left'
						})
					else:
						_doors.right.append({
							x = jj,
							y = ii,
							kind = 'right'
						})					
				"D": # TODO U/D door sprite
					if ii < grid_height / 2:
						_doors.up.append({
							x = jj,
							y = ii,
							kind = 'up'
						})
					else:
						_doors.down.append({
							x = jj,
							y = ii,
							kind = 'down'
						})	
				"W":						
					entity_name = "water"
					entity_grid.mark_blocker(jj, ii)
				"L":
					entity_name = "lava"
					entity_grid.mark_blocker(jj, ii)
				"I":
					entity_name = "ice"
				"G":
					entity_name = "goo"
					entity_grid.mark_blocker(jj, ii)
				"^":
					has_floor = true
					if name_details.flooring != null:
						entity_name = "floor_decoration"
						sprite_path = name_details.flooring
				"P":
					has_wall = true
					if name_details.painting != null:
						entity_name = "wall_decoration"
						sprite_path = name_details.painting
				"@":
					has_floor = true
					if name_details.statue != null:
						entity_name = "floor_decoration"
						sprite_path = name_details.statue
						entity_grid.mark_blocker(jj, ii)
				"S":
					has_floor = true
					brax_home = Vector2i(jj, ii)
				"s":
					has_floor = true
					brax_shop = Vector2i(jj, ii)
				"i":
					has_floor = true
					entity_grid.add_shop_pedestal(jj, ii, entity_grid.floor_level)
					shop_pedestal_cells.append(Vector2i(jj, ii))
				"X": # Invisible blocker
					has_floor = true
					entity_grid.mark_blocker(jj, ii)
				" ": # Empty space
					pass
				_:
					if not added_tile:
						if OD.Log.warn("Unhandled tile [" + tile_character + "]"):
							print(room_database_name)
			if has_floor:
				entity_grid.add_tile(jj, ii, "floor")
			if has_wall:
				entity_grid.add_tile(jj, ii, "wall")
			if entity_name != null:
				entity_grid.add_tile(jj, ii, entity_name, sprite_path)

	if brax_home != Vector2i(-1, -1) or brax_shop != Vector2i(-1, -1) or not shop_pedestal_cells.is_empty():
		entity_grid.pending_shop_def = {
			bounds = Rect2i(0, 0, grid_width, grid_height),
			brax_home = brax_home,
			brax_shop = brax_shop,
			pedestal_cells = shop_pedestal_cells
		}

	if _definition.has("script"):
		var room_scripts = OD.DataStructure.arrayify(_definition.script)
		for script_node in room_scripts:
			var parsed_conditions = []
			if script_node.has("condition"):
				for cond in OD.DataStructure.arrayify(script_node.condition):
					var cond_copy = cond.duplicate()
					if cond_copy.has("at") and at_positions.has(cond_copy.at):
						cond_copy.grid_pos = at_positions[cond_copy.at]
					elif cond_copy.has("x") and cond_copy.has("y"):
						cond_copy.grid_pos = Vector2i(int(cond_copy.x), int(cond_copy.y))
					parsed_conditions.append(cond_copy)
			var parsed_actions = []
			if script_node.has("action"):
				for act in OD.DataStructure.arrayify(script_node.action):
					var act_copy = act.duplicate()
					if act_copy.has("at") and at_positions.has(act_copy.at):
						act_copy.grid_pos = at_positions[act_copy.at]
					elif act_copy.has("x") and act_copy.has("y"):
						act_copy.grid_pos = Vector2i(int(act_copy.x), int(act_copy.y))
					parsed_actions.append(act_copy)
			entity_grid.add_room_script({
				repeat = int(script_node.repeat) if script_node.has("repeat") else 1,
				conditions = parsed_conditions,
				actions = parsed_actions
			})

func prep_tile_data(layer_name):
	var result = {
		_coordinate = {}
	}
	if _definition.has(layer_name):
		if typeof(_definition[layer_name]) == TYPE_ARRAY:
			for entry in _definition[layer_name]:
				if 'at' in entry:
					result[entry.at] = entry
				if 'x' in entry:
					if not result._coordinate.has(int(entry.x)):
						result._coordinate[int(entry.x)] = {}
					result._coordinate[int(entry.x)][int(entry.y)] = entry
		else:
			var entry = _definition[layer_name]
			if 'at' in entry:
					result[entry.at] = entry
			if 'x' in entry:
				if not result._coordinate.has(int(entry.x)):
					result._coordinate[int(entry.x)] = {}
				result._coordinate[int(entry.x)][int(entry.y)] = entry
	return result
	
func add_tile_if_match(x, y, tile_character, layer_name):		
	var layer = layer_lookup[layer_name]
	var item = null
	if x in layer._coordinate and y in layer._coordinate[x]:
		item = layer._coordinate[x][y]
	if tile_character in layer:
		item = layer[tile_character]
	if item != null:
		entity_grid.add_tile(x, y, "floor")
		if item.has('percent') and ! OD.Math.chance(item.percent):
			return true
		call(layer_name + "_tile_handler", item, x, y)
		return true
	return false

func customblocker_tile_handler(item, x, y):
	var animation = null
	if item.has('pngSprite'):
		animation = OD.Load.png_sprite(item.pngSprite, int(item.pngFirst), int(item.pngNum), int(item.pngRate))
	if item.has('png'):
		animation = OD.Load.animation(item.png)
	if animation != null:
		entity_grid.add_animation(x, y, "customblocker", animation)
		var is_blocker = not item.has("passable") or int(item.passable) == 0
		if is_blocker:
			entity_grid.mark_blocker(x, y)
		if item.has("id"):
			entity_grid.register_named_entity(item.id, animation, "customblocker", x, y, is_blocker)

func customengraving_tile_handler(item, x, y):
	var animation = null
	if item.has('pngSprite'):
		animation = OD.Load.png_sprite(item.pngSprite, int(item.pngFirst), int(item.pngNum), int(item.pngRate))
	if item.has('png'):
		animation = OD.Load.animation(item.png)
	if animation != null:
		entity_grid.add_animation(x, y, "customengraving", animation)
		if item.has("id"):
			entity_grid.register_named_entity(item.id, animation, "customengraving", x, y, false)

func element_tile_handler(item, x, y):
	var asset = OD.Assets.element(item.type)
	if asset == null:
		OD.Log.warn("Unhandled element tile type [" + item.type + "]")
	else:
		entity_grid.add_element(x, y, item.type, asset, { floor_level = entity_grid.floor_level })

func loot_tile_handler(item, x, y):
	if not item.has("type"):
		return
	var floor_lvl = max(1, int(entity_grid.floor_level)) if entity_grid != null else 1
	if item.type == 'zorkmids':
		var amount = max(5, randi_range(5, 18) + floor_lvl * 3)
		entity_grid.add_loot_item(x, y, { kind = "zorkmids", amount = amount })
	elif item.type == 'misc':
		entity_grid.add_loot_item(x, y, { kind = "lockpick", amount = 1 })
	else:
		var subtype = item.subtype if item.has('subtype') else null
		if subtype != null:
			var raw_loot = OD.Database.get_loot(item.type, subtype, floor_lvl)
			if raw_loot != null:
				var inst = OD.Database.create_item_instance(raw_loot)
				if inst != null:
					entity_grid.add_loot_item(x, y, { kind = "item", item = inst })
					return
		var rolled = OD.Database.roll_floor_loot(floor_lvl, str(item.type), 0.1 if str(item.type).to_lower() == "artifact" else 0.04)
		if rolled != null:
			entity_grid.add_loot_item(x, y, rolled)
		else:
			OD.Log.warn("Unhandled loot tile type [" + str(item.type) + "]")

func monster_tile_handler(item, x, y):
	var monster_name = ""
	if item.has('name') and str(item.name) != "":
		monster_name = str(item.name)
	else:
		var random_monster = OD.Database.get_random_monster_for_floor(entity_grid.floor_level)
		if random_monster != null and random_monster.has("name"):
			monster_name = str(random_monster.name)
	if monster_name == "":
		OD.Log.warn("Unhandled monster tile type [" + str(item.get("name", "")) + "]")
		return
	var spawned = entity_grid.spawn_monster_at(monster_name, x, y, entity_grid.floor_level, true, true)
	if spawned == null:
		OD.Log.warn("Failed to spawn monster [" + monster_name + "]")
			
func horde_tile_handler(item, x, y):
	if not item.has('name'):
		return
	var monster_name = str(item.name)
	var spawned = entity_grid.spawn_monster_at(monster_name, x, y, entity_grid.floor_level, true, true)
	if spawned == null:
		OD.Log.warn("Unhandled horde tile type [" + monster_name + "]")

func pedestal_tile_handler(_item, x, y):
	var animation = OD.Load.animation(OD.Resources.paths.pedestal)
	entity_grid.add_element(x, y, "pedestal", animation, { floor_level = entity_grid.floor_level })

func custombreakable_tile_handler(item, x, y):
	var animation = OD.Load.animation(item.png)
	entity_grid.add_element(x, y, "custom_breakable", animation, { name = item.get("name", "Breakable") })
	
func trap_tile_handler(item, x, y):
	var trap_name = item.name if item.has("name") else null
	var max_trap_level = max(1, int(entity_grid.floor_level) + 1)
	var trap_definition = OD.Database.get_trap(trap_name, max_trap_level)
	entity_grid.add_trap(x, y, trap_definition)
	
func possible_doors():
	var result = []
	for key in _doors.keys():
		if _doors[key].size() > 0:
			result.append(key)
	return result

func has_available_doors():
	for key in _doors.keys():
		if _doors[key].size() > 0:
			return true
	return false
	
func get_door(kind):
	if _doors[kind].size() == 0:
		return null	
	_doors[kind].shuffle()
	return _doors[kind][0]
	
func claim_door(x, y, kind, spawn_door = false, locked = false):
	var kill_index = null
	var index = 0
	for door in _doors[kind]:		
		if door.x == x and door.y == y:
			entity_grid.add_tile(door.x, door.y, "floor")
			if spawn_door:
				var orientation = "ns" if kind == "left" or kind == "right" else "ew"
				entity_grid.add_door(door.x, door.y, orientation, locked)
			kill_index = index
			break
		index += 1
	if kill_index != null:
		_doors[kind].remove_at(kill_index)

func seal_available_doors():
	for kind in _doors.keys():
		for door in _doors[kind]:
			entity_grid.add_tile(door.x, door.y, "wall")
