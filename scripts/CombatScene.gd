extends Node

var DEBUG_SCENES: bool = OS.is_debug_build()
var DEBUG_ANIM: bool = OS.is_debug_build()

const BG_TEXTURE_PATHS: PackedStringArray = [
	"res://resources/assets/background/bg_combat_1.png",
	"res://resources/assets/background/bg_combat_2.png",
	"res://resources/assets/background/bg_combat_3.png",
]
const DEATH_SCENE_PATH := "res://scenes/death/DeathScreen.tscn"

@onready var combat_manager: Node = $CombatManager
@onready var stage: Node2D = $Stage
@onready var player_node: Node = $Stage/Entities/PlayerNode
@onready var enemies_node: Node = $Stage/Entities/EnemiesNode
@onready var background: TextureRect = $BackgroundLayer/BackgroundRoot/Background

@export_group("Layout (fractions of viewport size)")
@export var player_x_fraction: float = 220.0 / 1280.0
@export var floor_y_fraction: float = 440.0 / 720.0
@export var enemy_start_x_fraction: float = 820.0 / 1280.0
@export var enemy_spacing_fraction: float = 120.0 / 1280.0
@export var base_sprite_scale: float = 2.0
@export var design_ref_min_size: float = 720.0
@export var sprite_scale_min: float = 1.0
@export var sprite_scale_max: float = 3.5
@export var battle_y_offset_px: float = 84.0
@export var player_ground_adjust_px: float = 54.0
@export var player_scale_multiplier: float = 1.5
@export var enemy_scale_multiplier: float = 1.5
@export var player_attack_offset_px: float = 78.0
@export var player_attack_move_sec: float = 0.14
@export var enemy_attack_offset_px: float = 70.0
@export var enemy_attack_move_sec: float = 0.12
@export var ally_attack_offset_px: float = 78.0
@export var ally_attack_move_sec: float = 0.12

var _player_sprite_anchor: Node2D
var _enemy_sprite_anchors: Array[Node2D] = []
var _ally_sprite_anchor: Node2D
var _ally_node: Node
var _player_animator: Node2D
var _player_home_position: Vector2 = Vector2.ZERO
var _last_player_hp: int = -1
var _attack_anim_running: bool = false
var _anim_queue: Array[Dictionary] = []
var _anim_worker_running: bool = false
var _is_blocking_visual: bool = false
var _pending_turn_start_clear: bool = false
var _block_waiting_for_enemy_round: bool = false
var _enemy_round_seen_since_block: bool = false
var _encounter_config: Dictionary = {}
var _enemy_last_hp: Dictionary = {}
var _anim_speed_mult: float = 1.0
var _impact_tween: Tween
var _final_boss_phase2_music_started: bool = false

var _em: Node
var _run_inventory: Node
var _run_cfg: Node
var _meta: Node
var _run_stats: Node
var _loot_toast: Node


func _ready() -> void:
	_log("[CombatScene] _ready() START")
	_play_sfx("combat_start", -4.0)

	get_viewport().size_changed.connect(_on_viewport_resized)

	_cache_autoloads()
	_pick_background()
	_setup_player()
	_setup_player_sprite()
	_spawn_enemies_and_sprites()
	_play_combat_music()

	_layout_stage()

	var enemy_list: Array = enemies_node.get_children()
	combat_manager.call("setup", player_node, enemy_list, _encounter_config)
	_wire_combat_signals()
	_last_player_hp = player_node.current_hp

	var ui: CanvasLayer = $UI as CanvasLayer
	ui.call("init", player_node, combat_manager)

	_start_combat_flow()

	_log("[CombatScene] _ready() END")


func _cache_autoloads() -> void:
	_em = get_node_or_null("/root/EncounterManager")
	_run_inventory = get_node_or_null("/root/RunInventory")
	_run_cfg = get_node_or_null("/root/RunConfig")
	_meta = get_node_or_null("/root/MetaProgression")
	_run_stats = get_node_or_null("/root/RunStats")
	_loot_toast = get_node_or_null("/root/LootToast")


