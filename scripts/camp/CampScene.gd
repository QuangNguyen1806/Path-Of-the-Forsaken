# CampScene — between encounters. Drives run inventory, crafting, and equipment UI.
extends Node

const DEBUG_SCENES := false
const CAMP_AUTO_HEAL_PERCENT := 0.15
const REST_HEAL_PERCENT := 0.15
const COMBAT_MAX_ENERGY := 6
const SCAVENGE_MAX_TYPES := 3
const SCAVENGE_MAX_QTY_PER_LOOT := 3
const SCAVENGE_MATERIAL_TABLE: Array[Dictionary] = [
	{"item_id": "iron_fragment", "weight": 24, "min_qty": 1, "max_qty": 2},
	{"item_id": "slime_gel", "weight": 22, "min_qty": 1, "max_qty": 2},
	{"item_id": "bandit_cloth", "weight": 18, "min_qty": 1, "max_qty": 2},
	{"item_id": "goblin_leather", "weight": 16, "min_qty": 1, "max_qty": 2},
	{"item_id": "rat_hide", "weight": 16, "min_qty": 1, "max_qty": 3},
	{"item_id": "pyrrhite_shard", "weight": 4, "min_qty": 1, "max_qty": 1},
]

const SLOT_ORDER: PackedStringArray = [
	"helmet", "chestpiece", "leggings", "boots",
	"weapon", "charm_1", "charm_2", "charm_3",
]

const SLOT_LABELS := {
	"helmet": "Helmet",
	"chestpiece": "Chest",
	"leggings": "Legs",
	"boots": "Boots",
	"weapon": "Weapon",
	"charm_1": "Accessory 1",
	"charm_2": "Accessory 2",
	"charm_3": "Accessory 3",
}

const RARITY_COLORS := {
	0: Color8(154, 144, 128),
	1: Color8(106, 170, 68),
	2: Color8(68, 153, 238),
	3: Color8(204, 102, 255),
}

@export_group("Layout (fractions of viewport)")
@export var knight_x_fraction: float = 400.0 / 1280.0
@export var knight_y_fraction: float = 460.0 / 720.0
@export var base_sprite_scale: float = 2.0
@export var design_ref_min_size: float = 720.0
@export var sprite_scale_min: float = 1.0
@export var sprite_scale_max: float = 3.5

@onready var encounter_label: Label = $UI/Root/MainChrome/MainHBox/StashColumn/SV1/EncounterLabel
@onready var stash_search: LineEdit = $UI/Root/MainChrome/MainHBox/StashColumn/SV1/StashSearch
@onready var craft_list: VBoxContainer = $UI/Root/MainChrome/MainHBox/StashColumn/SV1/StashScroll/CraftList
@onready var inv_search: LineEdit = $UI/Root/MainChrome/MainHBox/InventoryColumn/IV1/InvSearch
@onready var inv_list: VBoxContainer = $UI/Root/MainChrome/MainHBox/InventoryColumn/IV1/InvScroll/InvList
@onready var inspect_label: Label = $UI/Root/MainChrome/MainHBox/InventoryColumn/IV1/InspectPanel/InspectLabel
@onready var equip_grid: GridContainer = $UI/Root/MainChrome/MainHBox/RightColumn/EquipmentPanel/EV1/EquipGrid
@onready var line_hp: Label = $UI/Root/MainChrome/MainHBox/RightColumn/StatsPanel/StatsVBox/StatsBody/LineHP
@onready var line_energy: Label = $UI/Root/MainChrome/MainHBox/RightColumn/StatsPanel/StatsVBox/StatsBody/LineEnergy
@onready var line_level: Label = $UI/Root/MainChrome/MainHBox/RightColumn/StatsPanel/StatsVBox/StatsBody/LineLevel
@onready var line_str: Label = $UI/Root/MainChrome/MainHBox/RightColumn/StatsPanel/StatsVBox/StatsBody/LineSTR
@onready var line_con: Label = $UI/Root/MainChrome/MainHBox/RightColumn/StatsPanel/StatsVBox/StatsBody/LineCON
@onready var invest_btn: Button = $UI/Root/MainChrome/MainHBox/RightColumn/StatsPanel/StatsVBox/InvestButton

