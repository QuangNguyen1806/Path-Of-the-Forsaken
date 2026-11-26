# EncounterManager — autoload singleton that owns the full run state.
# Register in Project > Project Settings > AutoLoad:
#   Path : res://scripts/manager/EncounterManager.gd
#   Name : EncounterManager
class_name Encounter_Manager
extends Node

const TOTAL_ENCOUNTERS: int = 15
const ACT_COUNT: int = 3
const ENCOUNTERS_PER_ACT: Array[int] = [5, 5, 5]

const XP_TO_LEVEL: Array = [0, 0, 7, 15, 25, 35, 50, 70, 90, 120, 150]

# ── Persistent run state ───────────────────────────────────────────────────────
var current_encounter: int = 0
var player_hp_carry:   int = -1
var player_gold:       int = 0
var player_xp:         int = 0
var player_level:      int = 1
var player_con:        int = 0
var player_power:      int = 0
var unspent_points:    int = 0
var player_class:      String = "Knight"
var current_act: int = 1
var encounters_in_act: int = 0
var pending_boss_event_id: String = ""
var _last_selected_was_boss: bool = false
var fast_mode_enabled: bool = false
var run_flags: Dictionary = {}
var run_counters: Dictionary = {}
var seen_checks: Dictionary = {}
var seen_event_counts: Dictionary = {}

# ── Route / event / shop (post-camp flow) ─────────────────────────────────────
const SEEN_NOT_PICKED_MULT: float = 0.35
const ROUTE_OFFER_SIZE: int = 3
const ROUTE_SCENE_PATH: String = "res://scenes/routes/RouteScene.tscn"
const EVENT_SCENE_PATH: String = "res://scenes/events/EventScene.tscn"
const SHOP_SCENE_PATH: String = "res://scenes/shop/ShopScene.tscn"

## Picked route cards are excluded for the rest of the run. Skipped offers get a weight penalty.
var picked_route_event_ids: Array[String] = []
## event_id -> true if shown on a route and not chosen (applies SEEN_NOT_PICKED_MULT next roll).
var seen_not_picked_ids: Dictionary = {}

## Active narrative event (set when leaving route picker).
var active_event_id: String = ""
var active_event_step_id: String = ""

## Optional enemy team for the *next* combat (after an event/shop). Consumed in CombatScene.
var event_combat_override: Array = []
var event_combat_config: Dictionary = {}
var current_battle_mod: String = ""

## Shop opened from an event; consumed by ShopScene.
var pending_shop_listings: Array[Dictionary] = []
var pending_shop_fight_key: String = "" ## Passed to EnemyPool.templates_for_route_event after shop, or "" for default encounter spawn.
var pending_shop_title: String = "Shop"
var pending_shop_bg_path: String = "res://resources/assets/background/bg_shop.png"

# ── Scene paths ────────────────────────────────────────────────────────────────
const COMBAT_SCENE_PATH : String = "res://scenes/combat/CombatScene.tscn"
const CAMP_SCENE_PATH   : String = "res://scenes/camp/CampScene.tscn"
const VICTORY_SCENE_PATH: String = "res://scenes/victory/VictoryScene.tscn"
const MAIN_MENU_SCENE_PATH: String = "res://scenes/main_menu/MainMenu.tscn"

func _ready() -> void:
	print("[EncounterManager] Autoload _ready() — node is live at /root/EncounterManager")
	print("[EncounterManager] COMBAT_SCENE_PATH = ", COMBAT_SCENE_PATH, " → exists=", ResourceLoader.exists(COMBAT_SCENE_PATH))
	print("[EncounterManager] CAMP_SCENE_PATH   = ", CAMP_SCENE_PATH,   " → exists=", ResourceLoader.exists(CAMP_SCENE_PATH))
	print("[EncounterManager] VICTORY_SCENE_PATH = ", VICTORY_SCENE_PATH, " → exists=", ResourceLoader.exists(VICTORY_SCENE_PATH))
	print("[EncounterManager] MAIN_MENU_SCENE_PATH = ", MAIN_MENU_SCENE_PATH, " → exists=", ResourceLoader.exists(MAIN_MENU_SCENE_PATH))

