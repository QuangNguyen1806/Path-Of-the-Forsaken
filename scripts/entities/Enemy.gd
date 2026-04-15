class_name Enemy
extends BattleEntity

@export var skills: Array[SkillData] = []
@export var xp_reward: int = 10
@export var gold_reward: int = 5
@export var loot_table: LootTableData

func setup() -> void:
	super()

func choose_skill() -> SkillData:
	var available: Array[SkillData] = []
	for skill in skills:
		if skill.can_use(current_stamina):
			available.append(skill)
	if available.is_empty():
		return null
	return available[randi() % available.size()]

func tick_all_cooldowns() -> void:
	for skill in skills:
		skill.tick_cooldown()
