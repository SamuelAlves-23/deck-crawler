extends Control

func _ready() -> void:
	var start_button := $MarginContainer/VBox/StartButton
	start_button.pressed.connect(_on_start_button_pressed)
	
	var deck_button := $MarginContainer/VBox/DeckBuilder
	deck_button.pressed.connect(_on_deck_builder_pressed)
	
	var options_button := $MarginContainer/VBox/Options
	options_button.pressed.connect(_on_options_pressed)
	
	var exit_button := $MarginContainer/VBox/ExitButton
	exit_button.pressed.connect(_on_exit_button_pressed)

func _on_start_button_pressed() -> void:
	print("[MainMenu] Nueva Partida")
	# Ir al deck builder para elegir personaje y mazo
	GameManager.change_state(GameManager.GameState.DECK_BUILD)

func _on_deck_builder_pressed() -> void:
	print("[MainMenu] Deck Builder")
	GameManager.change_state(GameManager.GameState.DECK_BUILD)

func _on_options_pressed() -> void:
	print("[MainMenu] Opciones")

func _on_exit_button_pressed() -> void:
	get_tree().quit()
