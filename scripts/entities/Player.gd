class_name Player
extends BattleEntity

var skills: Array[SkillData] = []
var level: int = 1
var gold: int = 0

func setup() -> void:
	super()
	var em: Node = get_node_or_null("/root/EncounterManager")
	entity_name = String(em.get("player_class")) if em else "Knight"
	_load_skills()

func _load_skills() -> void:
	skills.clear()
	# .duplicate() is required so each entity gets its own cooldown_current
	# — Godot caches Resources, so load() returns the same object every time.
	var paths: Array[String] = [
		"res://resources/skills/strike.tres",
		"res://resources/skills/stab.tres",
	]
	if entity_name == "Commander":
		paths.append("res://resources/skills/summon_servant.tres")
		paths.append("res://resources/skills/summon_prospective_knight.tres")
	elif entity_name == "Rogue":
		paths.append("res://resources/skills/double_trouble.tres")
	elif entity_name == "Feybound":
		paths.append("res://resources/skills/double_trouble.tres")
		paths.append("res://resources/skills/devastating_strike.tres")
	else:
		paths.append("res://resources/skills/double_trouble.tres")
		paths.append("res://resources/skills/devastating_strike.tres")
	for path in paths:
		if ResourceLoader.exists(path):
			skills.append(load(path).duplicate())

func get_available_skills() -> Array[SkillData]:
	var available: Array[SkillData] = []
	for skill in skills:
		if skill.unlock_level <= level:
			available.append(skill)
	return available

func tick_all_cooldowns() -> void:
	for skill in skills:
		skill.tick_cooldown()
