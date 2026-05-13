extends Node

const CHALLENGE_MODIFIERS: Array[Dictionary] = [
	{"id": "ironclad", "name": "Ironclad", "coin_mult": 0.30, "kind": "challenge"},
	{"id": "glass_cannon", "name": "Glass Cannon", "coin_mult": 0.25, "kind": "challenge"},
	{"id": "elite_surge", "name": "Elite Surge", "coin_mult": 0.20, "kind": "challenge"},
	{"id": "cursed_loot", "name": "Cursed Loot", "coin_mult": 0.20, "kind": "challenge"},
	{"id": "no_shop", "name": "No Shop", "coin_mult": 0.15, "kind": "challenge"},
]

const EASE_MODIFIERS: Array[Dictionary] = [
	{"id": "extended_rest", "name": "Extended Rest", "coin_mult": -0.20, "kind": "ease"},
	{"id": "softened_enemies", "name": "Softened Enemies", "coin_mult": -0.30, "kind": "ease"},
	{"id": "extra_gold", "name": "Extra Gold", "coin_mult": -0.10, "kind": "ease"},
	{"id": "guided_path", "name": "Guided Path", "coin_mult": -0.10, "kind": "ease"},
]

var selected_class: String = "Knight"
var selected_modifiers: Array[String] = []


func reset_for_new_run() -> void:
	selected_class = "Knight"
	selected_modifiers.clear()


func set_selected_class(class_name: String) -> void:
	if class_name.is_empty():
		return
	selected_class = class_name


func set_selected_modifiers(mod_ids: Array[String]) -> void:
	selected_modifiers.clear()
	for mod_id in mod_ids:
		if is_valid_modifier(mod_id) and not mod_id in selected_modifiers:
			selected_modifiers.append(mod_id)


func has_modifier(mod_id: String) -> bool:
	return mod_id in selected_modifiers


func is_valid_modifier(mod_id: String) -> bool:
	for m in CHALLENGE_MODIFIERS:
		if String(m.get("id", "")) == mod_id:
			return true
	for m2 in EASE_MODIFIERS:
		if String(m2.get("id", "")) == mod_id:
			return true
	return false


func get_modifier_data(mod_id: String) -> Dictionary:
	for m in CHALLENGE_MODIFIERS:
		if String(m.get("id", "")) == mod_id:
			return m.duplicate(true)
	for m2 in EASE_MODIFIERS:
		if String(m2.get("id", "")) == mod_id:
			return m2.duplicate(true)
	return {}


func get_coin_multiplier() -> float:
	var mult: float = 1.0
	for mod_id in selected_modifiers:
		var d := get_modifier_data(mod_id)
		mult *= 1.0 + float(d.get("coin_mult", 0.0))
	return maxf(0.05, mult)


func get_coin_percent_preview() -> Dictionary:
	var challenge_total: float = 0.0
	var ease_total: float = 0.0
	for mod_id in selected_modifiers:
		var d := get_modifier_data(mod_id)
		var delta: float = float(d.get("coin_mult", 0.0))
		if delta >= 0.0:
			challenge_total += delta
		else:
			ease_total += delta
	return {
		"challenge": challenge_total,
		"ease": ease_total,
		"net": get_coin_multiplier() - 1.0,
	}


func get_challenge_modifiers() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for m in CHALLENGE_MODIFIERS:
		out.append(m.duplicate(true))
	return out


func get_ease_modifiers() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for m in EASE_MODIFIERS:
		out.append(m.duplicate(true))
	return out
