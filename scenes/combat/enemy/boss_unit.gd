class_name BossUnit
extends EnemyUnit

enum BossPhase {
	PHASE_1,
	PHASE_2,
	PHASE_3
}

var current_phase: BossPhase = BossPhase.PHASE_1
var action_count: int = 0

@onready var phase_label: Label = $PhaseLabel

func setup(data: EnemyData) -> void:
	# Escalar stats dependiendo de la dificultad
	var difficulty = data.boss_modifiers.get("difficulty", 1)
	
	max_hp = data.base_hp * (1 + (difficulty * 0.5))
	current_hp = max_hp
	armor = data.base_armor + difficulty
	
	name_label.text = data.display_name + " (Boss)"
	
	_update_health_bar()
	_update_phase_label()

func take_damage(amount: int) -> int:
	var actual := super(amount)
	
	# Comprobar cambio de fase
	if current_hp < max_hp * 0.6 and current_phase == BossPhase.PHASE_1:
		_change_phase(BossPhase.PHASE_2)
	elif current_hp < max_hp * 0.3 and current_phase == BossPhase.PHASE_2:
		_change_phase(BossPhase.PHASE_3)
	
	return actual

func _change_phase(new_phase: BossPhase) -> void:
	current_phase = new_phase
	
	match new_phase:
		BossPhase.PHASE_2:
			# Aumentar daño
			armor += 1
			var indicator := $SpecialIndicator
			if indicator:
				indicator.visible = true
				indicator.text = "PHASE 2!"
		BossPhase.PHASE_3:
			# Modo fury
			armor += 2
			var indicator := $SpecialIndicator
			if indicator:
				indicator.visible = true
				indicator.text = "FINAL PHASE!"
	
	# Animación de cambio de fase
	_play_phase_change_animation()
	_update_phase_label()

func _play_phase_change_animation() -> void:
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2(1.2, 1.2), 0.2)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.2)
	tween.tween_property(self, "modulate", Color(1.5, 0.5, 0.5), 0.2)
	tween.tween_property(self, "modulate", Color.WHITE, 0.2)

func _execute_ai() -> void:
	action_count += 1
	
	match current_phase:
		BossPhase.PHASE_1:
			_attack_player() if action_count % 2 == 0 else _special_attack_1()
		BossPhase.PHASE_2:
			if action_count % 3 == 0:
				_special_attack_2()
			else:
				_attack_player()
		BossPhase.PHASE_3:
			# Mayor agresividad
			_attack_player()
			await get_tree().create_timer(0.3).timeout
			if randf() > 0.5:
				_attack_player()

func _special_attack_1() -> void:
	# AoE attack
	await get_tree().create_timer(0.3).timeout
	var player_stats := GameManager.current_character_stats
	if player_stats:
		var damage := _calculate_damage() + 2
		player_stats.take_damage(damage)

func _special_attack_2() -> void:
	# Heal + shield
	heal(5)
	armor += 1

func _update_phase_label() -> void:
	if phase_label:
		match current_phase:
			BossPhase.PHASE_1:
				phase_label.text = "Phase 1"
			BossPhase.PHASE_2:
				phase_label.text = "Phase 2"
			BossPhase.PHASE_3:
				phase_label.text = "FINAL!"

func die() -> void:
	is_dead = true
	died.emit()
	EventBus.boss_defeated.emit()
	EventBus.game_won.emit()
	
	# Gran reward
	GameManager.add_gold(100)
	GameManager.gain_xp(100)
	
	# Animación épica de muerte
	var tween := create_tween()
	tween.tween_property(self, "rotation", PI * 2, 1.0)
	tween.tween_property(self, "modulate:a", 0.0, 1.0)
	tween.tween_callback(queue_free)
