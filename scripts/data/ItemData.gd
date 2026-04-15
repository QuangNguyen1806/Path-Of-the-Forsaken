class_name ItemData
extends Resource

enum ItemKind {
	EQUIPMENT,
	MATERIAL,
}

enum EquipSlot {
	NONE,
	HELMET,
	CHESTPIECE,
	LEGGINGS,
	BOOTS,
	WEAPON,
	CHARM,
}

enum Rarity {
	COMMON,
	UNCOMMON,
	RARE,
	EPIC,
}

@export var item_id: String = ""
@export var display_name: String = ""
@export_multiline var description: String = ""

@export var item_kind: ItemKind = ItemKind.EQUIPMENT
@export var equip_slot: EquipSlot = EquipSlot.NONE
@export var rarity: Rarity = Rarity.COMMON
@export var icon: Texture2D

# Core attribute bonuses.
@export var str_bonus: int = 0
@export var con_bonus: int = 0

# Optional derived combat bonuses.
@export var max_hp_bonus: int = 0
@export var base_damage_bonus: int = 0
@export var block_chance_bonus: float = 0.0
@export var block_reduction_bonus: float = 0.0

# Optional metadata for crafting / item tags.
@export var tags: PackedStringArray = []


func is_equipment() -> bool:
	return item_kind == ItemKind.EQUIPMENT


func is_material() -> bool:
	return item_kind == ItemKind.MATERIAL
