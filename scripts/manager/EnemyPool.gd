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
	var count = 2 if randf() < 0.4 else 1
	count = mini(count, pool.size())
	return pool.slice(0, count)

# ── EASY TIER (encounters 0-1) ────────────────────────────────────────────────
static func _easy_pool() -> Array:
	return [
		{
			"name": "Bandit Thug",
			"hp": 35, "dmg": 5, "stamina": 4,
			"block_chance": 0.05, "block_dr": 0.25,
			"skills": ["res://resources/skills/strike.tres"],
			"xp": 8, "gold": 4, "sprite_type": "thug"
		},
		{
			"name": "Bandit Archer",
			"hp": 22, "dmg": 6, "stamina": 5,
			"block_chance": 0.08, "block_dr": 0.15,
			"skills": ["res://resources/skills/strike.tres", "res://resources/skills/stab.tres"],
			"xp": 10, "gold": 6, "sprite_type": "archer"
		},
		{
			"name": "Goblin Scout",
			"hp": 18, "dmg": 4, "stamina": 6,
			"block_chance": 0.03, "block_dr": 0.10,
			"skills": ["res://resources/skills/stab.tres"],
			"xp": 7, "gold": 3, "sprite_type": "goblin"
		},
		{
			"name": "Cave Spider",
			"hp": 20, "dmg": 5, "stamina": 6,
			"block_chance": 0.05, "block_dr": 0.10,
			"skills": ["res://resources/skills/stab.tres"],
			"xp": 8, "gold": 3, "sprite_type": "spider"
		},
		{
			"name": "Skeleton Sentry",
			"hp": 26, "dmg": 5, "stamina": 4,
			"block_chance": 0.06, "block_dr": 0.20,
			"skills": ["res://resources/skills/strike.tres"],
			"xp": 9, "gold": 5, "sprite_type": "skeleton"
		},
		{
			"name": "Forest Wolf",
			"hp": 24, "dmg": 6, "stamina": 5,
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
			"hp": 55, "dmg": 8, "stamina": 4,
			"block_chance": 0.10, "block_dr": 0.35,
			"skills": ["res://resources/skills/strike.tres", "res://resources/skills/devastating_strike.tres"],
			"xp": 18, "gold": 10, "sprite_type": "orc"
		},
		{
			"name": "Dark Mage",
			"hp": 30, "dmg": 10, "stamina": 5,
			"block_chance": 0.04, "block_dr": 0.10,
			"skills": ["res://resources/skills/stab.tres", "res://resources/skills/devastating_strike.tres"],
			"xp": 20, "gold": 14, "sprite_type": "mage"
		},
		{
			"name": "Troll Brawler",
			"hp": 70, "dmg": 7, "stamina": 3,
			"block_chance": 0.12, "block_dr": 0.40,
			"skills": ["res://resources/skills/strike.tres"],
			"xp": 15, "gold": 8, "sprite_type": "troll"
		},
		{
			"name": "Rock Golem",
			"hp": 80, "dmg": 6, "stamina": 3,
			"block_chance": 0.20, "block_dr": 0.55,
			"skills": ["res://resources/skills/strike.tres", "res://resources/skills/devastating_strike.tres"],
			"xp": 22, "gold": 12, "sprite_type": "rock_golem"
		},
		{
			"name": "Goblin Shaman",
			"hp": 28, "dmg": 9, "stamina": 5,
			"block_chance": 0.04, "block_dr": 0.10,
			"skills": ["res://resources/skills/stab.tres", "res://resources/skills/devastating_strike.tres"],
			"xp": 17, "gold": 11, "sprite_type": "goblin"
		},
		{
			"name": "Swamp Witch",
			"hp": 35, "dmg": 11, "stamina": 5,
			"block_chance": 0.05, "block_dr": 0.12,
			"skills": ["res://resources/skills/stab.tres", "res://resources/skills/devastating_strike.tres"],
			"xp": 19, "gold": 13, "sprite_type": "witch"
		},
		{
			"name": "Giant Spider",
			"hp": 45, "dmg": 8, "stamina": 5,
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
			"hp": 75, "dmg": 12, "stamina": 5,
			"block_chance": 0.15, "block_dr": 0.45,
			"skills": ["res://resources/skills/strike.tres", "res://resources/skills/devastating_strike.tres", "res://resources/skills/stab.tres"],
			"xp": 30, "gold": 20, "sprite_type": "death_knight"
		},
		{
			"name": "Shadow Assassin",
			"hp": 45, "dmg": 14, "stamina": 6,
			"block_chance": 0.08, "block_dr": 0.20,
			"skills": ["res://resources/skills/stab.tres", "res://resources/skills/double_trouble.tres"],
			"xp": 28, "gold": 18, "sprite_type": "assassin"
		},
		{
			"name": "Bone Colossus",
			"hp": 90, "dmg": 9, "stamina": 4,
			"block_chance": 0.18, "block_dr": 0.50,
			"skills": ["res://resources/skills/strike.tres", "res://resources/skills/devastating_strike.tres"],
			"xp": 35, "gold": 22, "sprite_type": "colossus"
		},
		{
			"name": "Stone Golem",
			"hp": 100, "dmg": 8, "stamina": 3,
			"block_chance": 0.22, "block_dr": 0.60,
			"skills": ["res://resources/skills/strike.tres", "res://resources/skills/devastating_strike.tres"],
			"xp": 32, "gold": 20, "sprite_type": "rock_golem"
		},
		{
			"name": "Orc Warchief",
			"hp": 85, "dmg": 13, "stamina": 5,
			"block_chance": 0.14, "block_dr": 0.40,
			"skills": ["res://resources/skills/strike.tres", "res://resources/skills/devastating_strike.tres", "res://resources/skills/double_trouble.tres"],
			"xp": 33, "gold": 21, "sprite_type": "orc"
		},
		{
			"name": "Vampire Lord",
			"hp": 60, "dmg": 15, "stamina": 6,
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
			"hp": 150, "dmg": 15, "stamina": 6,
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