func start_run() -> void:
	print("[EncounterManager] start_run() called — resetting all run state")
	current_encounter = 0
	player_hp_carry   = -1
	player_gold       = 0
	player_xp         = 0
	player_level      = 1
	player_con        = 0
	player_power      = 0
	unspent_points    = 0
	player_class      = "Knight"
	current_act = 1
	encounters_in_act = 0
	pending_boss_event_id = ""
	_last_selected_was_boss = false
	run_flags.clear()
	run_counters.clear()
	seen_checks.clear()
	seen_event_counts.clear()
	current_battle_mod = ""
	event_combat_config.clear()
	_clear_route_and_event_state()

	var run_config: Node = get_node_or_null("/root/RunConfig")
	if run_config:
		if run_config.has_method("set_selected_class") and String(run_config.get("selected_class")).is_empty():
			run_config.call("set_selected_class", "Knight")
		player_class = String(run_config.get("selected_class"))
		if player_class.is_empty():
			player_class = "Knight"
	else:
		player_class = "Knight"

	var run_stats: Node = get_node_or_null("/root/RunStats")
	if run_stats and run_stats.has_method("reset_for_new_run"):
		run_stats.call("reset_for_new_run")
		run_stats.call("update_progress", current_act, current_encounter + 1)

	var run_inventory: Node = get_node_or_null("/root/RunInventory")
	if run_inventory:
		run_inventory.call("clear_for_new_run")

	var meta: Node = get_node_or_null("/root/MetaProgression")
	if meta and meta.has_method("get_run_start_bonuses"):
		var boons: Dictionary = meta.get_run_start_bonuses()
		player_power += int(boons.get("power_flat", 0))
		player_con += int(boons.get("con_flat", 0))
		unspent_points += int(boons.get("unspent_points_flat", 0))
		player_hp_carry = -1
		if run_inventory:
			var start_items: Dictionary = boons.get("start_items", {})
			for item_id in start_items.keys():
				var qty: int = int(start_items.get(item_id, 0))
				if qty > 0:
					run_inventory.call("add_item", String(item_id), qty)

	if run_config and run_config.has_method("has_modifier"):
		if run_config.call("has_modifier", "extra_gold"):
			player_gold += 40
	print("[EncounterManager] Run state reset complete → going to combat")
	_go_to_combat()

func next_encounter_or_camp() -> void:
	print("[EncounterManager] next_encounter_or_camp() called")
	print("[EncounterManager] current_encounter BEFORE increment = ", current_encounter)
	current_encounter += 1
	encounters_in_act += 1
	if _last_selected_was_boss:
		_advance_act_after_boss()
	elif pending_boss_event_id.is_empty() and encounters_in_act >= get_encounters_required_for_current_act():
		pending_boss_event_id = EventLibrary.get_act_boss_event_id(current_act)
	_last_selected_was_boss = false
	print("[EncounterManager] current_encounter AFTER increment = ", current_encounter)
	print("[EncounterManager] TOTAL_ENCOUNTERS = ", TOTAL_ENCOUNTERS)

	if current_encounter >= TOTAL_ENCOUNTERS:
		if has_defeated_final_dragon():
			print("[EncounterManager] All encounters done and dragon defeated → going to VICTORY")
			_go_to_victory()
			return
		pending_boss_event_id = EventLibrary.get_act_boss_event_id(ACT_COUNT)
		current_encounter = TOTAL_ENCOUNTERS - 1
		print("[EncounterManager] Victory blocked until dragon is defeated → forcing final boss route")
		if should_skip_camp():
			_go_to_route()
		else:
			_go_to_camp()
		return
	else:
		var run_stats: Node = get_node_or_null("/root/RunStats")
		if run_stats and run_stats.has_method("update_progress"):
			run_stats.call("update_progress", current_act, current_encounter + 1)
		if should_skip_camp():
			print("[EncounterManager] Ironclad active → skipping camp, going to route")
			_go_to_route()
		else:
			print("[EncounterManager] More encounters remain → going to CAMP")
			_go_to_camp()

func continue_after_camp() -> void:
	print("[EncounterManager] continue_after_camp() → route pick")
	_go_to_route()


func _clear_route_and_event_state() -> void:
	EventDebug.log("Encounter", "clear_route_and_event_state (picked/seen/active/shop/override reset)")
	picked_route_event_ids.clear()
	seen_not_picked_ids.clear()
	active_event_id = ""
	active_event_step_id = ""
	event_combat_override.clear()
	event_combat_config.clear()
	pending_shop_listings.clear()
	pending_shop_fight_key = ""
	pending_shop_title = "Shop"
	pending_shop_bg_path = "res://resources/assets/background/bg_shop.png"
	current_battle_mod = ""