@onready var main_chrome: MarginContainer = $UI/Root/MainChrome
@onready var bottom_full: HBoxContainer = $UI/Root/BottomFull
@onready var bottom_minimal: HBoxContainer = $UI/Root/BottomMinimal
@onready var hide_btn: Button = $UI/Root/BottomFull/HideButton
@onready var show_btn: Button = $UI/Root/BottomMinimal/ShowButton
@onready var ready_btn: Button = $UI/Root/BottomFull/ReadyButton
@onready var ready_btn_min: Button = $UI/Root/BottomMinimal/ReadyButtonMin
@onready var rest_btn: Button = $UI/Root/BottomFull/RestButton
@onready var heal_popup: Label = $UI/Root/HealPopup

@onready var invest_dim: ColorRect = $UI/Root/InvestDim
@onready var invest_panel: PanelContainer = $UI/Root/InvestPanel
@onready var points_label: Label = $UI/Root/InvestPanel/IV/PointsLabel
@onready var str_label: Label = $UI/Root/InvestPanel/IV/StrRow/StrLabel
@onready var str_spend_btn: Button = $UI/Root/InvestPanel/IV/StrRow/StrButton
@onready var con_label: Label = $UI/Root/InvestPanel/IV/ConRow/ConLabel
@onready var con_spend_btn: Button = $UI/Root/InvestPanel/IV/ConRow/ConButton
@onready var invest_confirm_btn: Button = $UI/Root/InvestPanel/IV/ConfirmButton

var _em: Node
var _run_inventory: Node
var _knight_anchor: Node2D
var _selected_item_id: String = ""
var _rumor_label: Label
var _night_choice_dim: ColorRect
var _night_choice_panel: PanelContainer


func _ready() -> void:
	var music: Node = get_node_or_null("/root/MusicManager")
	if music and music.has_method("play_bgm"):
		music.call("play_bgm", "camp_theme")
	_log("[CampScene] _ready()")

	get_viewport().size_changed.connect(_on_viewport_resized)

	_em = get_node_or_null("/root/EncounterManager")
	_run_inventory = get_node_or_null("/root/RunInventory")
	_apply_stats_text_style()
	_rumor_label = Label.new()
	_rumor_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_rumor_label.add_theme_font_size_override("font_size", 11)
	_rumor_label.add_theme_color_override("font_color", Color(0.77, 0.75, 0.68))
	var encounter_parent := encounter_label.get_parent()
	if encounter_parent:
		encounter_parent.add_child(_rumor_label)

	_populate_equipment_slots()
	_connect_inventory_signals()

	stash_search.text_changed.connect(_on_search_changed)
	inv_search.text_changed.connect(_on_search_changed)

	var max_hp := _get_effective_max_hp()
	var healed_amount: int = 0
	if _em:
		var hp_now: int = _em.player_hp_carry if _em.player_hp_carry >= 0 else max_hp
		var heal_mult: float = _em.get_camp_heal_multiplier() if _em.has_method("get_camp_heal_multiplier") else 1.0
		var heal: int = int(max_hp * CAMP_AUTO_HEAL_PERCENT * heal_mult)
		healed_amount = mini(heal, max_hp - hp_now)
		if healed_amount > 0:
			_em.player_hp_carry = hp_now + healed_amount
			var rs: Node = get_node_or_null("/root/RunStats")
			if rs and rs.has_method("record_healed"):
				rs.call("record_healed", healed_amount)

	_refresh_all_panels()

	heal_popup.visible = false
	if healed_amount > 0:
		heal_popup.text = "+%d HP" % healed_amount
		heal_popup.visible = true
		_fade_out_popup()

	var sprite_layer: Node2D = $Stage/SpriteLayer
	_knight_anchor = Node2D.new()
	sprite_layer.add_child(_knight_anchor)
	var knight_draw_script: Script = load("res://scripts/ui/CharacterSprite.gd") as Script
	if knight_draw_script:
		var sleep_sprite := knight_draw_script.new() as Node2D
		sleep_sprite.rotation_degrees = 90.0
		sleep_sprite.position = Vector2(-16.0, -8.0)
		_knight_anchor.add_child(sleep_sprite)
	else:
		push_error("CampScene: CharacterSprite.gd failed to load for sleeping sprite")

	_layout_stage()

	ready_btn.pressed.connect(_on_ready_pressed)
	ready_btn_min.pressed.connect(_on_ready_pressed)
	ready_btn.text = "Ready"
	ready_btn_min.text = "Ready"
	rest_btn.visible = false
	rest_btn.disabled = true
	hide_btn.pressed.connect(_on_hide_pressed)
	show_btn.pressed.connect(_on_show_pressed)
	invest_btn.pressed.connect(_open_invest_menu)
	invest_confirm_btn.pressed.connect(_close_invest_menu)
	str_spend_btn.pressed.connect(_on_spend_str)
	con_spend_btn.pressed.connect(_on_spend_con)
	invest_dim.gui_input.connect(_on_invest_dim_input)
	_build_night_choice_popup()


