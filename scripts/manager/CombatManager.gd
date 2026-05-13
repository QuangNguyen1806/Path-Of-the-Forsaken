class_name CombatManager
extends Node

signal player_turn_started
signal enemy_turn_started
signal combat_ended(player_won: bool)
signal log_message(text: String)
signal action_banner(text: String)
signal entities_updated
signal player_skill_animation(skill_name: String, target)
signal enemy_skill_animation(skill_name: String, enemy)
signal ally_skill_animation(skill_name: String, ally, target)
signal player_block_animation
signal summon_requested(kind: String)
signal ally_turn_started(ally)
signal ally_turn_ended
signal encounter_info_changed(text: String)
signal enemy_intents_changed(intents: Array)

const PLAYER_ATTACK_VISUAL_LEAD_SEC := 0.85
const ENEMY_ATTACK_VISUAL_LEAD_SEC := 0.36
const ALLY_ATTACK_VISUAL_LEAD_SEC := 0.36

enum State { AWAITING_PLAYER, PROCESSING, ENEMY_TURN, AWAITING_ALLY, WIN, LOSE }

var state: State = State.AWAITING_PLAYER
var player
var enemies: Array = []
var ally
var player_blocking: bool = false
var turn_number: int = 0
var encounter_config: Dictionary = {}
var _hazard_id: String = ""
var _template_id: String = "default"
var _wave_triggered: bool = false
var _run_cfg: Node
var _enemy_intents: Dictionary = {}
var _combat_hooks: Dictionary = {}
var _first_attack_spent: bool = false
var _skip_enemy_turn_once_available: bool = false
var _shadow_applied: bool = false

func setup(p, enemy_array: Array, config: Dictionary = {}) -> void:
	player = p
	enemies = enemy_array
	_run_cfg = get_node_or_null("/root/RunConfig")
	_enemy_intents.clear()
	_combat_hooks = {}
	_first_attack_spent = false
	_skip_enemy_turn_once_available = false
	_shadow_applied = false
	encounter_config = config.duplicate(true)
	_hazard_id = String(encounter_config.get("hazard", ""))
	_template_id = String(encounter_config.get("template", "default"))
	_wave_triggered = false
	player.entity_died.connect(_on_player_died)
	for e in enemies:
		e.entity_died.connect(_check_win_condition)
		e.entity_died.connect(_on_enemy_died_for_stats)
		e.entity_died.connect(_on_enemy_died_intent_refresh)
	encounter_info_changed.emit(get_encounter_brief())
	_load_boon_hooks()


func set_ally(new_ally) -> void:
	ally = new_ally

func start_combat() -> void:
	turn_number = 0
	_first_attack_spent = false
	log_message.emit("=== Battle Start! ===")
	if not _hazard_id.is_empty():
		log_message.emit("Hazard active: %s." % _hazard_id.capitalize())
	_begin_player_turn()

func get_alive_enemies() -> Array:
	return enemies.filter(func(e): return e.is_alive())

# --- PLAYER ACTIONS ---

