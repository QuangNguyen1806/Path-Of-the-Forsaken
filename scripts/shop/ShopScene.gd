extends Node

## Camp-style three-column chrome: Shop | Inventory + inspect | Equipment + stats.
## Background comes from EncounterManager so event shops can share the same UI.

const THEME_PATH := "res://resources/ui/game_theme.tres"
const DEFAULT_BG_PATH := "res://resources/assets/background/bg_shop.png"
const COMBAT_MAX_ENERGY := 6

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

var _em: Node
var _ri: Node

var _shop_search: LineEdit
var _shop_list: VBoxContainer
var _inv_search: LineEdit
var _inv_list: VBoxContainer
var _inspect_rtl: RichTextLabel
var _equip_grid: GridContainer
var _line_hp: Label
var _line_energy: Label
var _line_level: Label
var _line_str: Label
var _line_con: Label

var _selected_item_id: String = ""
var _selected_shop_item_id: String = ""
var _selected_shop_price: int = 0
var _shop_header: Label


func _ready() -> void:
	_em = get_node_or_null("/root/EncounterManager")
	_ri = get_node_or_null("/root/RunInventory")
	if _em == null:
		get_tree().change_scene_to_file("res://scenes/combat/CombatScene.tscn")
		return

	EventDebug.log(
		"ShopScene",
		"_ready",
		{"pending_shop_listings": _em.pending_shop_listings, "post_shop_fight_key": _em.pending_shop_fight_key, "gold": _em.player_gold}
	)

	var t: Theme
	if ResourceLoader.exists(THEME_PATH):
		t = load(THEME_PATH) as Theme

	var bg_layer := CanvasLayer.new()
	bg_layer.layer = -10
	add_child(bg_layer)
	var bg_root := Control.new()
	bg_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg_layer.add_child(bg_root)
	var bg_path: String = String(_em.get("pending_shop_bg_path")) if _em else DEFAULT_BG_PATH
	if bg_path.is_empty():
		bg_path = DEFAULT_BG_PATH
	var bg_texture := _load_png_texture(bg_path)
	if bg_texture != null:
		var tr := TextureRect.new()
		tr.set_anchors_preset(Control.PRESET_FULL_RECT)
		tr.texture = bg_texture
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bg_root.add_child(tr)

	var ui := CanvasLayer.new()
	add_child(ui)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	if t:
		root.theme = t
	ui.add_child(root)

	var main_margin := MarginContainer.new()
	main_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_margin.add_theme_constant_override("margin_left", 10)
	main_margin.add_theme_constant_override("margin_right", 10)
	main_margin.add_theme_constant_override("margin_top", 10)
	main_margin.add_theme_constant_override("margin_bottom", 58)
	root.add_child(main_margin)

	var main_h := HBoxContainer.new()
	main_h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_h.add_theme_constant_override("separation", 10)
	main_margin.add_child(main_h)

	# ── Left: Shop ───────────────────────────────────────
	var shop_col := _make_panel_column()
	main_h.add_child(shop_col)
	shop_col.size_flags_stretch_ratio = 1.0

	var shop_v := VBoxContainer.new()
	shop_v.add_theme_constant_override("separation", 6)
	shop_col.add_child(shop_v)

	var shop_title := Label.new()
	shop_title.text = String(_em.get("pending_shop_title")) if _em else "Shop"
	shop_title.add_theme_font_size_override("font_size", 17)
	shop_v.add_child(shop_title)

	_shop_header = Label.new()
	_shop_header.add_theme_font_size_override("font_size", 14)
	_shop_header.add_theme_color_override("font_color", Color.BLACK)
	_shop_header.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	shop_v.add_child(_shop_header)

	_shop_search = LineEdit.new()
	_shop_search.placeholder_text = "Search…"
	_shop_search.custom_minimum_size = Vector2(0, 28)
	_shop_search.text_changed.connect(func(_t): _refresh_shop_list())
	shop_v.add_child(_shop_search)

	var shop_sc := ScrollContainer.new()
	shop_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	shop_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	shop_v.add_child(shop_sc)

	_shop_list = VBoxContainer.new()
	_shop_list.add_theme_constant_override("separation", 6)
	_shop_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shop_sc.add_child(_shop_list)

	# ── Middle: Inventory + inspect ────────────────────────
	var mid_col := _make_panel_column()
	main_h.add_child(mid_col)
	mid_col.size_flags_stretch_ratio = 1.35

	var mid_v := VBoxContainer.new()
	mid_v.add_theme_constant_override("separation", 6)
	mid_col.add_child(mid_v)

	var inv_title := Label.new()
	inv_title.text = "Inventory"
	inv_title.add_theme_font_size_override("font_size", 17)
	mid_v.add_child(inv_title)

	_inv_search = LineEdit.new()
	_inv_search.placeholder_text = "Search…"
	_inv_search.custom_minimum_size = Vector2(0, 28)
	_inv_search.text_changed.connect(func(_t): _refresh_inventory_list())
	mid_v.add_child(_inv_search)

	var inv_sc := ScrollContainer.new()
	inv_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inv_sc.custom_minimum_size = Vector2(0, 160)
	inv_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	mid_v.add_child(inv_sc)

	_inv_list = VBoxContainer.new()
	_inv_list.add_theme_constant_override("separation", 4)
	_inv_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inv_sc.add_child(_inv_list)

	var inspect_panel := PanelContainer.new()
	inspect_panel.custom_minimum_size = Vector2(0, 160)
	mid_v.add_child(inspect_panel)

	_inspect_rtl = RichTextLabel.new()
	_inspect_rtl.bbcode_enabled = true
	_inspect_rtl.scroll_active = true
	_inspect_rtl.custom_minimum_size = Vector2(0, 140)
	_inspect_rtl.add_theme_font_size_override("normal_font_size", 13)
	inspect_panel.add_child(_inspect_rtl)

	# ── Right: Equipment + stats ───────────────────────────
	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(280, 0)
	right.size_flags_stretch_ratio = 1.0
	right.add_theme_constant_override("separation", 8)
	main_h.add_child(right)

	var equip_panel := _make_panel_column()
	equip_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	equip_panel.size_flags_stretch_ratio = 0.55
	right.add_child(equip_panel)

	var equip_v := VBoxContainer.new()
	equip_v.add_theme_constant_override("separation", 6)
	equip_panel.add_child(equip_v)

	var equip_title := Label.new()
	equip_title.text = "Equipment"
	equip_title.add_theme_font_size_override("font_size", 15)
	equip_v.add_child(equip_title)

	_equip_grid = GridContainer.new()
	_equip_grid.columns = 4
	_equip_grid.add_theme_constant_override("h_separation", 6)
	_equip_grid.add_theme_constant_override("v_separation", 6)
	equip_v.add_child(_equip_grid)

	var stats_panel := _make_panel_column()
	stats_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(stats_panel)

	var stats_v := VBoxContainer.new()
	stats_v.add_theme_constant_override("separation", 4)
	stats_panel.add_child(stats_v)

	var stats_title := Label.new()
	stats_title.text = "Stats"
	stats_title.add_theme_font_size_override("font_size", 15)
	stats_v.add_child(stats_title)

	var stats_body := VBoxContainer.new()
	stats_body.add_theme_constant_override("separation", 3)
	stats_v.add_child(stats_body)

	_line_hp = _make_stat_line(stats_body)
	_line_energy = _make_stat_line(stats_body)
	_line_level = _make_stat_line(stats_body)
	_line_str = _make_stat_line(stats_body)
	_line_con = _make_stat_line(stats_body)

	# Bottom bar
	var bottom := HBoxContainer.new()
	bottom.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_left = 12
	bottom.offset_right = -12
	bottom.offset_top = -52
	bottom.offset_bottom = -8
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom.add_theme_constant_override("separation", 12)
	root.add_child(bottom)

	var leave := Button.new()
	leave.text = "Leave shop — continue"
	leave.custom_minimum_size = Vector2(280, 44)
	leave.add_theme_font_size_override("font_size", 17)
	leave.pressed.connect(_on_leave_pressed)
	bottom.add_child(leave)

	_connect_inventory_signals()
	_populate_equipment_slots()
	_refresh_all()

	get_viewport().size_changed.connect(func():
		_refresh_all()
	)