func _go_to_route() -> void:
	if not ResourceLoader.exists(ROUTE_SCENE_PATH):
		push_error("[EncounterManager] RouteScene missing — falling back to combat")
		EventDebug.log("Encounter", "_go_to_route: RouteScene missing → combat")
		_go_to_combat()
		return
	EventDebug.log("Encounter", "scene → RouteScene", ROUTE_SCENE_PATH)
	get_tree().change_scene_to_file(ROUTE_SCENE_PATH)


## Weighted sample of route cards (see plan). Returns Array of entry dicts from EventLibrary pool.
func sample_route_offer() -> Array[Dictionary]:
	EventDebug.log(
		"RoutePool",
		"sample_route_offer",
		{
			"current_encounter": current_encounter,
			"exclude_picked": picked_route_event_ids.duplicate(),
			"seen_not_picked_ids": seen_not_picked_ids.duplicate(),
		}
	)
	var pool: Array = EventLibrary.get_forest_pool()
	if not pending_boss_event_id.is_empty():
		for entry in pool:
			if String((entry as Dictionary).get("event_id", "")) == pending_boss_event_id:
				EventDebug.log("RoutePool", "mandatory boss offer", {"event_id": pending_boss_event_id})
				return [entry]
	var eligible: Array[Dictionary] = []
	for entry in pool:
		var eid: String = String(entry.get("event_id", ""))
		if eid.is_empty():
			continue
		if bool(entry.get("is_boss", false)):
			continue
		if int(entry.get("act", 1)) != current_act:
			continue
		var required_flag: String = String(entry.get("requires_flag", ""))
		if not required_flag.is_empty() and not has_flag(required_flag):
			continue
		if eid in picked_route_event_ids and not _is_repeatable_route_event(eid):
			continue
		## Show only when `current_encounter` (1-based run index after wins) is high enough.
		if current_encounter < int(entry.get("min_encounter", 0)):
			continue
		var w0: float = float(entry.get("base_weight", 1.0))
		var seen_penalty: bool = eid in seen_not_picked_ids
		if seen_penalty:
			w0 *= SEEN_NOT_PICKED_MULT
		var seen_count: int = get_event_seen_count(eid)
		w0 = maxf(1.0, w0 - float(seen_count * 1.5))
		w0 *= _event_build_bias(eid)
		var relic_stress: int = get_counter("relic_stress")
		if relic_stress > 0:
			if String(entry.get("arc_id", "")) == "relic_arc":
				w0 *= 1.0 + (0.12 * float(relic_stress))
			if eid in ["evt_haunted", "evt_boss_haunted"]:
				w0 *= 1.0 + (0.08 * float(relic_stress))
		var row: Dictionary = (entry as Dictionary).duplicate()
		row["_eff_weight"] = w0
		eligible.append(row)
	var weight_summary: Dictionary = {}
	for row2 in eligible:
		weight_summary[String(row2.get("event_id", ""))] = row2.get("_eff_weight", 0.0)
	EventDebug.log("RoutePool", "eligible after filters", {"count": eligible.size(), "eff_weights": weight_summary})
	var result: Array[Dictionary] = []
	var k: int = mini(ROUTE_OFFER_SIZE, eligible.size())
	# Need fallbacks if pool thin
	if eligible.is_empty():
		var fb0: Array[Dictionary] = EventLibrary.get_fallback_route_cards(ROUTE_OFFER_SIZE)
		EventDebug.log("RoutePool", "eligible empty → fallbacks only", fb0)
		return fb0
	for pick_n in range(k):
		var total_w: float = 0.0
		for row in eligible:
			total_w += float(row.get("_eff_weight", 1.0))
		if total_w <= 0.0:
			break
		var r: float = randf() * total_w
		var acc: float = 0.0
		var pick_idx: int = -1
		for j in range(eligible.size()):
			acc += float(eligible[j].get("_eff_weight", 1.0))
			if r <= acc:
				pick_idx = j
				break
		if pick_idx < 0:
			pick_idx = 0
		var chosen: Dictionary = eligible[pick_idx]
		var cid: String = String(chosen.get("event_id", ""))
		EventDebug.log("RoutePool", "weighted pick %d" % (pick_n + 1), {"picked_id": cid, "roll": r, "total_w": total_w})
		result.append(chosen)
		# remove same event from this offer (no replacement)
		var next_eligible: Array[Dictionary] = []
		for row in eligible:
			if String(row.get("event_id", "")) == cid:
				continue
			next_eligible.append(row)
		eligible = next_eligible
	while result.size() > ROUTE_OFFER_SIZE:
		result.pop_back()
	var final_ids: PackedStringArray = []
	for e in result:
		final_ids.append(String(e.get("event_id", "")))
	EventDebug.log("RoutePool", "final offer (card order)", final_ids)
	return result


