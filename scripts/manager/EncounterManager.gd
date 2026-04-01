# EncounterManager — autoload singleton that owns the full run state.
# Register in Project > Project Settings > AutoLoad:
#   Path : res://scripts/manager/EncounterManager.gd
#   Name : EncounterManager
class_name EncounterManager
extends Node

const TOTAL_ENCOUNTERS: int = 7

# XP required to REACH each level (index = level number)
# e.g. XP_TO_LEVEL[2] = 20 means you need 20 total XP to be level 2
const XP_TO_LEVEL: Array = [0, 0, 20, 55, 110, 185, 280, 395, 530, 685, 860]

# ── Persistent run state ───────────────────────────────────────────────────────
var current_encounter: int = 0
var player_hp_carry:   int = -1   # -1 = fresh start, use max HP
var player_gold:       int = 0
var player_xp:         int = 0
var player_level:      int = 1
var player_con:        int = 0   # Constitution points invested
var player_power:      int = 0   # Power (str_stat) points invested
var unspent_points:    int = 0   # Stat points ready to allocate at camp

# ── Scene paths ────────────────────────────────────────────────────────────────
const COMBAT_SCENE_PATH : String = "res://scenes/combat/CombatScene.tscn"
const CAMP_SCENE_PATH   : String = "res://scenes/camp/CampScene.tscn"
const VICTORY_SCENE_PATH: String = "res://scenes/combat/CombatScene.tscn"  # swap when ready

func start_run() -> void:
	current_encounter = 0
	player_hp_carry   = -1
	player_gold       = 0
	player_xp         = 0
	player_level      = 1
	player_con        = 0
	player_power      = 0
	unspent_points    = 0
	_go_to_combat()

func next_encounter_or_camp() -> void:
	current_encounter += 1
	if current_encounter >= TOTAL_ENCOUNTERS:
		_go_to_victory()
	else:
		_go_to_camp()

func continue_after_camp() -> void:
	_go_to_combat()

# ── XP / Leveling ──────────────────────────────────────────────────────────────

func add_xp(amount: int) -> void:
	player_xp += amount
	_check_level_up()

func _check_level_up() -> void:
	var max_tracked_level: int = XP_TO_LEVEL.size() - 1
	while player_level < max_tracked_level:
		var xp_needed: int = XP_TO_LEVEL[player_level + 1]
		if player_xp >= xp_needed:
			player_level += 1
			unspent_points += 1
		else:
			break

func xp_to_next_level() -> int:
	var next: int = player_level + 1
	if next >= XP_TO_LEVEL.size():
		return 0   # max level
	return XP_TO_LEVEL[next] - player_xp

# ── Scene transitions ──────────────────────────────────────────────────────────

func _go_to_combat() -> void:
	if ResourceLoader.exists(COMBAT_SCENE_PATH):
		get_tree().change_scene_to_file(COMBAT_SCENE_PATH)
	else:
		push_error("EncounterManager: CombatScene not found at " + COMBAT_SCENE_PATH)

func _go_to_camp() -> void:
	if ResourceLoader.exists(CAMP_SCENE_PATH):
		get_tree().change_scene_to_file(CAMP_SCENE_PATH)
	else:
		push_error("EncounterManager: CampScene not found at " + CAMP_SCENE_PATH)
		# Do NOT silently fall through to combat — surface the error clearly

func _go_to_victory() -> void:
	if ResourceLoader.exists(VICTORY_SCENE_PATH):
		get_tree().change_scene_to_file(VICTORY_SCENE_PATH)
	else:
		push_error("EncounterManager: Victory scene not found at " + VICTORY_SCENE_PATH)

# ── State helpers called by CombatScene ───────────────────────────────────────

func save_player_state(player) -> void:
	player_hp_carry = player.current_hp
	player_gold     = player.gold
	player_xp       = player.get("xp") if player.get("xp") != null else player_xp
	player_level    = player.level
	if player.stats:
		player_con   = player.stats.con
		player_power = player.stats.str_stat

func restore_player_state(player) -> void:
	if player.stats:
		player.stats.con      = player_con
		player.stats.str_stat = player_power
	if player_hp_carry >= 0:
		player.current_hp = player_hp_carry
		player.hp_changed.emit(player.current_hp, player.stats.get_max_hp())
	else:
		# Fresh start — set to full derived HP
		player.current_hp = player.stats.get_max_hp()
		player.hp_changed.emit(player.current_hp, player.stats.get_max_hp())
	player.gold  = player_gold
	player.level = player_level

func is_boss_encounter() -> bool:
	return current_encounter == TOTAL_ENCOUNTERS - 1

func get_encounter_label() -> String:
	if is_boss_encounter():
		return "BOSS ENCOUNTER"
	return "Encounter %d / %d" % [current_encounter + 1, TOTAL_ENCOUNTERS]
