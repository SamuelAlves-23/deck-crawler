# GameManager.gd
# Autoload principal - gestiona el estado global del juego, progresión y datos del jugador.
# Disponible globalmente como `GameManager`.
extends Node

# Estados posibles del juego
enum GameState {
	MENU,           # Menú principal
	DECK_BUILD,     # Seleccionar personaje y mazo
	PLAYING,        # En zona de la mazmorra (no combate)
	COMBAT,         # En combate
	VICTORY,        # Pantalla de victoria
	GAME_OVER       # Pantalla de game over
}

# Fases del turno
enum TurnPhase {
	PLAYER_TURN,    # Turno del jugador
	ENEMY_TURN,     # Turno de enemigos
	RRESOLVING,      # Resolviendo efectos
	EVENT           # Procesando evento
}

# Estado actual del juego
var current_state: GameState = GameState.MENU
var current_turn: TurnPhase = TurnPhase.PLAYER_TURN

# === DATOS DEL JUGADOR ===
var current_character: CharacterData                          # Personaje seleccionado
var current_character_stats: CharacterStats           # Stats runtime del jugador

# === PROGRESIÓN IN-GAME ===
var player_level: int = 1                 # Nivel actual
var player_xp: int = 0                  # XP acumulada
var xp_to_next_level: int = 100           # XP necesaria para siguiente nivel

# === ECONOMÍA ===
var gold: int = 0                       # Oro actual en partida
var total_gold_earned: int = 0          # Oro total ganado (para estadísticas)

# === INVENTARIO ===
# Los items se equipan directamente al obtenerlos - no hay sistema de slots
# Todos los modificadores de equipped_items se aplican al personaje
var equipped_items: Array[ItemData] = []   # Items actualmente equipados
var inventory: Array[ItemData] = []     # Inventario (para futura tienda)

# === MANO DEL JUGADOR ===
var hand: Array[ActionData] = []          # Cartas en mano
var cooldown_actions: Array[ActionData] = [] # Acciones en cooldown

# === DECK ===
var deck_cards: Array = []               # Cartas del mazo
var discard_pile: Array = []            # Cartas descartadas

# === COMBATE ===
var enemies: Array = []                 # Enemigos actuales
var current_enemy_index: int = 0        # Índice del enemigo actuando

# === PROGRESIÓN DE NIVEL ===
var current_level_id: String = ""
var current_room: int = 0               # Sala actual
var total_rooms: int = 10                # Total de salas por partida

# === ESTADÍSTICAS ===
var enemies_defeated: int = 0            # Enemigos derrotados
var damage_dealt_total: int = 0           # Daño total causado
var gold_earned: int = 0                # Oro ganado en la partida


# Inicialización al empezar el juego
func _ready() -> void:
	# Always available, never freed
	process_mode = Node.PROCESS_MODE_ALWAYS


# Iniciar una nueva partida
# character: CharacterData - personaje seleccionado
# deck: Array[ActionData] - deck inicial
func start_new_game(character: CharacterData, deck) -> void:
	current_character = character
	current_character_stats = CharacterStats.new()
	current_character_stats.max_health = character.base_hp
	current_character_stats.current_health = character.base_hp
	current_character_stats.armor = character.base_armor
	current_character_stats.damage = character.base_damage
	current_character_stats.max_ap = character.max_ap
	current_character_stats.current_ap = character.ap_per_turn
	
	deck_cards = deck.duplicate()
	shuffle_deck()
	
	# Reset progresión
	player_level = 1
	player_xp = 0
	xp_to_next_level = 100
	gold = 0
	equipped_items.clear()
	inventory.clear()
	hand.clear()
	cooldown_actions.clear()
	
	# Reset estadísticas
	enemies_defeated = 0
	damage_dealt_total = 0
	gold_earned = 0
	current_room = 0
	
	current_state = GameState.PLAYING


# Mezclar el deck y limpiar descarte
func shuffle_deck() -> void:
	deck_cards.shuffle()
	discard_pile.clear()


# Robar una carta del deck
func draw_card() -> ActionData:
	if deck_cards.is_empty():
		if discard_pile.is_empty():
			return null
		deck_cards = discard_pile.duplicate()
		discard_pile.clear()
		deck_cards.shuffle()
	
	var card := deck_cards.pop_back() as ActionData
	EventBus.card_drawn.emit(card)
	return card


# Añadir carta al descarte
func add_to_discard(card) -> void:
	discard_pile.append(card)