func _setup_player() -> void:
	var player_stats := CharacterStats.new()
	player_stats.max_hp = 65
	player_stats.base_damage = 7
	player_stats.max_stamina = 6
	player_stats.block_chance = 0.05
	player_stats.block_damage_reduction = 0.50
	if _meta and _meta.has_method("get_run_start_bonuses"):
		var boons: Dictionary = _meta.get_run_start_bonuses()
		player_stats.max_hp += int(boons.get("max_hp_flat", 0))
		player_stats.max_hp = int(round(float(player_stats.max_hp) * (1.0 + float(boons.get("max_hp_mult", 0.0)))))
	player_node.stats = player_stats
	if _em and _em.has_method("has_flag") and bool(_em.call("has_flag", "camp_tired")):
		player_stats.max_stamina = maxi(1, player_stats.max_stamina - 1)
		_em.call("clear_flag", "camp_tired")
	if _em and _em.has_method("has_flag") and bool(_em.call("has_flag", "watched_the_road")):
		player_stats.block_chance += 0.08
		_em.call("clear_flag", "watched_the_road")

	if _em:
		player_node.level = _em.player_level
		player_node.call("setup")
		_em.restore_player_state(player_node)
		if bool(_em.get("fast_mode_enabled")):
			_anim_speed_mult = 0.55
	else:
		player_node.level = 5
		player_node.call("setup")

	_apply_equipment_bonuses_to_player(player_node, _run_inventory)
	_apply_run_modifiers_to_player(player_node, _em)


func _setup_player_sprite() -> void:
	var knight_anim_script: Script = load("res://scripts/ui/KnightAnimator.gd") as Script
	if knight_anim_script:
		_player_sprite_anchor = Node2D.new()
		stage.add_child(_player_sprite_anchor)
		_player_animator = knight_anim_script.new() as Node2D
		if _player_animator:
			_player_animator.name = "KnightAnimator"
			_player_sprite_anchor.add_child(_player_animator)
	else:
		push_error("CombatScene: KnightAnimator.gd failed to load")


func _spawn_enemies_and_sprites() -> void:
	var encounter_index: int = int(_em.current_encounter) if _em else 0
	var late_scale: Dictionary = _get_late_enemy_scale(encounter_index)
	var hp_mult: float = float(late_scale.get("hp_mult", 1.0))
	var dmg_mult: float = float(late_scale.get("dmg_mult", 1.0))
	var enemy_script: Script = load("res://scripts/entities/Enemy.gd") as Script
	var enemy_sprite_script: Script = load("res://scripts/ui/EnemySprite.gd") as Script
	if not enemy_script:
		push_error("CombatScene: Enemy.gd failed to load")

	var templates: Array = []
	if _em and _em.has_method("take_encounter_config"):
		_encounter_config = _em.call("take_encounter_config") as Dictionary
	if _encounter_config.is_empty() and _em and _em.has_method("take_event_combat_override"):
		templates = _em.call("take_event_combat_override") as Array
		if not templates.is_empty():
			_encounter_config = {"team": templates, "template": "default", "hazard": ""}
	if _encounter_config.is_empty():
		var pending_mod: String = String(_em.get("current_battle_mod")) if _em else ""
		_encounter_config = EnemyPool.pick_config_for_encounter(encounter_index, pending_mod)
		if _em and not pending_mod.is_empty():
			_em.set("current_battle_mod", "")
	templates = _encounter_config.get("team", [])
	if _run_cfg and _run_cfg.has_method("has_modifier"):
		if _run_cfg.call("has_modifier", "elite_surge") and not templates.is_empty():
			templates.append((templates[0] as Dictionary).duplicate(true))
	if templates.is_empty():
		templates = EnemyPool.pick_team_for_encounter(encounter_index)
		_encounter_config = {"team": templates, "template": "default", "hazard": ""}

	for i in templates.size():
		var template: Dictionary = templates[i]
		var enemy: Node = enemy_script.new()
		var stats := CharacterStats.new()
		var enemy_hp: int = int(round(float(template["hp"]) * hp_mult))
		if _run_cfg and _run_cfg.has_method("has_modifier") and _run_cfg.call("has_modifier", "softened_enemies"):
			enemy_hp = maxi(1, int(round(float(enemy_hp) * 0.75)))
		stats.max_hp = enemy_hp
		stats.base_damage = maxi(1, int(round(float(template["dmg"]) * dmg_mult)))
		if String(template.get("sprite_type", "")) == "dragon" and _meta and _meta.has_method("get_run_start_bonuses"):
			var boons: Dictionary = _meta.get_run_start_bonuses()
			var hooks: Dictionary = boons.get("combat_hooks", {})
			var tags: Dictionary = boons.get("tag_counts", {})
			if bool(hooks.get("void3_weaken_final_boss", false)) and int(tags.get("void", 0)) >= 3:
				stats.base_damage = maxi(1, stats.base_damage - 2)
				enemy_hp = maxi(1, int(round(float(enemy_hp) * 0.9)))
				stats.max_hp = enemy_hp
		stats.max_stamina = template["stamina"]
		stats.block_chance = template["block_chance"]
		stats.block_damage_reduction = template["block_dr"]
		enemy.entity_name = template["name"]
		enemy.stats = stats
		enemy.xp_reward = template.get("xp", 10)
		enemy.gold_reward = template.get("gold", 5)
		enemy.loot_table = LootRegistry.get_loot_table(template)
		enemy.set_meta("boss_soul_id", String(template.get("boss_soul_id", "")))
		enemy.set_meta("boss_soul_qty", int(template.get("boss_soul_qty", 1)))

		var e_skills: Array[SkillData] = []
		for path in template["skills"]:
			if ResourceLoader.exists(path):
				e_skills.append(load(path).duplicate())
			else:
				push_warning("CombatScene: Skill resource not found: %s" % path)
		enemy.skills = e_skills

		enemies_node.add_child(enemy)
		enemy.call("setup")
		_enemy_last_hp[enemy] = enemy.current_hp
		var captured_enemy: Node = enemy
		enemy.entity_died.connect(func(): _on_enemy_died_visual(captured_enemy))
		enemy.hp_changed.connect(_on_enemy_hp_changed.bind(captured_enemy))

		if _run_cfg and _run_cfg.has_method("has_modifier") and _run_cfg.call("has_modifier", "toxic_opening"):
			var poison := StatusEffect.new()
			poison.type = StatusEffect.Type.BLEED
			poison.duration = 2
			poison.value = 0.12
			enemy.apply_status(poison)

		if enemy_sprite_script:
			var anchor := Node2D.new()
			stage.add_child(anchor)
			_enemy_sprite_anchors.append(anchor)
			var spr: Node = enemy_sprite_script.new()
			spr.sprite_type = template.get("sprite_type", "thug")
			anchor.add_child(spr)