func player_execute_skill(skill, target) -> void:
	if state != State.AWAITING_PLAYER:
		return
	var required_stamina: int = _effective_skill_cost(skill)
	if skill.cooldown_current > 0 or int(player.get("current_stamina")) < required_stamina:
		log_message.emit("Not enough stamina for %s." % skill.skill_name)
		return

	state = State.PROCESSING
	player.spend_stamina(required_stamina)
	skill.on_use()
	if skill.skill_name == "Summon Servant" or skill.skill_name == "Summon Prospective Knight":
		var kind := "prospective_knight" if skill.skill_name == "Summon Prospective Knight" else "servant"
		log_message.emit("You use %s." % skill.skill_name)
		action_banner.emit(skill.skill_name)
		summon_requested.emit(kind)
		entities_updated.emit()
		_begin_enemy_turn()
		return

	var total_dmg = 0
	for _i in range(skill.hit_count):
		var raw = int(player.stats.get_damage() * skill.damage_multiplier * player.get_outgoing_multiplier())
		if not _first_attack_spent:
			raw += int(_combat_hooks.get("first_attack_flat_bonus", 0))
		raw = int(round(float(raw) * _lore_damage_multiplier()))
		raw = _apply_defensive_modifiers(raw)
		var dealt = target.take_damage(raw)
		total_dmg += dealt
	_first_attack_spent = true
	if _hazard_id == "thorns":
		var thorn_dmg: int = player.take_damage(1)
		log_message.emit("Thorns bite back for %d damage." % thorn_dmg)
		if not player.is_alive():
			entities_updated.emit()
			return

	log_message.emit(
		"You attacked %s with %s for %d damage." % [target.entity_name, skill.skill_name, total_dmg]
	)
	_record_player_damage(total_dmg)
	action_banner.emit(skill.skill_name)
	player_skill_animation.emit(skill.skill_name, target)
	await get_tree().create_timer(PLAYER_ATTACK_VISUAL_LEAD_SEC).timeout
	_try_apply_effect(skill, target)
	entities_updated.emit()

	if state == State.WIN or state == State.LOSE:
		return
	_begin_enemy_turn()


func ally_execute_skill(skill, target) -> void:
	if state != State.AWAITING_ALLY or ally == null:
		return
	var required_stamina: int = _effective_skill_cost(skill)
	if skill.cooldown_current > 0 or int(ally.get("current_stamina")) < required_stamina:
		log_message.emit("%s lacks stamina for %s." % [ally.entity_name, skill.skill_name])
		return
	state = State.PROCESSING
	ally.spend_stamina(required_stamina)
	skill.on_use()
	action_banner.emit(skill.skill_name)
	ally_skill_animation.emit(skill.skill_name, ally, target)
	await get_tree().create_timer(ALLY_ATTACK_VISUAL_LEAD_SEC).timeout

	var total_dmg := 0
	for _i in range(skill.hit_count):
		var raw = int(ally.stats.get_damage() * skill.damage_multiplier * ally.get_outgoing_multiplier())
		raw = int(round(float(raw) * _lore_damage_multiplier()))
		raw = _apply_defensive_modifiers(raw)
		if String(player.entity_name) == "Commander":
			raw = int(round(raw * 1.20))
		var dealt = target.take_damage(raw)
		total_dmg += dealt
	if _hazard_id == "thorns":
		var ally_thorn: int = ally.take_damage(1)
		log_message.emit("%s is nicked by thorns for %d." % [ally.entity_name, ally_thorn])
	log_message.emit("%s used %s on %s for %d damage." % [ally.entity_name, skill.skill_name, target.entity_name, total_dmg])
	_record_player_damage(total_dmg)
	entities_updated.emit()
	if state == State.WIN or state == State.LOSE:
		return
	ally_turn_ended.emit()
	_begin_player_turn()

func player_use_focus() -> void:
	if state != State.AWAITING_PLAYER:
		return
	state = State.PROCESSING
	player.gain_stamina()
	log_message.emit("You focus... (+1 Stamina)")
	action_banner.emit("Focus")
	entities_updated.emit()
	_begin_enemy_turn()

func player_use_block() -> void:
	if state != State.AWAITING_PLAYER:
		return
	state = State.PROCESSING
	player_blocking = true
	log_message.emit("You raise your shield! (50% damage reduction this turn)")
	var on_block_stamina: int = _get_on_block_stamina_gain()
	if on_block_stamina > 0:
		player.current_stamina = mini(player.stats.max_stamina, player.current_stamina + on_block_stamina)
		log_message.emit("Bulwark boon grants +%d stamina." % on_block_stamina)
	action_banner.emit("Block")
	player_block_animation.emit()
	entities_updated.emit()
	_begin_enemy_turn()


