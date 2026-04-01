# EncounterManager — autoload singleton that owns the full run state.
# Register in Project > Project Settings > AutoLoad:
#   Path : res://scripts/manager/EncounterManager.gd
#   Name : EncounterManager
class_name EncounterManager
extends Node

const TOTAL_ENCOUNTERS: int = 7

# ── Persistent run state ───────────────────────────────────────────────────────
var current_encounter: int = 0
var player_hp_carry:   int = -1   # -1 = fresh start, use max HP
var player_gold:       int = 0
var player_xp:         int = 0
var player_level:      int = 1
var player_stats_overrides: Dictionary = {}

# ── Scene paths ────────────────────────────────────────────────────────────────
# Update these to match your actual .tscn file locations.
const COMBAT_SCENE_PATH : String = "res://scenes/combat/CombatScene.tscn"
const CAMP_SCENE_PATH   : String = "res://scenes/camp/CampScene.tscn"
const VICTORY_SCENE_PATH: String = "res://scenes/combat/CombatScene.tscn"  # swap when ready

func start_run() -> void:
	current_encounter = 0
	player_hp_carry   = -1
	player_gold       = 0
	player_xp         = 0
	player_level      = 1
	player_stats_overrides.clear()
	_go_to_combat()

func next_encounter_or_camp() -> void:
	current_encounter += 1
	if current_encounter >= TOTAL_ENCOUNTERS:
		_go_to_victory()
	else:
		_go_to_camp()

func continue_after_camp() -> void:
	_go_to_combat()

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
		push_error("EncounterManager: CampScene not found at " + CAMP_SCENE_PATH + " — create scenes/camp/CampScene.tscn in the editor")
		# Fallback: go straight to next combat so the game doesn't soft-lock
		_go_to_combat()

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

func restore_player_state(player) -> void:
	if player_hp_carry >= 0:
		player.current_hp = player_hp_carry
		player.hp_changed.emit(player.current_hp, player.stats.get_max_hp())
	player.gold  = player_gold
	player.level = player_level

func is_boss_encounter() -> bool:
	return current_encounter == TOTAL_ENCOUNTERS - 1

func get_encounter_label() -> String:
	if is_boss_encounter():
		return "BOSS ENCOUNTER"
	return "Encounter %d / %d" % [current_encounter + 1, TOTAL_ENCOUNTERS]
