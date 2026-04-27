extends Control
class_name StatsHUD

@onready var hp_value: Label = $Panel/VBox/HPContainer/HPValue
@onready var hp_bar: ProgressBar = $Panel/VBox/HPContainer/HPBar
@onready var ap_value: Label = $Panel/VBox/APContainer/APValue
@onready var ap_bar: ProgressBar = $Panel/VBox/APContainer/APBar
@onready var level_label: Label = $Panel/VBox/LevelContainer/LevelLabel
@onready var gold_label: Label = $Panel/VBox/GoldLabel

func _ready() -> void:
	# Conectar señales
	EventBus.hp_changed.connect(_on_hp_changed)
	EventBus.ap_changed.connect(_on_ap_changed)
	EventBus.gold_gained.connect(_on_gold_changed)
	
	# Actualizar UI inicial
	_update_all()

func _process(_delta: float) -> void:
	# Actualización continua si es necesario
	pass

func _update_all() -> void:
	_update_hp()
	_update_ap()
	_update_level()
	_update_gold()

func _update_hp() -> void:
	var stats := GameManager.current_character_stats
	if stats:
		hp_value.text = "%d/%d" % [stats.current_health, stats.max_health]
		hp_bar.value = (float(stats.current_health) / stats.max_health) * 100.0

func _update_ap() -> void:
	var stats := GameManager.current_character_stats
	if stats:
		ap_value.text = "%d/%d" % [stats.current_ap, stats.max_ap]
		ap_bar.value = (float(stats.current_ap) / stats.max_ap) * 100.0

func _update_level() -> void:
	level_label.text = "Level: %d" % GameManager.player_level

func _update_gold() -> void:
	gold_label.text = "Gold: %d" % GameManager.gold

func _on_hp_changed(current: int, maximum: int) -> void:
	hp_value.text = "%d/%d" % [current, maximum]
	hp_bar.value = (float(current) / maximum * 100.0

func _on_ap_changed(current: int, max: int) -> void:
	ap_value.text = "%d/%d" % [current, max]
	ap_bar.value = (float(current) / max * 100.0

func _on_gold_changed(amount: int) -> void:
	gold_label.text = "Gold: %d" % GameManager.gold