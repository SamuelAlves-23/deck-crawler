extends Node2D
class_name EnemyUnit

signal action_completed
signal damaged(amount: int)
signal died

var enemy_data: EnemyData

var current_hp: int
var max_hp: int
var armor: int
var current_action: ActionData

var is_acting: bool = false
var is_dead: bool = false

@onready var sprite: Sprite2D = $Sprite
@onready var health_bar: ProgressBar = $HealthBar
@onready var name_label: Label = $NameLabel
@onready var action_indicator: Label = $ActionIndicator

func _ready() -> void:
	_setup_visuals()

func setup(data: EnemyData) -> void:
	enemy_data = data
	
	max_hp = data.base_hp
	current_hp = max_hp
	armor = data.base_armor
	
	name_label.text = data.display_name
	
	_update_health_bar()

func _setup_visuals() -> void:
	# Estilo de la barra de vida
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.2, 0.2, 0.2)
	health_bar.add_theme_stylebox_override("background", style)
	
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.8, 0.2, 0.2)
	health_bar.add_theme_stylebox_override("fill", fill)

func take_damage(amount: int) -> int:
	var actual := maxi(amount - armor, 1)
	current_hp = maxi(current_hp - actual, 0)
	
	damaged.emit(actual)
	EventBus.enemy_hp_changed.emit(self, current_hp, max_hp)
	
	# Animación de daño
	_play_damage_animation()
	
	_update_health_bar()
	
	if current_hp <= 0:
		die()
	
	return actual

func die() -> void:
	is_dead = true
	died.emit()
	EventBus.enemy_died.emit(self)
	
	# Animación de muerte
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.5)
	tween.tween_callback(queue_free)

func heal(amount: int) -> void:
	var old := current_hp
	current_hp = mini(current_hp + amount, max_hp)
	
	if current_hp != old:
		EventBus.enemy_healed.emit(self, current_hp - old)
	
	_update_health_bar()

func act() -> void:
	if is_dead or is_acting:
		return
	
	is_acting = true
	action_indicator.visible = true
	
	# IA del enemigo
	await _execute_ai()
	
	is_acting = false
	action_indicator.visible = false
	action_completed.emit()

func _execute_ai() -> void:
	if not enemy_data:
		return
	
	match enemy_data.ai_type:
		EnemyData.AIType.AGGRESSIVE:
			_attack_player()
		EnemyData.AIType.DEFENSIVE:
			_defensive_action()
		EnemyData.AIType.HEALER:
			_healer_action()

func _attack_player() -> void:
	await get_tree().create_timer(0.3).timeout
	
	var player_stats := GameManager.current_character_stats
	if not player_stats:
		return
	
	# Calcular daño
	var damage := _calculate_damage()
	var actual := player_stats.take_damage(damage)
	
	EventBus.damage_received.emit(actual, self)
	EventBus.enemy_action_started.emit(self)

func _calculate_damage() -> int:
	var dice_type := enemy_data.dice_type if enemy_data else 4
	var dice_amount := enemy_data.dice_amount if enemy_data else 1
	
	var total := 0
	for i in range(dice_amount):
		total += randi_range(1, dice_type)
	
	return total

func _defensive_action() -> void:
	# +2 armadura temporal
	armor += 2
	await get_tree().create_timer(1.0).timeout
	armor = max(armor - 2, enemy_data.base_armor if enemy_data else 0)

func _healer_action() -> void:
	# Curarse a sí mismo o a otro enemigo
	var heal_amount := randi_range(3, 6)
	heal(heal_amount)

func _play_damage_animation() -> void:
	var tween := create_tween()
	tween.tween_property(self, "modulate", Color(1.5, 0.5, 0.5), 0.1)
	tween.tween_property(self, "modulate", Color.WHITE, 0.1)

func _update_health_bar() -> void:
	health_bar.value = (float(current_hp) / max_hp) * 100.0

func is_alive() -> bool:
	return current_hp > 0 and not is_dead
