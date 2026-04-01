extends Node2D

@onready var combat_manager = $CombatManager
@onready var player_node    = $Entities/PlayerNode
@onready var enemies_node   = $Entities/EnemiesNode

# ── Sprite layout constants ────────────────────────────────────────────────
# BattleEntity extends Node (no position property).
# Sprites live on independent Node2D anchors added directly to this scene.
const FLOOR_Y       = 440   # y-pixel where character feet sit
const PLAYER_X      = 220   # player anchor x
const ENEMY_START_X = 820   # first enemy anchor x
const ENEMY_SPACING = 120   # gap between extra enemies
const SPRITE_SCALE  = 2.0

# Holds sprite anchor nodes so we can free them on scene change
var _sprite_anchors: Array[Node2D] = []

func _ready() -> void:
	var ui = get_node("UI")

	# ── Player stats ───────────────────────────────────────────────────────
	var player_stats = CharacterStats.new()
	player_stats.max_hp                 = 65
	player_stats.base_damage            = 7
	player_stats.max_stamina            = 6
	player_stats.block_chance           = 0.05
	player_stats.block_damage_reduction = 0.50
	player_node.stats = player_stats

	if Engine.has_singleton("EncounterManager"):
		var em = Engine.get_singleton("EncounterManager")
		player_node.level = em.player_level
		player_node.call("setup")
		em.restore_player_state(player_node)
	else:
		player_node.level = 5
		player_node.call("setup")

	# ── Background ─────────────────────────────────────────────────────────
	var encounter_index = 0
	if Engine.has_singleton("EncounterManager"):
		encounter_index = Engine.get_singleton("EncounterManager").current_encounter

	var bg_script = load("res://scripts/ui/BackgroundGenerator.gd")
	if bg_script:
		var bg = bg_script.new()
		bg.encounter_index = encounter_index
		add_child(bg)
		move_child(bg, 0)

	# ── Player sprite anchor (Node2D at the right screen position) ─────────
	var char_sprite_script = load("res://scripts/ui/CharacterSprite.gd")
	if char_sprite_script:
		var player_anchor = Node2D.new()
		player_anchor.position = Vector2(PLAYER_X, FLOOR_Y)
		player_anchor.scale    = Vector2(SPRITE_SCALE, SPRITE_SCALE)
		add_child(player_anchor)
		_sprite_anchors.append(player_anchor)

		var char_sprite = char_sprite_script.new()
		player_anchor.add_child(char_sprite)

	# ── Spawn enemies ──────────────────────────────────────────────────────
	var EnemyScript       = load("res://scripts/entities/Enemy.gd")
	var EnemySpriteScript = load("res://scripts/ui/EnemySprite.gd")
	var templates = EnemyPool.pick_team_for_encounter(encounter_index)

	for i in templates.size():
		var template = templates[i]

		# Entity node (logic only — extends Node, no position)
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

		enemies_node.add_child(enemy)
		enemy.call("setup")

		# Sprite anchor — separate Node2D at the correct screen position
		if EnemySpriteScript:
			var enemy_anchor = Node2D.new()
			# Flip scale.x so enemy faces left toward the player
			enemy_anchor.scale    = Vector2(-SPRITE_SCALE, SPRITE_SCALE)
			enemy_anchor.position = Vector2(ENEMY_START_X + i * ENEMY_SPACING, FLOOR_Y)
			add_child(enemy_anchor)
			_sprite_anchors.append(enemy_anchor)

			var sprite_node = EnemySpriteScript.new()
			sprite_node.sprite_type = template.get("sprite_type", "thug")
			enemy_anchor.add_child(sprite_node)

	# ── Wire up combat ─────────────────────────────────────────────────────
	var enemy_list = []
	for e in enemies_node.get_children():
		enemy_list.append(e)

	combat_manager.call("setup", player_node, enemy_list)
	ui.call("init", player_node, combat_manager)
	combat_manager.call("start_combat")

	combat_manager.connect("combat_ended", _on_combat_ended)

func _on_combat_ended(player_won: bool) -> void:
	if player_won:
		for enemy in enemies_node.get_children():
			player_node.gold += enemy.gold_reward
			if player_node.get("xp") != null:
				player_node.xp += enemy.xp_reward

		if Engine.has_singleton("EncounterManager"):
			Engine.get_singleton("EncounterManager").save_player_state(player_node)

		await get_tree().create_timer(1.5).timeout

		if Engine.has_singleton("EncounterManager"):
			Engine.get_singleton("EncounterManager").next_encounter_or_camp()
		else:
			get_tree().reload_current_scene()
	else:
		_show_game_over()

func _show_game_over() -> void:
	combat_manager.set_process(false)
	combat_manager.set_process_input(false)

	# Full-screen dark overlay (CanvasLayer so it renders above everything)
	var canvas = CanvasLayer.new()
	canvas.layer = 10
	add_child(canvas)

	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.78)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(overlay)

	var vbox = VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_CENTER)
	vbox.custom_minimum_size = Vector2(420, 240)
	vbox.position -= vbox.custom_minimum_size * 0.5
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	overlay.add_child(vbox)

	var title = Label.new()
	title.text = "YOU DIED"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 56)
	title.add_theme_color_override("font_color", Color(0.85, 0.12, 0.10))
	vbox.add_child(title)

	var sub = Label.new()
	sub.text = "The Forsaken Road claims another soul."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 18)
	sub.add_theme_color_override("font_color", Color(0.75, 0.68, 0.55))
	vbox.add_child(sub)

	var spacer = Control.new()
	spacer.custom_minimum_size = Vector2(0, 30)
	vbox.add_child(spacer)

	var restart_btn = Button.new()
	restart_btn.text = "Begin Again"
	restart_btn.custom_minimum_size = Vector2(200, 50)
	restart_btn.add_theme_font_size_override("font_size", 22)
	vbox.add_child(restart_btn)
	restart_btn.pressed.connect(_on_restart_pressed)

func _on_restart_pressed() -> void:
	if Engine.has_singleton("EncounterManager"):
		Engine.get_singleton("EncounterManager").start_run()
	else:
		get_tree().reload_current_scene()
