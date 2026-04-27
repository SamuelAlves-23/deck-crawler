extends Control

var selected_character: CharacterData
var selected_deck: DeckData

var character_cards: Array[Button] = []
var deck_cards: Array[Button] = []

func _ready() -> void:
	_setup_ui()
	
	var start_button := $MarginContainer/VBox/StartButton
	start_button.pressed.connect(_on_start_button_pressed)
	start_button.disabled = true
	
	var back_button := $MarginContainer/VBox/BackButton
	back_button.pressed.connect(_on_back_button_pressed)

func _setup_ui() -> void:
	var char_grid := $MarginContainer/VBox/CharacterGrid
	
	# Personajes de ejemplo (serán remplazados por datos reales)
	var characters := [
		{"name": "Wizard", "desc": "Daño mágico", "stats": "HP:10 ATK:3"},
		{"name": "Rogue", "desc": "Velocidad", "stats": "HP:10 ATK:4"},
		{"name": "Soldier", "desc": "Defensa", "stats": "HP:12 ATK:2"}
	]
	
	for i in range(characters.size()):
		var btn := Button.new()
		btn.text = characters[i]["name"]
		btn.custom_minimum_size = Vector2(150, 100)
		
		var idx := i
		btn.pressed.connect(func(): _on_character_selected(idx))
		
		char_grid.add_child(btn)
		character_cards.append(btn)
	
	var deck_grid := $MarginContainer/VBox/DeckGrid
	
	# Mazos de ejemplo
	var decks := [
		{"name": "Training Woods", "difficulty": 1},
		{"name": "Goblin Cave", "difficulty": 2},
		{"name": "Dark Dungeon", "difficulty": 3}
	]
	
	for i in range(decks.size()):
		var btn := Button.new()
		btn.text = decks[i]["name"]
		btn.custom_minimum_size = Vector2(150, 80)
		
		var idx := i
		btn.pressed.connect(func(): _on_deck_selected(idx))
		
		deck_grid.add_child(btn)
		deck_cards.append(btn)

func _on_character_selected(index: int) -> void:
	# Deseleccionar anterior
	for btn in character_cards:
		btn.button_pressed = false
	
	character_cards[index].button_pressed = true
	
	match index:
		0: selected_character = _create_wizard()
		1: selected_character = _create_rogue()
		2: selected_character = _create_soldier()
	
	_update_preview()
	_check_can_start()

func _on_deck_selected(index: int) -> void:
	for btn in deck_cards:
		btn.button_pressed = false
	
	deck_cards[index].button_pressed = true
	
	match index:
		0: selected_deck = _create_training_deck()
		1: selected_deck = _create_goblin_deck()
		2: selected_deck = _create_dark_deck()
	
	_check_can_start()

func _update_preview() -> void:
	if not selected_character:
		return
	
	var preview := $PreviewPanel
	preview.visible = true
	
	var name_label := $PreviewPanel/PreviewName
	name_label.text = selected_character.display_name
	
	var stats_label := $PreviewPanel/PreviewStats
	stats_label.text = "HP: %d\nArmor: %d\nATK: %d\nAP: %d/%d" % [
		selected_character.base_hp,
		selected_character.base_armor,
		selected_character.base_damage,
		selected_character.ap_per_turn,
		selected_character.max_ap
	]

func _check_can_start() -> void:
	var start_button := $MarginContainer/VBox/StartButton
	start_button.disabled = not (selected_character and selected_deck)

func _on_start_button_pressed() -> void:
	if not selected_character or not selected_deck:
		return
	
	print("[DeckBuilder] Iniciando con: %s + %s" % [selected_character.display_name, selected_deck.display_name])
	
	var action_list: Array[ActionData] = []
	# Acciones iniciales basadas en el personaje
	if selected_character.starting_actions.size() > 0:
		action_list = selected_character.starting_actions.duplicate()
	else:
		# Placeholder si no hay acciones definidas
		action_list = _get_default_actions()
	
	GameManager.start_new_game(selected_character, action_list)
	GameManager.change_state(GameManager.GameState.PLAYING)

func _on_back_button_pressed() -> void:
	GameManager.change_state(GameManager.GameState.MENU)

# Placeholder character creators (serán remplazados por recursos)
func _create_wizard() -> CharacterData:
	var char := CharacterData.new()
	char.character_id = &"wizard"
	char.display_name = "Wizard"
	char.description = "Maestro de las artes arcanas"
	char.base_hp = 10
	char.base_armor = 0
	char.base_damage = 3
	char.max_ap = 6
	char.ap_per_turn = 4
	return char

func _create_rogue() -> CharacterData:
	var char := CharacterData.new()
	char.character_id = &"rogue"
	char.display_name = "Pícaro"
	char.description = "Experto en ataques furtivos"
	char.base_hp = 10
	char.base_armor = 1
	char.base_damage = 4
	char.max_ap = 6
	char.ap_per_turn = 4
	return char

func _create_soldier() -> CharacterData:
	var char := CharacterData.new()
	char.character_id = &"soldier"
	char.display_name = "Soldado"
	char.description = "Guerrero profesional"
	char.base_hp = 12
	char.base_armor = 2
	char.base_damage = 2
	char.max_ap = 6
	char.ap_per_turn = 4
	return char

func _create_training_deck() -> DeckData:
	var deck := DeckData.new()
	deck.deck_id = &"training_woods"
	deck.display_name = "Training Woods"
	deck.total_cards = 20
	deck.difficulty = 1
	return deck

func _create_goblin_deck() -> DeckData:
	var deck := DeckData.new()
	deck.deck_id = &"goblin_cave"
	deck.display_name = "Goblin Cave"
	deck.total_cards = 25
	deck.difficulty = 2
	return deck

func _create_dark_deck() -> DeckData:
	var deck := DeckData.new()
	deck.deck_id = &"dark_dungeon"
	deck.display_name = "Dark Dungeon"
	deck.total_cards = 30
	deck.difficulty = 3
	return deck

func _get_default_actions() -> Array[ActionData]:
	# Acciones de ejemplo para testing
	var list: Array[ActionData] = []
	
	var attack := ActionData.new()
	attack.action_id = &"basic_attack"
	attack.display_name = "Attack"
	attack.description = "Basic attack"
	attack.ap_cost = 1
	attack.dice_amount = 1
	attack.dice_type = 6
	attack.target_type = 0  # Enemy
	list.append(attack)
	
	var power := ActionData.new()
	power.action_id = &"power_strike"
	power.display_name = "Power Strike"
	power.description = "Strong attack"
	power.ap_cost = 2
	power.dice_amount = 1
	power.dice_type = 8
	power.target_type = 0
	power.cooldown = 1
	list.append(power)
	
	var heal := ActionData.new()
	heal.action_id = &"heal"
	heal.display_name = "Heal"
	heal.description = "Heal self"
	heal.ap_cost = 1
	heal.dice_amount = 1
	heal.dice_type = 6
	heal.target_type = 2  # Self
	list
	
	return list
