extends Node

# Biblioteca de recursos cargados desde .tres

var characters: Dictionary = {}
var actions: Dictionary = {}
var enemies: Dictionary = {}
var items: Dictionary = {}
var dungeon_decks: Dictionary = {}
var enemy_decks: Dictionary = {}

var _loaded: bool = false

func _ready() -> void:
	if not _loaded:
		load_resources()

func load_resources() -> void:
	# Cargar characters
	var char_dir := DirAccess.open("res://resources/character/")
	if char_dir:
		char_dir.list_dir_begin()
		var file_name := char_dir.get_next()
		while file_name != "":
			if file_name.ends_with(".tres"):
				var res := load("res://resources/character/" + file_name)
				if res:
					characters[res.character_id] = res
			file_name = char_dir.get_next()
		char_dir.list_dir_end()
	
	# Cargar actions
	var act_dir := DirAccess.open("res://resources/action/")
	if act_dir:
		act_dir.list_dir_begin()
		var file_name := act_dir.get_next()
		while file_name != "":
			if file_name.ends_with(".tres"):
				var res := load("res://resources/action/" + file_name)
				if res:
					actions[res.action_id] = res
			file_name = act_dir.get_next()
		act_dir.list_dir_end()
	
	# Cargar enemies
	var enemy_dir := DirAccess.open("res://resources/enemy/")
	if enemy_dir:
		enemy_dir.list_dir_begin()
		var file_name := enemy_dir.get_next()
		while file_name != "":
			if file_name.ends_with(".tres"):
				var res := load("res://resources/enemy/" + file_name)
				if res:
					enemies[res.enemy_id] = res
			file_name = enemy_dir.get_next()
		enemy_dir.list_dir_end()
	
	# Cargar items
	var item_dir := DirAccess.open("res://resources/item/")
	if item_dir:
		item_dir.list_dir_begin()
		var file_name := item_dir.get_next()
		while file_name != "":
			if file_name.ends_with(".tres"):
				var res := load("res://resources/item/" + file_name)
				if res:
					items[res.item_id] = res
			file_name = item_dir.get_next()
		item_dir.list_dir_end()
	
	_loaded = true
	print("[CardLibrary] Recursos cargados:")
	print("  Characters: %d" % characters.size())
	print("  Actions: %d" % actions.size())
	print("  Enemies: %d" % enemies.size())
	print("  Items: %d" % items.size())

func get_character(id: StringName) -> CharacterData:
	return characters.get(id)

func get_action(id: StringName) -> ActionData:
	return actions.get(id)

func get_enemy(id: StringName) -> EnemyData:
	return enemies.get(id)

func get_item(id: StringName) -> ItemData:
	return items.get(id)

func get_all_characters() -> Array:
	return characters.values()

func get_all_actions() -> Array:
	return actions.values()

func get_actions_for_character(char_id: StringName) -> Array:
	var result: Array[ActionData] = []
	for action in actions.values():
		if action.character.character_id == char_id:
			result.append(action)
	return result

func reload_library() -> void:
	characters.clear()
	actions.clear()
	enemies.clear()
	items.clear()
	_loaded = false
	load_resources()
