class_name LootTableData
extends Resource

@export_range(0.0, 1.0, 0.01) var drop_chance: float = 0.70
@export var max_rolls: int = 1

# Each dictionary entry expects:
# {
#   "item_id": String,
#   "weight": int,
#   "min_qty": int,
#   "max_qty": int
# }
@export var entries: Array[Dictionary] = []


func roll_drops() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if entries.is_empty():
		return result
	if randf() > drop_chance:
		return result

	var total_weight: int = 0
	for entry in entries:
		total_weight += int(entry.get("weight", 0))
	if total_weight <= 0:
		return result

	for _i in range(maxi(1, max_rolls)):
		var pick: Dictionary = _pick_weighted(total_weight)
		if pick.is_empty():
			continue
		var min_qty: int = maxi(1, int(pick.get("min_qty", 1)))
		var max_qty: int = maxi(min_qty, int(pick.get("max_qty", min_qty)))
		var qty: int = randi_range(min_qty, max_qty)
		result.append({
			"item_id": String(pick.get("item_id", "")),
			"qty": qty,
		})
	return _merge_results(result)


func _pick_weighted(total_weight: int) -> Dictionary:
	var roll: int = randi() % total_weight
	var cumulative: int = 0
	for entry in entries:
		cumulative += int(entry.get("weight", 0))
		if roll < cumulative:
			return entry
	return {}


func _merge_results(raw_results: Array[Dictionary]) -> Array[Dictionary]:
	var merged: Dictionary = {}
	for entry in raw_results:
		var item_id: String = String(entry.get("item_id", ""))
		var qty: int = int(entry.get("qty", 0))
		if item_id.is_empty() or qty <= 0:
			continue
		merged[item_id] = int(merged.get(item_id, 0)) + qty

	var flattened: Array[Dictionary] = []
	for item_id in merged.keys():
		flattened.append({
			"item_id": item_id,
			"qty": int(merged[item_id]),
		})
	return flattened
