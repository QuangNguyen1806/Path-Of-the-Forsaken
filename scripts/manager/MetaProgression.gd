extends Node

const SAVE_PATH := "user://meta_save.json"
const SAVE_VERSION := 1

signal meta_changed

var forsaken_coins: int = 0
var owned_boons: Array[String] = []
var last_run_echoes: Array[String] = []


func _ready() -> void:
	load_data()


func load_data() -> void:
	forsaken_coins = 0
	owned_boons.clear()
	last_run_echoes.clear()
	if not FileAccess.file_exists(SAVE_PATH):
		save_data()
		return

	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		push_warning("MetaProgression: failed to open save file for read")
		return
	var parsed = JSON.parse_string(f.get_as_text())
	if not (parsed is Dictionary):
		push_warning("MetaProgression: save file is malformed, using defaults")
		return

	var d: Dictionary = parsed
	var _save_version: int = int(d.get("save_version", 0))
	forsaken_coins = maxi(0, int(d.get("forsaken_coins", 0)))
	var raw_boons: Array = d.get("owned_boons", [])
	for v in raw_boons:
		var boon_id := String(v)
		if BoonRegistry.is_valid_boon(boon_id) and not boon_id in owned_boons:
			owned_boons.append(boon_id)
	var raw_echoes: Array = d.get("last_run_echoes", [])
	for e in raw_echoes:
		var line: String = String(e)
		if not line.is_empty():
			last_run_echoes.append(line)
	meta_changed.emit()