func _connect_inventory_signals() -> void:
	if _run_inventory == null:
		return
	_run_inventory.connect("inventory_changed", _refresh_all_panels)
	_run_inventory.connect("materials_changed", _refresh_all_panels)
	_run_inventory.connect("equipment_changed", _refresh_all_panels)
	_run_inventory.connect("loot_received", _on_loot_received)


func _on_viewport_resized() -> void:
	_layout_stage()


func _layout_stage() -> void:
	var size: Vector2 = get_viewport().get_visible_rect().size
	var scale_f: float = clampf(
		base_sprite_scale * minf(size.x, size.y) / design_ref_min_size,
		sprite_scale_min,
		sprite_scale_max
	)
	if _knight_anchor:
		_knight_anchor.position = Vector2(size.x * knight_x_fraction, size.y * knight_y_fraction)
		_knight_anchor.scale = Vector2(scale_f, scale_f)


func _populate_equipment_slots() -> void:
	for child in equip_grid.get_children():
		child.queue_free()

	for slot_key in SLOT_ORDER:
		var b := Button.new()
		b.custom_minimum_size = Vector2(120, 48)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.clip_text = true
		b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		b.set_meta("slot_key", slot_key)
		b.pressed.connect(func():
			_on_equip_slot_pressed(slot_key)
		)
		equip_grid.add_child(b)

	_refresh_equipment_slots()


func _refresh_all_panels() -> void:
	_refresh_labels()
	_refresh_inventory_list()
	_refresh_craft_list()
	_refresh_equipment_slots()
	_refresh_inspect_panel()


func _trigger_rest_micro_event() -> void:
	if _em == null:
		return
	var roll: int = randi() % 4
	match roll:
		0:
			_em.add_xp(10)
			_em.set_flag("dream_visited")
			_show_scavenge_gain_toast("You dream a name you almost remember. +10 XP")
		1:
			var rs: Node = get_node_or_null("/root/RunStats")
			if rs and rs.has_method("record_lore_shard"):
				rs.call("record_lore_shard", "camp_moth", "A pale moth sat in the firelight without burning.")
			_show_scavenge_gain_toast("A pale moth rests on your hand. The fire goes quiet.")
		2:
			if int(_em.player_con) >= 3:
				var max_hp: int = _get_effective_max_hp()
				var hp_now: int = _em.player_hp_carry if _em.player_hp_carry >= 0 else max_hp
				_em.player_hp_carry = mini(max_hp, hp_now + 6)
				_show_scavenge_gain_toast("You wake rested. +6 HP")
			else:
				_em.set_flag("camp_tired")
				_show_scavenge_gain_toast("Something circled camp. -1 stamina next fight.")
		_:
			_show_scavenge_gain_toast("The fire cracks. Nobody talks.")


func _get_equipment_bonuses() -> Dictionary:
	if _run_inventory:
		return _run_inventory.call("get_total_bonuses")
	return {
		"str_bonus": 0,
		"con_bonus": 0,
		"max_hp_bonus": 0,
	}


func _get_effective_max_hp() -> int:
	if _em and _em.has_method("get_effective_max_hp_for_run"):
		return int(_em.get_effective_max_hp_for_run())
	var base: int = 65
	var con: int = _em.player_con if _em else 0
	var bonuses := _get_equipment_bonuses()
	base += (con + int(bonuses.get("con_bonus", 0))) * 5
	base += int(bonuses.get("max_hp_bonus", 0))
	return base


func _apply_stats_text_style() -> void:
	var labels: Array[Label] = [line_hp, line_energy, line_level, line_str, line_con]
	for label in labels:
		label.add_theme_color_override("font_color", Color(0.96, 0.96, 0.96, 1.0))
	line_level.add_theme_font_size_override("font_size", 17)


