# TurnManager.gd
# Gestor de turnos - controla las fases del combate y acciones del jugador.
# Maneja: inicio/fin de turnos, regeneración de AP, cooldowns, IA de enemigos.
extends Node
class_name TurnManager

# Señales de cambio de fase
signal turn_started(phase: int)
signal turn_ended(phase: int)
signal phase_changed(from_phase: int, to_phase: int)

# Fases principales del juego
enum TurnPhase {
	PLAYER_TURN,    # Jugador puede actuar
	ENEMY_TURN,    # Enemigos actúan
	RRESOLVING,     # Resolviendo efectos
	EVENT          # Procesando evento
}

# Sub-fases del combate
enum CombatPhase {
	SETUP,
	PLAYER_ACTIONS,
	ENEMY_TURN,
	RRESOLVE,
	RREWARD,
	COMPLETE
}

var current_phase: TurnPhase = TurnPhase.PLAYER_TURN
var combat_state: CombatPhase = CombatPhase.SETUP
var player_actions_remaining: bool = true


# Iniciar combate
func start_combat() -> void:
	combat_state = CombatPhase.SETUP
	current_phase = TurnPhase.PLAYER_TURN
	player_actions_remaining = true
	EventBus.combat_started.emit([])
	turn_started.emit(current_phase)


# Iniciar turno del jugador
func start_player_turn() -> void:
	current_phase = TurnPhase.PLAYER_TURN
	player_actions_remaining = true
	
	# Regenerar AP
	if GameManager.current_character_stats:
		GameManager.current_character_stats.current_ap = GameManager.current_character_stats.max_ap
	
	# Reducir cooldowns
	for action in GameManager.cooldown_actions:
		if action.current_cooldown > 0:
			action.current_cooldown -= 1
	
	EventBus.ap_changed.emit(
		GameManager.current_character_stats.current_ap,
		GameManager.current_character_stats.max_ap
	)
	turn_started.emit(current_phase)


# Fin del turno del jugador - empezar turno enemigo
func end_player_turn() -> void:
	turn_ended.emit(current_phase)
	start_enemy_turn()


# Iniciar turno de enemigos
func start_enemy_turn() -> void:
	current_phase = TurnPhase.ENEMY_TURN
	turn_started.emit(current_phase)
	_process_enemy_actions()


# Procesar acciones de todos los enemigos
func _process_enemy_actions() -> void:
	var enemies := GameManager.enemies
	
	for enemy in enemies:
		if not enemy:
			continue
		EventBus.enemy_action_started.emit(enemy)
		
		# Calcular daño del enemigo
		var damage := _calculate_enemy_damage(enemy)
		
		if GameManager.current_character_stats:
			var actual := GameManager.current_character_stats.take_damage(damage)
			EventBus.damage_received.emit(actual, enemy)
		
		await get_tree().create_timer(0.5).timeout
	
	turn_ended.emit(current_phase)
	
	# Comprobar si jugador sigue vivo
	if GameManager.current_character_stats and GameManager.current_character_stats.current_health > 0:
		start_player_turn()
	else:
		EventBus.game_lost.emit()


# Calcular daño de un enemigo
func _calculate_enemy_damage(enemy) -> int:
	var base_damage := 3
	var dice_type = enemy.dice_type if "dice_type" in enemy else 4
	var dice_count = enemy.dice_amount if "dice_amount" in enemy else 1
	
	var total := 0
	for i in range(dice_count):
		total += randi_range(1, dice_type)
	total += base_damage
	return total


# Ver si jugador puede actuar
func can_player_act() -> bool:
	return current_phase == TurnPhase.PLAYER_TURN and player_actions_remaining


# Usar una acción
func use_action(action) -> bool:
	if not can_player_act():
		return false
	var stats := GameManager.current_character_stats
	if not stats:
		return false
	if not stats.consume_ap(action.ap_cost):
		return false
	if action.cooldown > 0:
		GameManager.cooldown_actions.append(action)
	EventBus.action_used.emit(action)
	EventBus.ap_spent.emit(action.ap_cost)
	return true


# Finalizar combate
func end_combat(victory: bool) -> void:
	combat_state = CombatPhase.COMPLETE
	EventBus.combat_ended.emit(victory)
	if victory:
		EventBus.combat_victory.emit()
	else:
		EventBus.game_lost.emit()