# Robar mano inicial (3 cartas)
func draw_initial_hand() -> void:
	hand.clear()
	for i in range(3):
		var card := draw_card()
		if card:
			hand.append(card)


# Añadir acción a la mano
func add_action_to_hand(action: ActionData) -> void:
	if hand.size() < 7:
		hand.append(action)
	else:
		add_to_discard(action)


# Remover acción de la mano (usada o descartada)
func remove_action_from_hand(action: ActionData) -> void:
	var idx := hand.find(action)
	if idx >= 0:
		hand.remove_at(idx)
		add_to_discard(action)


# Avanzar cooldowns al inicio de cada turno
func advance_cooldowns() -> void:
	for action in cooldown_actions.duplicate():
		action.current_cooldown -= 1
		if action.current_cooldown <= 0:
			cooldown_actions.erase(action)
			EventBus.action_recovered.emit(action)
	
	EventBus.player_turn_started.emit()


# Añadir XP y comprobar level up
func gain_xp(amount: int) -> void:
	player_xp += amount
	if player_xp >= xp_to_next_level:
		level_up()


# Subir de nivel
func level_up() -> void:
	player_xp -= xp_to_next_level
	player_level += 1
	xp_to_next_level = int(xp_to_next_level * 1.5)
	EventBus.player_leveled_up.emit(player_level)


# Añadir oro
func add_gold(amount: int) -> void:
	gold += amount
	gold_earned += amount
	total_gold_earned += amount  # Para save
	EventBus.gold_gained.emit(amount)


# Gastar oro (retorna true si exitoso)
func spend_gold(amount: int) -> bool:
	if gold >= amount:
		gold -= amount
		EventBus.gold_spent.emit(amount)
		return true
	return false


# Equipar un item - se aplica directamente al personaje
# Los items no tienen slots, todos los modificadores se aplican inmediatamente
func equip_item(item: ItemData) -> void:
	equipped_items.append(item)
	apply_item_mods(item)


# Aplicar modificadores de un item al personaje
func apply_item_mods(item: ItemData) -> void:
	if not current_character_stats:
		return
	
	# Aplicar modificadores de stats
	if item.stat_mods.has("damage"):
		current_character_stats.damage += item.stat_mods["damage"]
	if item.stat_mods.has("armor"):
		current_character_stats.armor += item.stat_mods["armor"]
	if item.stat_mods.has("max_health"):
		current_character_stats.max_health += item.stat_mods["max_health"]
		current_character_stats.current_health += item.stat_mods["max_health"]
	
	# Curación si tiene
	if item.stat_mods.has("heal"):
		current_character_stats.heal(item.stat_mods["heal"])
	
	# Modificadores de AP
	if item.stat_mods.has("max_ap"):
		current_character_stats.max_ap += item.stat_mods["max_ap"]
	if item.stat_mods.has("ap_per_turn"):
		current_character_stats.ap_per_turn += item.stat_mods["ap_per_turn"]


# Obtener modificadores de acciones (incluye items equipados)
func get_action_modifiers() -> Dictionary:
	var mods := {"damage": current_character_stats.damage}
	
	# Añadir modificadores de dados de cada item
	for item in equipped_items:
		if item.dice_mods.has("amount"):
			mods["dice_amount"] = mods.get("dice_amount", 0) + item.dice_mods["amount"]
		if item.dice_mods.has("type"):
			mods["dice_type"] = mods.get("dice_type", 0) + item.dice_mods["type"]
	
	return mods


# Cambiar estado del juego
func change_state(new_state: GameState) -> void:
	current_state = new_state
	match new_state:
		GameState.MENU:
			get_tree().change_scene_to_file("res://scenes/main/main_menu.tscn")
		GameState.DECK_BUILD:
			get_tree().change_scene_to_file("res://scenes/main/deck_builder.tscn")
		GameState.PLAYING:
			get_tree().change_scene_to_file("res://scenes/main/game.tscn")
		GameState.COMBAT:
			current_state = GameState.COMBAT
		GameState.VICTORY:
			get_tree().change_scene_to_file("res://scenes/ui/screens/victory.tscn")
		GameState.GAME_OVER:
			get_tree().change_scene_to_file("res://scenes/ui/screens/game_over.tscn")


# Input global - pulsar ESC para menú/pause
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		match current_state:
			GameState.MENU:
				get_tree().quit()
			GameState.PLAYING, GameState.COMBAT:
				# Toggle pause (no implementado)
				pass