func _refresh_labels() -> void:
	if not _em:
		encounter_label.text = "Next: —"
		line_hp.text = "Health: —"
		line_energy.text = "Energy: %d / %d (each battle)" % [COMBAT_MAX_ENERGY, COMBAT_MAX_ENERGY]
		line_level.text = "Level: —"
		line_str.text = "STR: —"
		line_con.text = "CON: —"
		invest_btn.text = "Invest Points (0)"
		invest_btn.disabled = true
		return

	var bonuses := _get_equipment_bonuses()
	var total_str: int = _em.player_power + int(bonuses.get("str_bonus", 0))
	var total_con: int = _em.player_con + int(bonuses.get("con_bonus", 0))

	var max_hp := _get_effective_max_hp()
	var hp_now: int = _em.player_hp_carry if _em.player_hp_carry >= 0 else max_hp
	encounter_label.text = "Next: %s" % _em.get_forest_corner_label()
	if _rumor_label:
		_rumor_label.text = _em.get_known_checks_hint()

	line_hp.text = "Health: %d / %d" % [hp_now, max_hp]
	line_energy.text = "Energy: %d / %d (each battle)" % [COMBAT_MAX_ENERGY, COMBAT_MAX_ENERGY]

	var xp_next: int = _em.xp_to_next_level()
	var xp_note: String = "%d XP to next" % xp_next if xp_next > 0 else "MAX"
	line_level.text = "Level: %d  (%s)    GOLD: %d" % [_em.player_level, xp_note, _em.player_gold]

	line_str.text = "STR: %d (+%d gear)  Damage: %d" % [total_str, int(bonuses.get("str_bonus", 0)), total_str * 2]
	line_con.text = "CON: %d (+%d gear)  Max HP bonus: +%d" % [total_con, int(bonuses.get("con_bonus", 0)), int(bonuses.get("max_hp_bonus", 0))]

	var pts: int = _em.unspent_points
	invest_btn.text = "Invest Points (%d)" % pts
	invest_btn.disabled = pts <= 0


func _refresh_inventory_list() -> void:
	for child in inv_list.get_children():
		child.queue_free()

	if _run_inventory == null:
		var empty := Label.new()
		empty.text = "RunInventory autoload missing."
		inv_list.add_child(empty)
		return

	var query: String = inv_search.text.strip_edges().to_lower()
	var rows: Array[Dictionary] = _run_inventory.call("get_inventory_view")
	var mat_rows: Array[Dictionary] = _run_inventory.call("get_materials_view")
	var shown: int = 0
	for row in rows:
		var item_id: String = String(row.get("item_id", ""))
		var name: String = String(row.get("name", item_id))
		var qty: int = int(row.get("qty", 1))
		if not query.is_empty() and name.to_lower().find(query) < 0:
			continue
		var rarity: int = int(row.get("rarity", 0))
		inv_list.add_child(_build_inventory_row(item_id, name, qty, rarity, true))
		shown += 1

	for row in mat_rows:
		var item_id: String = String(row.get("item_id", ""))
		var base_name: String = String(row.get("name", item_id))
		var name: String = "%s [Material]" % base_name
		var qty: int = int(row.get("qty", 1))
		if not query.is_empty() and base_name.to_lower().find(query) < 0:
			continue
		var rarity: int = int(row.get("rarity", 0))
		inv_list.add_child(_build_inventory_row(item_id, name, qty, rarity, false))
		shown += 1

	if shown == 0:
		var empty := Label.new()
		empty.text = "No inventory items."
		empty.add_theme_color_override("font_color", Color8(122, 112, 96))
		inv_list.add_child(empty)


func _build_inventory_row(item_id: String, name: String, qty: int, rarity: int, can_equip: bool) -> Control:
	var row_panel := PanelContainer.new()
	row_panel.custom_minimum_size = Vector2(0, 44)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row_panel.add_child(row)

	var name_label := Label.new()
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.text = "%s (x%d)" % [name, qty]
	name_label.clip_text = true
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_label.add_theme_color_override("font_color", RARITY_COLORS.get(rarity, Color8(154, 144, 128)))
	row.add_child(name_label)

	var inspect_btn := Button.new()
	inspect_btn.text = "Inspect"
	inspect_btn.custom_minimum_size = Vector2(60, 22)
	inspect_btn.pressed.connect(func():
		_selected_item_id = item_id
		_refresh_inspect_panel()
	)
	row.add_child(inspect_btn)

	if can_equip:
		var equip_btn := Button.new()
		equip_btn.text = "Equip"
		equip_btn.custom_minimum_size = Vector2(54, 22)
		equip_btn.pressed.connect(func():
			if _run_inventory.call("equip", item_id):
				_selected_item_id = item_id
				_refresh_all_panels()
		)
		row.add_child(equip_btn)

	return row_panel