func _wire_combat_signals() -> void:
	combat_manager.connect("player_skill_animation", _on_player_skill_animation)
	combat_manager.connect("enemy_skill_animation", _on_enemy_skill_animation)
	combat_manager.connect("ally_skill_animation", _on_ally_skill_animation)
	combat_manager.connect("player_block_animation", _on_player_block_animation)
	combat_manager.connect("summon_requested", _on_summon_requested)
	combat_manager.connect("player_turn_started", _on_player_turn_started_visual)
	combat_manager.connect("enemy_turn_started", _on_enemy_turn_started_visual)
	player_node.hp_changed.connect(_on_player_hp_changed)
	player_node.entity_died.connect(_on_player_died_visual)


func _start_combat_flow() -> void:
	combat_manager.call("start_combat")
	combat_manager.connect("combat_ended", _on_combat_ended)


func _pick_background() -> void:
	var act: int = int(_em.current_act) if _em else 1
	var encounter_idx: int = int(_em.current_encounter) if _em else 0
	var by_act: Dictionary = {
		1: [BG_TEXTURE_PATHS[0]],
		2: [BG_TEXTURE_PATHS[1]],
		3: [BG_TEXTURE_PATHS[2]],
	}
	var source: Array = by_act.get(act, BG_TEXTURE_PATHS)
	if encounter_idx >= 5 and act >= 2:
		source = [BG_TEXTURE_PATHS[act - 1], BG_TEXTURE_PATHS[2]]
	var paths: Array[String] = []
	for p in source:
		if ResourceLoader.exists(p):
			paths.append(p)
	if paths.is_empty():
		for p in BG_TEXTURE_PATHS:
			if ResourceLoader.exists(p):
				paths.append(p)
	if paths.is_empty():
		push_error("CombatScene: No combat background textures found")
		return
	var choice: String = paths[randi() % paths.size()]
	background.texture = load(choice) as Texture2D


