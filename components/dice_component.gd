# DiceComponent.gd
# Componente para tiradas de dados.
# Maneja todos los tipos de dados (D4-D20) y modifiers.
extends Node
class_name DiceComponent

# Señales
signal dice_rolled(dice_type: int, result: int)
signal dice_batch_results(results: Array[int])

# Semilla para debug - -1 = random
@export var base_seed: int = -1

# Tipos de dados disponibles
enum DiceType {
	D4 = 4,
	D6 = 6,
	D8 = 8,
	D10 = 10,
	D12 = 12,
	D20 = 20
}

func _ready() -> void:
	# Establecer semilla para reproducibilidad en debug
	if base_seed >= 0:
		seed(base_seed)


# Tirar un dado individual
# Retorna el resultado (1 a dice_type)
func roll(dice_type: int) -> int:
	if dice_type < 4 or dice_type > 20:
		push_warning("[DiceComponent] Tipo de dado inválido: %d" % dice_type)
		return 1
	
	var result := 0
	
	# Soporta solo D4, D6, D8, D10, D12, D20
	match dice_type:
		4: result = randi() % 4 + 1
		6: result = randi() % 6 + 1
		8: result = randi() % 8 + 1
		10: result = randi() % 10 + 1
		12: result = randi() % 12 + 1
		20: result = randi() % 20 + 1
	
	dice_rolled.emit(dice_type, result)
	return result


# Tirar múltiples dados del mismo tipo
# Retorna array con resultados individuales
func roll_multiple(amount: int, dice_type: int) -> Array[int]:
	var results: Array[int] = []
	for i in range(amount):
		results.append(roll(dice_type))
	dice_batch_results.emit(results)
	return results


# Tirar dados con modificador
# Suma el modificador a la tirada total
func roll_with_modifier(amount: int, dice_type: int, modifier: int) -> int:
	var results := roll_multiple(amount, dice_type)
	var total := 0
	for r in results:
		total += r
	total += modifier
	return total


# Tirada de ataque con crítico automático en máximos
# Retorna dict con: roll, damage (con bonus), is_critical
func roll_attack(dice_type: int, damage_bonus: int = 0) -> Dictionary:
	var attack_roll := roll(dice_type)
	# Crítico en máximo del tipo o 20 natural
	var is_critical := attack_roll == dice_type or attack_roll == 20
	
	var damage := attack_roll + damage_bonus
	if is_critical:
		damage *= 2
	
	return {
		"roll": attack_roll,
		"damage": damage,
		"critical": is_critical
	}