func _event_build_bias(event_id: String) -> float:
	var checks: Array[Dictionary] = EventLibrary.get_event_checks(event_id)
	if checks.is_empty():
		return 1.0
	var bias: float = 1.0
	for row in checks:
		var kind: String = String((row as Dictionary).get("check", ""))
		var threshold: int = int((row as Dictionary).get("threshold", 0))
		match kind:
			"STR":
				if player_power >= threshold:
					bias *= 1.18
			"CON":
				if player_con >= threshold:
					bias *= 1.18
	return clampf(bias, 1.0, 1.45)


## Call when player commits a card. `offered_ids` = all event_ids shown this screen.
func commit_route_selection(offered_event_ids: Array[String], picked_event_id: String) -> void:
	EventDebug.log(
		"RoutePick",
		"commit_route_selection",
		{"offered": offered_event_ids, "picked": picked_event_id}
	)
	for eid in offered_event_ids:
		if eid != picked_event_id and not eid.is_empty():
			seen_not_picked_ids[eid] = true
	if seen_not_picked_ids.has(picked_event_id):
		seen_not_picked_ids.erase(picked_event_id)
	if not _is_repeatable_route_event(picked_event_id) and not picked_event_id in picked_route_event_ids:
		picked_route_event_ids.append(picked_event_id)
	var selected_meta: Dictionary = EventLibrary.get_route_meta(picked_event_id)
	_last_selected_was_boss = bool(selected_meta.get("is_boss", false))
	if _last_selected_was_boss:
		pending_boss_event_id = ""
	active_event_id = picked_event_id
	var prev_seen: int = int(seen_event_counts.get(picked_event_id, 0))
	seen_event_counts[picked_event_id] = prev_seen + 1
	if prev_seen == 0:
		var meta: Node = get_node_or_null("/root/MetaProgression")
		if meta and meta.has_method("get_run_start_bonuses"):
			var hooks: Dictionary = meta.call("get_run_start_bonuses").get("combat_hooks", {})
			var xp_bonus: int = int(hooks.get("xp_per_unique_event", 0))
			if xp_bonus > 0:
				add_xp(xp_bonus)
	var data: Dictionary = EventLibrary.get_event_data(picked_event_id)
	active_event_step_id = String(data.get("start", "start"))
	EventDebug.log(
		"RoutePick",
		"state after commit",
		{
			"active_event_id": active_event_id,
			"active_event_step_id": active_event_step_id,
			"picked_route_event_ids": picked_route_event_ids.duplicate(),
			"seen_not_picked_ids": seen_not_picked_ids.duplicate(),
		}
	)


func go_to_event_scene() -> void:
	if not ResourceLoader.exists(EVENT_SCENE_PATH):
		EventDebug.log("Encounter", "EventScene missing → finish_event_to_combat(forest_medium)")
		finish_event_to_combat("forest_medium")
		return
	EventDebug.log("Encounter", "scene → EventScene", EVENT_SCENE_PATH)
	get_tree().change_scene_to_file(EVENT_SCENE_PATH)


func _is_repeatable_route_event(event_id: String) -> bool:
	var meta: Dictionary = EventLibrary.get_route_meta(event_id)
	if bool(meta.get("once_per_run", false)):
		return false
	return String(meta.get("category", "")) == "shop"


## Set enemy templates for the next combat (cleared after read in CombatScene).
func set_next_combat_override(templates: Array) -> void:
	event_combat_override = templates
	event_combat_config = {"team": templates, "template": "default", "hazard": String(current_battle_mod)}


