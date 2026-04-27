extends Node
class_name APComponent

signal ap_changed(current: int, max: int)
signal ap_depleted
signal ap_full
signal ap_spent(amount: int)
signal ap_gained(amount: int)

@export var max_ap: int = 6
@export var ap_per_turn: int = 4

var current_ap: int:
	set(value):
		var old := current_ap
		current_ap = mini(value, max_ap)
		if current_ap != old:
			ap_changed.emit(current_ap, max_ap)
			if current_ap <= 0:
				ap_depleted.emit()
			elif current_ap == max_ap:
				ap_full.emit()

func _ready() -> void:
	current_ap = ap_per_turn

func can_spend(amount: int) -> bool:
	return current_ap >= amount

func spend(amount: int) -> bool:
	if can_spend(amount):
		current_ap -= amount
		ap_spent.emit(amount)
		return true
	return false

func gain(amount: int) -> void:
	current_ap += amount
	ap_gained.emit(amount)

func regenerate() -> void:
	current_ap = ap_per_turn

func reset() -> void:
	current_ap = max_ap
