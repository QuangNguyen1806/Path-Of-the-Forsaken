# EnemyPool — defines all enemy templates and provides randomised teams per encounter tier.
class_name EnemyPool
extends RefCounted

static func get_pool_for_tier(tier: int) -> Array:
	match tier:
		0: return _easy_pool()
		1: return _medium_pool()
		2: return _hard_pool()
		_: return _boss_pool()

static func pick_team_for_encounter(encounter_index: int) -> Array:
	if encounter_index == 6:
		return _boss_pool()
	var tier: int
	if encounter_index <= 1:
		tier = 0
	elif encounter_index <= 3:
		tier = 1
	else:
		tier = 2

	var pool = get_pool_for_tier(tier)
	pool.shuffle()
	var count = 2 if randf() < 0.34 else 1
	count = mini(count, pool.size())
	return pool.slice(0, count)


static func pick_config_for_encounter(encounter_index: int, battle_mod: String = "") -> Dictionary:
	var team: Array = pick_team_for_encounter(encounter_index)
	var template_id: String = "default"
	var hazard_id: String = ""
	if encounter_index >= 2 and randf() < 0.33:
		template_id = "waves"
		if team.size() > 0:
			team.append((team[0] as Dictionary).duplicate(true))
	if battle_mod.is_empty():
		if encounter_index >= 3 and randf() < 0.25:
			hazard_id = "thorns"
	else:
		hazard_id = battle_mod
	return {"team": team, "template": template_id, "hazard": hazard_id}


static func config_for_route_event(key: String, battle_mod: String = "") -> Dictionary:
	var team: Array = templates_for_route_event(key)
	var template_id: String = "default"
	var hazard_id: String = battle_mod
	var wave_team: Array = []
	match key:
		"king_boss":
			if team.size() > 0:
				team[0]["name"] = "King of the Forest"
			template_id = "tank_support"
		"bandit_boss":
			template_id = "default"
			hazard_id = battle_mod
		"haunted_boss":
			hazard_id = "ward" if battle_mod.is_empty() else battle_mod
			template_id = "waves"
			if team.size() > 0:
				wave_team.append((team[0] as Dictionary).duplicate(true))
		"strange_boss":
			hazard_id = "flames" if battle_mod.is_empty() else battle_mod
			template_id = "glass_cannon"
		"dragon_final_boss":
			hazard_id = "flames" if battle_mod.is_empty() else battle_mod
			template_id = "tank_support"
		_:
			pass
	var cfg := {"team": team, "template": template_id, "hazard": hazard_id}
	if not wave_team.is_empty():
		cfg["wave_team"] = wave_team
	return cfg

# ── EASY TIER (encounters 0-1) ────────────────────────────────────────────────
static func _easy_pool() -> Array:
	return [
		{
			"name": "Bandit Thug",
			"hp": 33, "dmg": 5, "stamina": 4,
			"block_chance": 0.05, "block_dr": 0.25,
			"skills": ["res://resources/skills/strike.tres"],
			"xp": 8, "gold": 4, "sprite_type": "thug"
		},
		{
			"name": "Bandit Archer",
			"hp": 24, "dmg": 5, "stamina": 5,
			"block_chance": 0.08, "block_dr": 0.15,
			"skills": ["res://resources/skills/strike.tres", "res://resources/skills/stab.tres"],
			"xp": 10, "gold": 6, "sprite_type": "archer"
		},
		{
			"name": "Goblin Scout",
			"hp": 20, "dmg": 4, "stamina": 6,
			"block_chance": 0.03, "block_dr": 0.10,
			"skills": ["res://resources/skills/stab.tres"],
			"xp": 7, "gold": 3, "sprite_type": "goblin"
		},
		{
			"name": "Cave Spider",
			"hp": 22, "dmg": 5, "stamina": 5,
			"block_chance": 0.05, "block_dr": 0.10,
			"skills": ["res://resources/skills/stab.tres"],
			"xp": 8, "gold": 3, "sprite_type": "spider"
		},
		{
			"name": "Skeleton Sentry",
			"hp": 28, "dmg": 5, "stamina": 4,
			"block_chance": 0.06, "block_dr": 0.20,
			"skills": ["res://resources/skills/strike.tres"],
			"xp": 9, "gold": 5, "sprite_type": "skeleton"
		},
		{
			"name": "Forest Wolf",
			"hp": 24, "dmg": 5, "stamina": 5,
			"block_chance": 0.04, "block_dr": 0.10,
			"skills": ["res://resources/skills/strike.tres", "res://resources/skills/stab.tres"],
			"xp": 9, "gold": 4, "sprite_type": "wolf"
		},
	]