func save_data() -> void:
	var d := {
		"save_version": SAVE_VERSION,
		"forsaken_coins": forsaken_coins,
		"owned_boons": owned_boons,
		"last_run_echoes": last_run_echoes,
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		push_warning("MetaProgression: failed to open save file for write")
		return
	f.store_string(JSON.stringify(d, "\t"))


func add_coins(amount: int) -> void:
	if amount <= 0:
		return
	forsaken_coins += amount
	save_data()
	meta_changed.emit()


func purchase_boon(boon_id: String) -> bool:
	if not BoonRegistry.is_valid_boon(boon_id):
		return false
	if boon_id in owned_boons:
		return false
	var boon := BoonRegistry.get_boon(boon_id)
	var cost: int = int(boon.get("cost", 0))
	if cost <= 0 or forsaken_coins < cost:
		return false
	forsaken_coins -= cost
	owned_boons.append(boon_id)
	save_data()
	meta_changed.emit()
	return true


func has_boon(boon_id: String) -> bool:
	return boon_id in owned_boons


func capture_run_echoes(flags: Array) -> void:
	last_run_echoes.clear()
	for f in flags:
		var flag: String = String(f)
		match flag:
			"fed_exile":
				last_run_echoes.append("A carving reads: \"Someone shared food when it mattered.\"")
			"left_message":
				last_run_echoes.append("A roadside stone says: \"Your words outlived your footsteps.\"")
			"killed_messenger":
				last_run_echoes.append("A rumor hangs in campfire smoke: \"A courier never reached the city.\"")
			"spared_messenger":
				last_run_echoes.append("A traveler mutters: \"An exile spared me once.\"")
			"shadowmarked":
				last_run_echoes.append("Char on old stone: \"The fog remembers your touch.\"")
			_:
				pass
	if last_run_echoes.is_empty():
		last_run_echoes.append("A weathered grave marker: \"The road remembers, even when names are gone.\"")
	save_data()
	meta_changed.emit()


func get_echo_line() -> String:
	if last_run_echoes.is_empty():
		return "A weathered marker stands by the path, unreadable except for one word: REMEMBER."
	return String(last_run_echoes[randi() % last_run_echoes.size()])


func get_coin_multiplier_bonus() -> float:
	var bonus: float = 0.0
	for boon_id in owned_boons:
		var effects: Dictionary = BoonRegistry.get_boon(boon_id).get("effects", {})
		bonus += float(effects.get("coin_mult_bonus", 0.0))
	return bonus


func get_run_start_bonuses() -> Dictionary:
	var out := {
		"max_hp_flat": 0,
		"max_hp_mult": 0.0,
		"power_flat": 0,
		"con_flat": 0,
		"camp_heal_bonus": 0.0,
		"one_time_revive_count": 0,
		"unspent_points_flat": 0,
		"check_bonus_flat": 0,
		"start_items": {},
		"combat_hooks": {
			"on_block_stamina": 0,
			"first_attack_flat_bonus": 0,
			"bloodlust_heal_on_early_kill": 0,
			"steel3_kill_stamina": 0,
			"revive_grants_max_hp_flat": 0,
			"long_walk_con_per_event": 0,
			"xp_per_unique_event": 0,
			"damage_mult_per_lore_shard": 0.0,
			"shadow_corrupt_power_flat": 0,
			"shadow_corrupt_max_hp_flat": 0,
			"void2_shadowmarked_skip_enemy_turn_once": false,
			"void3_weaken_final_boss": false,
			"wander2_camp_floor_ratio": 0.0,
		},
		"tag_counts": {"steel": 0, "wander": 0, "void": 0},
	}
	var steel_tags: int = 0
	var wander_tags: int = 0
	var void_tags: int = 0
	var steel_synergy_bonus: int = 0
	var wander3_revive_count_bonus: int = 0
	for boon_id in owned_boons:
		var effects: Dictionary = BoonRegistry.get_boon(boon_id).get("effects", {})
		out["max_hp_flat"] += int(effects.get("max_hp_flat", 0))
		out["max_hp_mult"] += float(effects.get("max_hp_mult", 0.0))
		out["power_flat"] += int(effects.get("power_flat", 0))
		out["camp_heal_bonus"] += float(effects.get("camp_heal_bonus", 0.0))
		out["unspent_points_flat"] += int(effects.get("unspent_points_flat", 0))
		var tag: String = String(effects.get("synergy_tag", ""))
		match tag:
			"steel":
				steel_tags += 1
			"wander":
				wander_tags += 1
			"void":
				void_tags += 1
		steel_synergy_bonus += int(effects.get("steel_synergy_power_flat", 0))
		wander3_revive_count_bonus = maxi(wander3_revive_count_bonus, int(effects.get("wander3_revive_count", 0)))
		var hooks: Dictionary = out.get("combat_hooks", {})
		hooks["on_block_stamina"] += int(effects.get("on_block_stamina_gain", 0))
		hooks["first_attack_flat_bonus"] += int(effects.get("first_attack_flat_bonus", 0))
		hooks["bloodlust_heal_on_early_kill"] += int(effects.get("bloodlust_heal_on_early_kill", 0))
		hooks["steel3_kill_stamina"] = maxi(int(hooks.get("steel3_kill_stamina", 0)), int(effects.get("steel3_kill_stamina", 0)))
		hooks["revive_grants_max_hp_flat"] += int(effects.get("revive_grants_max_hp_flat", 0))
		hooks["long_walk_con_per_event"] += int(effects.get("long_walk_con_per_event", 0))
		hooks["xp_per_unique_event"] += int(effects.get("xp_per_unique_event", 0))
		hooks["damage_mult_per_lore_shard"] += float(effects.get("damage_mult_per_lore_shard", 0.0))
		hooks["shadow_corrupt_power_flat"] += int(effects.get("shadow_corrupt_power_flat", 0))
		hooks["shadow_corrupt_max_hp_flat"] += int(effects.get("shadow_corrupt_max_hp_flat", 0))
		if bool(effects.get("void2_shadowmarked_skip_enemy_turn_once", false)):
			hooks["void2_shadowmarked_skip_enemy_turn_once"] = true
		if bool(effects.get("void3_weaken_final_boss", false)):
			hooks["void3_weaken_final_boss"] = true
		hooks["wander2_camp_floor_ratio"] = maxf(float(hooks.get("wander2_camp_floor_ratio", 0.0)), float(effects.get("wander2_camp_floor_ratio", 0.0)))
		out["combat_hooks"] = hooks
		out["check_bonus_flat"] += int(effects.get("nameless_check_bonus", 0))
		var start_items: Dictionary = out.get("start_items", {})
		var potion_qty: int = int(effects.get("start_item_minor_healing_potion", 0))
		if potion_qty > 0:
			start_items["minor_healing_potion"] = int(start_items.get("minor_healing_potion", 0)) + potion_qty
		out["start_items"] = start_items
		out["one_time_revive_count"] += int(effects.get("one_time_revive", 0))
	if steel_tags >= 2 and steel_synergy_bonus > 0:
		out["power_flat"] += steel_synergy_bonus
	if wander_tags >= 3 and wander3_revive_count_bonus > 0:
		out["one_time_revive_count"] = maxi(int(out.get("one_time_revive_count", 0)), wander3_revive_count_bonus)
	if int(out.get("one_time_revive_count", 0)) <= 0:
		out["one_time_revive_count"] = 0
	out["tag_counts"] = {"steel": steel_tags, "wander": wander_tags, "void": void_tags}
	return out
