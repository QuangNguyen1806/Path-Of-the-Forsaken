extends Node2D

@onready var combat_manager = $CombatManager
@onready var player_node    = $Entities/PlayerNode
@onready var enemies_node   = $Entities/EnemiesNode

const FLOOR_Y       = 440
const PLAYER_X      = 220
const ENEMY_START_X = 820
const ENEMY_SPACING = 120
const SPRITE_SCALE  = 2.0

const BG_NODE_NAMES: Array = ["BG1", "BG2", "BG3"]

func _ready() -> void:
	print("[CombatScene] _ready() START")

	# ── BG DEBUG ──────────────────────────────────────────────────────────────
	print("[CombatScene] Scanning for BG nodes as direct children...")
	print("[CombatScene] Direct children of CombatScene root:")
	for child in get_children():
		print("  - ", child.name, " (", child.get_class(), ")")

	var available_bgs: Array = []
	for bg_name in BG_NODE_NAMES:
		var n = get_node_or_null(bg_name)
		if n != null:
			print("[CombatScene] Found BG node: '", bg_name, "' | class=", n.get_class(), " | visible=", n.visible)
			if n.texture == null:
				print("[CombatScene] WARNING: '", bg_name, "' has NO texture assigned in Inspector! Background will be invisible.")
			else:
				print("[CombatScene] '", bg_name, "' texture OK → ", n.texture.resource_path)
			n.visible = false
			available_bgs.append(n)
		else:
			print("[CombatScene] ERROR: BG node '", bg_name, "' NOT FOUND as direct child. Check scene tree!")

	# Fix: force all BG TextureRects to fill the viewport (they have no Control parent, so anchors don't work)
	var vp_size = get_viewport().get_visible_rect().size
	for bg in available_bgs:
		bg.size = vp_size
		bg.position = Vector2.ZERO
		bg.stretch_mode = TextureRect.STRETCH_SCALE

	print("[CombatScene] available_bgs count = ", available_bgs.size())
	if available_bgs.size() > 0:
		var chosen = available_bgs[randi() % available_bgs.size()]
		chosen.visible = true
		print("[CombatScene] Chose background: '", chosen.name, "' → set visible=true")
		print("[CombatScene] Chosen node texture = ", chosen.texture)
		print("[CombatScene] Chosen node size = ", chosen.size)
		print("[CombatScene] Chosen node rect_global_position = ", chosen.global_position)
	else:
		print("[CombatScene] ERROR: No BG nodes found at all — scene tree may be wrong!")

	# ── EncounterManager DEBUG ─────────────────────────────────────────────────
	print("[CombatScene] Checking EncounterManager autoload...")
	var em = get_node_or_null("/root/EncounterManager")
	if em:
		print("[CombatScene] EncounterManager FOUND → current_encounter=", em.current_encounter,
			" | player_level=", em.player_level,
			" | player_hp_carry=", em.player_hp_carry,
			" | player_gold=", em.player_gold)
	else:
		print("[CombatScene] ERROR: EncounterManager NOT FOUND at /root/EncounterManager! Check Project > AutoLoad settings.")

	# ── UI node DEBUG ──────────────────────────────────────────────────────────
	print("[CombatScene] Checking UI node...")
	var ui = get_node_or_null("UI")
	if ui:
		print("[CombatScene] UI node found: ", ui.name, " class=", ui.get_class())
	else:
		print("[CombatScene] ERROR: UI node NOT FOUND!")

	# ── Player stats ───────────────────────────────────────────────────────────
	print("[CombatScene] Setting up player stats...")
	var player_stats = CharacterStats.new()
	player_stats.max_hp                 = 65
	player_stats.base_damage            = 7
	player_stats.max_stamina            = 6
	player_stats.block_chance           = 0.05
	player_stats.block_damage_reduction = 0.50
	player_node.stats = player_stats
	print("[CombatScene] Player stats set → max_hp=", player_stats.max_hp, " base_damage=", player_stats.base_damage)

	if em:
		print("[CombatScene] Restoring player state from EncounterManager...")
		player_node.level = em.player_level
		player_node.call("setup")
		em.restore_player_state(player_node)
		print("[CombatScene] Player state restored → level=", player_node.level, " hp=", player_node.current_hp)
	else:
		print("[CombatScene] No EncounterManager — using fallback level 5")
		player_node.level = 5
		player_node.call("setup")

	# ── Player sprite ──────────────────────────────────────────────────────────
	print("[CombatScene] Loading CharacterSprite script...")
	var char_sprite_script = load("res://scripts/ui/CharacterSprite.gd")
	if char_sprite_script:
		print("[CombatScene] CharacterSprite.gd loaded OK")
		var player_anchor = Node2D.new()
		player_anchor.position = Vector2(PLAYER_X, FLOOR_Y)
		player_anchor.scale    = Vector2(SPRITE_SCALE, SPRITE_SCALE)
		add_child(player_anchor)
		player_anchor.add_child(char_sprite_script.new())
	else:
		print("[CombatScene] ERROR: CharacterSprite.gd failed to load!")

	# ── Spawn enemies ──────────────────────────────────────────────────────────
	var encounter_index = 0
	var em2 = get_node_or_null("/root/EncounterManager")
	if em2:
		encounter_index = em2.current_encounter
	print("[CombatScene] Spawning enemies for encounter_index=", encounter_index)

	var EnemyScript       = load("res://scripts/entities/Enemy.gd")
	var EnemySpriteScript = load("res://scripts/ui/EnemySprite.gd")
	if not EnemyScript:
		print("[CombatScene] ERROR: Enemy.gd failed to load!")
	if not EnemySpriteScript:
		print("[CombatScene] WARNING: EnemySprite.gd failed to load — enemies will have no sprite")

	var templates = EnemyPool.pick_team_for_encounter(encounter_index)
	print("[CombatScene] Enemy templates count = ", templates.size())

	for i in templates.size():
		var template = templates[i]
		print("[CombatScene] Spawning enemy [", i, "]: ", template.get("name", "???"), " hp=", template.get("hp"), " dmg=", template.get("dmg"))
		var enemy    = EnemyScript.new()
		var stats    = CharacterStats.new()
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
			else:
				print("[CombatScene] WARNING: Skill resource not found: ", path)
		enemy.skills = e_skills

		enemies_node.add_child(enemy)
		enemy.call("setup")
		print("[CombatScene] Enemy '", enemy.entity_name, "' added & setup complete")

		if EnemySpriteScript:
			var anchor = Node2D.new()
			anchor.scale    = Vector2(-SPRITE_SCALE, SPRITE_SCALE)
			anchor.position = Vector2(ENEMY_START_X + i * ENEMY_SPACING, FLOOR_Y)
			add_child(anchor)
			var spr = EnemySpriteScript.new()
			spr.sprite_type = template.get("sprite_type", "thug")
			anchor.add_child(spr)

	# ── Wire up combat ─────────────────────────────────────────────────────────
	print("[CombatScene] Wiring up combat manager...")
	var enemy_list = []
	for e in enemies_node.get_children():
		enemy_list.append(e)
	print("[CombatScene] enemy_list size = ", enemy_list.size())

	combat_manager.call("setup", player_node, enemy_list)
	print("[CombatScene] combat_manager.setup() called")

	ui.call("init", player_node, combat_manager)
	print("[CombatScene] ui.init() called")

	combat_manager.call("start_combat")
	print("[CombatScene] combat_manager.start_combat() called")

	combat_manager.connect("combat_ended", _on_combat_ended)
	print("[CombatScene] combat_ended signal connected")
	print("[CombatScene] _ready() END")

