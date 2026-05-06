class_name CraftingRecipes
extends RefCounted

const RECIPES := [
	{
		"item_id": "leather_helmet",
		"display_name": "Leather Helmet",
		"requirements": {"goblin_leather": 3},
	},
	{
		"item_id": "bandit_tunic",
		"display_name": "Bandit Tunic",
		"requirements": {"bandit_cloth": 3},
	},
	{
		"item_id": "slime_earring",
		"display_name": "Slime Earring",
		"requirements": {"slime_gel": 3},
	},
	{
		"item_id": "iron_helmet",
		"display_name": "Iron Helmet",
		"requirements": {"iron_fragment": 3},
	},
	{
		"item_id": "iron_leggings",
		"display_name": "Iron Leggings",
		"requirements": {"iron_fragment": 3},
	},
	{
		"item_id": "red_dragon_hide_boots",
		"display_name": "Red Dragon Hide Boots",
		"requirements": {"dragon_hide": 3, "pyrrhite_shard": 2},
	},
	{
		"item_id": "pyrrhite_greaves",
		"display_name": "Pyrrhite Greaves",
		"requirements": {"pyrrhite_shard": 4},
	},
	{
		"item_id": "fey_quiver",
		"display_name": "Fey Quiver",
		"requirements": {"pyrrhite_shard": 2, "bandit_cloth": 2},
	},
	{
		"item_id": "bandits_blade",
		"display_name": "Bandit's Blade",
		"requirements": {"bandit_soul": 1},
	},
	{
		"item_id": "bandits_chestpiece",
		"display_name": "Bandit's Chestpiece",
		"requirements": {"bandit_soul": 1},
	},
	{
		"item_id": "bandits_necklace_charm",
		"display_name": "Bandit's Necklace Charm",
		"requirements": {"bandit_soul": 1},
	},
	{
		"item_id": "haunted_blade",
		"display_name": "Haunted Blade",
		"requirements": {"haunted_soul": 1},
	},
	{
		"item_id": "haunted_chestpiece",
		"display_name": "Haunted Chestpiece",
		"requirements": {"haunted_soul": 1},
	},
	{
		"item_id": "haunted_necklace_charm",
		"display_name": "Haunted Necklace Charm",
		"requirements": {"haunted_soul": 1},
	},
	{
		"item_id": "strange_blade",
		"display_name": "Strange Blade",
		"requirements": {"strange_soul": 1},
	},
	{
		"item_id": "strange_chestpiece",
		"display_name": "Strange Chestpiece",
		"requirements": {"strange_soul": 1},
	},
	{
		"item_id": "strange_necklace_charm",
		"display_name": "Strange Necklace Charm",
		"requirements": {"strange_soul": 1},
	},
]


static func get_all() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for recipe in RECIPES:
		result.append((recipe as Dictionary).duplicate(true))
	return result