# ── MEDIUM TIER (encounters 2-3) ──────────────────────────────────────────────
static func _medium_pool() -> Array:
	return [
		{
			"name": "Orc Warrior",
			"hp": 54, "dmg": 7, "stamina": 4,
			"block_chance": 0.10, "block_dr": 0.35,
			"skills": ["res://resources/skills/strike.tres", "res://resources/skills/devastating_strike.tres"],
			"xp": 18, "gold": 10, "sprite_type": "orc"
		},
		{
			"name": "Dark Mage",
			"hp": 34, "dmg": 8, "stamina": 5,
			"block_chance": 0.04, "block_dr": 0.10,
			"skills": ["res://resources/skills/stab.tres", "res://resources/skills/devastating_strike.tres"],
			"xp": 20, "gold": 14, "sprite_type": "mage"
		},
		{
			"name": "Troll Brawler",
			"hp": 64, "dmg": 7, "stamina": 3,
			"block_chance": 0.12, "block_dr": 0.40,
			"skills": ["res://resources/skills/strike.tres"],
			"xp": 15, "gold": 8, "sprite_type": "troll"
		},
		{
			"name": "Rock Golem",
			"hp": 75, "dmg": 6, "stamina": 3,
			"block_chance": 0.20, "block_dr": 0.55,
			"skills": ["res://resources/skills/strike.tres", "res://resources/skills/devastating_strike.tres"],
			"xp": 22, "gold": 12, "sprite_type": "rock_golem"
		},
		{
			"name": "Goblin Shaman",
			"hp": 30, "dmg": 8, "stamina": 5,
			"block_chance": 0.04, "block_dr": 0.10,
			"skills": ["res://resources/skills/stab.tres", "res://resources/skills/devastating_strike.tres"],
			"xp": 17, "gold": 11, "sprite_type": "goblin"
		},
		{
			"name": "Swamp Witch",
			"hp": 36, "dmg": 9, "stamina": 5,
			"block_chance": 0.05, "block_dr": 0.12,
			"skills": ["res://resources/skills/stab.tres", "res://resources/skills/devastating_strike.tres"],
			"xp": 19, "gold": 13, "sprite_type": "witch"
		},
		{
			"name": "Giant Spider",
			"hp": 42, "dmg": 7, "stamina": 5,
			"block_chance": 0.06, "block_dr": 0.15,
			"skills": ["res://resources/skills/stab.tres", "res://resources/skills/strike.tres"],
			"xp": 16, "gold": 9, "sprite_type": "spider"
		},
	]

