extends Node

const ITEM_ROOT := "res://resources/items"

const EQUIPMENT_SLOT_KEYS: PackedStringArray = [
	"helmet",
	"chestpiece",
	"leggings",
	"boots",
	"weapon",
	"charm_1",
	"charm_2",
	"charm_3",
]

signal inventory_changed
signal materials_changed
signal equipment_changed
signal loot_received(summary_text: String)

var inventory_items: Dictionary = {} # item_id -> qty
var materials: Dictionary = {} # item_id -> qty
var equipment_slots: Dictionary = {
	"helmet": "",
	"chestpiece": "",
	"leggings": "",
	"boots": "",
	"weapon": "",
	"charm_1": "",
	"charm_2": "",
	"charm_3": "",
}

var _item_defs: Dictionary = {} # item_id -> ItemData
var _last_loot_summary: String = ""


func _ready() -> void:
	_rebuild_item_cache()
	# Dev: so first launch (main scene = combat) still has consumables to test.
	add_item("minor_healing_potion", 2)


func _rebuild_item_cache() -> void:
	_item_defs.clear()
	# Exported builds (HTML5 / itch.io): DirAccess often won't list real .tres under res://,
	# so the item cache stays empty and the whole inventory appears broken. ResourceLoader
	# listing matches packaged resources in exports (Godot 4.x).
	_scan_items_via_resource_loader(ITEM_ROOT)
	if _item_defs.is_empty():
		_scan_items_recursive_dir_access(ITEM_ROOT)
	if _item_defs.is_empty():
		push_error("RunInventory: failed to discover any ItemData under %s (check export includes resources/items)." % ITEM_ROOT)


func _scan_items_via_resource_loader(path: String) -> void:
	var entries: PackedStringArray = ResourceLoader.list_directory(path)
	for entry in entries:
		if entry.is_empty() or entry.begins_with("."):
			continue
		if entry.ends_with("/"):
			var sub: String = entry.trim_suffix("/")
			if sub.is_empty():
				continue
			_scan_items_via_resource_loader(path.path_join(sub))
			continue
		var file_name := String(entry)
		if file_name.ends_with(".remap"):
			file_name = file_name.trim_suffix(".remap")
		if not file_name.ends_with(".tres"):
			continue
		var full_path := path.path_join(file_name)
		var item := load(full_path) as ItemData
		if item == null or item.item_id.is_empty():
			continue
		_item_defs[item.item_id] = item


func _scan_items_recursive_dir_access(path: String) -> void:
	var dir := DirAccess.open(path)
	if dir == null:
		return
	dir.list_dir_begin()
	while true:
		var name := dir.get_next()
		if name.is_empty():
			break
		if name.begins_with("."):
			continue
		var full_path := path.path_join(name)
		if dir.current_is_dir():
			_scan_items_recursive_dir_access(full_path)
			continue
		if not name.ends_with(".tres"):
			continue
		var item := load(full_path) as ItemData
		if item == null or item.item_id.is_empty():
			continue
		_item_defs[item.item_id] = item
	dir.list_dir_end()


func clear_for_new_run() -> void:
	inventory_items.clear()
	materials.clear()
	for slot in EQUIPMENT_SLOT_KEYS:
		equipment_slots[slot] = ""
	_last_loot_summary = ""
	add_item("minor_healing_potion", 2)
	inventory_changed.emit()
	materials_changed.emit()
	equipment_changed.emit()


func get_item(item_id: String) -> ItemData:
	return _item_defs.get(item_id) as ItemData


func get_item_name(item_id: String) -> String:
	var item := get_item(item_id)
	return item.display_name if item else item_id


func add_item(item_id: String, qty: int = 1) -> bool:
	if qty <= 0:
		return false
	var item := get_item(item_id)
	if item == null:
		push_warning("RunInventory: unknown item_id '%s'" % item_id)
		return false
	if item.is_material():
		materials[item_id] = int(materials.get(item_id, 0)) + qty
		materials_changed.emit()
	elif item.is_equipment() or item.is_consumable():
		inventory_items[item_id] = int(inventory_items.get(item_id, 0)) + qty
		inventory_changed.emit()
	else:
		inventory_items[item_id] = int(inventory_items.get(item_id, 0)) + qty
		inventory_changed.emit()
	return true


func remove_item(item_id: String, qty: int = 1) -> bool:
	if qty <= 0:
		return false
	var item := get_item(item_id)
	if item == null:
		return false
	var source: Dictionary = materials if item.is_material() else inventory_items
	var current: int = int(source.get(item_id, 0))
	if current < qty:
		return false
	current -= qty
	if current <= 0:
		source.erase(item_id)
	else:
		source[item_id] = current
	if item.is_material():
		materials_changed.emit()
	else:
		inventory_changed.emit()
	return true