func _make_panel_column() -> PanelContainer:
	var p := PanelContainer.new()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.11, 0.11, 0.12, 0.72)
	st.set_border_width_all(1)
	st.border_color = Color(0.28, 0.3, 0.34, 1.0)
	st.set_corner_radius_all(4)
	st.content_margin_left = 10
	st.content_margin_right = 10
	st.content_margin_top = 10
	st.content_margin_bottom = 10
	p.add_theme_stylebox_override("panel", st)
	return p


func _load_png_texture(path: String) -> Texture2D:
	if path.is_empty():
		return null
	var img := Image.new()
	var err := img.load(ProjectSettings.globalize_path(path))
	if err == OK:
		return ImageTexture.create_from_image(img)
	return load(path) as Texture2D


func _make_stat_line(parent: Control) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", 14)
	l.add_theme_color_override("font_color", Color.BLACK)
	parent.add_child(l)
	return l


func _connect_inventory_signals() -> void:
	if _ri == null:
		return
	if not _ri.inventory_changed.is_connected(_refresh_all):
		_ri.inventory_changed.connect(_refresh_all)
	if not _ri.materials_changed.is_connected(_refresh_all):
		_ri.materials_changed.connect(_refresh_all)
	if not _ri.equipment_changed.is_connected(_refresh_all):
		_ri.equipment_changed.connect(_refresh_all)


