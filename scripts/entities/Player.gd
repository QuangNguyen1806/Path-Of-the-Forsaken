class_name Player
extends BattleEntity

var skills: Array[SkillData] = []
var level: int = 1
var gold: int = 0

func setup() -> void:
	super()
	entity_name = "Knight"
	_load_skills()

func _load_skills() -> void:
	# Load all Knight skill resources
	var paths = [
		"res://resources/skills/strike.tres",
		"res://resources/skills/stab.tres",
		"res://resources/skills/double_trouble.tres",
		"res://resources/skills/devastating_strike.tres",
	]
	for path in paths:
		if ResourceLoader.exists(path):
			skills.append(load(path))

func get_available_skills() -> Array[SkillData]:
	var available: Array[SkillData] = []
	for skill in skills:
		if skill.unlock_level <= level:
			available.append(skill)
	return available

func tick_all_cooldowns() -> void:
	for skill in skills:
		skill.tick_cooldown()
