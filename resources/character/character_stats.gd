extends Resource
class_name CharacterStats

signal stat_changed(stat_name: String, new_value)

var max_health: int = 10
var current_health: int = 10

var armor: int = 0
var damage: int = 3

var max_ap: int = 6
var current_ap: int = 0
var ap_per_turn: int = 4

func _init() -> void:
	current_health = max_health
	current_ap = ap_per_turn

func heal(amount: int) -> void:
	var old := current_health
	current_health = mini(current_health + amount, max_health)
	if current_health != old:
		stat_changed.emit("health", current_health)

func take_damage(amount: int) -> int:
	var actual := maxi(amount - armor, 1)
	current_health = maxi(current_health - actual, 0)
	stat_changed.emit("health", current_health)
	return actual

func is_alive() -> bool:
	return current_health > 0

func reset_ap() -> void:
	current_ap = max_ap

func consume_ap(amount: int) -> bool:
	if current_ap >= amount:
		current_ap -= amount
		stat_changed.emit("ap", current_ap)
		return true
	return false

func add_ap(amount: int) -> void:
	current_ap = mini(current_ap + amount, max_ap)
	stat_changed.emit("ap", current_ap)

func duplicate_for_runtime() -> CharacterStats:
	var copy := duplicate() as CharacterStats
	copy.current_health = copy.max_health
	copy.current_ap = copy.max_ap
	return copy
