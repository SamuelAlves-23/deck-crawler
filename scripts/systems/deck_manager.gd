extends Node
class_name DeckManager

signal card_drawn(card)
signal deck_reshuffled
signal event_triggered(event_data)
signal treasure_obtained(item)

var deck: Array = []
var discard_pile: Array = []

var dungeon_deck: DeckData
var treasure_deck: DeckData
var enemy_deck: EnemyDeckData

var current_enemies: Array = []
var boss: EnemyData

var boss_apartado: bool = false

func _ready() -> void:
	pass

func setup(dungeon: DeckData, treasure: DeckData, enemy: EnemyDeckData) -> void:
	dungeon_deck = dungeon
	treasure_deck = treasure
	enemy_deck = enemy
	
	_build_deck()
	_shuffle()

func _build_deck() -> void:
	deck.clear()
	
	var total := dungeon_deck.total_cards if dungeon_deck else 30
	
	# Distribución: 60% eventos, 30% enemigos, 10% tesoros
	var dungeon_cards := int(total * 0.6)
	var enemy_cards := int(total * 0.3)
	var treasure_cards := total - dungeon_cards - enemy_cards
	
	# Añadir cartas de mazmorra (eventos)
	for i in range(dungeon_cards):
		deck.append({"type": "event"})
	
	# Añadir enemigos
	for i in range(enemy_cards):
		var is_last := (i == enemy_cards - 1)
		var enemy := _get_random_enemy()
		if is_last and enemy_deck and enemy_deck.boss_data:
			boss = enemy_deck.boss_data
			enemy = boss
		
		deck.append({
			"type": "enemy",
			"enemy": enemy
		})
	
	# Añadir tesoros
	for i in range(treasure_cards):
		deck.append({"type": "treasure"})

func _shuffle() -> void:
	if deck.size() > 0:
		deck.shuffle()

func draw_card() -> Variant:
	if deck.is_empty():
		if discard_pile.is_empty():
			return null
		deck = discard_pile.duplicate()
		discard_pile.clear()
		_shuffle()
		EventBus.card_resolved.emit(null)
	
	var card = deck.pop_back()
	return _process_card(card)

func _process_card(card) -> Variant:
	match typeof(card):
		TYPE_DICTIONARY:
			var card_type: String = card.get("type", "event")
			match card_type:
				"enemy":
					var enemy_data := card.get("enemy") as EnemyData
					if enemy_data and enemy_data.is_boss and not boss_apartado:
						# Encontramos al boss
						EventBus.boss_encountered.emit(enemy_data)
						return {"type": "boss", "enemy": enemy_data}
					
					current_enemies = _create_enemy_group(enemy_data)
					EventBus.combat_started.emit(current_enemies)
					return {"type": "combat", "enemies": current_enemies}
				
				"treasure":
					var value := randi_range(5, 20) + (dungeon_deck.difficulty if dungeon_deck else 1) * 5
					EventBus.treasure_obtained.emit(null)
					return {"type": "treasure", "value": value}
				
				"event":
					return _create_event()
		
	return card

func _create_enemy_group(enemy_data: EnemyData) -> Array:
	var num := randi_range(1, min(3, dungeon_deck.difficulty if dungeon_deck else 1) + 1)
	var enemies: Array = []
	
	for i in range(num):
		enemies.append(enemy_data)
	
	return enemies

func _create_event() -> Dictionary:
	var events := [
		{"type": "rest", "heal": 5},
		{"type": "ambush", "damage": 3},
		{"type": "treasure_extra", "gold": 10},
		{"type": "empty", "description": "Sala vacía"}
	]
	return events[randi() % events.size()]

func _get_random_enemy() -> EnemyData:
	if enemy_deck and enemy_deck.enemies.size() > 0:
		return enemy_deck.enemies[randi() % enemy_deck.enemies.size()]
	return null

func apartar_boss() -> void:
	boss_apartado = true
	# Remover al boss del mazo
	for i in range(deck.size() - 1, -1, -1):
		var card = deck[i]
		if card.has("type") and card.type == "enemy":
			var enemy = card.get("enemy")
			if enemy and enemy.is_boss:
				deck.remove_at(i)
				boss_apartado = true

func add_to_discard(card) -> void:
	discard_pile.append(card)

func get_cards_remaining() -> int:
	return deck.size()

func get_discard_count() -> int:
	return discard_pile.size()
