class_name BoonRegistry
extends RefCounted

const BOONS: Dictionary = {
	"iron_soul": {
		"id": "iron_soul",
		"name": "Iron Soul",
		"category": "Combat",
		"cost": 50,
		"description": "Max HP +15 per run start.",
		"effects": {"max_hp_flat": 15, "synergy_tag": "steel"},
	},
	"keen_edge": {
		"id": "keen_edge",
		"name": "Keen Edge",
		"category": "Combat",
		"cost": 80,
		"description": "Start each run with +1 STR.",
		"effects": {"power_flat": 1, "synergy_tag": "steel"},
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
	"veteran_drills": {
		"id": "veteran_drills",
		"name": "Veteran Drills",
		"category": "Meta",
		"cost": 200,
		"description": "Start each run with +1 unspent stat point.",
		"effects": {"unspent_points_flat": 1},
	},
	"ashen_vigor": {
		"id": "ashen_vigor",
		"name": "Ashen Vigor",
		"category": "Combat",
		"cost": 140,
		"description": "Increase run-start max HP by 10% after flat bonuses.",
		"effects": {"max_hp_mult": 0.10},
	},
	"shield_instinct": {
		"id": "shield_instinct",
		"name": "Shield Instinct",
		"category": "Survival",
		"cost": 130,
		"description": "Gain +1 stamina whenever you Block.",
		"effects": {"on_block_stamina_gain": 1},
	},
	"steel_resonance": {
		"id": "steel_resonance",
		"name": "Steel Resonance",
		"category": "Meta",
		"cost": 180,
		"description": "If two Steel-tag boons are owned, gain +1 STR at run start.",
		"effects": {"steel_synergy_power_flat": 1},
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
