extends Resource
class_name ActionData

@export var action_id: StringName
@export var display_name: String
@export_multiline var description: String

@export var ap_cost: int = 1
@export var cooldown: int = 0
@export var current_cooldown: int = 0

@export var dice_amount: int = 1
@export var dice_type: int = 8  # D4=4, D6=6, D8=8, D10=10, D12=12, D20=20

@export_enum("Enemy", "AllEnemies", "Self") var target_type: int = 0

@export var level_required: int = 1

@export var character: CharacterData

@export var effects: Array[EffectData]

@export var sprite: Texture2D
@export var icon: Texture2D

enum TargetType {
	ENEMY,
	ALL_ENEMIES,
	SELF
}

func is_ready() -> bool:
	return current_cooldown <= 0

func reset_cooldown() -> void:
	current_cooldown = cooldown