func player_use_consumable_item(item: ItemData, run_inventory: Node) -> bool:
	if state != State.AWAITING_PLAYER or item == null or not item.is_consumable():
		EventDebug.log("CombatItem", "use consumable blocked", {"state": state, "item": item})
		return false
	if not run_inventory.call("remove_item", item.item_id, 1):
		EventDebug.log("CombatItem", "remove_item failed", item.item_id)
		return false
	var max_hp: int = player.stats.get_max_hp()
	var amt: int = item.heal_flat + int(round(float(max_hp) * item.heal_percent_of_max))
	if amt <= 0:
		amt = 1
	var pre_hp: int = player.current_hp
	player.heal(amt)
	var healed_now: int = maxi(0, player.current_hp - pre_hp)
	var run_stats: Node = get_node_or_null("/root/RunStats")
	if run_stats and run_stats.has_method("record_healed"):
		run_stats.call("record_healed", healed_now)
	EventDebug.log(
		"CombatItem",
		"used consumable",
		{
			"item_id": item.item_id,
			"heal_amount": amt,
			"hp_after": player.current_hp,
			"max_hp": max_hp,
		}
	)
	log_message.emit("You use %s (+%d HP)." % [item.display_name, amt])
	action_banner.emit("Item: %s" % item.display_name)
	entities_updated.emit()
	_begin_enemy_turn()
	return true

# --- TURN FLOW ---

func _begin_player_turn() -> void:
	turn_number += 1
	state = State.AWAITING_PLAYER
	player_blocking = false
	_apply_shadow_corruption_once()

	player.gain_stamina()
	_apply_hazard_tick()
	var msgs = player.process_status_effects()
	for m in msgs: log_message.emit(m)

	if not player.is_alive():
		return

	player.tick_all_cooldowns()
	entities_updated.emit()
	log_message.emit("Turn %d — Your move." % turn_number)
	_plan_enemy_intents()
	player_turn_started.emit()

func _begin_enemy_turn() -> void:
	if _skip_enemy_turn_once_available:
		_skip_enemy_turn_once_available = false
		log_message.emit("Void Resonance distorts time — enemies lose this turn.")
		_begin_player_turn()
		return
	state = State.ENEMY_TURN
	enemy_turn_started.emit()
	if _template_id == "waves" and not _wave_triggered and turn_number >= 3:
		_wave_triggered = true
		log_message.emit("A second wave surges through the enemy line!")
		for enemy in enemies:
			if enemy.is_alive():
				enemy.heal(4)

	for enemy in enemies:
		if not enemy.is_alive():
			continue

		enemy.gain_stamina()
		if _has_modifier("enemy_regen"):
			enemy.heal(2)
			log_message.emit("%s regains 2 HP." % enemy.entity_name)

		if enemy.is_stunned():
			log_message.emit("%s is stunned — loses their turn!" % enemy.entity_name)
			var stun_msgs = enemy.process_status_effects()
			for m in stun_msgs: log_message.emit(m)
			enemy.tick_all_cooldowns()
			entities_updated.emit()
			continue

		var msgs = enemy.process_status_effects()
		for m in msgs: log_message.emit(m)

		if not enemy.is_alive():
			continue

		enemy.tick_all_cooldowns()

		var skill = _consume_enemy_planned_skill(enemy)
		if skill == null:
			skill = enemy.choose_skill()
		if skill == null:
			log_message.emit("%s skips — no stamina." % enemy.entity_name)
			continue

		enemy.spend_stamina(skill.stamina_cost)
		skill.on_use()

		action_banner.emit(skill.skill_name)
		enemy_skill_animation.emit(skill.skill_name, enemy)
		await get_tree().create_timer(ENEMY_ATTACK_VISUAL_LEAD_SEC).timeout

		var target = _pick_enemy_target()
		var raw = int(enemy.stats.get_damage() * skill.damage_multiplier * enemy.get_outgoing_multiplier())
		if target == player and player_blocking:
			raw = maxi(1, int(raw * 0.5))
		raw = _apply_defensive_modifiers(raw)
		var dealt = target.take_damage(raw)
		if _hazard_id == "thorns":
			var enemy_thorn: int = enemy.take_damage(1)
			log_message.emit("%s takes %d thorn damage." % [enemy.entity_name, enemy_thorn])

		if target == player and player_blocking:
			log_message.emit(
				"%s used %s on you for %d damage (blocked — half)." % [enemy.entity_name, skill.skill_name, dealt]
			)
		elif target == player:
			log_message.emit("%s used %s on you for %d damage." % [enemy.entity_name, skill.skill_name, dealt])
		else:
			log_message.emit("%s used %s on %s for %d damage." % [enemy.entity_name, skill.skill_name, target.entity_name, dealt])

		_try_apply_effect(skill, target)
		entities_updated.emit()
		_emit_enemy_intents_changed()

		if not player.is_alive():
			return

	if ally != null and ally.is_alive():
		_begin_ally_turn()
	else:
		_begin_player_turn()

