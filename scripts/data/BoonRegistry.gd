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
		"effects": {"camp_heal_bonus": 0.10, "synergy_tag": "wander"},
	},
	"survivors_blood": {
		"id": "survivors_blood",
		"name": "Survivor's Blood",
		"category": "Survival",
		"cost": 120,
		"description": "Revive once per run at 1 HP.",
		"effects": {"one_time_revive": 1, "synergy_tag": "wander"},
	},
	"coin_hoarder": {
		"id": "coin_hoarder",
		"name": "Coin Hoarder",
		"category": "Meta",
		"cost": 150,
		"description": "Gain 10% more Forsaken Coins.",
		"effects": {"coin_mult_bonus": 0.10, "synergy_tag": "void"},
	},
	"veteran_drills": {
		"id": "veteran_drills",
		"name": "Veteran Drills",
		"category": "Meta",
		"cost": 200,
		"description": "Start each run with +1 unspent stat point.",
		"effects": {"unspent_points_flat": 1, "synergy_tag": "void"},
	},
	"ashen_vigor": {
		"id": "ashen_vigor",
		"name": "Ashen Vigor",
		"category": "Combat",
		"cost": 140,
		"description": "Increase run-start max HP by 10% after flat bonuses.",
		"effects": {"max_hp_mult": 0.10, "synergy_tag": "steel"},
	},
	"shield_instinct": {
		"id": "shield_instinct",
		"name": "Shield Instinct",
		"category": "Survival",
		"cost": 130,
		"description": "Gain +1 stamina whenever you Block.",
		"effects": {"on_block_stamina_gain": 1, "synergy_tag": "wander"},
	},
	"steel_resonance": {
		"id": "steel_resonance",
		"name": "Steel Resonance",
		"category": "Meta",
		"cost": 180,
		"description": "If two Steel-tag boons are owned, gain +1 STR at run start.",
		"effects": {"steel_synergy_power_flat": 1, "synergy_tag": "steel_synergy"},
	},
	"bloodlust": {
		"id": "bloodlust",
		"name": "Bloodlust",
		"category": "Combat",
		"cost": 190,
		"description": "Killing an enemy within the first 3 turns heals 2 HP.",
		"effects": {"bloodlust_heal_on_early_kill": 2, "synergy_tag": "steel"},
	},
	"executioners_mark": {
		"id": "executioners_mark",
		"name": "Executioner's Mark",
		"category": "Combat",
		"cost": 185,
		"description": "Your first attack each combat deals +3 damage.",
		"effects": {"first_attack_flat_bonus": 3, "synergy_tag": "steel"},
	},
	"tempered_will": {
		"id": "tempered_will",
		"name": "Tempered Will",
		"category": "Combat",
		"cost": 200,
		"description": "Start run with +2 STR and -10 max HP.",
		"effects": {"power_flat": 2, "max_hp_flat": -10, "synergy_tag": "steel"},
	},
	"iron_tide": {
		"id": "iron_tide",
		"name": "Iron Tide",
		"category": "Combat",
		"cost": 230,
		"description": "If 3 Steel boons are owned, kills grant +1 stamina.",
		"effects": {"steel3_kill_stamina": 1, "synergy_tag": "steel_synergy"},
	},
	"scar_tissue": {
		"id": "scar_tissue",
		"name": "Scar Tissue",
		"category": "Survival",
		"cost": 175,
		"description": "When revive triggers, gain +5 max HP this run.",
		"effects": {"revive_grants_max_hp_flat": 5, "synergy_tag": "wander"},
	},
	"the_long_walk": {
		"id": "the_long_walk",
		"name": "The Long Walk",
		"category": "Survival",
		"cost": 150,
		"description": "Gain +1 CON for each non-combat event in Act I.",
		"effects": {"long_walk_con_per_event": 1, "synergy_tag": "wander"},
	},
	"exiles_pack": {
		"id": "exiles_pack",
		"name": "Exile's Pack",
		"category": "Survival",
		"cost": 120,
		"description": "Start each run with a Minor Healing Potion.",
		"effects": {"start_item_minor_healing_potion": 1, "synergy_tag": "wander"},
	},
	"enduring_mark": {
		"id": "enduring_mark",
		"name": "Enduring Mark",
		"category": "Survival",
		"cost": 210,
		"description": "With 2 Wander boons, camp heal floors HP to 70%.",
		"effects": {"wander2_camp_floor_ratio": 0.70, "synergy_tag": "wander_synergy"},
	},
	"forsaken_resolve": {
		"id": "forsaken_resolve",
		"name": "Forsaken Resolve",
		"category": "Survival",
		"cost": 260,
		"description": "With 3 Wander boons, Survivor's Blood can trigger twice.",
		"effects": {"wander3_revive_count": 2, "synergy_tag": "wander_synergy"},
	},
	"the_nameless_gift": {
		"id": "the_nameless_gift",
		"name": "The Nameless Gift",
		"category": "Meta",
		"cost": 190,
		"description": "If you remain nameless, gain +2 to event stat checks.",
		"effects": {"nameless_check_bonus": 2, "synergy_tag": "void"},
	},
	"fractured_memory": {
		"id": "fractured_memory",
		"name": "Fractured Memory",
		"category": "Meta",
		"cost": 170,
		"description": "Each unique event seen this run grants +2 XP.",
		"effects": {"xp_per_unique_event": 2, "synergy_tag": "void"},
	},
	"echo_lore": {
		"id": "echo_lore",
		"name": "Echo Lore",
		"category": "Meta",
		"cost": 180,
		"description": "Each lore shard gives +2% damage this run.",
		"effects": {"damage_mult_per_lore_shard": 0.02, "synergy_tag": "void"},
	},
	"accords_shadow": {
		"id": "accords_shadow",
		"name": "Accord's Shadow",
		"category": "Meta",
		"cost": 210,
		"description": "If you kill the messenger, gain +3 STR and lose 10 max HP.",
		"effects": {"shadow_corrupt_power_flat": 3, "shadow_corrupt_max_hp_flat": -10, "synergy_tag": "void"},
	},
	"void_resonance": {
		"id": "void_resonance",
		"name": "Void Resonance",
		"category": "Meta",
		"cost": 250,
		"description": "With 2 Void boons and Shadowmarked, skip the first enemy turn once per run.",
		"effects": {"void2_shadowmarked_skip_enemy_turn_once": true, "synergy_tag": "void_synergy"},
	},
	"names_end": {
		"id": "names_end",
		"name": "Name's End",
		"category": "Meta",
		"cost": 280,
		"description": "Reach Act III with 3 Void boons to weaken the final boss.",
		"effects": {"void3_weaken_final_boss": true, "synergy_tag": "void_synergy"},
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