func take_event_combat_override() -> Array:
	if not event_combat_config.is_empty():
		var team: Array = event_combat_config.get("team", [])
		var old_cfg: Dictionary = event_combat_config.duplicate(true)
		event_combat_config.clear()
		current_battle_mod = ""
		EventDebug.log("CombatSpawn", "take_event_combat_override from config", old_cfg)
		return team
	var t: Array = event_combat_override
	event_combat_override = []
	if t.size() > 0:
		var names: PackedStringArray = []
		for tmpl in t:
			names.append(String((tmpl as Dictionary).get("name", "?")))
		EventDebug.log("CombatSpawn", "take_event_combat_override (consumed)", {"enemies": names})
	else:
		EventDebug.log("CombatSpawn", "take_event_combat_override (empty — use default encounter table)")
	return t


func take_encounter_config() -> Dictionary:
	if event_combat_config.is_empty():
		return {}
	var cfg: Dictionary = event_combat_config.duplicate(true)
	event_combat_config.clear()
	current_battle_mod = ""
	EventDebug.log("CombatSpawn", "take_encounter_config (consumed)", cfg)
	return cfg


func begin_event_shop(
	shop_listings: Array,
	post_combat_fight_key: String = "",
	shop_title: String = "Shop",
	shop_bg_path: String = "res://resources/assets/background/bg_shop.png"
) -> void:
	if is_shop_disabled():
		EventDebug.log("Shop", "begin_event_shop blocked by no_shop modifier → combat")
		finish_event_to_combat(post_combat_fight_key)
		return
	pending_shop_listings = shop_listings as Array[Dictionary]
	pending_shop_fight_key = post_combat_fight_key
	pending_shop_title = shop_title
	pending_shop_bg_path = shop_bg_path
	EventDebug.log(
		"Shop",
		"begin_event_shop",
		{
			"listings": pending_shop_listings.duplicate(),
			"post_combat_fight_key": post_combat_fight_key,
			"shop_title": shop_title,
			"shop_bg_path": shop_bg_path,
		}
	)
	if not ResourceLoader.exists(SHOP_SCENE_PATH):
		EventDebug.log("Shop", "ShopScene missing → finish_event_to_combat instead")
		finish_event_to_combat(post_combat_fight_key)
		return
	EventDebug.log("Shop", "scene → ShopScene", SHOP_SCENE_PATH)
	get_tree().change_scene_to_file(SHOP_SCENE_PATH)


func finish_shop_and_go_to_combat() -> void:
	EventDebug.log("Shop", "finish_shop_and_go_to_combat (leaving shop)")
	if not pending_shop_fight_key.is_empty():
		event_combat_config = EnemyPool.config_for_route_event(pending_shop_fight_key, current_battle_mod)
		event_combat_override = event_combat_config.get("team", [])
		EventDebug.log("Shop", "next combat override from post_shop_fight", {"key": pending_shop_fight_key, "config": event_combat_config})
	else:
		EventDebug.log("Shop", "post_shop_fight_key empty — next combat uses default encounter roll (no override)")
	pending_shop_listings.clear()
	pending_shop_fight_key = ""
	pending_shop_title = "Shop"
	pending_shop_bg_path = "res://resources/assets/background/bg_shop.png"
	_go_to_combat()


## Max HP (camp formula) for healing between battles without a Player node.
func get_effective_max_hp_for_run() -> int:
	var base: int = 65
	var con: int = player_con
	var ri: Node = get_node_or_null("/root/RunInventory")
	if ri and ri.has_method("get_total_bonuses"):
		var b: Dictionary = ri.get_total_bonuses()
		base += (con + int(b.get("con_bonus", 0))) * 5
		base += int(b.get("max_hp_bonus", 0))
	var meta: Node = get_node_or_null("/root/MetaProgression")
	if meta and meta.has_method("get_run_start_bonuses"):
		var boons: Dictionary = meta.get_run_start_bonuses()
		base += int(boons.get("max_hp_flat", 0))
		base = int(round(float(base) * (1.0 + float(boons.get("max_hp_mult", 0.0)))))
	var run_cfg: Node = get_node_or_null("/root/RunConfig")
	if run_cfg and run_cfg.has_method("has_modifier") and run_cfg.call("has_modifier", "glass_cannon"):
		base = maxi(1, int(round(float(base) * 0.5)))
	return base


