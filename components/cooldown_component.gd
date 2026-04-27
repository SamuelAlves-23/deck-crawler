extends Node
class_name CooldownComponent

signal cooldown_started(action_id: StringName)
signal cooldown_tick(action_id: StringName, remaining: int)
signal cooldown_ready(action_id: StringName)

@export var track_multiple: bool = true

var _cooldowns: Dictionary = {}

func _process(delta: float) -> void:
	var to_remove: Array = []
	
	for action_id in _cooldowns:
		_cooldowns[action_id] -= delta
		cooldown_tick.emit(action_id, _cooldowns[action_id])
		
		if _cooldowns[action_id] <= 0:
			to_remove.append(action_id)
	
	for action_id in to_remove:
		_cooldowns.erase(action_id)
		cooldown_ready.emit(action_id)

func start_cooldown(action_id: StringName, turns: int) -> void:
	_cooldowns[action_id] = turns
	cooldown_started.emit(action_id)

func get_cooldown(action_id: StringName) -> int:
	return _cooldowns.get(action_id, 0)

func is_ready(action_id: StringName) -> bool:
	return not _cooldowns.has(action_id) or _cooldowns[action_id] <= 0

func clear_cooldown(action_id: StringName) -> void:
	if _cooldowns.has(action_id):
		_cooldowns.erase(action_id)
		cooldown_ready.emit(action_id)

func clear_all() -> void:
	for action_id in _cooldowns.keys():
		cooldown_ready.emit(action_id)
	_cooldowns.clear()