# --- HELPERS ---

func _try_apply_effect(skill, target) -> void:
	var etype = skill.get("effect_type")
	if etype == null or int(etype) == int(SkillData.EffectType.NONE):
		return
	var effect_map := {
		int(SkillData.EffectType.BLEED): StatusEffect.Type.BLEED,
		int(SkillData.EffectType.STUN): StatusEffect.Type.STUN,
		int(SkillData.EffectType.WEAKEN): StatusEffect.Type.WEAKEN,
	}
	if not effect_map.has(int(etype)):
		return
	var effect = StatusEffect.new()
	effect.duration = skill.get("effect_duration")
	effect.value    = skill.get("effect_value")
	effect.type = effect_map[int(etype)]
	target.apply_status(effect)
	log_message.emit("%s is now %s!" % [target.entity_name, effect.get_display_name()])


func _pick_enemy_target():
	if ally != null and ally.is_alive() and randi() % 2 == 0:
		return ally
	return player


func _has_modifier(mod_id: String) -> bool:
	return _run_cfg != null and _run_cfg.has_method("has_modifier") and bool(_run_cfg.call("has_modifier", mod_id))


func _effective_skill_cost(skill) -> int:
	var extra: int = 1 if _has_modifier("stamina_tax") else 0
	return int(skill.stamina_cost) + extra


func _get_on_block_stamina_gain() -> int:
	var meta: Node = get_node_or_null("/root/MetaProgression")
	if meta == null or not meta.has_method("get_run_start_bonuses"):
		return 0
	var boons: Dictionary = meta.get_run_start_bonuses()
	var hooks: Dictionary = boons.get("combat_hooks", {})
	return maxi(0, int(hooks.get("on_block_stamina", 0)))


func _plan_enemy_intents() -> void:
	_enemy_intents.clear()
	for enemy in enemies:
		if enemy == null or not enemy.is_alive():
			continue
		var choices: Array = []
		for skill in enemy.skills:
			if skill == null:
				continue
			if skill.cooldown_current > 0:
				continue
			if int(enemy.get("current_stamina")) < int(skill.stamina_cost):
				continue
			choices.append(skill)
		if choices.is_empty():
			continue
		var chosen = choices[randi() % choices.size()]
		_enemy_intents[enemy] = chosen
	_emit_enemy_intents_changed()


func _consume_enemy_planned_skill(enemy):
	if enemy == null:
		return null
	if not _enemy_intents.has(enemy):
		return null
	var planned = _enemy_intents[enemy]
	_enemy_intents.erase(enemy)
	return planned


