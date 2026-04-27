extends Resource
class_name EffectData

@export var effect_id: StringName
@export var display_name: String

@export_enum("Damage", "Heal", "Shield", "Buff", "Debuff") var effect_type: int

@export var value: int = 0
@export var turns: int = 0  # 0 = permanente

enum EffectType {
	DAMAGE,
	HEAL,
	SHIELD,
	BUFF,
	DEBUFF
}
