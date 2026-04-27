extends Control

func _ready() -> void:
	$MarginContainer/VBox/MainMenuButton.pressed.connect(_on_main_menu_pressed)
	$MarginContainer/VBox/PlayAgainButton.pressed.connect(_on_play_again_pressed)
	
	# Mostrar stats
	var gold_label := $MarginContainer/VBox/GoldEarned
	gold_label.text = "Oro total: %d" % GameManager.gold_earned
	
	var enemies_label := $MarginContainer/VBox/EnemiesDefeated
	enemies_label.text = "Enemigos derrotados: %d" % GameManager.enemies_defeated
	
	var damage_label := $MarginContainer/VBox/DamageDealt
	damage_label.text = "Daño causado: %d" % GameManager.damage_dealt_total

func _on_main_menu_pressed() -> void:
	GameManager.change_state(GameManager.GameState.MENU)

func _on_play_again_pressed() -> void:
	GameManager.change_state(GameManager.GameState.DECK_BUILD)