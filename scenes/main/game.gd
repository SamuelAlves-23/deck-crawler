extends Node2D
class_name Game

signal turn_changed(phase: int)
signal room_changed(room: int)

@onready var hand_panel: Control = $HandPanel
@onready var end_turn_button: Button = $EndTurnButton

var deck_manager: DeckManager
var turn_manager: TurnManager

func _ready() -> void:
	print("[Game] Iniciando...")
	
	# Inicializar managers
	deck_manager = DeckManager.new()
	add_child(deck_manager)
	
	turn_manager = TurnManager.new()
	add_child(turn_manager)
	
	# Conectar señales
	EventBus.player_turn_started.connect(_on_turn_started)
	EventBus.player_turn_ended.connect	(_on_turn_ended)
	EventBus.card_drawn.connect(_on_card_drawn)
	EventBus.combat_started.connect(_on_combat_started)
	EventBus.combat_ended.connect(_on_combat_ended)
	EventBus.player_leveled_up.connect(_on_level_up)
	EventBus.game_won.connect(_on_game_won)
	EventBus.game_lost.connect(_on_game_lost)
	
	# Boton de fin de turno
	end_turn_button.pressed.connect(_on_end_turn_pressed)
	
	# Iniciar juego
	_start_room()

func _start_room() -> void:
	GameManager.current_room += 1
	
	_update_ui()
	
	# Robar carta del mazo
	var card = deck_manager.draw_card()
	if card:
		_add_card_to_hand(card)

func _add_card_to_hand(card) -> void:
	# Anadir a la mano visual
	if hand_panel.visible == false:
		hand_panel.visible = true
	
	# Aqui se crearian las cartas visuales
	# Por ahora solo debug
	print("[Game] Carta robada: %s" % card.display_name if card else "None")

func _on_end_turn_pressed() -> void:
	print("[Game] Fin de turno del jugador")
	EventBus.player_turn_ended.emit()
	turn_manager.end_player_turn()

func _on_turn_started(phase: int) -> void:
	print("[Game] Turno cambiado: %d" % phase)
	_update_ui()

func _on_turn_ended(phase: int) -> void:
	pass

func _on_card_drawn(card) -> void:
	_add_card_to_hand(card)

func _on_combat_started(enemies: Array) -> void:
	print("[Game] Combate iniciado: %d enemigos" % enemies.size())

func _on_combat_ended(victory: bool) -> void:
	if victory:
		print("[Game] Victoria!")
		# Reward de oro basado en enemigos derrotados
		var gold := 10 + (GameManager.enemies.size() * 5)
		GameManager.add_gold(gold)
		
		# XP por combate
		GameManager.gain_xp(25)
		
		# Continuar al siguiente cuarto
		if GameManager.current_room < GameManager.total_rooms:
			_start_room()
		else:
			# ¡Jefe!
			EventBus.boss_encountered.emit(null)
	else:
		EventBus.game_lost.emit()

func _on_level_up(new_level: int) -> void:
	print("[Game] Subiste a nivel %d!" % new_level)
	# Aqui mostraria el UI de elegir accion

func _on_game_won() -> void:
	print("[Game] Juego ganado!")
	GameManager.change_state(GameManager.GameState.VICTORY)

func _on_game_lost() -> void:
	print("[Game] Juego perdido!")
	GameManager.change_state(GameManager.GameState.GAME_OVER)

func _update_ui() -> void:
	var top_bar := $CanvasLayer/UI/TopBar/HBox
	
	var room_label := top_bar.get_node("RoomLabel")
	room_label.text = "Room: %d/%d" % [GameManager.current_room, GameManager.total_rooms]
	
	var gold_label := top_bar.get_node("GoldLabel")
	gold_label.text = "Gold: %d" % GameManager.gold
	
	var level_label := top_bar.get_node("LevelLabel")
	level_label.text = "Level: %d" % GameManager.player_level

func get_dice_component() -> DiceComponent:
	# Obtener el componente de dados del nodo
	var dice := DiceComponent.new()
	add_child(dice)
	return dice