func _refresh_craft_list() -> void:
	for child in craft_list.get_children():
		child.queue_free()

	var recipes: Array[Dictionary] = CraftingRecipes.get_all()
	var query: String = stash_search.text.strip_edges().to_lower()
	var shown: int = 0
	for recipe in recipes:
		var name: String = String(recipe.get("display_name", "Unknown Recipe"))
		if not query.is_empty() and name.to_lower().find(query) < 0:
			continue
		craft_list.add_child(_build_recipe_row(recipe))
		shown += 1

	if shown == 0:
		var empty := Label.new()
		empty.text = "No matching recipes."
		empty.add_theme_color_override("font_color", Color8(122, 112, 96))
		craft_list.add_child(empty)


func _build_recipe_row(recipe: Dictionary) -> Control:
	var row_panel := PanelContainer.new()
	row_panel.custom_minimum_size = Vector2(0, 56)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	row_panel.add_child(v)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	v.add_child(top)

	var name: String = String(recipe.get("display_name", "Recipe"))
	var item_id: String = String(recipe.get("item_id", ""))
	var name_label := Label.new()
	name_label.text = name
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(name_label)

	var craft_btn := Button.new()
	craft_btn.text = "Craft"
	craft_btn.custom_minimum_size = Vector2(52, 22)
	var req: Dictionary = recipe.get("requirements", {})
	craft_btn.disabled = _run_inventory == null or not _run_inventory.call("can_craft", req)
	craft_btn.pressed.connect(func():
		_on_craft_pressed(item_id, req)
	)
	top.add_child(craft_btn)

	var inspect_btn := Button.new()
	inspect_btn.text = "Inspect"
	inspect_btn.custom_minimum_size = Vector2(54, 22)
	inspect_btn.pressed.connect(func():
		_selected_item_id = item_id
		_refresh_inspect_panel()
	)
	top.add_child(inspect_btn)

	var req_label := Label.new()
	req_label.text = _format_requirements(req)
	req_label.add_theme_font_size_override("font_size", 11)
	req_label.add_theme_color_override("font_color", Color8(122, 112, 96))
	v.add_child(req_label)
	return row_panel


func _format_requirements(requirements: Dictionary) -> String:
	if requirements.is_empty():
		return "No materials required."
	var parts: PackedStringArray = []
	for item_id in requirements.keys():
		var needed: int = int(requirements[item_id])
		var mats: Dictionary = _run_inventory.get("materials") if _run_inventory else {}
		var have: int = int(mats.get(item_id, 0))
		var name: String = _run_inventory.call("get_item_name", String(item_id)) if _run_inventory else String(item_id)
		parts.append("%s %d/%d" % [name, have, needed])
	return "Requires: %s" % ", ".join(parts)


func _on_craft_pressed(item_id: String, requirements: Dictionary) -> void:
	if _run_inventory == null:
		return
	if not _run_inventory.call("consume_materials", requirements):
		return
	_run_inventory.call("add_item", item_id, 1)
	_selected_item_id = item_id
	_refresh_all_panels()


func _refresh_equipment_slots() -> void:
	if _run_inventory == null:
		return
	var slots: Dictionary = _run_inventory.get("equipment_slots")
	for child in equip_grid.get_children():
		if child is not Button:
			continue
		var button := child as Button
		var slot_key: String = String(button.get_meta("slot_key", ""))
		var slot_label: String = SLOT_LABELS.get(slot_key, slot_key)
		var item_id: String = String(slots.get(slot_key, ""))
		if item_id.is_empty():
			button.text = "%s\nEmpty" % slot_label
			button.add_theme_color_override("font_color", Color8(122, 112, 96))
		else:
			var item_name: String = _run_inventory.call("get_item_name", item_id)
			button.text = "%s\n%s" % [slot_label, item_name]
			button.add_theme_color_override("font_color", Color8(240, 232, 216))


