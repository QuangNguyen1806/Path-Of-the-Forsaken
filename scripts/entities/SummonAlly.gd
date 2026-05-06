class_name SummonAlly
extends BattleEntity

var skills: Array[SkillData] = []


func setup_summon(kind: String) -> void:
	var stats_data := CharacterStats.new()
	match kind:
		"prospective_knight":
			entity_name = "Prospective Knight"
			stats_data.max_hp = 36
			stats_data.base_damage = 5
			stats_data.max_stamina = 5
			_load_skill("res://resources/skills/strike.tres")
			_load_skill("res://resources/skills/double_trouble.tres")
		_:
			entity_name = "Servant"
			stats_data.max_hp = 24
			stats_data.base_damage = 3
			stats_data.max_stamina = 4
			_load_skill("res://resources/skills/strike.tres")
	stats = stats_data
	setup()


func _load_skill(path: String) -> void:
	if ResourceLoader.exists(path):
		skills.append(load(path).duplicate())


func get_available_skills() -> Array[SkillData]:
	var available: Array[SkillData] = []
	for skill in skills:
		available.append(skill)
	return available


func tick_all_cooldowns() -> void:
	for skill in skills:
		skill.tick_cooldown()
