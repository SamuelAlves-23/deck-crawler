extends Resource
class_name DeckData

@export var deck_id: StringName
@export var display_name: String
@export_multiline var description: String

@export_enum("Dungeon", "Treasure", "Enemy") var deck_type: int = 0

enum DeckType {
	DUNGEON,
	TREASURE,
	ENEMY
}

@export var cards: Array  # Mixed array of event/treasure/enemy references

@export var total_cards: int = 30

@export var dungeon_theme: String = ""

@export var difficulty: int = 1
