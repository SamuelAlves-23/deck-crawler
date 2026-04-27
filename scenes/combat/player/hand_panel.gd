extends HBoxContainer
class_name HandPanel

signal action_selected(action: ActionData)
signal action_targeted(action: ActionData, target)

var selected_action: ActionData
var card_buttons: Array[TextureRect] = []

@onready var ap_label: Label = $APLabel

const CARD_WIDTH := 120
const CARD_HEIGHT := 160

func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	
	# Conectar señales del GameManager
	EventBus.ap_changed.connect(_on_ap_changed)
	EventBus.card_drawn.connect(_on_card_drawn)
	EventBus.action_used.connect(_on_action_used)
	EventBus.action_recovered.connect(_on_action_recovered)
	EventBus.player_turn_started.connect(_on_player_turn_started)
	
	_update_ap_label()

func _process(delta: float) -> void:
	# Actualizar posición de las cartas
	_update_card_positions()

func _update_card_positions() -> void:
	var i := 0
	for card in card_buttons:
		if card:
			var target_x := (i * (CARD_WIDTH + 15)) - ((card_buttons.size() * CARD_WIDTH) / 2)
			card.position.x = lerp(card.position.x, target_x, 0.2)
			i += 1

func add_card(action: ActionData) -> void:
	if GameManager.hand.size() >= 7:
		return
	
	var card := _create_card_visual(action)
	add_child(card)
	card_buttons.append(card)
	GameManager.hand.append(action)
	
	# Animación de entrada
	card.scale = Vector2.ZERO
	var tween := create_tween()
	tween.tween_property(card, "scale", Vector2.ONE, 0.3)

func remove_card(action: ActionData) -> void:
	var idx := GameManager.hand.find(action)
	if idx < 0:
		return
	
	# Encontrar el botón visual correspondiente
	var visual := card_buttons[idx] if idx < card_buttons.size() else null
	
	# Animación de salida
	if visual:
		var tween := create_tween()
		tween.tween_property(visual, "scale", Vector2.ZERO, 0.2)
		tween.tween_callback(visual.queue_free)
	
	# Remover de las estructuras
	if idx < card_buttons.size():
		card_buttons.remove_at(idx)
	GameManager.hand.remove_at(idx)

func _create_card_visual(action: ActionData) -> TextureRect:
	var card := TextureRect.new()
	card.size = Vector2(CARD_WIDTH, CARD_HEIGHT)
	
	# Fondo de tarjeta (placeholder de color)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.2, 0.2, 0.3)
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.4, 0.4, 0.6)
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	card.add_theme_stylebox_override("panel", style)
	
	# Nombre de la acción
	var label := Label.new()
	label.text = action.display_name
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.position.y = 10
	label.size = Vector2(CARD_WIDTH, 40)
	card.add_child(label)
	
	# Coste de AP
	var ap_cost := Label.new()
	ap_cost.text = "AP: %d" % action.ap_cost
	ap_cost.position = Vector2(5, 50)
	ap_cost.add_theme_font_size_override("font_size", 14)
	card.add_child(ap_cost)
	
	# Información de dados
	var dice_info := Label.new()
	dice_info.text = "%dd%d" % [action.dice_amount, action.dice_type]
	dice_info.position = Vector2(5, 70)
	dice_info.add_theme_font_size_override("font_size", 18)
	card.add_child(dice_info)
	
	# cooldown
	if action.cooldown > 0:
		var cd := Label.new()
		cd.text = "CD: %d" % action.cooldown
		cd.position = Vector2(5, 100)
		cd.add_theme_font_size_override("font_size", 12)
		card.add_child(cd)
	
	# Interacción
	card.gui_input.connect(func(event): _on_card_input(event, action))
	
	return card

func _on_card_input(event: InputEvent, action: ActionData) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		select_action(action)

func select_action(action: ActionData) -> void:
	# Comprobar si se puede usar
	var stats := GameManager.current_character_stats
	if not stats:
		return
	
	if action.current_cooldown > 0:
		print("[HandPanel] Acción en cooldown")
		return
	
	if stats.current_ap < action.ap_cost:
		print("[HandPanel] AP insuficiente")
		return
	
	selected_action = action
	action_selected.emit(action)
	
	# Highlight visual
	_highlight_selected(action)

func _highlight_selected(action: ActionData) -> void:
	for i in range(card_buttons.size()):
		var card := card_buttons[i]
		if card and i < GameManager.hand.size() and GameManager.hand[i] == action:
			var style := card.get_theme_stylebox("panel") as StyleBoxFlat
			if style:
				style.border_color = Color(1, 0.8, 0.2)  # Gold highlight

func _clear_selection() -> void:
	selected_action = null
	
	for card in card_buttons:
		if card:
			var style := card.get_theme_stylebox("panel") as StyleBoxFlat
			if style:
				style.border_color = Color(0.4, 0.4, 0.6)

func _on_ap_changed(current: int, max: int) -> void:
	_update_ap_label()
	_update_card_states()

func _update_ap_label() -> void:
	var stats := GameManager.current_character_stats
	if stats:
		ap_label.text = "AP: %d/%d" % [stats.current_ap, stats.max_ap]
	else:
		ap_label.text = "AP: 0/6"

func _update_card_states() -> void:
	var stats := GameManager.current_character_stats
	if not stats:
		return
	
	for i in range(card_buttons.size()):
		var card := card_buttons[i]
		if card and i < GameManager.hand.size():
			var action := GameManager.hand[i]
			var style := card.get_theme_stylebox("panel") as StyleBoxFlat
			
			var disabled := false
			if action.current_cooldown > 0:
				disabled = true
				if style:
					style.modulate = Color(0.5, 0.5, 0.5)  # Greyed out
			elif stats.current_ap < action.ap_cost:
				disabled = true
				if style:
					style.modulate = Color(0.7, 0.7, 0.7)  # Dimmed
			else:
				if style:
					style.modulate = Color.WHITE
			
			card.mouse_default_cursor_shape =  \
				2 if disabled else 2  # ARROW if disabled else HAND

func _on_card_drawn(action: ActionData) -> void:
	add_card(action)

func _on_action_used(action: ActionData) -> void:
	remove_card(action)

func _on_action_recovered(action: ActionData) -> void:
	# Actualizar el cooldown de la acción en la mano
	if action in GameManager.hand:
		var idx := GameManager.hand.find(action)
		if idx >= 0 and idx < card_buttons.size():
			_update_card_states()

func _on_player_turn_started() -> void:
	_clear_selection()
	_update_card_states()

func clear_hand() -> void:
	for card in card_buttons:
		if card:
			card.queue_free()
	card_buttons.clear()
	GameManager.hand.clear()