func _emit_enemy_intents_changed() -> void:
	var payload: Array[Dictionary] = []
	for enemy in _enemy_intents.keys():
		var skill = _enemy_intents[enemy]
		if enemy == null or skill == null:
			continue
		payload.append(
			{
				"enemy": enemy,
				"skill_name": String(skill.skill_name),
				"damage_multiplier": float(skill.damage_multiplier),
				"effect_type": int(skill.effect_type),
			}
		)
	enemy_intents_changed.emit(payload)


func _begin_ally_turn() -> void:
	if ally == null or not ally.is_alive():
		_begin_player_turn()
		return
	state = State.AWAITING_ALLY
	ally.gain_stamina()
	var msgs = ally.process_status_effects()
	for m in msgs: log_message.emit(m)
	ally.tick_all_cooldowns()
	entities_updated.emit()
	log_message.emit("%s's move." % ally.entity_name)
	ally_turn_started.emit(ally)

func _check_win_condition() -> void:
	entities_updated.emit()
	if get_alive_enemies().is_empty():
		_enemy_intents.clear()
		_emit_enemy_intents_changed()
		state = State.WIN
		log_message.emit("All enemies defeated!")
		combat_ended.emit(true)

func _on_player_died() -> void:
	var meta: Node = get_node_or_null("/root/MetaProgression")
	var run_stats: Node = get_node_or_null("/root/RunStats")
	if player != null and meta and meta.has_method("get_run_start_bonuses") and run_stats and run_stats.has_method("can_consume_revive"):
		var boons: Dictionary = meta.get_run_start_bonuses()
		var revive_count: int = int(boons.get("one_time_revive_count", 0))
		if revive_count > 0 and bool(run_stats.call("can_consume_revive", revive_count)):
			var hooks: Dictionary = boons.get("combat_hooks", {})
			var max_hp_boost: int = int(hooks.get("revive_grants_max_hp_flat", 0))
			if max_hp_boost > 0:
				player.stats.max_hp += max_hp_boost
			player.current_hp = 1
			player.hp_changed.emit(1, player.stats.get_max_hp())
			log_message.emit("Survivor's Blood drags you back to your feet.")
			entities_updated.emit()
			return
	state = State.LOSE
	_enemy_intents.clear()
	_emit_enemy_intents_changed()
	if player != null:
		player.current_hp = 0
		player.hp_changed.emit(0, player.stats.get_max_hp())
	log_message.emit("You have fallen...")
	entities_updated.emit()
	combat_ended.emit(false)


func _apply_hazard_tick() -> void:
	if _hazard_id == "flames":
		var pool: Array = [player]
		for e in enemies:
			if e.is_alive():
				pool.append(e)
		if ally != null and ally.is_alive():
			pool.append(ally)
		if pool.is_empty():
			return
		var idx: int = randi() % pool.size()
		var target = pool[idx]
		var dealt: int = target.take_damage(1)
		log_message.emit("Flames scorch %s for %d damage." % [target.entity_name, dealt])
	elif _hazard_id == "spring_blessing":
		var heal_amt: int = 2
		var pre_hp: int = player.current_hp
		player.heal(heal_amt)
		var actual_heal: int = maxi(0, player.current_hp - pre_hp)
		var run_stats: Node = get_node_or_null("/root/RunStats")
		if run_stats and run_stats.has_method("record_healed"):
			run_stats.call("record_healed", actual_heal)
		log_message.emit("Spring blessing restores %d HP." % heal_amt)


func _apply_defensive_modifiers(raw: int) -> int:
	if _hazard_id == "ward" and turn_number <= 2:
		return maxi(1, int(round(float(raw) * 0.8)))
	return raw


func get_encounter_brief() -> String:
	var bits: PackedStringArray = []
	if not _template_id.is_empty() and _template_id != "default":
		bits.append("Template: %s" % _template_id.capitalize())
	if not _hazard_id.is_empty():
		bits.append("Hazard: %s" % _hazard_id.capitalize())
	if bits.is_empty():
		return "Template: Standard"
	return " | ".join(bits)