# ── HARD TIER (encounters 4-5) ────────────────────────────────────────────────
static func _hard_pool() -> Array:
	return [
		{
			"name": "Death Knight",
			"hp": 78, "dmg": 10, "stamina": 5,
			"block_chance": 0.15, "block_dr": 0.45,
			"skills": ["res://resources/skills/strike.tres", "res://resources/skills/devastating_strike.tres", "res://resources/skills/stab.tres"],
			"xp": 30, "gold": 20, "sprite_type": "death_knight"
		},
		{
			"name": "Shadow Assassin",
			"hp": 46, "dmg": 11, "stamina": 6,
			"block_chance": 0.08, "block_dr": 0.20,
			"skills": ["res://resources/skills/stab.tres", "res://resources/skills/double_trouble.tres"],
			"xp": 28, "gold": 18, "sprite_type": "assassin"
		},
		{
			"name": "Bone Colossus",
			"hp": 94, "dmg": 8, "stamina": 4,
			"block_chance": 0.18, "block_dr": 0.50,
			"skills": ["res://resources/skills/strike.tres", "res://resources/skills/devastating_strike.tres"],
			"xp": 35, "gold": 22, "sprite_type": "colossus"
		},
		{
			"name": "Stone Golem",
			"hp": 98, "dmg": 8, "stamina": 3,
			"block_chance": 0.22, "block_dr": 0.60,
			"skills": ["res://resources/skills/strike.tres", "res://resources/skills/devastating_strike.tres"],
			"xp": 32, "gold": 20, "sprite_type": "rock_golem"
		},
		{
			"name": "Orc Warchief",
			"hp": 86, "dmg": 11, "stamina": 5,
			"block_chance": 0.14, "block_dr": 0.40,
			"skills": ["res://resources/skills/strike.tres", "res://resources/skills/devastating_strike.tres", "res://resources/skills/double_trouble.tres"],
			"xp": 33, "gold": 21, "sprite_type": "orc"
		},
		{
			"name": "Vampire Lord",
			"hp": 64, "dmg": 12, "stamina": 6,
			"block_chance": 0.10, "block_dr": 0.25,
			"skills": ["res://resources/skills/stab.tres", "res://resources/skills/double_trouble.tres", "res://resources/skills/devastating_strike.tres"],
			"xp": 36, "gold": 24, "sprite_type": "death_knight"
		},
	]

# ── BOSS ──────────────────────────────────────────────────────────────────────
static func _boss_pool() -> Array:
	return [
		{
			"name": "The Forsaken Lord",
			"hp": 145, "dmg": 13, "stamina": 6,
			"block_chance": 0.20, "block_dr": 0.50,
			"skills": [
				"res://resources/skills/strike.tres",
				"res://resources/skills/devastating_strike.tres",
				"res://resources/skills/stab.tres",
				"res://resources/skills/double_trouble.tres"
			],
			"xp": 100, "gold": 60, "sprite_type": "boss"
		},
	]


