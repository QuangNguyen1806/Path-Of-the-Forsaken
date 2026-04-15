class_name LootRegistry
extends RefCounted

const TABLE_PATHS := {
	"goblin": "res://resources/loot/tables/goblin_table.tres",
	"bandit": "res://resources/loot/tables/bandit_table.tres",
	"beast": "res://resources/loot/tables/beast_table.tres",
	"skeleton": "res://resources/loot/tables/skeleton_table.tres",
	"warrior": "res://resources/loot/tables/warrior_table.tres",
	"mystic": "res://resources/loot/tables/mystic_table.tres",
	"cultist": "res://resources/loot/tables/cultist_table.tres",
	"boss": "res://resources/loot/tables/boss_table.tres",
}

static var _cache: Dictionary = {}


static func get_loot_table(template: Dictionary) -> LootTableData:
	var name_lower: String = String(template.get("name", "")).to_lower()
	var sprite_type: String = String(template.get("sprite_type", "")).to_lower()
	var key := _resolve_key(name_lower, sprite_type)
	return _load_table(key)


static func _resolve_key(name_lower: String, sprite_type: String) -> String:
	if name_lower.find("forsaken lord") >= 0:
		return "boss"
	if sprite_type in ["goblin"]:
		return "goblin"
	if sprite_type in ["thug", "archer"]:
		return "bandit"
	if sprite_type in ["spider", "wolf"]:
		return "beast"
	if sprite_type in ["skeleton"]:
		return "skeleton"
	if sprite_type in ["orc", "troll", "rock_golem", "colossus"]:
		return "warrior"
	if sprite_type in ["mage", "witch"]:
		return "mystic"
	if sprite_type == "boss":
		return "boss"
	if sprite_type in ["assassin", "death_knight", "boss"]:
		return "cultist"
	return "beast"


static func _load_table(key: String) -> LootTableData:
	if _cache.has(key):
		return _cache[key] as LootTableData
	var path: String = String(TABLE_PATHS.get(key, ""))
	if path.is_empty():
		return null
	var table := load(path) as LootTableData
	_cache[key] = table
	return table