func _play_combat_music() -> void:
	var music: Node = get_node_or_null("/root/MusicManager")
	if music == null or not music.has_method("play_bgm"):
		return
	var key: String = "combat_theme"
	_final_boss_phase2_music_started = false
	var boss_fight: bool = _em and _em.has_method("is_boss_encounter") and bool(_em.call("is_boss_encounter"))
	if boss_fight:
		var act: int = int(_em.current_act) if _em else 1
		if _is_dragon_boss_fight() or act >= 3:
			key = "boss_final_phase1_theme"
		elif act == 2:
			key = "boss_act2_theme"
		else:
			key = "boss_act1_theme"
	music.call("play_bgm", key)


func _on_viewport_resized() -> void:
	_layout_stage()


func _layout_stage() -> void:
	var size: Vector2 = get_viewport().get_visible_rect().size
	var scale_f: float = clampf(
		base_sprite_scale * minf(size.x, size.y) / design_ref_min_size,
		sprite_scale_min,
		sprite_scale_max
	)
	if _player_sprite_anchor:
		_player_home_position = Vector2(size.x * player_x_fraction, size.y * floor_y_fraction)
		_player_home_position.y += battle_y_offset_px
		_player_home_position.y += player_ground_adjust_px
		if not _attack_anim_running:
			_player_sprite_anchor.position = _player_home_position
		_player_sprite_anchor.scale = Vector2(scale_f * player_scale_multiplier, scale_f * player_scale_multiplier)
	if _ally_sprite_anchor:
		_ally_sprite_anchor.position = _player_home_position + Vector2(92.0, 0.0)
		_ally_sprite_anchor.scale = Vector2(scale_f * 1.4, scale_f * 1.4)
	for i in _enemy_sprite_anchors.size():
		var anchor: Node2D = _enemy_sprite_anchors[i]
		anchor.position = Vector2(
			size.x * enemy_start_x_fraction + float(i) * size.x * enemy_spacing_fraction,
			size.y * floor_y_fraction
		)
		anchor.position.y += battle_y_offset_px
		anchor.scale = Vector2(-scale_f * enemy_scale_multiplier, scale_f * enemy_scale_multiplier)


func _log(msg: String) -> void:
	if DEBUG_SCENES:
		print(msg)


func _on_combat_ended(player_won: bool) -> void:
	if player_won:
		if _em and _is_dragon_boss_fight() and _em.has_method("mark_final_dragon_defeated"):
			_em.call("mark_final_dragon_defeated")
		var rolled_drops: Array[Dictionary] = []
		for enemy in enemies_node.get_children():
			if enemy.loot_table == null:
				continue
			var drops: Array[Dictionary] = enemy.loot_table.roll_drops()
			for entry in drops:
				rolled_drops.append(entry)
		if _run_inventory and not rolled_drops.is_empty():
			_run_inventory.call("apply_loot", rolled_drops)
		if _run_inventory:
			_grant_boss_soul_drop(_run_inventory)
			_grant_flagged_event_rewards(_run_inventory)

		if _em:
			for enemy in enemies_node.get_children():
				player_node.gold += enemy.gold_reward
				if _run_stats and _run_stats.has_method("record_gold_gain"):
					_run_stats.call("record_gold_gain", int(enemy.gold_reward))
				_em.add_xp(enemy.xp_reward)
			if _run_cfg and _run_cfg.has_method("has_modifier") and _run_cfg.call("has_modifier", "cursed_loot"):
				player_node.current_hp = maxi(1, player_node.current_hp - 2)
				player_node.hp_changed.emit(player_node.current_hp, player_node.stats.get_max_hp())
			player_node.level = _em.player_level
			player_node.set("xp", _em.player_xp)
			_em.save_player_state(player_node)
			await get_tree().create_timer(_post_combat_delay_sec(_em)).timeout
			_em.next_encounter_or_camp()
		else:
			await get_tree().create_timer(1.2).timeout
			get_tree().reload_current_scene()
	else:
		_show_game_over()