# Route / scripted events: return team template dicts (same shape as pick_team entries).
static func templates_for_route_event(key: String) -> Array:
	var e: Array = _easy_pool()
	var m: Array = _medium_pool()
	var h: Array = _hard_pool()
	var out: Array = []
	match key:
		"goblin", "goblin_scout":
			out.append(e[2])
		"wolf":
			out.append(e[5])
		"spider", "cave_spider":
			out.append(e[3])
		"fire_swarm":
			out.append(m[6].duplicate(true))
		"bandit", "thug", "bandit_thug":
			out.append(e[0])
		"archer", "bandit_archer":
			out.append(e[1])
		"pair_bandits":
			out.append(e[0])
			out.append(e[1])
		"orc", "orc_warrior":
			out.append(m[0])
		"mage", "dark_mage":
			out.append(m[1])
		"troll", "troll_brawler":
			out.append(m[2])
		"rock_golem":
			out.append(m[3])
		"shaman", "goblin_shaman":
			out.append(m[4])
		"swamp_witch", "witch":
			out.append(m[5])
		"giant_spider":
			out.append(m[6])
		"beast_pair":
			out.append(e[5])
			out.append(e[3])
		"death_knight", "knight_duo":
			out.append(h[0])
		"assassin", "shadow":
			out.append(h[1])
		"colossus", "bone_giant":
			out.append(h[2])
		"stone_titan", "stone_golem":
			out.append(h[3])
		"orc_warchief":
			out.append(h[4])
		"vampire", "vamp":
			out.append(h[5])
		"haunted_undead", "skeleton", "sentry":
			out.append(e[4])
		"mini_rival", "adventurer", "rival":
			out.append(h[1])
		"guards", "enforcer_duo":
			out.append(m[0])
			out.append(e[0])
		"soldier_hard":
			out.append(m[0].duplicate(true))
			out.append(e[1].duplicate(true))
		"grief_stricken_knight":
			out.append(h[0].duplicate(true))
		"wolf_pack":
			out.append(e[5].duplicate(true))
			out.append(e[5].duplicate(true))
		"wolf_ambush":
			out.append(e[5].duplicate(true))
		"forest_cursed":
			out.append(e[3].duplicate(true))
			out.append(e[4].duplicate(true))
		"altar_guardian":
			out.append(m[1].duplicate(true))
			out.append(m[3].duplicate(true))
		"scavenger_raid":
			out.append(e[0].duplicate(true))
			out.append(e[2].duplicate(true))
		"angry_gamblers":
			out.append(e[0].duplicate(true))
			out.append(e[1].duplicate(true))
		"merchant_guard":
			out.append(m[0].duplicate(true))
			out.append(m[1].duplicate(true))
		"bone_road_sentinel":
			out.append(h[2].duplicate(true))
		"enraged_giant":
			out.append(h[3].duplicate(true))
		"ambush", "strange_man":
			out.append(m[0])
		"blood_oak_bloom":
			out.append(
				{
					"name": "Oak Warden",
					"hp": 64, "dmg": 6, "stamina": 4,
					"block_chance": 0.08, "block_dr": 0.16,
					"skills": ["res://resources/skills/strike.tres"],
					"xp": 16, "gold": 10, "sprite_type": "blood_oak_warden"
				}
			)
		"blood_oak_wrath":
			out.append(
				{
					"name": "Oak Revenant",
					"hp": 82, "dmg": 6, "stamina": 5,
					"block_chance": 0.09, "block_dr": 0.20,
					"skills": ["res://resources/skills/strike.tres", "res://resources/skills/stab.tres"],
					"xp": 22, "gold": 12, "sprite_type": "blood_oak_revenant"
				}
			)
		"trapper_poachers":
			out.append(
				{
					"name": "Poacher",
					"hp": 48, "dmg": 5, "stamina": 4,
					"block_chance": 0.05, "block_dr": 0.12,
					"skills": ["res://resources/skills/strike.tres"],
					"xp": 12, "gold": 8, "sprite_type": "trapper_poacher"
				}
			)
			out.append(
				{
					"name": "Snarehand",
					"hp": 44, "dmg": 5, "stamina": 4,
					"block_chance": 0.04, "block_dr": 0.10,
					"skills": ["res://resources/skills/stab.tres"],
					"xp": 12, "gold": 8, "sprite_type": "trapper_poacher"
				}
			)
		"stream_guardians":
			out.append(
				{
					"name": "River Wisp",
					"hp": 54, "dmg": 5, "stamina": 5,
					"block_chance": 0.06, "block_dr": 0.12,
					"skills": ["res://resources/skills/stab.tres"],
					"xp": 14, "gold": 9, "sprite_type": "stream_wisp"
				}
			)
			out.append(
				{
					"name": "River Wisp",
					"hp": 54, "dmg": 5, "stamina": 5,
					"block_chance": 0.06, "block_dr": 0.12,
					"skills": ["res://resources/skills/strike.tres"],
					"xp": 14, "gold": 9, "sprite_type": "stream_wisp"
				}
			)
		"stream_thornpack":
			out.append(
				{
					"name": "Thorn Beast",
					"hp": 72, "dmg": 6, "stamina": 4,
					"block_chance": 0.07, "block_dr": 0.16,
					"skills": ["res://resources/skills/strike.tres", "res://resources/skills/stab.tres"],
					"xp": 20, "gold": 10, "sprite_type": "thorn_beast"
				}
			)
		"smuggler_enforcers":
			out.append(
				{
					"name": "Relic Enforcer",
					"hp": 64, "dmg": 6, "stamina": 4,
					"block_chance": 0.07, "block_dr": 0.16,
					"skills": ["res://resources/skills/strike.tres"],
					"xp": 16, "gold": 10, "sprite_type": "relic_enforcer"
				}
			)
			out.append(
				{
					"name": "Caseguard",
					"hp": 58, "dmg": 6, "stamina": 4,
					"block_chance": 0.06, "block_dr": 0.14,
					"skills": ["res://resources/skills/stab.tres"],
					"xp": 16, "gold": 10, "sprite_type": "relic_enforcer"
				}
			)
		"smuggler_pursuit":
			out.append(
				{
					"name": "Relic Tracker",
					"hp": 78, "dmg": 7, "stamina": 5,
					"block_chance": 0.08, "block_dr": 0.18,
					"skills": ["res://resources/skills/strike.tres", "res://resources/skills/stab.tres"],
					"xp": 20, "gold": 12, "sprite_type": "relic_enforcer"
				}
			)
		"shrine_sentinels":
			out.append(
				{
					"name": "Shrine Sentinel",
					"hp": 72, "dmg": 6, "stamina": 5,
					"block_chance": 0.08, "block_dr": 0.17,
					"skills": ["res://resources/skills/strike.tres"],
					"xp": 18, "gold": 10, "sprite_type": "shrine_sentinel"
				}
			)
		"shrine_backlash":
			out.append(
				{
					"name": "Backlash Warden",
					"hp": 84, "dmg": 7, "stamina": 5,
					"block_chance": 0.09, "block_dr": 0.20,
					"skills": ["res://resources/skills/strike.tres", "res://resources/skills/double_trouble.tres"],
					"xp": 24, "gold": 13, "sprite_type": "shrine_sentinel"
				}
			)
		"caravan_raiders":
			out.append(
				{
					"name": "Caravan Raider",
					"hp": 60, "dmg": 6, "stamina": 4,
					"block_chance": 0.06, "block_dr": 0.14,
					"skills": ["res://resources/skills/strike.tres"],
					"xp": 15, "gold": 9, "sprite_type": "caravan_raider"
				}
			)
			out.append(
				{
					"name": "Caravan Raider",
					"hp": 60, "dmg": 6, "stamina": 4,
					"block_chance": 0.06, "block_dr": 0.14,
					"skills": ["res://resources/skills/stab.tres"],
					"xp": 15, "gold": 9, "sprite_type": "caravan_raider"
				}
			)
		"oath_trial":
			out.append(
				{
					"name": "Oath Champion",
					"hp": 92, "dmg": 7, "stamina": 5,
					"block_chance": 0.09, "block_dr": 0.20,
					"skills": ["res://resources/skills/strike.tres", "res://resources/skills/stab.tres"],
					"xp": 26, "gold": 14, "sprite_type": "oath_champion"
				}
			)
		"debt_collectors":
			out.append(
				{
					"name": "Debt Collector",
					"hp": 64, "dmg": 6, "stamina": 5,
					"block_chance": 0.09, "block_dr": 0.20,
					"skills": ["res://resources/skills/strike.tres", "res://resources/skills/stab.tres"],
					"xp": 22, "gold": 13, "sprite_type": "debt_collector"
				}
			)
			out.append(
				{
					"name": "Ledger Guard",
					"hp": 52, "dmg": 5, "stamina": 4,
					"block_chance": 0.08, "block_dr": 0.16,
					"skills": ["res://resources/skills/strike.tres"],
					"xp": 16, "gold": 10, "sprite_type": "debt_collector"
				}
			)
		"debt_collectors_tail":
			out.append(
				{
					"name": "Pursuit Collector",
					"hp": 76, "dmg": 7, "stamina": 4,
					"block_chance": 0.08, "block_dr": 0.18,
					"skills": ["res://resources/skills/stab.tres"],
					"xp": 18, "gold": 11, "sprite_type": "debt_collector"
				}
			)
		"campfire_scouts":
			out.append(
				{
					"name": "Night Scout",
					"hp": 72, "dmg": 7, "stamina": 4,
					"block_chance": 0.07, "block_dr": 0.15,
					"skills": ["res://resources/skills/strike.tres", "res://resources/skills/stab.tres"],
					"xp": 16, "gold": 10, "sprite_type": "night_scout"
				}
			)
		"campfire_stalkers":
			out.append(
				{
					"name": "Campfire Stalker",
					"hp": 86, "dmg": 8, "stamina": 5,
					"block_chance": 0.09, "block_dr": 0.20,
					"skills": ["res://resources/skills/strike.tres", "res://resources/skills/double_trouble.tres"],
					"xp": 24, "gold": 13, "sprite_type": "night_stalker"
				}
			)
		"king_boss":
			out.append(h[4].duplicate(true))
			out.append(m[0].duplicate(true))
		"bandit_boss":
			out.append(
				{
					"name": "Bandit Captain",
					"hp": 58, "dmg": 2, "stamina": 4,
					"block_chance": 0.06, "block_dr": 0.18,
					"skills": ["res://resources/skills/strike.tres"],
					"xp": 24, "gold": 14, "sprite_type": "bandit_captain",
					"boss_soul_id": "bandit_soul"
				}
			)
			out.append(
				{
					"name": "Bandit Brute",
					"hp": 58, "dmg": 4, "stamina": 3,
					"block_chance": 0.07, "block_dr": 0.22,
					"skills": ["res://resources/skills/strike.tres"],
					"xp": 22, "gold": 13, "sprite_type": "bandit_brute"
				}
			)
			out.append(
				{
					"name": "Bandit Lancer",
					"hp": 44, "dmg": 4, "stamina": 4,
					"block_chance": 0.04, "block_dr": 0.12,
					"skills": ["res://resources/skills/stab.tres"],
					"xp": 18, "gold": 11, "sprite_type": "bandit_lancer"
				}
			)
		"haunted_boss":
			out.append(
				{
					"name": "Haunted Sovereign",
					"hp": 92, "dmg": 6, "stamina": 5,
					"block_chance": 0.07, "block_dr": 0.18,
					"skills": ["res://resources/skills/strike.tres", "res://resources/skills/stab.tres"],
					"xp": 34, "gold": 22, "sprite_type": "haunted_boss_ref",
					"boss_soul_id": "haunted_soul"
				}
			)
		"strange_boss":
			out.append(
				{
					"name": "The Strange Man",
					"hp": 104, "dmg": 7, "stamina": 5,
					"block_chance": 0.10, "block_dr": 0.24,
					"skills": ["res://resources/skills/strike.tres", "res://resources/skills/stab.tres", "res://resources/skills/double_trouble.tres"],
					"xp": 42, "gold": 26, "sprite_type": "strange_man_ref",
					"boss_soul_id": "strange_soul"
				}
			)
		"dragon_final_boss":
			out.append(
				{
					"name": "Ancient Ashen Dragon",
					"hp": 160, "dmg": 7, "stamina": 8,
					"block_chance": 0.18, "block_dr": 0.45,
					"skills": [
						"res://resources/skills/dragon_bite.tres",
						"res://resources/skills/dragon_claw_combo.tres",
						"res://resources/skills/dragon_tail_slam.tres",
						"res://resources/skills/dragon_fire_breath.tres",
					],
					"xp": 150, "gold": 90, "sprite_type": "dragon",
					"boss_soul_id": "dragon_hide",
					"boss_soul_qty": 3
				}
			)
		"boss_lite", "hunter":
			out.append(h[0])
		"forest_default", "wraith", "wisp":
			if e.size() > 4:
				out.append(e[4])
		"forest_soft":
			return pick_team_for_encounter(0)
		"forest_medium":
			return pick_team_for_encounter(2)
		"forest_hard":
			return pick_team_for_encounter(5)
		_:
			return pick_team_for_encounter(1)
	# Some keys fall through to pick_team; ensure we have enemies
	if out.is_empty():
		return pick_team_for_encounter(1)
	# Return deep copy so skills arrays are not shared across spawns
	var copy: Array = []
	for t in out:
		copy.append(t.duplicate(true))
	return copy
