extends Node

const SAVE_PATH := "user://meta_save.json"
const SAVE_VERSION := 1

signal meta_changed

var forsaken_coins: int = 0
var owned_boons: Array[String] = []


func _ready() -> void:
	load_data()


func load_data() -> void:
	forsaken_coins = 0
	owned_boons.clear()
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
	meta_changed.emit()


func save_data() -> void:
	var d := {
		"save_version": SAVE_VERSION,
		"forsaken_coins": forsaken_coins,
		"owned_boons": owned_boons,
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
		"camp_heal_bonus": 0.0,
		"one_time_revive": false,
		"unspent_points_flat": 0,
		"combat_hooks": {"on_block_stamina": 0},
	}
	var steel_tags: int = 0
	var steel_synergy_bonus: int = 0
	for boon_id in owned_boons:
		var effects: Dictionary = BoonRegistry.get_boon(boon_id).get("effects", {})
		out["max_hp_flat"] += int(effects.get("max_hp_flat", 0))
		out["max_hp_mult"] += float(effects.get("max_hp_mult", 0.0))
		out["power_flat"] += int(effects.get("power_flat", 0))
		out["camp_heal_bonus"] += float(effects.get("camp_heal_bonus", 0.0))
		out["unspent_points_flat"] += int(effects.get("unspent_points_flat", 0))
		if String(effects.get("synergy_tag", "")) == "steel":
			steel_tags += 1
		steel_synergy_bonus += int(effects.get("steel_synergy_power_flat", 0))
		var hooks: Dictionary = out.get("combat_hooks", {})
		hooks["on_block_stamina"] += int(effects.get("on_block_stamina_gain", 0))
		out["combat_hooks"] = hooks
		if bool(effects.get("one_time_revive", false)):
			out["one_time_revive"] = true
	if steel_tags >= 2 and steel_synergy_bonus > 0:
		out["power_flat"] += steel_synergy_bonus
	return out