func _on_equip_slot_pressed(slot_key: String) -> void:
	if _run_inventory == null:
		return
	var slots: Dictionary = _run_inventory.get("equipment_slots")
	var item_id: String = String(slots.get(slot_key, ""))
	if item_id.is_empty():
		return
	_run_inventory.call("unequip", slot_key)
	_selected_item_id = item_id
	_refresh_all_panels()


func _refresh_inspect_panel() -> void:
	if _selected_item_id.is_empty() or _run_inventory == null:
		var loot_summary: String = _run_inventory.call("get_last_loot_summary") if _run_inventory else ""
		inspect_label.text = "Not Inspecting Anything..."
		if not loot_summary.is_empty():
			inspect_label.text += "\nLast loot: %s" % loot_summary
		return

	var item: ItemData = _run_inventory.call("get_item", _selected_item_id)
	if item == null:
		inspect_label.text = "Unknown item."
		return

	var lines: PackedStringArray = []
	lines.append("%s" % item.display_name)
	lines.append(item.description)
	lines.append("Type: %s" % _slot_name_from_item(item))
	var bonus_parts: PackedStringArray = []
	if item.str_bonus != 0:
		bonus_parts.append("+%d STR" % item.str_bonus)
	if item.con_bonus != 0:
		bonus_parts.append("+%d CON" % item.con_bonus)
	if item.max_hp_bonus != 0:
		bonus_parts.append("+%d Max HP" % item.max_hp_bonus)
	if item.base_damage_bonus != 0:
		bonus_parts.append("+%d Base Damage" % item.base_damage_bonus)
	if item.block_chance_bonus != 0.0:
		bonus_parts.append("+%d%% Block Chance" % int(round(item.block_chance_bonus * 100.0)))
	if item.block_reduction_bonus != 0.0:
		bonus_parts.append("+%d%% Block Reduction" % int(round(item.block_reduction_bonus * 100.0)))
	if bonus_parts.is_empty():
		bonus_parts.append("No stat bonuses")
	lines.append("Bonuses: %s" % ", ".join(bonus_parts))
	inspect_label.text = "\n".join(lines)


func _slot_name_from_item(item: ItemData) -> String:
	match item.equip_slot:
		ItemData.EquipSlot.HELMET:
			return "Helmet"
		ItemData.EquipSlot.CHESTPIECE:
			return "Chestpiece"
		ItemData.EquipSlot.LEGGINGS:
			return "Leggings"
		ItemData.EquipSlot.BOOTS:
			return "Boots"
		ItemData.EquipSlot.WEAPON:
			return "Weapon"
		ItemData.EquipSlot.CHARM:
			return "Accessory"
		_:
			return "Material"


func _on_search_changed(_new_text: String) -> void:
	_refresh_inventory_list()
	_refresh_craft_list()


func _on_loot_received(_summary_text: String) -> void:
	# Loot summary toast is handled globally by LootToast autoload.
	_refresh_inspect_panel()


func _on_hide_pressed() -> void:
	if invest_panel.visible:
		_close_invest_menu()
	main_chrome.visible = false
	bottom_full.visible = false
	bottom_minimal.visible = true


func _on_show_pressed() -> void:
	main_chrome.visible = true
	bottom_full.visible = true
	bottom_minimal.visible = false


func _open_invest_menu() -> void:
	if not _em or _em.unspent_points <= 0:
		return
	_refresh_invest_panel()
	invest_dim.visible = true
	invest_panel.visible = true


func _close_invest_menu() -> void:
	invest_dim.visible = false
	invest_panel.visible = false


func _on_invest_dim_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_close_invest_menu()


func _refresh_invest_panel() -> void:
	if not _em:
		return
	var pts: int = _em.unspent_points
	points_label.text = "Points: %d" % pts
	str_label.text = "STR %d  (+2 damage per point)" % _em.player_power
	con_label.text = "CON %d  (+5 max HP per point)" % _em.player_con
	str_spend_btn.disabled = pts <= 0
	con_spend_btn.disabled = pts <= 0


func _on_spend_str() -> void:
	if not _em or _em.unspent_points <= 0:
		return
	_em.unspent_points -= 1
	_em.player_power += 1
	_refresh_invest_panel()
	_refresh_labels()


