extends Node2D

@onready var combat_manager = $CombatManager
@onready var player_node    = $Entities/PlayerNode
@onready var enemies_node   = $Entities/EnemiesNode

func _ready() -> void:
	var ui = get_node("UI")

	# --- Player stats ---
	var player_stats = CharacterStats.new()
	player_stats.max_hp              = 65
	player_stats.base_damage         = 7
	player_stats.max_stamina         = 6
	player_stats.block_chance        = 0.05
	player_stats.block_damage_reduction = 0.50
	player_node.stats = player_stats

	# Restore level / gold / hp from EncounterManager if it exists
	if Engine.has_singleton("EncounterManager"):
		var em = Engine.get_singleton("EncounterManager")
		player_node.level = em.player_level
		player_node.call("setup")
		em.restore_player_state(player_node)
	else:
		player_node.level = 5
		player_node.call("setup")

	# --- Spawn enemies from EnemyPool ---
	var EnemyScript = load("res://scripts/entities/Enemy.gd")
	var EnemySpriteScript = load("res://scripts/ui/EnemySprite.gd")

	var encounter_index = 0
	if Engine.has_singleton("EncounterManager"):
		encounter_index = Engine.get_singleton("EncounterManager").current_encounter

	var templates = EnemyPool.pick_team_for_encounter(encounter_index)

	for template in templates:
		var enemy = EnemyScript.new()
		var stats = CharacterStats.new()
		stats.max_hp                 = template["hp"]
		stats.base_damage            = template["dmg"]
		stats.max_stamina            = template["stamina"]
		stats.block_chance           = template["block_chance"]
		stats.block_damage_reduction = template["block_dr"]
		enemy.entity_name = template["name"]
		enemy.stats       = stats
		enemy.xp_reward   = template.get("xp", 10)
		enemy.gold_reward = template.get("gold", 5)

		var e_skills: Array[SkillData] = []
		for path in template["skills"]:
			if ResourceLoader.exists(path):
				e_skills.append(load(path).duplicate())
		enemy.skills = e_skills

		# Attach procedural sprite
		var sprite_node = EnemySpriteScript.new()
		sprite_node.sprite_type = template.get("sprite_type", "thug")
		enemy.add_child(sprite_node)

		enemies_node.add_child(enemy)
		enemy.call("setup")

	# --- Background ---
	var bg_script = load("res://scripts/ui/BackgroundGenerator.gd")
	if bg_script:
		var bg = bg_script.new()
		bg.encounter_index = encounter_index
		add_child(bg)
		move_child(bg, 0)

	# --- Player sprite ---
	var char_sprite_script = load("res://scripts/ui/CharacterSprite.gd")
	if char_sprite_script:
		var char_sprite = char_sprite_script.new()
		player_node.add_child(char_sprite)

	# --- Wire up ---
	var enemy_list = []
	for e in enemies_node.get_children():
		enemy_list.append(e)

	combat_manager.call("setup", player_node, enemy_list)
	ui.call("init", player_node, combat_manager)
	combat_manager.call("start_combat")

	# Listen for combat end to hand off to EncounterManager
	combat_manager.connect("combat_ended", _on_combat_ended)

func _on_combat_ended(player_won: bool) -> void:
	if not Engine.has_singleton("EncounterManager"):
		return
	var em = Engine.get_singleton("EncounterManager")
	if player_won:
		# Collect XP and gold from defeated enemies
		for enemy in enemies_node.get_children():
			player_node.gold += enemy.gold_reward
			var xp_val = enemy.xp_reward
			if player_node.get("xp") != null:
				player_node.xp += xp_val
		em.save_player_state(player_node)
		await get_tree().create_timer(1.5).timeout
		em.next_encounter_or_camp()
	else:
		await get_tree().create_timer(2.0).timeout
		em.start_run()   # restart run on death
