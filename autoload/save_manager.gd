extends Node

const SAVE_PATH := "user://save_game.dat"

var current_save: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func save_game() -> bool:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("[SaveManager] No se pudo crear el archivo de guardado")
		return false
	
	var save_data := {
		"version": "1.0",
		"timestamp": Time.get_unix_time_from_system(),
		"meta_currency": GameManager.gold_earned,
		"unlocked_characters": [],  # IDs de personajes desbloqueados
		"unlocked_decks": [],
		"unlocked_actions": [],
		"stats": {
			"enemies_defeated": GameManager.enemies_defeated,
			"damage_dealt": GameManager.damage_dealt_total,
			"games_played": 1,
			"games_won": 1 if GameManager.current_state == GameManager.GameState.VICTORY else 0
		}
	}
	
	var json := JSON.stringify(save_data)
	file.store_string(json)
	file.close()
	
	print("[SaveManager] Partida guardada")
	return true

func load_game() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_error("[SaveManager] No se pudo abrir el archivo de guardado")
		return {}
	
	var json := file.get_as_text()
	file.close()
	
	var parsed = JSON.parse_string(json)
	if parsed == null:
		push_error("[SaveManager] Error al parsear el archivo")
		return {}
	
	print("[SaveManager] Partida cargada")
	return parsed

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
		print("[SaveManager] Guardado eliminado")

func reset_save() -> void:
	delete_save()
	GameManager.gold_earned = 0
	GameManager.enemies_defeated = 0
	GameManager.damage_dealt_total = 0
