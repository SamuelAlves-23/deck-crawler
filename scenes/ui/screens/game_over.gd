extends Control

func _ready() -> void:
	$MarginContainer/VBox/MainMenuButton.pressed.connect(_on_main_menu_pressed)
	$MarginContainer/VBox/RetryButton.pressed.connect(_on_retry_pressed)
	
	# Calcular recompensa (mitad)
	var gold := GameManager.gold_earned / 2
	GameManager.gold += gold
	
	# Mostrar stats
	var gold_label := $MarginContainer/VBox/GoldEarned
	gold_label.text = "Oro ganado: %d" % gold
	
	var enemies_label := $MarginContainer/VBox/EnemiesDefeated
	enemies_label.text = "Enemigos derrotados: %d" % GameManager.enemies_defeated

func _on_main_menu_pressed() -> void:
	GameManager.change_state(GameManager.GameState.MENU)

func _on_retry_pressed() -> void:
	GameManager.change_state(GameManager.GameState.DECK_BUILD)