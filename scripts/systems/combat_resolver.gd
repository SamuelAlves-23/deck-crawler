extends Node
class_name CombatResolver

var dice_component: DiceComponent

signal damage_dealt(amount: int, target, is_critical: bool)
signal combat_resolved(victory: bool)

func _ready() -> void:
	dice_component = DiceComponent.new()
	add_child(dice_component)

func resolve_action(action: ActionData, target) -> Dictionary:
	var result := {
		"success": false,
		"damage": 0,
		"heal": 0,
		"effects": [],
		"rolls": []
	}
	
	# Obtener modificadores del personaje
	var mods := GameManager.get_action_modifiers()
	var damage_bonus = mods.get("damage", 0)
	var dice_amount = action.dice_amount + mods.get("dice_amount", 0)
	var dice_type = action.dice_type + mods.get("dice_type", 0)
	
	# Tirar dados
	var rolls: Array[int] = []
	var total := 0
	for i in range(dice_amount):
		var roll := dice_component.roll(dice_type)
		rolls.append(roll)
		total += roll
	
	# Añadir modificadores
	total += damage_bonus
	result["rolls"] = rolls
	
	# Procesar según tipo de objetivo
	match action.target_type:
		ActionData.TargetType.ENEMY:
			result = _resolve_attack(total, target, result)
		ActionData.TargetType.ALL_ENEMIES:
			result = _resolve_aoe(total, target, result)
		ActionData.TargetType.SELF:
			result = _resolve_self(total, action, result)
	
	# Emitir señales
	if result["damage"] > 0:
		EventBus.damage_dealt.emit(result["damage"], target, result.get("critical", false))
	
	return result

func _resolve_attack(total_damage: int, target, result: Dictionary) -> Dictionary:
	# Aplicar armadura del objetivo
	var armor := 0
	if "armor" in target:
		armor = target.armor
	
	var damage := maxi(total_damage - armor, 1)
	result["damage"] = damage
	result["success"] = true
	
	# Crítico si roll máximos
	EventBus.damage_dealt.emit(damage, target, false)
	
	return result

func _resolve_aoe(total_damage: int, targets, result: Dictionary) -> Dictionary:
	if targets is Array:
		for target in targets:
			_resolve_attack(total_damage, target, result)
	
	return result

func _resolve_self(total: int, action: ActionData, result: Dictionary) -> Dictionary:
	var stats := GameManager.current_character_stats
	if not stats:
		return result
	
	# Buscar efecto de curación en la acción
	if action.effects.size() > 0:
		for effect in action.effects:
			match effect.effect_type:
				EffectData.EffectType.HEAL:
					stats.heal(effect.value)
					result["heal"] = effect.value
					EventBus.healed.emit(effect.value)
	
	result["success"] = true
	return result

func roll_enemy_attack(enemy) -> Dictionary:
	var result := {"damage": 0, "rolls": []}
	
	var dice = enemy.dice_type if "dice_type" in enemy else 4
	var amount = enemy.dice_amount if enemy.has("dice_amount") else 1
	
	var total := 0
	for i in range(amount):
		var roll := dice_component.roll(dice)
		result["rolls"].append(roll)
		total += roll
	
	result["damage"] = total
	return result

func calculate_damage(rolls: Array[int], modifier: int) -> int:
	var total := 0
	for roll in rolls:
		total += roll
	total += modifier
	return max(total, 1)

func check_critical(dice_type: int, rolls: Array[int]) -> bool:
	for roll in rolls:
		if roll == dice_type:
			return true
	return false
