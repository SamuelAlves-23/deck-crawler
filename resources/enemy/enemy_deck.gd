extends Resource
class_name EnemyDeckData

@export var deck_id: StringName
@export var display_name: String
@export_multiline var description: String

@export var enemies: Array[EnemyData]

@export var action_pool: Array[ActionData]  # Acciones que puede usar el enemigo

@export var boss_data: EnemyData

@export var difficulty: int = 1