func equip(item_id: String, preferred_slot: String = "") -> bool:
	var item := get_item(item_id)
	if item == null or not item.is_equipment() or item.equip_slot == ItemData.EquipSlot.NONE:
		return false
	if int(inventory_items.get(item_id, 0)) <= 0:
		return false

	var target_slot := _resolve_slot(item, preferred_slot)
	if target_slot.is_empty():
		return false

	var currently_equipped: String = String(equipment_slots.get(target_slot, ""))
	if not currently_equipped.is_empty():
		add_item(currently_equipped, 1)

	remove_item(item_id, 1)
	equipment_slots[target_slot] = item_id
	equipment_changed.emit()
	return true


func unequip(slot_key: String) -> bool:
	if not equipment_slots.has(slot_key):
		return false
	var item_id: String = String(equipment_slots.get(slot_key, ""))
	if item_id.is_empty():
		return false
	equipment_slots[slot_key] = ""
	var ok := add_item(item_id, 1)
	equipment_changed.emit()
	return ok


func get_total_bonuses() -> Dictionary:
	var totals := {
		"str_bonus": 0,
		"con_bonus": 0,
		"max_hp_bonus": 0,
		"base_damage_bonus": 0,
		"block_chance_bonus": 0.0,
		"block_reduction_bonus": 0.0,
	}
	for slot in EQUIPMENT_SLOT_KEYS:
		var item_id: String = String(equipment_slots.get(slot, ""))
		if item_id.is_empty():
			continue
		var item := get_item(item_id)
		if item == null:
			continue
		totals["str_bonus"] += item.str_bonus
		totals["con_bonus"] += item.con_bonus
		totals["max_hp_bonus"] += item.max_hp_bonus
		totals["base_damage_bonus"] += item.base_damage_bonus
		totals["block_chance_bonus"] += item.block_chance_bonus
		totals["block_reduction_bonus"] += item.block_reduction_bonus
	return totals


func get_inventory_view() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for item_id in inventory_items.keys():
		var qty: int = int(inventory_items[item_id])
		if qty <= 0:
			continue
		var item := get_item(String(item_id))
		rows.append({
			"item_id": String(item_id),
			"qty": qty,
			"name": item.display_name if item else String(item_id),
			"rarity": item.rarity if item else 0,
		})
	rows.sort_custom(func(a, b): return String(a["name"]) < String(b["name"]))
	return rows


func get_materials_view() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for item_id in materials.keys():
		var qty: int = int(materials[item_id])
		if qty <= 0:
			continue
		var item := get_item(String(item_id))
		rows.append({
			"item_id": String(item_id),
			"qty": qty,
			"name": item.display_name if item else String(item_id),
			"rarity": item.rarity if item else 0,
		})
	rows.sort_custom(func(a, b): return String(a["name"]) < String(b["name"]))
	return rows


## Accepts untyped Array so callers using Object.call() (Variant) still match.
func apply_loot(drops: Array, emit_signal: bool = true) -> String:
	var parts: PackedStringArray = []
	for entry in drops:
		if not entry is Dictionary:
			continue
		var d: Dictionary = entry
		var item_id: String = String(d.get("item_id", ""))
		var qty: int = int(d.get("qty", 0))
		if item_id.is_empty() or qty <= 0:
			continue
		if not add_item(item_id, qty):
			continue
		var name := get_item_name(item_id)
		if qty > 1:
			parts.append("+%d %s" % [qty, name])
		else:
			parts.append("+%s" % name)
	_last_loot_summary = ", ".join(parts)
	if emit_signal and not _last_loot_summary.is_empty():
		loot_received.emit(_last_loot_summary)
	return _last_loot_summary


func consume_materials(requirements: Dictionary) -> bool:
	for item_id in requirements.keys():
		var needed: int = int(requirements[item_id])
		if int(materials.get(item_id, 0)) < needed:
			return false
	for item_id in requirements.keys():
		remove_item(String(item_id), int(requirements[item_id]))
	return true


func can_craft(requirements: Dictionary) -> bool:
	for item_id in requirements.keys():
		if int(materials.get(item_id, 0)) < int(requirements[item_id]):
			return false
	return true


func get_last_loot_summary() -> String:
	return _last_loot_summary


func _resolve_slot(item: ItemData, preferred_slot: String) -> String:
	if item.equip_slot == ItemData.EquipSlot.CHARM:
		if not preferred_slot.is_empty() and preferred_slot.begins_with("charm_"):
			return preferred_slot
		for charm_slot in ["charm_1", "charm_2", "charm_3"]:
			if String(equipment_slots.get(charm_slot, "")).is_empty():
				return charm_slot
		return "charm_1"

	var slot_map := {
		ItemData.EquipSlot.HELMET: "helmet",
		ItemData.EquipSlot.CHESTPIECE: "chestpiece",
		ItemData.EquipSlot.LEGGINGS: "leggings",
		ItemData.EquipSlot.BOOTS: "boots",
		ItemData.EquipSlot.WEAPON: "weapon",
	}
	return String(slot_map.get(item.equip_slot, ""))