func _grant_boss_soul_drop(run_inventory: Node) -> void:
	var granted_souls: Dictionary = {}
	for enemy in enemies_node.get_children():
		var soul_id: String = String(enemy.get_meta("boss_soul_id", ""))
		if soul_id.is_empty():
			continue
		var qty: int = int(enemy.get_meta("boss_soul_qty", 1))
		granted_souls[soul_id] = int(granted_souls.get(soul_id, 0)) + maxi(1, qty)
	for soul_id in granted_souls.keys():
		var qty: int = int(granted_souls[soul_id])
		run_inventory.call("add_item", soul_id, qty)
		if _loot_toast and _loot_toast.has_method("show_message"):
			var label: String = soul_id.capitalize().replace("_", " ")
			var suffix: String = " x%d" % qty if qty > 1 else ""
			_loot_toast.call("show_message", "+%s%s" % [label, suffix])


func _is_dragon_boss_fight() -> bool:
	var team: Array = _encounter_config.get("team", [])
	for t in team:
		var d: Dictionary = t as Dictionary
		if String(d.get("sprite_type", "")) == "dragon":
			return true
	for enemy in enemies_node.get_children():
		if String(enemy.entity_name).to_lower().find("dragon") >= 0:
			return true
	return false


func _grant_flagged_event_rewards(run_inventory: Node) -> void:
	if _em == null or run_inventory == null or not _em.has_method("has_flag"):
		return
	if bool(_em.call("has_flag", "pending_humming_dagger")):
		run_inventory.call("add_item", "humming_dagger", 1)
		if _loot_toast and _loot_toast.has_method("show_message"):
			_loot_toast.call("show_message", "+Humming Dagger")
		if _em.has_method("clear_flag"):
			_em.call("clear_flag", "pending_humming_dagger")
	if bool(_em.call("has_flag", "pending_hollow_torch_loot")):
		_grant_event_chest_loot(run_inventory)
		if _em.has_method("clear_flag"):
			_em.call("clear_flag", "pending_hollow_torch_loot")


func _grant_event_chest_loot(run_inventory: Node) -> void:
	var gold_gain: int = randi_range(12, 28)
	if _em:
		_em.player_gold += gold_gain
	var rs: Node = get_node_or_null("/root/RunStats")
	if rs and rs.has_method("record_gold_gain"):
		rs.call("record_gold_gain", gold_gain)
	var possible: Array[Dictionary] = [
		{"item_id": "iron_fragment", "qty": 2},
		{"item_id": "slime_gel", "qty": 2},
		{"item_id": "goblin_leather", "qty": 1},
		{"item_id": "bandit_cloth", "qty": 1},
		{"item_id": "minor_healing_potion", "qty": 1},
	]
	possible.shuffle()
	var drops: Array = [possible[0], possible[1]]
	var summary: String = String(run_inventory.call("apply_loot", drops))
	if _loot_toast and _loot_toast.has_method("show_message"):
		var parts: PackedStringArray = ["+%d gold" % gold_gain]
		if not summary.is_empty():
			parts.append(summary)
		_loot_toast.call("show_message", ", ".join(parts))


func _show_game_over() -> void:
	combat_manager.set_process(false)
	combat_manager.set_process_input(false)
	if ResourceLoader.exists(DEATH_SCENE_PATH):
		get_tree().change_scene_to_file(DEATH_SCENE_PATH)
	else:
		get_tree().reload_current_scene()


func _on_player_skill_animation(skill_name: String, target) -> void:
	_enqueue_animation({"kind": "player", "skill_name": skill_name, "target": target})


func _run_player_skill_animation(skill_name: String, target) -> void:
	if _player_animator == null or _player_sprite_anchor == null:
		return
	if _player_animator.has_method("is_dead_locked") and bool(_player_animator.call("is_dead_locked")):
		return
	_anim_log("run player skill anim -> %s" % skill_name)
	_play_sfx("magic_charge" if _looks_magic_skill(skill_name) else "combat_slash", -5.0)
	_is_blocking_visual = false

	var target_anchor := _get_enemy_anchor_for_target(target)
	if target_anchor:
		_player_animator.call("face_toward", target_anchor.position.x - _player_sprite_anchor.position.x)
		var attack_pos := target_anchor.position + Vector2(-player_attack_offset_px, 0.0)
		var tw_in := create_tween()
		tw_in.tween_property(_player_sprite_anchor, "position", attack_pos, player_attack_move_sec * _anim_speed_mult).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		await tw_in.finished

	await _player_animator.call("play_skill_animation", skill_name)
	var tw_out := create_tween()
	tw_out.tween_property(_player_sprite_anchor, "position", _player_home_position, player_attack_move_sec * _anim_speed_mult).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await tw_out.finished

	if not _is_blocking_visual:
		_player_animator.call("play_idle")
	_anim_log("skill anim completed -> %s" % skill_name)