func get_camp_heal_multiplier() -> float:
	var mult: float = 1.0
	var run_cfg: Node = get_node_or_null("/root/RunConfig")
	if run_cfg and run_cfg.has_method("has_modifier") and run_cfg.call("has_modifier", "extended_rest"):
		mult *= 2.0
	var meta: Node = get_node_or_null("/root/MetaProgression")
	if meta and meta.has_method("get_run_start_bonuses"):
		var boons: Dictionary = meta.get_run_start_bonuses()
		mult *= 1.0 + float(boons.get("camp_heal_bonus", 0.0))
	return mult


func should_skip_camp() -> bool:
	var run_cfg: Node = get_node_or_null("/root/RunConfig")
	return run_cfg and run_cfg.has_method("has_modifier") and run_cfg.call("has_modifier", "ironclad")


func is_shop_disabled() -> bool:
	var run_cfg: Node = get_node_or_null("/root/RunConfig")
	return run_cfg and run_cfg.has_method("has_modifier") and run_cfg.call("has_modifier", "no_shop")


## Set optional combat override for `fight_key` (EnemyPool) then load combat.
func finish_event_to_combat(fight_key: String) -> void:
	EventDebug.log("Encounter", "finish_event_to_combat", {"fight_key": fight_key})
	if not fight_key.is_empty():
		event_combat_config = EnemyPool.config_for_route_event(fight_key, current_battle_mod)
		event_combat_override = event_combat_config.get("team", [])
		EventDebug.log("Encounter", "event_combat_override set", {"config": event_combat_config})
	else:
		EventDebug.log("Encounter", "fight_key empty — no override; combat uses encounter index only")
		event_combat_override.clear()
		event_combat_config.clear()
	_go_to_combat()

# ── XP / Leveling ──────────────────────────────────────────────────────────────

func add_xp(amount: int) -> void:
	print("[EncounterManager] add_xp(", amount, ") → player_xp before=", player_xp)
	player_xp += amount
	print("[EncounterManager] player_xp after=", player_xp)
	_check_level_up()

func _check_level_up() -> void:
	var max_tracked_level: int = XP_TO_LEVEL.size() - 1
	while player_level < max_tracked_level:
		var xp_needed: int = XP_TO_LEVEL[player_level + 1]
		if player_xp >= xp_needed:
			player_level += 1
			unspent_points += 1
			print("[EncounterManager] LEVEL UP → player_level=", player_level, " unspent_points=", unspent_points)
		else:
			break

func xp_to_next_level() -> int:
	var next: int = player_level + 1
	if next >= XP_TO_LEVEL.size():
		return 0
	return XP_TO_LEVEL[next] - player_xp

# ── Scene transitions ──────────────────────────────────────────────────────────

func _go_to_combat() -> void:
	if current_encounter >= TOTAL_ENCOUNTERS and event_combat_override.is_empty() and event_combat_config.is_empty() and has_defeated_final_dragon():
		EventDebug.log("CombatTransition", "_go_to_combat blocked after final encounter → victory")
		_go_to_victory()
		return
	var ov_count: int = event_combat_override.size()
	var ov_names: PackedStringArray = []
	for t0 in event_combat_override:
		ov_names.append(String((t0 as Dictionary).get("name", "?")))
	print("[EncounterManager] _go_to_combat() → path=", COMBAT_SCENE_PATH)
	print("[EncounterManager] ResourceLoader.exists(COMBAT_SCENE_PATH) = ", ResourceLoader.exists(COMBAT_SCENE_PATH))
	EventDebug.log(
		"CombatTransition",
		"_go_to_combat",
		{"path": COMBAT_SCENE_PATH, "override_enemy_count": ov_count, "override_enemies": ov_names, "encounter_index": current_encounter}
	)
	if ResourceLoader.exists(COMBAT_SCENE_PATH):
		print("[EncounterManager] Calling get_tree().change_scene_to_file(COMBAT_SCENE_PATH)")
		get_tree().change_scene_to_file(COMBAT_SCENE_PATH)
	else:
		push_error("[EncounterManager] ERROR: CombatScene not found at " + COMBAT_SCENE_PATH)
		print("[EncounterManager] ERROR: CombatScene not found at ", COMBAT_SCENE_PATH)

