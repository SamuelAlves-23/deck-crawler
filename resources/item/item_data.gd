# ItemData.gd
# Recurso que representa un objeto/equipamiento en el juego.
# Los items se equipan directamente sin slots - se aplican todos los modificadores
# al personaje cuando se obtienen.
extends Resource
class_name ItemData

# Identificador único del item
@export var item_id: StringName
@export var display_name: String
@export_multiline var description: String

# Tipo de item (para categorizeión visual)
@export_enum("Weapon", "Armor", "Accessory", "Consumable") var item_type: int = 0

# Modificadores de stats que se aplican al equipar
# Keys válidas: "damage", "armor", "max_health", "heal", "max_ap", "ap_per_turn"
@export var stat_mods: Dictionary = {}

# Modificadores de dados (se suman a las tiradas)
# Keys válidas: "amount" (+1 dado), "type" (+2 al tipo de dado)
@export var dice_mods: Dictionary = {}

# Rareza del item (1=malo, 5=épico) - afecta aparición y precio
@export var rarity: int = 1
# Precio base del item
@export var price: int = 10

# Sprites para visualización
@export var sprite: Texture2D
@export var icon: Texture2D
