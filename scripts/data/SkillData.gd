class_name SkillData
extends Resource

enum TargetType  { ENEMY, SELF }
enum EffectType  { NONE, BLEED, STUN, WEAKEN }

@export var skill_name: String = ""
@export var description: String = ""
@export var damage_multiplier: float = 1.0   # 1.0 = 100%, 2.0 = 200%
@export var stamina_cost: int = 0
@export var cooldown_max: int = 0            # 0 = no cooldown
@export var hit_count: int = 1              # Double Trouble = 2
@export var target_type: TargetType = TargetType.ENEMY
@export var effect_type: EffectType = EffectType.NONE
@export var effect_value: float = 0.0       # bleed = 0.25 (25% dmg/turn)
@export var effect_duration: int = 0
@export var unlock_level: int = 1

# Runtime state — not exported, resets each run
var cooldown_current: int = 0

func can_use(current_stamina: int) -> bool:
	return current_stamina >= stamina_cost and cooldown_current == 0

func on_use() -> void:
	cooldown_current = cooldown_max

func tick_cooldown() -> void:
	if cooldown_current > 0:
		cooldown_current -= 1

func get_cooldown_text() -> String:
	if cooldown_current > 0:
		return "CD: %d" % cooldown_current
	return ""
