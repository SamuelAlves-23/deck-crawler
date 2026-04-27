extends Resource
class_name CharacterData

@export var character_id: StringName
@export var display_name: String
@export_multiline var description: String

@export var base_hp: int = 10
@export var base_armor: int = 0
@export var base_damage: int = 3

@export var max_ap: int = 6
@export var ap_per_turn: int = 4

@export var starting_actions: Array[ActionData]
@export var upgrade_pool: Array[ActionData]

@export var sprite: Texture2D
@export var icon: Texture2D
