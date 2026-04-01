# EncounterManager — singleton-style autoload node that owns the full run.
# Add to Project > AutoLoad as "EncounterManager".
class_name EncounterManager
extends Node

const TOTAL_ENCOUNTERS: int = 7

# Persistent run state
var current_encounter: int = 0
var player_hp_carry: int   = -1   # -1 means fresh start
var player_gold: int       = 0
var player_xp: int         = 0
var player_level: int      = 1
var player_stats_overrides: Dictionary = {}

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
		# All done — final boss handled inside combat as encounter 7
		_go_to_victory()
	else:
		_go_to_camp()

func continue_after_camp() -> void:
	_go_to_combat()

# ---- scene transitions ----

func _go_to_combat() -> void:
	get_tree().change_scene_to_file("res://scenes/combat/CombatScene.tscn")

func _go_to_camp() -> void:
	get_tree().change_scene_to_file("res://scenes/camp/CampScene.tscn")

func _go_to_victory() -> void:
	# Placeholder — change to a real victory scene when ready
	get_tree().change_scene_to_file("res://scenes/combat/CombatScene.tscn")

# ---- helpers called by CombatScene ----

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
