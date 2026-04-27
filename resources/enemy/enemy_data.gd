extends Resource
class_name EnemyData

@export var enemy_id: StringName
@export var display_name: String
@export_multiline var description: String

@export var base_hp: int = 8
@export var base_armor: int = 0

@export var dice_amount: int = 1
@export var dice_type: int = 4  # D4

@export var gold_reward: int = 10

@export var enemy_deck: EnemyDeckData

@export var is_boss: bool = false

@export_enum("Aggressive", "Defensive", "Healer") var ai_type: int = 0

@export var boss_modifiers: Dictionary

@export var sprite: Texture2D
@export var icon: Texture2D

enum AIType {
	AGGRESSIVE,
	DEFENSIVE,
	HEALER
}
