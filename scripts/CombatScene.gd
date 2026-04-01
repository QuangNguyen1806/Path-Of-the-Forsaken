extends Node2D

@onready var combat_manager = $CombatManager
@onready var player_node    = $Entities/PlayerNode
@onready var enemies_node   = $Entities/EnemiesNode

func _ready() -> void:
	var ui = get_node("UI")

	# --- Player ---
	var player_stats = CharacterStats.new()
	player_stats.max_hp = 65
	player_stats.base_damage = 7
	player_stats.max_stamina = 6
	player_stats.block_chance = 0.05
	player_stats.block_damage_reduction = 0.50
	player_node.stats = player_stats
	player_node.level = 5
	player_node.call("setup")

	# --- Enemy 1: Bandit Thug (tanky melee) ---
	var EnemyScript = load("res://scripts/entities/Enemy.gd")

	var enemy1 = EnemyScript.new()
	var e1_stats = CharacterStats.new()
	e1_stats.max_hp = 40
	e1_stats.base_damage = 6
	e1_stats.max_stamina = 4
	e1_stats.block_chance = 0.05
	e1_stats.block_damage_reduction = 0.30
	enemy1.entity_name = "Bandit Thug"
	enemy1.stats = e1_stats
	var e1_skills: Array[SkillData] = []
	e1_skills.append(load("res://resources/skills/strike.tres").duplicate())
	e1_skills.append(load("res://resources/skills/stab.tres").duplicate())
	enemy1.skills = e1_skills
	enemies_node.add_child(enemy1)
	enemy1.call("setup")

	# --- Enemy 2: Bandit Archer (fast, low hp) ---
	var enemy2 = EnemyScript.new()
	var e2_stats = CharacterStats.new()
	e2_stats.max_hp = 22
	e2_stats.base_damage = 5
	e2_stats.max_stamina = 6
	e2_stats.block_chance = 0.08
	e2_stats.block_damage_reduction = 0.20
	enemy2.entity_name = "Bandit Archer"
	enemy2.stats = e2_stats
	var e2_skills: Array[SkillData] = []
	e2_skills.append(load("res://resources/skills/strike.tres").duplicate())
	e2_skills.append(load("res://resources/skills/devastating_strike.tres").duplicate())
	enemy2.skills = e2_skills
	enemies_node.add_child(enemy2)
	enemy2.call("setup")

	# --- Wire up ---
	combat_manager.call("setup", player_node, [enemy1, enemy2])
	ui.call("init", player_node, combat_manager)
	combat_manager.call("start_combat")
