extends Node2D
class_name LevelManager

signal room_entered(room_num: int)
signal room_completed(room_num: int)
signal dungeon_completed
signal boss_encountered

var current_room: int = 0
var total_rooms: int = 10

var rewards_accumulated: Array = []

@onready var deck_manager: DeckManager

func _ready() -> void:
	pass

func start_dungeon(dungeon_deck: DeckData, treasure_deck: DeckData, enemy_deck: EnemyDeckData) -> void:
	current_room = 0
	rewards_accumulated.clear()
	
	deck_manager.setup(dungeon_deck, treasure_deck, enemy_deck)
	_enter_next_room()

func _enter_next_room() -> void:
	current_room += 1
	room_entered.emit(current_room)
	
	var card = deck_manager.draw_card()
	_process_room_card(card)

func _process_room_card(card) -> void:
	if card == null:
		# Mazo vacío
		_finish_dungeon()
		return
	
	match typeof(card):
		TYPE_DICTIONARY:
			var card_type: String = card.get("type", "")
			match card_type:
				"combat":
					# Iniciar combate
					var enemies = card.get("enemies", [])
					EventBus.combat_started.emit(enemies)
				
				"boss":
					# Encontramos al boss
					boss_encountered.emit()
					EventBus.boss_encountered.emit(card.get("enemy"))
				
				"treasure":
					var value: int = card.get("value", 10)
					GameManager.add_gold(value)
				
				"event":
					_process_event(card)
		TYPE_OBJECT:
			# Es una ActionData, añadir a la mano
			GameManager.add_action_to_hand(card)

func _process_event(event: Dictionary) -> void:
	var event_type: String = event.get("type", "empty")
	
	match event_type:
		"rest":
			var heal = event.get("heal", 5)
			if GameManager.current_character_stats:
				GameManager.current_character_stats.heal(heal)
			EventBus.event_triggered.emit(null)
		
		"ambush":
			var damage = event.get("damage", 3)
			if GameManager.current_character_stats:
				GameManager.current_character_stats.take_damage(damage)
			EventBus.event_triggered.emit(null)
		
		"treasure_extra":
			var gold = event.get("gold", 10)
			GameManager.add_gold(gold)
			EventBus.event_triggered.emit(null)
		
		"empty":
			# Sala vacía, pasar directamente
			await get_tree().create_timer(0.5).timeout
			_enter_next_room()

func on_combat_victory() -> void:
	room_completed.emit(current_room)
	
	# Reward
	var gold := 10 + (randi() % 10)
	GameManager.add_gold(gold)
	
	# XP
	GameManager.gain_xp(25 + (current_room * 2))
	
	# Continuar
	await get_tree().create_timer(1.0).timeout
	if current_room < total_rooms:
		_enter_next_room()
	else:
		_finish_dungeon()

func apart_boss() -> void:
	deck_manager.apartar_boss()
	# Continuar a la siguiente sala
	_enter_next_room()

func _finish_dungeon() -> void:
	dungeon_completed.emit()

func get_progress() -> float:
	return float(current_room) / float(total_rooms)