func _on_enemy_died_for_stats() -> void:
	var run_stats: Node = get_node_or_null("/root/RunStats")
	if run_stats and run_stats.has_method("record_enemy_kill"):
		run_stats.call("record_enemy_kill")
	if player != null and player.is_alive():
		if turn_number <= 3:
			var bloodlust_heal: int = int(_combat_hooks.get("bloodlust_heal_on_early_kill", 0))
			if bloodlust_heal > 0:
				player.heal(bloodlust_heal)
				log_message.emit("Bloodlust surges: +%d HP." % bloodlust_heal)
		var stamina_gain: int = int(_combat_hooks.get("steel3_kill_stamina", 0))
		if stamina_gain > 0 and int(_steel_tag_count()) >= 3:
			player.current_stamina = mini(player.stats.max_stamina, player.current_stamina + stamina_gain)
			player.stamina_changed.emit(player.current_stamina, player.stats.max_stamina)
			log_message.emit("Iron Tide grants +%d stamina." % stamina_gain)


func _record_player_damage(total_dmg: int) -> void:
	if total_dmg <= 0:
		return
	var run_stats: Node = get_node_or_null("/root/RunStats")
	if run_stats and run_stats.has_method("record_damage_dealt"):
		run_stats.call("record_damage_dealt", total_dmg)


func _on_enemy_died_intent_refresh() -> void:
	_plan_enemy_intents()


func _load_boon_hooks() -> void:
	var meta: Node = get_node_or_null("/root/MetaProgression")
	if meta == null or not meta.has_method("get_run_start_bonuses"):
		return
	var boons: Dictionary = meta.get_run_start_bonuses()
	_combat_hooks = boons.get("combat_hooks", {})
	var tags: Dictionary = boons.get("tag_counts", {})
	var void_count: int = int(tags.get("void", 0))
	if bool(_combat_hooks.get("void2_shadowmarked_skip_enemy_turn_once", false)) and void_count >= 2:
		var em: Node = get_node_or_null("/root/EncounterManager")
		if em and em.has_method("has_flag") and bool(em.call("has_flag", "shadowmarked")):
			_skip_enemy_turn_once_available = true


func _lore_damage_multiplier() -> float:
	var per_shard: float = float(_combat_hooks.get("damage_mult_per_lore_shard", 0.0))
	if per_shard <= 0.0:
		return 1.0
	var rs: Node = get_node_or_null("/root/RunStats")
	if rs == null:
		return 1.0
	var lore_count: int = int((rs as Node).get("lore_shards").size()) if rs.get("lore_shards") != null else 0
	return 1.0 + (per_shard * float(lore_count))


func _steel_tag_count() -> int:
	var meta: Node = get_node_or_null("/root/MetaProgression")
	if meta == null or not meta.has_method("get_run_start_bonuses"):
		return 0
	var boons: Dictionary = meta.get_run_start_bonuses()
	var tags: Dictionary = boons.get("tag_counts", {})
	return int(tags.get("steel", 0))


func _apply_shadow_corruption_once() -> void:
	if _shadow_applied:
		return
	var em: Node = get_node_or_null("/root/EncounterManager")
	if em == null or not em.has_method("has_flag"):
		return
	if not bool(em.call("has_flag", "killed_messenger")):
		return
	var power_bonus: int = int(_combat_hooks.get("shadow_corrupt_power_flat", 0))
	var hp_delta: int = int(_combat_hooks.get("shadow_corrupt_max_hp_flat", 0))
	if power_bonus == 0 and hp_delta == 0:
		return
	player.stats.str_stat += power_bonus
	player.stats.max_hp += hp_delta
	player.current_hp = mini(player.current_hp, player.stats.get_max_hp())
	player.hp_changed.emit(player.current_hp, player.stats.get_max_hp())
	log_message.emit("Accord's Shadow twists your strength.")
	_shadow_applied = true