func _refresh_all() -> void:
	_refresh_shop_list()
	_refresh_inventory_list()
	_refresh_equipment_slots()
	_refresh_stats()
	_refresh_inspect_panel()


func _get_equipment_bonuses() -> Dictionary:
	if _ri:
		return _ri.call("get_total_bonuses")
	return {"str_bonus": 0, "con_bonus": 0, "max_hp_bonus": 0}


func _get_effective_max_hp() -> int:
	if _em and _em.has_method("get_effective_max_hp_for_run"):
		return int(_em.get_effective_max_hp_for_run())
	var base: int = 65
	var con: int = _em.player_con if _em else 0
	var bonuses := _get_equipment_bonuses()
	base += (con + int(bonuses.get("con_bonus", 0))) * 5
	base += int(bonuses.get("max_hp_bonus", 0))
	return base


func _refresh_stats() -> void:
	if not _em:
		return
	if _shop_header:
		_shop_header.text = "%s   —   Gold: %d" % [_em.get_forest_corner_label(), int(_em.player_gold)]
	var bonuses := _get_equipment_bonuses()
	var total_str: int = _em.player_power + int(bonuses.get("str_bonus", 0))
	var total_con: int = _em.player_con + int(bonuses.get("con_bonus", 0))
	var max_hp := _get_effective_max_hp()
	var hp_now: int = _em.player_hp_carry if _em.player_hp_carry >= 0 else max_hp
	_line_hp.text = "Health: %d / %d" % [hp_now, max_hp]
	_line_energy.text = "Energy: %d / %d (each battle)" % [COMBAT_MAX_ENERGY, COMBAT_MAX_ENERGY]
	var xp_next: int = _em.xp_to_next_level()
	var xp_note: String = "%d XP to next" % xp_next if xp_next > 0 else "MAX"
	_line_level.add_theme_font_size_override("font_size", 17)
	_line_level.text = "Level: %d  (%s)    GOLD: %d" % [_em.player_level, xp_note, _em.player_gold]
	_line_str.text = "STR: %d (+%d gear)  Damage: %d" % [total_str, int(bonuses.get("str_bonus", 0)), total_str * 2]
	_line_con.text = "CON: %d (+%d gear)  Max HP bonus: +%d" % [total_con, int(bonuses.get("con_bonus", 0)), int(bonuses.get("max_hp_bonus", 0))]


func _populate_equipment_slots() -> void:
	for c in _equip_grid.get_children():
		c.queue_free()
	for slot_key in SLOT_ORDER:
		var b := Button.new()
		b.custom_minimum_size = Vector2(112, 44)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.clip_text = true
		b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		b.set_meta("slot_key", slot_key)
		var sk: String = slot_key
		b.pressed.connect(func(): _on_equip_slot_pressed(sk))
		_equip_grid.add_child(b)