func _go_to_camp() -> void:
	print("[EncounterManager] _go_to_camp() → path=", CAMP_SCENE_PATH)
	print("[EncounterManager] ResourceLoader.exists(CAMP_SCENE_PATH) = ", ResourceLoader.exists(CAMP_SCENE_PATH))
	if ResourceLoader.exists(CAMP_SCENE_PATH):
		print("[EncounterManager] Calling get_tree().change_scene_to_file(CAMP_SCENE_PATH)")
		get_tree().change_scene_to_file(CAMP_SCENE_PATH)
	else:
		push_error("[EncounterManager] ERROR: CampScene not found at " + CAMP_SCENE_PATH)
		print("[EncounterManager] ERROR: CampScene NOT FOUND at ", CAMP_SCENE_PATH)
		print("[EncounterManager] This is why the game keeps going back to combat instead of camp!")

func _go_to_victory() -> void:
	print("[EncounterManager] _go_to_victory() → path=", VICTORY_SCENE_PATH)
	print("[EncounterManager] ResourceLoader.exists(VICTORY_SCENE_PATH) = ", ResourceLoader.exists(VICTORY_SCENE_PATH))
	if ResourceLoader.exists(VICTORY_SCENE_PATH):
		get_tree().change_scene_to_file(VICTORY_SCENE_PATH)
	else:
		push_error("[EncounterManager] ERROR: Victory scene not found at " + VICTORY_SCENE_PATH)
		print("[EncounterManager] ERROR: Victory scene not found at ", VICTORY_SCENE_PATH)

# ── State helpers ─────────────────────────────────────────────────────────────

func save_player_state(player) -> void:
	print("[EncounterManager] save_player_state() called")
	player_hp_carry = player.current_hp
	player_gold     = player.gold
	player_xp       = player.get("xp") if player.get("xp") != null else player_xp
	player_level    = player.level
	player_class    = String(player.entity_name)
	print("[EncounterManager] Saved → hp=", player_hp_carry, " gold=", player_gold,
		" xp=", player_xp, " level=", player_level,
		" con=", player_con, " power=", player_power, " class=", player_class)

func restore_player_state(player) -> void:
	print("[EncounterManager] restore_player_state() called")
	print("[EncounterManager] Restoring → hp_carry=", player_hp_carry, " gold=", player_gold,
		" level=", player_level, " con=", player_con, " power=", player_power, " class=", player_class)
	if player.stats:
		player.stats.con      = player_con
		player.stats.str_stat = player_power
	if player_hp_carry >= 0:
		player.current_hp = player_hp_carry
		player.hp_changed.emit(player.current_hp, player.stats.get_max_hp())
	else:
		player.current_hp = player.stats.get_max_hp()
		player.hp_changed.emit(player.current_hp, player.stats.get_max_hp())
	player.gold  = player_gold
	player.level = player_level
	player.entity_name = player_class
	print("[EncounterManager] Player restored → current_hp=", player.current_hp, " gold=", player.gold, " level=", player.level)

func is_boss_encounter() -> bool:
	return _last_selected_was_boss or not pending_boss_event_id.is_empty()

func get_encounter_label() -> String:
	return get_act_progress_label()


func get_encounters_required_for_current_act() -> int:
	var idx: int = clampi(current_act - 1, 0, ENCOUNTERS_PER_ACT.size() - 1)
	return ENCOUNTERS_PER_ACT[idx]


func get_act_progress_label() -> String:
	var req: int = get_encounters_required_for_current_act()
	var now: int = mini(encounters_in_act + 1, req)
	var act_roman: PackedStringArray = ["I", "II", "III"]
	var rn: String = act_roman[clampi(current_act - 1, 0, act_roman.size() - 1)]
	return "Act %s (%d/%d)" % [rn, now, req]


func get_act_campfire_line() -> String:
	match current_act:
		1:
			return "Act I, the Wilds. The road belongs to bandits. Five stops, then their crew."
		2:
			return "Act II, the haunted wood. Old debts and the clearing wait past five more stops."
		3:
			return "Act III, the last gate. The Strange Man's road ends at the Ashen Dragon."
		_:
			return "The fire is low. The road still has a name for you."


func get_forest_corner_label() -> String:
	return "Forest - %s" % get_act_progress_label()