func _get_enemy_anchor_for_target(target) -> Node2D:
	var idx := enemies_node.get_children().find(target)
	if idx >= 0 and idx < _enemy_sprite_anchors.size():
		return _enemy_sprite_anchors[idx]
	return null


func _on_enemy_died_visual(enemy: Node) -> void:
	var anchor := _get_enemy_anchor_for_target(enemy)
	if anchor == null:
		return
	anchor.visible = false
	_play_sfx("combat_enemy_death", -4.0)


func _on_enemy_hp_changed(new_hp: int, _max_hp: int, enemy: Node) -> void:
	var last_hp: int = int(_enemy_last_hp.get(enemy, new_hp))
	if new_hp < last_hp:
		_play_sfx("combat_hit", -7.0, randf_range(0.94, 1.07))
		_impact_feedback(new_hp <= 0)
	if (not _final_boss_phase2_music_started) and _is_dragon_boss_fight():
		var enemy_name: String = String(enemy.entity_name).to_lower()
		if enemy_name.find("dragon") >= 0 and _max_hp > 0 and new_hp > 0 and new_hp <= int(round(float(_max_hp) * 0.5)):
			var music: Node = get_node_or_null("/root/MusicManager")
			if music and music.has_method("play_bgm"):
				music.call("play_bgm", "boss_final_phase2_theme")
				_final_boss_phase2_music_started = true
	_enemy_last_hp[enemy] = new_hp


func _get_late_enemy_scale(encounter_index: int) -> Dictionary:
	if _em:
		var act: int = int(_em.get("current_act"))
		if act >= 3:
			return {"hp_mult": 1.5, "dmg_mult": 1.5}
		if act >= 2:
			return {"hp_mult": 1.3, "dmg_mult": 1.3}
	# Fallback for any edge case where act tracking is unavailable.
	if encounter_index >= 10:
		return {"hp_mult": 1.5, "dmg_mult": 1.5}
	if encounter_index >= 5:
		return {"hp_mult": 1.3, "dmg_mult": 1.3}
	return {"hp_mult": 1.0, "dmg_mult": 1.0}


func _on_summon_requested(kind: String) -> void:
	if _ally_sprite_anchor:
		_ally_sprite_anchor.queue_free()
		_ally_sprite_anchor = null
	if _ally_node:
		_ally_node.queue_free()
		_ally_node = null

	var summon_script := load("res://scripts/entities/SummonAlly.gd") as Script
	if summon_script == null:
		return
	_ally_node = summon_script.new()
	_ally_node.name = "SummonAlly"
	stage.add_child(_ally_node)
	_ally_node.call("setup_summon", kind)
	_ally_node.entity_died.connect(_on_ally_died_visual)
	combat_manager.call("set_ally", _ally_node)

	_ally_sprite_anchor = Node2D.new()
	stage.add_child(_ally_sprite_anchor)
	var sprite := Sprite2D.new()
	var sprite_path := "res://resources/assets/sprites/summons/summon_servant.png"
	if kind == "prospective_knight":
		sprite_path = "res://resources/assets/sprites/summons/summon_prospective_knight.png"
	sprite.texture = _load_runtime_texture(sprite_path)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = true
	sprite.offset = Vector2(0.0, -32.0)
	_ally_sprite_anchor.add_child(sprite)
	_layout_stage()


func _on_ally_died_visual() -> void:
	if _ally_sprite_anchor:
		_ally_sprite_anchor.visible = false


func _on_ally_skill_animation(skill_name: String, _ally, target) -> void:
	if _ally_sprite_anchor == null:
		return
	var target_anchor := _get_enemy_anchor_for_target(target)
	if target_anchor == null:
		return
	_enqueue_animation({"kind": "ally", "skill_name": skill_name, "anchor": _ally_sprite_anchor, "target_anchor": target_anchor})