func _on_spend_con() -> void:
	if not _em or _em.unspent_points <= 0:
		return
	_em.unspent_points -= 1
	_em.player_con += 1
	if _em.player_hp_carry >= 0:
		_em.player_hp_carry = mini(_em.player_hp_carry + 5, _get_effective_max_hp())
	_refresh_invest_panel()
	_refresh_labels()


func _fade_out_popup() -> void:
	await get_tree().create_timer(1.5).timeout
	var tween := create_tween()
	tween.tween_property(heal_popup, "modulate:a", 0.0, 0.8)
	await tween.finished
	heal_popup.visible = false
	heal_popup.modulate.a = 1.0


func _on_ready_pressed() -> void:
	_play_sfx("ui_confirm", -3.0)
	_open_night_choice_popup()


func _roll_scavenge_material() -> Dictionary:
	var total_weight: int = 0
	for row in SCAVENGE_MATERIAL_TABLE:
		total_weight += int((row as Dictionary).get("weight", 1))
	if total_weight <= 0:
		return {}
	var roll: int = randi() % total_weight
	var acc: int = 0
	for row in SCAVENGE_MATERIAL_TABLE:
		acc += int((row as Dictionary).get("weight", 1))
		if roll < acc:
			return row
	return SCAVENGE_MATERIAL_TABLE[0]


func _roll_scavenge_bundle() -> Array[Dictionary]:
	var target_types: int = randi_range(0, SCAVENGE_MAX_TYPES)
	var chosen_ids: Dictionary = {}
	var drops: Array[Dictionary] = []
	var attempts: int = 0
	while drops.size() < target_types and attempts < 20:
		attempts += 1
		var pick: Dictionary = _roll_scavenge_material()
		var item_id: String = String(pick.get("item_id", ""))
		if item_id.is_empty() or chosen_ids.has(item_id):
			continue
		chosen_ids[item_id] = true
		var qty: int = randi_range(0, SCAVENGE_MAX_QTY_PER_LOOT)
		if qty <= 0:
			continue
		drops.append({"item_id": item_id, "qty": qty})
	if drops.is_empty():
		var fallback: Dictionary = _roll_scavenge_material()
		var fallback_id: String = String(fallback.get("item_id", "iron_fragment"))
		drops.append({"item_id": fallback_id, "qty": 1})
	return drops


func _build_night_choice_popup() -> void:
	var root: Node = get_node_or_null("UI/Root")
	if root == null:
		return
	_night_choice_dim = ColorRect.new()
	_night_choice_dim.visible = false
	_night_choice_dim.color = Color(0.0, 0.0, 0.0, 0.62)
	_night_choice_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_night_choice_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(_night_choice_dim)

	_night_choice_panel = PanelContainer.new()
	_night_choice_panel.visible = false
	_night_choice_panel.custom_minimum_size = Vector2(520, 300)
	_night_choice_panel.set_anchors_preset(Control.PRESET_CENTER)
	_night_choice_panel.position = Vector2(-260, -150)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.09, 0.11, 0.96)
	style.border_color = Color(0.28, 0.30, 0.34, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	_night_choice_panel.add_theme_stylebox_override("panel", style)
	root.add_child(_night_choice_panel)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	_night_choice_panel.add_child(col)

	var title := Label.new()
	title.text = "What would you like to do for tonight?"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.96, 0.95, 0.92))
	col.add_child(title)

	var hint := Label.new()
	var act_line := "Choose one action, then continue to the route."
	if _em and _em.has_method("get_act_campfire_line"):
		act_line = String(_em.call("get_act_campfire_line"))
	hint.text = act_line
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", Color(0.76, 0.78, 0.82))
	col.add_child(hint)

	var btn_col := VBoxContainer.new()
	btn_col.add_theme_constant_override("separation", 8)
	col.add_child(btn_col)

	var rest_choice := Button.new()
	rest_choice.text = "Rest (Heal 15%)"
	rest_choice.custom_minimum_size = Vector2(0, 40)
	rest_choice.pressed.connect(_on_night_choice_rest)
	btn_col.add_child(rest_choice)

	var scav_choice := Button.new()
	scav_choice.text = "Scavenge (Materials)"
	scav_choice.custom_minimum_size = Vector2(0, 40)
	scav_choice.pressed.connect(_on_night_choice_scavenge)
	btn_col.add_child(scav_choice)

	var watch_choice := Button.new()
	watch_choice.text = "Keep Watch (+12 gold, steadier next fight)"
	watch_choice.custom_minimum_size = Vector2(0, 40)
	watch_choice.pressed.connect(_on_night_choice_watch)
	btn_col.add_child(watch_choice)


