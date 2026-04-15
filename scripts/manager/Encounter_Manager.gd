# EncounterManager — autoload singleton that owns the full run state.
# Register in Project > Project Settings > AutoLoad:
#   Path : res://scripts/manager/EncounterManager.gd
#   Name : EncounterManager
class_name Encounter_Manager
extends Node

const TOTAL_ENCOUNTERS: int = 7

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

# ── Scene paths ────────────────────────────────────────────────────────────────
const COMBAT_SCENE_PATH : String = "res://scenes/combat/CombatScene.tscn"
const CAMP_SCENE_PATH   : String = "res://scenes/camp/CampScene.tscn"
const VICTORY_SCENE_PATH: String = "res://scenes/combat/CombatScene.tscn"  # swap when ready

func _ready() -> void:
	print("[EncounterManager] Autoload _ready() — node is live at /root/EncounterManager")
	print("[EncounterManager] COMBAT_SCENE_PATH = ", COMBAT_SCENE_PATH, " → exists=", ResourceLoader.exists(COMBAT_SCENE_PATH))
	print("[EncounterManager] CAMP_SCENE_PATH   = ", CAMP_SCENE_PATH,   " → exists=", ResourceLoader.exists(CAMP_SCENE_PATH))
	print("[EncounterManager] VICTORY_SCENE_PATH = ", VICTORY_SCENE_PATH, " → exists=", ResourceLoader.exists(VICTORY_SCENE_PATH))
	print("[EncounterManager] NOTE: VICTORY_SCENE_PATH currently points to CombatScene — this is intentional until a victory scene exists")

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
	var run_inventory: Node = get_node_or_null("/root/RunInventory")
	if run_inventory:
		run_inventory.call("clear_for_new_run")
	print("[EncounterManager] Run state reset complete → going to combat")
	_go_to_combat()

func next_encounter_or_camp() -> void:
	print("[EncounterManager] next_encounter_or_camp() called")
	print("[EncounterManager] current_encounter BEFORE increment = ", current_encounter)
	current_encounter += 1
	print("[EncounterManager] current_encounter AFTER increment = ", current_encounter)
	print("[EncounterManager] TOTAL_ENCOUNTERS = ", TOTAL_ENCOUNTERS)

	if current_encounter >= TOTAL_ENCOUNTERS:
		print("[EncounterManager] All encounters done → going to VICTORY")
		_go_to_victory()
	else:
		print("[EncounterManager] More encounters remain → going to CAMP")
		_go_to_camp()

func continue_after_camp() -> void:
	print("[EncounterManager] continue_after_camp() called → going to combat")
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
	print("[EncounterManager] _go_to_combat() → path=", COMBAT_SCENE_PATH)
	print("[EncounterManager] ResourceLoader.exists(COMBAT_SCENE_PATH) = ", ResourceLoader.exists(COMBAT_SCENE_PATH))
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
	print("[EncounterManager] Saved → hp=", player_hp_carry, " gold=", player_gold,
		" xp=", player_xp, " level=", player_level,
		" con=", player_con, " power=", player_power)

func restore_player_state(player) -> void:
	print("[EncounterManager] restore_player_state() called")
	print("[EncounterManager] Restoring → hp_carry=", player_hp_carry, " gold=", player_gold,
		" level=", player_level, " con=", player_con, " power=", player_power)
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
	print("[EncounterManager] Player restored → current_hp=", player.current_hp, " gold=", player.gold, " level=", player.level)

func is_boss_encounter() -> bool:
	return current_encounter == TOTAL_ENCOUNTERS - 1

func get_encounter_label() -> String:
	if is_boss_encounter():
		return "BOSS ENCOUNTER"
	return "Encounter %d / %d" % [current_encounter + 1, TOTAL_ENCOUNTERS]