func _run_ally_skill_animation(skill_name: String, anchor: Node2D, target_anchor: Node2D) -> void:
	var home := anchor.position
	var attack_pos := target_anchor.position + Vector2(-ally_attack_offset_px, 0.0)
	_anim_log("ally attack anim -> %s" % skill_name)
	_play_sfx("combat_slash", -6.0, 1.05)
	var tw_in := create_tween()
	tw_in.tween_property(anchor, "position", attack_pos, ally_attack_move_sec * _anim_speed_mult).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await tw_in.finished
	var tw_out := create_tween()
	tw_out.tween_property(anchor, "position", home, ally_attack_move_sec * _anim_speed_mult).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await tw_out.finished


func _load_runtime_texture(path: String) -> Texture2D:
	var img := Image.new()
	if img.load(ProjectSettings.globalize_path(path)) == OK:
		return ImageTexture.create_from_image(img)
	return load(path) as Texture2D


func _on_enemy_skill_animation(skill_name: String, enemy) -> void:
	var anchor := _get_enemy_anchor_for_target(enemy)
	if anchor == null:
		return
	_enqueue_animation({"kind": "enemy", "skill_name": skill_name, "anchor": anchor})


func _run_enemy_skill_animation(skill_name: String, anchor: Node2D) -> void:
	if anchor.get_child_count() > 0:
		var sprite := anchor.get_child(0)
		if sprite and sprite.has_method("play_attack_animation_for_skill"):
			sprite.call("play_attack_animation_for_skill", skill_name)
		elif sprite and sprite.has_method("play_attack_animation"):
			sprite.call("play_attack_animation")
	var home := anchor.position
	var attack_pos := _player_home_position + Vector2(enemy_attack_offset_px, 0.0)
	_anim_log("enemy attack anim -> %s" % skill_name)
	_play_sfx("magic_fire" if _looks_magic_skill(skill_name) else "combat_slash", -6.0, 0.95)
	var tw_in := create_tween()
	tw_in.tween_property(anchor, "position", attack_pos, enemy_attack_move_sec * _anim_speed_mult).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await tw_in.finished
	var tw_out := create_tween()
	tw_out.tween_property(anchor, "position", home, enemy_attack_move_sec * _anim_speed_mult).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await tw_out.finished


func _enqueue_animation(entry: Dictionary) -> void:
	_anim_queue.append(entry)
	if _anim_worker_running:
		return
	_anim_worker_running = true
	_process_animation_queue()


func _process_animation_queue() -> void:
	while not _anim_queue.is_empty():
		var entry: Dictionary = _anim_queue.pop_front()
		_attack_anim_running = true
		match String(entry.get("kind", "")):
			"player":
				await _run_player_skill_animation(String(entry.get("skill_name", "")), entry.get("target"))
			"ally":
				await _run_ally_skill_animation(
					String(entry.get("skill_name", "")),
					entry.get("anchor") as Node2D,
					entry.get("target_anchor") as Node2D
				)
			"enemy":
				await _run_enemy_skill_animation(String(entry.get("skill_name", "")), entry.get("anchor") as Node2D)
			_:
				pass
		_attack_anim_running = false
		if _pending_turn_start_clear:
			_pending_turn_start_clear = false
			_is_blocking_visual = false
			if _player_animator:
				_player_animator.call("clear_block_hold")
	_anim_worker_running = false


func _on_player_block_animation() -> void:
	if _player_animator == null:
		return
	_anim_log("signal player_block_animation")
	_play_sfx("combat_block", -5.0)
	_is_blocking_visual = true
	_block_waiting_for_enemy_round = true
	_enemy_round_seen_since_block = false
	_player_animator.call("play_block_hold")


func _on_player_turn_started_visual() -> void:
	if _player_animator == null:
		return
	if _attack_anim_running:
		_pending_turn_start_clear = true
		_anim_log("signal player_turn_started deferred (attack running)")
		return
	if _is_blocking_visual and _block_waiting_for_enemy_round and not _enemy_round_seen_since_block:
		_anim_log("player_turn_started received before enemy round completed; keep block hold")
		return
	_anim_log("signal player_turn_started -> clear block hold")
	_is_blocking_visual = false
	_block_waiting_for_enemy_round = false
	_enemy_round_seen_since_block = false
	_player_animator.call("clear_block_hold")


func _on_enemy_turn_started_visual() -> void:
	if _block_waiting_for_enemy_round:
		_enemy_round_seen_since_block = true
		_anim_log("enemy round seen while blocking")