func _open_night_choice_popup() -> void:
	if _night_choice_dim == null or _night_choice_panel == null:
		return
	_night_choice_dim.visible = true
	_night_choice_panel.visible = true


func _close_night_choice_popup() -> void:
	if _night_choice_dim:
		_night_choice_dim.visible = false
	if _night_choice_panel:
		_night_choice_panel.visible = false


func _on_night_choice_rest() -> void:
	_play_sfx("heal", -4.0)
	_close_night_choice_popup()
	if _em:
		var max_hp := _get_effective_max_hp()
		var hp_now: int = _em.player_hp_carry if _em.player_hp_carry >= 0 else max_hp
		var heal_mult: float = _em.get_camp_heal_multiplier() if _em.has_method("get_camp_heal_multiplier") else 1.0
		var heal: int = int(max_hp * REST_HEAL_PERCENT * heal_mult)
		var actual: int = mini(heal, max_hp - hp_now)
		if actual > 0:
			_em.player_hp_carry = hp_now + actual
			var rs: Node = get_node_or_null("/root/RunStats")
			if rs and rs.has_method("record_healed"):
				rs.call("record_healed", actual)
			_show_scavenge_gain_toast("+%d HP" % actual)
	_trigger_rest_micro_event()
	_refresh_all_panels()
	_go_to_route_after_night_choice()


func _on_night_choice_scavenge() -> void:
	_play_sfx("ui_use_item", -4.0)
	_close_night_choice_popup()
	var loot_parts: PackedStringArray = []
	var drops: Array[Dictionary] = _roll_scavenge_bundle()
	for row in drops:
		var item_id: String = String((row as Dictionary).get("item_id", ""))
		var qty: int = int((row as Dictionary).get("qty", 1))
		if item_id.is_empty() or qty <= 0:
			continue
		if _run_inventory and _run_inventory.call("add_item", item_id, qty):
			var name: String = _run_inventory.call("get_item_name", item_id)
			loot_parts.append("+%d %s" % [qty, name] if qty > 1 else "+%s" % name)
	if loot_parts.is_empty():
		# Hard fallback: guarantee at least one crafting material.
		if _run_inventory:
			for fallback in SCAVENGE_MATERIAL_TABLE:
				var fallback_id: String = String((fallback as Dictionary).get("item_id", ""))
				if fallback_id.is_empty():
					continue
				if _run_inventory.call("add_item", fallback_id, 1):
					var fallback_name: String = _run_inventory.call("get_item_name", fallback_id)
					loot_parts.append("+%s" % fallback_name)
					break
	if not loot_parts.is_empty():
		_show_scavenge_gain_toast(", ".join(loot_parts))
	_refresh_all_panels()
	_go_to_route_after_night_choice()


func _on_night_choice_watch() -> void:
	_play_sfx("ui_confirm", -3.0)
	_close_night_choice_popup()
	if _em:
		_em.player_gold += 12
		var rs: Node = get_node_or_null("/root/RunStats")
		if rs and rs.has_method("record_gold_gain"):
			rs.call("record_gold_gain", 12)
		_em.set_flag("watched_the_road")
		if _em.has_method("clear_flag"):
			_em.call("clear_flag", "camp_tired")
	_show_scavenge_gain_toast("+12 gold. You keep the fire.")
	_refresh_all_panels()
	_go_to_route_after_night_choice()


func _go_to_route_after_night_choice() -> void:
	var em: Node = get_node_or_null("/root/EncounterManager")
	if em:
		em.continue_after_camp()
	else:
		get_tree().change_scene_to_file("res://scenes/combat/CombatScene.tscn")


func _show_scavenge_gain_toast(summary: String) -> void:
	_play_sfx("ui_buy_sell", -4.0)
	var toast: Node = get_node_or_null("/root/LootToast")
	if toast and toast.has_method("show_message"):
		toast.call("show_message", summary)


func _play_sfx(key: String, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	var sfx: Node = get_node_or_null("/root/SfxManager")
	if sfx and sfx.has_method("play_sfx"):
		sfx.call("play_sfx", key, volume_db, pitch)


func _log(msg: String) -> void:
	if DEBUG_SCENES:
		print(msg)