func _refresh_equipment_slots() -> void:
	if _ri == null:
		return
	var slots: Dictionary = _ri.get("equipment_slots")
	for child in _equip_grid.get_children():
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
			var item_name: String = _ri.call("get_item_name", item_id)
			button.text = "%s\n%s" % [slot_label, item_name]
			button.add_theme_color_override("font_color", Color8(240, 232, 216))


func _on_equip_slot_pressed(slot_key: String) -> void:
	if _ri == null:
		return
	var slots: Dictionary = _ri.get("equipment_slots")
	var item_id: String = String(slots.get(slot_key, ""))
	if item_id.is_empty():
		return
	_play_sfx("ui_use_item", -5.0)
	_ri.call("unequip", slot_key)
	_selected_item_id = item_id
	_selected_shop_item_id = ""
	_refresh_all()


func _refresh_shop_list() -> void:
	for c in _shop_list.get_children():
		c.queue_free()
	_selected_shop_item_id = ""
	var q: String = _shop_search.text.strip_edges().to_lower()
	var arr: Array = _em.pending_shop_listings
	if arr.is_empty():
		var lab := Label.new()
		lab.text = "Nothing for sale here."
		_shop_list.add_child(lab)
		_refresh_inspect_panel()
		return
	for row in arr:
		var d: Dictionary = row
		var id: String = String(d.get("item_id", ""))
		var price: int = int(d.get("price", 0))
		var iname: String = id
		if _ri:
			var it = _ri.call("get_item", id)
			if it:
				iname = it.display_name
		if not q.is_empty() and iname.to_lower().find(q) < 0:
			continue
		_shop_list.add_child(_build_shop_row(id, iname, price))
	_refresh_inspect_panel()


func _build_shop_row(item_id: String, display_name: String, price: int) -> Control:
	var panel := PanelContainer.new()
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	panel.add_child(row)

	var text_block := VBoxContainer.new()
	text_block.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text_block)

	var name_lbl := Label.new()
	name_lbl.text = display_name
	name_lbl.add_theme_font_size_override("font_size", 15)
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_block.add_child(name_lbl)

	var price_lbl := Label.new()
	price_lbl.text = "%d Gold" % price
	price_lbl.add_theme_font_size_override("font_size", 13)
	price_lbl.add_theme_color_override("font_color", Color(0.92, 0.82, 0.35))
	text_block.add_child(price_lbl)

	var btn_col := VBoxContainer.new()
	btn_col.add_theme_constant_override("separation", 4)
	row.add_child(btn_col)

	var buy := Button.new()
	buy.text = "Buy"
	buy.custom_minimum_size = Vector2(76, 28)
	buy.disabled = int(_em.player_gold) < price
	var cap_id: String = item_id
	var cap_price: int = price
	var cap_name: String = display_name
	buy.pressed.connect(func(): _on_buy(cap_id, cap_price, cap_name))
	btn_col.add_child(buy)

	var ins := Button.new()
	ins.text = "Inspect"
	ins.custom_minimum_size = Vector2(76, 28)
	ins.pressed.connect(func(): _on_inspect_shop(cap_id, cap_price))
	btn_col.add_child(ins)

	return panel


func _on_inspect_shop(item_id: String, price: int) -> void:
	_play_sfx("ui_hover", -8.0)
	_selected_shop_item_id = item_id
	_selected_shop_price = price
	_selected_item_id = ""
	_refresh_inspect_panel()


func _on_buy(item_id: String, price: int, _iname: String) -> void:
	if int(_em.player_gold) < price:
		_play_sfx("ui_decline", -4.0)
		return
	if _ri and _ri.call("add_item", item_id, 1):
		_play_sfx("ui_buy_sell", -3.0)
		_em.player_gold -= price
		_selected_shop_item_id = item_id
		_selected_shop_price = price
		_refresh_all()