func _on_player_hp_changed(new_hp: int, _max_hp: int) -> void:
	if _last_player_hp < 0:
		_last_player_hp = new_hp
		return
	if new_hp < _last_player_hp and new_hp > 0 and _player_animator != null:
		_anim_log("hp drop %d -> %d : play hurt" % [_last_player_hp, new_hp])
		_play_sfx("combat_hit", -6.0, 0.92)
		_player_animator.call("play_hurt_once")
		_impact_feedback(false)
	_last_player_hp = new_hp


func _on_player_died_visual() -> void:
	if _player_animator != null:
		_anim_log("player_died -> play dead")
		_play_sfx("combat_enemy_death", -3.0, 0.85)
		_player_animator.call("play_dead_hold_last_frame")


func _apply_equipment_bonuses_to_player(player: Node, run_inventory: Node) -> void:
	if run_inventory == null or player == null or player.stats == null:
		return
	var bonuses: Dictionary = run_inventory.call("get_total_bonuses")
	player.stats.str_stat += int(bonuses.get("str_bonus", 0))
	player.stats.con += int(bonuses.get("con_bonus", 0))
	player.stats.max_hp += int(bonuses.get("max_hp_bonus", 0))
	player.stats.base_damage += int(bonuses.get("base_damage_bonus", 0))
	player.stats.block_chance = clampf(
		player.stats.block_chance + float(bonuses.get("block_chance_bonus", 0.0)),
		0.0,
		0.95
	)
	player.stats.block_damage_reduction = clampf(
		player.stats.block_damage_reduction + float(bonuses.get("block_reduction_bonus", 0.0)),
		0.0,
		0.95
	)
	player.current_hp = mini(player.current_hp, player.stats.get_max_hp())
	player.hp_changed.emit(player.current_hp, player.stats.get_max_hp())


func _anim_log(msg: String) -> void:
	if DEBUG_ANIM:
		print("[CombatAnim] ", msg)


func _looks_magic_skill(skill_name: String) -> bool:
	var s: String = skill_name.to_lower()
	return s.find("fire") >= 0 or s.find("magic") >= 0 or s.find("poison") >= 0 or s.find("thunder") >= 0


func _play_sfx(key: String, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	var sfx: Node = get_node_or_null("/root/SfxManager")
	if sfx and sfx.has_method("play_sfx"):
		sfx.call("play_sfx", key, volume_db, pitch)


func _impact_feedback(strong: bool) -> void:
	if strong:
		await get_tree().create_timer(0.025).timeout
	if _impact_tween and _impact_tween.is_running():
		_impact_tween.kill()
	var mag: float = 8.0 if strong else 4.0
	var steps: int = 5 if strong else 3
	_impact_tween = create_tween()
	for i in range(steps):
		var t: float = float(i) / float(maxi(1, steps - 1))
		var amp: float = lerpf(mag, 0.0, t)
		var x: float = sin(t * PI * 6.0) * amp
		var y: float = cos(t * PI * 5.0) * amp * 0.45
		_impact_tween.tween_property(stage, "position", Vector2(x, y), 0.018 + t * 0.01)
	_impact_tween.tween_property(stage, "position", Vector2.ZERO, 0.05).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _post_combat_delay_sec(em: Node) -> float:
	if em and bool(em.get("fast_mode_enabled")):
		return 0.35
	return 1.2


func _template_names(templates: Array) -> PackedStringArray:
	var a: PackedStringArray = []
	for t in templates:
		a.append(String((t as Dictionary).get("name", "?")))
	return a


func _apply_run_modifiers_to_player(player: Node, em: Node) -> void:
	if player == null or player.stats == null:
		return
	var run_cfg: Node = _run_cfg
	if run_cfg == null or not run_cfg.has_method("has_modifier"):
		return
	if run_cfg.call("has_modifier", "glass_cannon"):
		var current_max: int = player.stats.get_max_hp()
		var new_max: int = maxi(1, int(round(float(current_max) * 0.5)))
		player.stats.max_hp = maxi(1, new_max - (player.stats.con * 5))
		player.current_hp = mini(player.current_hp, player.stats.get_max_hp())
		player.hp_changed.emit(player.current_hp, player.stats.get_max_hp())
		if em:
			em.player_hp_carry = player.current_hp