func _on_combat_ended(player_won: bool) -> void:
	print("[CombatScene] _on_combat_ended() called → player_won=", player_won)
	var em = get_node_or_null("/root/EncounterManager")
	print("[CombatScene] EncounterManager present = ", em != null)

	if player_won:
		if em:
			print("[CombatScene] Player won! Collecting rewards...")
			for enemy in enemies_node.get_children():
				print("[CombatScene]   + gold=", enemy.gold_reward, " xp=", enemy.xp_reward, " from '", enemy.entity_name, "'")
				player_node.gold += enemy.gold_reward
				em.add_xp(enemy.xp_reward)
			player_node.set("xp", em.player_xp)
			em.save_player_state(player_node)
			print("[CombatScene] Player state saved. current_encounter=", em.current_encounter)
			print("[CombatScene] Waiting 1.2s before calling em.next_encounter_or_camp()...")
			await get_tree().create_timer(1.2).timeout
			print("[CombatScene] Calling em.next_encounter_or_camp() now")
			em.next_encounter_or_camp()
		else:
			print("[CombatScene] WARNING: No EncounterManager — falling back to reload_current_scene()")
			await get_tree().create_timer(1.2).timeout
			get_tree().reload_current_scene()
	else:
		print("[CombatScene] Player lost — showing game over screen")
		_show_game_over()

func _show_game_over() -> void:
	print("[CombatScene] _show_game_over() called")
	combat_manager.set_process(false)
	combat_manager.set_process_input(false)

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

	var btn = Button.new()
	btn.text = "Begin Again"
	btn.custom_minimum_size = Vector2(200, 50)
	btn.add_theme_font_size_override("font_size", 22)
	vbox.add_child(btn)
	btn.pressed.connect(_on_restart_pressed)

func _on_restart_pressed() -> void:
	print("[CombatScene] _on_restart_pressed() called")
	var em = get_node_or_null("/root/EncounterManager")
	if em:
		print("[CombatScene] Calling em.start_run()")
		em.start_run()
	else:
		print("[CombatScene] No EncounterManager — calling reload_current_scene()")
		get_tree().reload_current_scene()
