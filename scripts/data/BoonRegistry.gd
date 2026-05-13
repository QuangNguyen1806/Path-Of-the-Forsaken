class_name BoonRegistry
extends RefCounted

const BOONS: Dictionary = {
	"iron_soul": {
		"id": "iron_soul",
		"name": "Iron Soul",
		"category": "Combat",
		"cost": 50,
		"description": "Max HP +15 per run start.",
		"effects": {"max_hp_flat": 15},
	},
	"keen_edge": {
		"id": "keen_edge",
		"name": "Keen Edge",
		"category": "Combat",
		"cost": 80,
		"description": "Start each run with +1 STR.",
		"effects": {"power_flat": 1},
	},
	"wanderers_grace": {
		"id": "wanderers_grace",
		"name": "Wanderer's Grace",
		"category": "Survival",
		"cost": 60,
		"description": "Camp heals 10% more HP.",
		"effects": {"camp_heal_bonus": 0.10},
	},
	"survivors_blood": {
		"id": "survivors_blood",
		"name": "Survivor's Blood",
		"category": "Survival",
		"cost": 120,
		"description": "Revive once per run at 1 HP.",
		"effects": {"one_time_revive": true},
	},
	"coin_hoarder": {
		"id": "coin_hoarder",
		"name": "Coin Hoarder",
		"category": "Meta",
		"cost": 150,
		"description": "Gain 10% more Forsaken Coins.",
		"effects": {"coin_mult_bonus": 0.10},
	},
	"unlock_rogue": {
		"id": "unlock_rogue",
		"name": "Unlock: Rogue",
		"category": "Unlock",
		"cost": 200,
		"description": "Unlock Rogue for class select.",
		"effects": {"unlock_rogue": true},
	},
}

static func get_all() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for v in BOONS.values():
		out.append((v as Dictionary).duplicate(true))
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("cost", 0)) < int(b.get("cost", 0))
	)
	return out


static func get_boon(boon_id: String) -> Dictionary:
	if not BOONS.has(boon_id):
		return {}
	return (BOONS[boon_id] as Dictionary).duplicate(true)


static func is_valid_boon(boon_id: String) -> bool:
	return BOONS.has(boon_id)