func _refresh_inventory_list() -> void:
	for c in _inv_list.get_children():
		c.queue_free()
	if _ri == null:
		var miss := Label.new()
		miss.text = "RunInventory missing."
		_inv_list.add_child(miss)
		return
	var query: String = _inv_search.text.strip_edges().to_lower()
	var rows: Array[Dictionary] = _ri.call("get_inventory_view")
	var mat_rows: Array[Dictionary] = _ri.call("get_materials_view")
	var shown: int = 0
	for row in rows:
		var item_id: String = String(row.get("item_id", ""))
		var name: String = String(row.get("name", item_id))
		var qty: int = int(row.get("qty", 1))
		if not query.is_empty() and name.to_lower().find(query) < 0:
			continue
		var rarity: int = int(row.get("rarity", 0))
		_inv_list.add_child(_build_inv_row(item_id, name, qty, rarity, true))
		shown += 1
	for row in mat_rows:
		var item_id: String = String(row.get("item_id", ""))
		var base_name: String = String(row.get("name", item_id))
		var name: String = "%s [Material]" % base_name
		var qty: int = int(row.get("qty", 1))
		if not query.is_empty() and base_name.to_lower().find(query) < 0:
			continue
		var rarity: int = int(row.get("rarity", 0))
		_inv_list.add_child(_build_inv_row(item_id, name, qty, rarity, false))
		shown += 1
	if shown == 0:
		var empty := Label.new()
		empty.text = "No matching items."
		empty.add_theme_color_override("font_color", Color8(122, 112, 96))
		_inv_list.add_child(empty)


func _build_inv_row(item_id: String, name: String, qty: int, rarity: int, can_equip: bool) -> Control:
	var row_panel := PanelContainer.new()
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
	inspect_btn.custom_minimum_size = Vector2(64, 26)
	var cap: String = item_id
	inspect_btn.pressed.connect(func(): _on_inspect_inventory(cap))
	row.add_child(inspect_btn)
	if can_equip:
		var equip_btn := Button.new()
		equip_btn.text = "Equip"
		equip_btn.custom_minimum_size = Vector2(56, 26)
		var cap_eq: String = item_id
		equip_btn.pressed.connect(func():
			if _ri.call("equip", cap_eq):
				_selected_item_id = cap_eq
				_selected_shop_item_id = ""
				_refresh_all()
		)
		row.add_child(equip_btn)
	return row_panel


func _on_inspect_inventory(item_id: String) -> void:
	_play_sfx("ui_hover", -8.0)
	_selected_item_id = item_id
	_selected_shop_item_id = ""
	_refresh_inspect_panel()


func _refresh_inspect_panel() -> void:
	if _inspect_rtl == null:
		return
	if not _selected_shop_item_id.is_empty():
		var it_shop: ItemData = _ri.call("get_item", _selected_shop_item_id) if _ri else null
		if it_shop == null:
			_inspect_rtl.text = "[b]Unknown[/b]"
			return
		var sb: PackedStringArray = []
		sb.append("[b]%s[/b]" % it_shop.display_name)
		sb.append(it_shop.description)
		sb.append("\n[b]Shop price:[/b] %d gold" % _selected_shop_price)
		if it_shop.is_equipment():
			sb.append("[b]Bonuses:[/b] STR %+d, CON %+d" % [it_shop.str_bonus, it_shop.con_bonus])
		if it_shop.is_consumable():
			sb.append(
				"[b]When used:[/b] heals %d + %.0f%% max HP"
				% [it_shop.heal_flat, it_shop.heal_percent_of_max * 100.0]
			)
		_inspect_rtl.text = "\n".join(sb)
		return

	if _selected_item_id.is_empty() or _ri == null:
		_inspect_rtl.text = "Inspect a shop listing or your inventory."
		return

	var item: ItemData = _ri.call("get_item", _selected_item_id)
	if item == null:
		_inspect_rtl.text = "Unknown item."
		return
	var lines: PackedStringArray = []
	lines.append("[b]%s[/b]" % item.display_name)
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
	_inspect_rtl.text = "\n".join(lines)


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


func _on_leave_pressed() -> void:
	_play_sfx("ui_confirm", -3.0)
	EventDebug.log("ShopScene", "Leave shop → finish_shop_and_go_to_combat")
	_em.call("finish_shop_and_go_to_combat")


func _play_sfx(key: String, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	var sfx: Node = get_node_or_null("/root/SfxManager")
	if sfx and sfx.has_method("play_sfx"):
		sfx.call("play_sfx", key, volume_db, pitch)