func _advance_act_after_boss() -> void:
	var max_hp: int = get_effective_max_hp_for_run()
	var hp_now: int = player_hp_carry if player_hp_carry >= 0 else max_hp
	var heal_amt: int = maxi(1, int(round(float(max_hp) * 0.15)))
	player_hp_carry = mini(max_hp, hp_now + heal_amt)
	if current_act < ACT_COUNT:
		current_act += 1
	encounters_in_act = 0
	pending_boss_event_id = ""
	EventDebug.log("Act", "advanced after boss", {"current_act": current_act, "post_boss_heal": heal_amt, "hp_now": player_hp_carry, "max_hp": max_hp})


func set_flag(flag: String) -> void:
	if flag.is_empty():
		return
	run_flags[flag] = true
	EventDebug.log("Flags", "set_flag", flag)


func clear_flag(flag: String) -> void:
	if run_flags.has(flag):
		run_flags.erase(flag)
		EventDebug.log("Flags", "clear_flag", flag)


func has_flag(flag: String) -> bool:
	return run_flags.has(flag)


func get_public_flags() -> Array[String]:
	var whitelist: PackedStringArray = [
		"exile_ally",
		"shadowmarked",
		"fed_exile",
		"left_message",
		"spared_messenger",
		"killed_messenger",
		"acknowledged_self",
		"denied_self",
	]
	var out: Array[String] = []
	for f in whitelist:
		if has_flag(f):
			out.append(f)
	return out


func get_build_identity_banner() -> String:
	var meta: Node = get_node_or_null("/root/MetaProgression")
	if meta == null or not meta.has_method("get_run_start_bonuses"):
		return ""
	var boons: Dictionary = meta.get_run_start_bonuses()
	var tags: Dictionary = boons.get("tag_counts", {})
	var steel_count: int = int(tags.get("steel", 0))
	var wander_count: int = int(tags.get("wander", 0))
	var void_count: int = int(tags.get("void", 0))
	if has_flag("shadowmarked") and void_count >= 2:
		return "The void recognizes one of its own."
	if steel_count >= 2:
		return "The Steel Path hardens you."
	if wander_count >= 3:
		return "You endure like the Forsaken were meant to."
	return ""


func increment_counter(key: String, delta: int = 1) -> int:
	if key.is_empty():
		return 0
	var now: int = int(run_counters.get(key, 0)) + delta
	run_counters[key] = now
	EventDebug.log("Counters", "increment", {"key": key, "delta": delta, "value": now})
	return now


func get_counter(key: String) -> int:
	return int(run_counters.get(key, 0))


func set_current_battle_mod(mod_id: String) -> void:
	match mod_id:
		"wards_active":
			current_battle_mod = "ward"
		"muddy_ground":
			current_battle_mod = "thorns"
		_:
			current_battle_mod = mod_id
	EventDebug.log("BattleMod", "set_current_battle_mod", mod_id)


func note_seen_check(event_id: String, check_kind: String, threshold: int, passed: bool) -> void:
	if event_id.is_empty() or check_kind.is_empty():
		return
	var key: String = "%s:%s:%d" % [event_id, check_kind, threshold]
	seen_checks[key] = {"event_id": event_id, "check": check_kind, "threshold": threshold, "passed": passed}


func get_known_checks_hint() -> String:
	if seen_checks.is_empty():
		return "Rumors: STR 4 and CON 3 open some paths."
	var lines: PackedStringArray = []
	for v in seen_checks.values():
		lines.append("%s %d" % [String(v.get("check", "")), int(v.get("threshold", 0))])
	if lines.is_empty():
		return "Rumors: STR 4 and CON 3 open some paths."
	return "Known checks: %s" % ", ".join(lines)


func get_event_seen_count(event_id: String) -> int:
	return int(seen_event_counts.get(event_id, 0))


func get_run_debug_snapshot() -> Dictionary:
	return {
		"act": current_act,
		"encounters_in_act": encounters_in_act,
		"encounters_required": get_encounters_required_for_current_act(),
		"pending_boss_event_id": pending_boss_event_id,
		"dragon_defeated": has_defeated_final_dragon(),
		"run_flags": run_flags.duplicate(true),
		"run_counters": run_counters.duplicate(true),
	}


func mark_final_dragon_defeated() -> void:
	set_flag("dragon_final_boss_defeated")


func has_defeated_final_dragon() -> bool:
	return has_flag("dragon_final_boss_defeated")
