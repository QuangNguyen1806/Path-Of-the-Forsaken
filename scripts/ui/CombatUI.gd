extends CanvasLayer

## Layout vs reference battle mock (full-screen shot you sent):
## • Bottom dock (class + HP/ST + Fight row): ~10% of viewport height.
## • Skill name strip: ~8–10% vh, full width, ~1% vh gap above the dock.
## • Left column (Turn + status list): ~15% vw wide, up to ~40% vh tall.
const FRAC_REF_LEFT_W := 0.15
const FRAC_REF_LEFT_H := 0.40
const FRAC_REF_BOTTOM_DOCK := 0.10
const FRAC_REF_DOCK_STRIP_GAP := 0.010
## Skill / action banner strip height (~8–10% vh), full width.
const FRAC_REF_SKILL_STRIP := 0.09
## Raise the banner strip above the dock (fraction of viewport height).
const FRAC_BANNER_EXTRA_LIFT := 0.022

const DRAWER_OPEN_HEIGHT := 120.0
const DRAWER_TWEEN_SEC := 0.38

const BANNER_PHASE_IN_SEC := 0.32
## Pause while the bar sits centered (full width, flush with the strip).
const BANNER_HOLD_CENTER_SEC := 1.0
const BANNER_PHASE_OUT_SEC := 0.32

const HP_FILL := Color(0.906, 0.298, 0.235, 1.0)
const STAMINA_FILL := Color(0.204, 0.596, 0.859, 1.0)
const BAR_BG := Color(0.12, 0.12, 0.14, 1.0)

@onready var main_margin: MarginContainer = $Root/MainMargin
@onready var bottom_section: VBoxContainer = $Root/MainMargin/MainVBox/BottomSection
@onready var turn_sidebar: PanelContainer = $Root/MainMargin/MainVBox/TopRow/TurnSidebar
@onready var turn_label: Label = $Root/MainMargin/MainVBox/TopRow/TurnSidebar/SideMargin/SideVBox/TurnLabel
@onready var enemy_scroll_sidebar: ScrollContainer = $Root/MainMargin/MainVBox/TopRow/TurnSidebar/SideMargin/SideVBox/EnemyScroll
@onready var enemy_area: VBoxContainer = $Root/MainMargin/MainVBox/TopRow/TurnSidebar/SideMargin/SideVBox/EnemyScroll/EnemyArea

@onready var class_label: Label = $Root/MainMargin/MainVBox/BottomSection/ClassGoldRow/ClassLabel
@onready var gold_label: Label = $Root/MainMargin/MainVBox/BottomSection/ClassGoldRow/GoldLabel
@onready var hp_bar: ProgressBar = $Root/MainMargin/MainVBox/BottomSection/BarsRow/HPBlock/HPInner/HPBar
@onready var hp_label: Label = $Root/MainMargin/MainVBox/BottomSection/BarsRow/HPBlock/HPInner/HPLabel
@onready var stamina_bar: ProgressBar = $Root/MainMargin/MainVBox/BottomSection/BarsRow/StaminaBlock/StaminaInner/StaminaBar
@onready var stamina_label: Label = $Root/MainMargin/MainVBox/BottomSection/BarsRow/StaminaBlock/StaminaInner/StaminaLabel

@onready var skill_drawer: PanelContainer = $Root/MainMargin/MainVBox/BottomSection/SkillDrawer
@onready var skill_scroll: ScrollContainer = $Root/MainMargin/MainVBox/BottomSection/SkillDrawer/DrawerMargin/DrawerVBox/SkillScroll
@onready var skill_grid: GridContainer = $Root/MainMargin/MainVBox/BottomSection/SkillDrawer/DrawerMargin/DrawerVBox/SkillScroll/SkillGrid
@onready var drawer_back_btn: Button = $Root/MainMargin/MainVBox/BottomSection/SkillDrawer/DrawerMargin/DrawerVBox/DrawerBackButton

@onready var fight_btn: Button = $Root/MainMargin/MainVBox/BottomSection/BottomBar/FightButton
@onready var items_btn: Button = $Root/MainMargin/MainVBox/BottomSection/BottomBar/ItemsButton
@onready var focus_btn: Button = $Root/MainMargin/MainVBox/BottomSection/BottomBar/FocusButton
@onready var block_btn: Button = $Root/MainMargin/MainVBox/BottomSection/BottomBar/BlockButton

@onready var action_banner: Control = $Root/ActionBanner
@onready var slide_panel: PanelContainer = $Root/ActionBanner/SlidePanel
@onready var banner_label: Label = $Root/ActionBanner/SlidePanel/BannerLabel

@onready var target_popup: PanelContainer = $Root/EnemyTargetPopup
@onready var target_btns_vbox: VBoxContainer = $Root/EnemyTargetPopup/VBox/TargetButtonsVBox
@onready var target_back_btn: Button = $Root/EnemyTargetPopup/VBox/BackButton

var player_ref: Node
var combat_ref: Node
var pending_skill = null
var enemy_panel_data: Dictionary = {}

var _drawer_open: bool = false
var _banner_queue: Array[Dictionary] = []
var _banner_worker_running: bool = false
var _enemy_turn_context: bool = false
var _items_popup: PanelContainer
var _items_list_vbox: VBoxContainer


func init(player, combat) -> void:
	player_ref = player
	combat_ref = combat

	_apply_bar_style(hp_bar, HP_FILL)
	_apply_bar_style(stamina_bar, STAMINA_FILL)
	var banner_bg := StyleBoxFlat.new()
	# Reference: flat full-width charcoal bar, semi-opaque, no rounded corners.
	banner_bg.bg_color = Color(0.12, 0.12, 0.13, 0.88)
	banner_bg.set_corner_radius_all(0)
	banner_bg.content_margin_left = 12
	banner_bg.content_margin_right = 12
	banner_bg.content_margin_top = 6
	banner_bg.content_margin_bottom = 6
	slide_panel.add_theme_stylebox_override("panel", banner_bg)
	slide_panel.modulate = Color.WHITE
	banner_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	banner_label.clip_text = true
	banner_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	banner_label.add_theme_color_override("font_color", Color.WHITE)
	banner_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.55))
	banner_label.add_theme_constant_override("outline_size", 3)

	turn_sidebar.clip_contents = true
	turn_sidebar.size_flags_vertical = Control.SIZE_SHRINK_BEGIN

	get_viewport().size_changed.connect(_layout_combat_proportions)
	_layout_combat_proportions()

	combat_ref.connect("entities_updated", _refresh_all)
	combat_ref.connect("action_banner", _on_action_banner)
	combat_ref.connect("player_turn_started", _on_player_turn)
	combat_ref.connect("enemy_turn_started", _on_enemy_turn)
	combat_ref.connect("combat_ended", _on_combat_ended)

	fight_btn.pressed.connect(_on_fight_pressed)
	items_btn.pressed.connect(_on_items_pressed)
	focus_btn.pressed.connect(_on_focus_pressed)
	block_btn.pressed.connect(_on_block_pressed)
	drawer_back_btn.pressed.connect(_on_drawer_back_pressed)
	target_back_btn.pressed.connect(_on_target_back_pressed)

	skill_drawer.visible = false
	skill_scroll.custom_minimum_size.y = 0.0
	target_popup.visible = false
	_build_items_popup()

	_build_enemy_panels()
	_refresh_all()
	_update_turn_label()
	_set_action_bar_disabled(true)


func _layout_combat_proportions() -> void:
	var r: Vector2 = get_viewport().get_visible_rect().size
	var vx: float = r.x
	var vy: float = r.y

	# Left: ~15% width × ~40% height (turn + enemy list). No custom_maximum_size on
	# PanelContainer in some Godot builds — use min height + clip + scroll instead.
	var side_h: float = maxf(160.0, vy * FRAC_REF_LEFT_H)
	turn_sidebar.custom_minimum_size = Vector2(maxf(140.0, vx * FRAC_REF_LEFT_W), side_h)
	enemy_scroll_sidebar.size_flags_vertical = Control.SIZE_EXPAND_FILL
	enemy_scroll_sidebar.custom_minimum_size.y = 0.0

	main_margin.add_theme_constant_override("margin_bottom", maxi(6, int(vy * 0.012)))

	# Skill strip sits just above the bottom dock (same stacking as reference).
	var dock_h: int = maxi(56, int(vy * FRAC_REF_BOTTOM_DOCK))
	var strip_gap: int = maxi(2, int(vy * FRAC_REF_DOCK_STRIP_GAP))
	var banner_h: int = maxi(40, int(vy * FRAC_REF_SKILL_STRIP))
	var lift: int = maxi(8, int(vy * FRAC_BANNER_EXTRA_LIFT))
	action_banner.offset_bottom = -(dock_h + strip_gap + lift)
	action_banner.offset_top = -(dock_h + strip_gap + banner_h + lift)

	# Bottom dock ~10% vh: class row + one thick bar row + action row (reference proportions).
	var bar_h: int = maxi(24, int(vy * 0.036))
	hp_bar.custom_minimum_size.y = float(bar_h)
	stamina_bar.custom_minimum_size.y = float(bar_h)

	var btn_h: int = maxi(40, int(vy * 0.048))
	fight_btn.custom_minimum_size.y = btn_h
	items_btn.custom_minimum_size.y = btn_h
	focus_btn.custom_minimum_size.y = btn_h
	block_btn.custom_minimum_size.y = btn_h

	class_label.add_theme_font_size_override("font_size", maxi(13, int(vy * 0.022)))
	gold_label.add_theme_font_size_override("font_size", maxi(13, int(vy * 0.022)))
	turn_label.add_theme_font_size_override("font_size", maxi(17, int(vy * 0.028)))
	banner_label.add_theme_font_size_override("font_size", maxi(18, int(vy * 0.030)))

	# Keep the bottom stack from shrinking below ~10% vh (reference dock size).
	bottom_section.custom_minimum_size.y = float(dock_h)

	slide_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	slide_panel.offset_left = 0.0
	slide_panel.offset_top = 0.0
	slide_panel.offset_right = 0.0
	slide_panel.offset_bottom = 0.0


func _apply_bar_style(bar: ProgressBar, fill: Color) -> void:
	var bg := StyleBoxFlat.new()
	bg.bg_color = BAR_BG
	bg.set_corner_radius_all(3)
	var fg := StyleBoxFlat.new()
	fg.bg_color = fill
	fg.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fg)


func _apply_bar_style_to_dynamic(bar: ProgressBar, fill: Color) -> void:
	_apply_bar_style(bar, fill)


func _update_turn_label() -> void:
	if combat_ref == null:
		turn_label.text = "Turn —"
		return
	turn_label.text = "Turn %d" % int(combat_ref.get("turn_number"))


func _build_enemy_panels() -> void:
	for child in enemy_area.get_children():
		child.queue_free()
	enemy_panel_data.clear()

	for enemy in combat_ref.get("enemies"):
		var data: Dictionary = _create_enemy_panel(enemy)
		enemy_area.add_child(data.panel)
		enemy_panel_data[enemy] = data


func _create_enemy_panel(enemy) -> Dictionary:
	var panel := PanelContainer.new()
	panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	panel.add_child(vbox)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 6)
	margin.add_theme_constant_override("margin_right", 6)
	margin.add_theme_constant_override("margin_top", 4)
	margin.add_theme_constant_override("margin_bottom", 4)
	vbox.add_child(margin)

	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 4)
	margin.add_child(inner)

	var name_lbl := Label.new()
	name_lbl.text = enemy.entity_name
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	name_lbl.add_theme_font_size_override("font_size", 13)
	inner.add_child(name_lbl)

	var hp_row := HBoxContainer.new()
	inner.add_child(hp_row)
	var hp_b := ProgressBar.new()
	hp_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hp_b.custom_minimum_size = Vector2(0, 14)
	hp_b.max_value = enemy.stats.get_max_hp()
	hp_b.value = enemy.get("current_hp")
	hp_b.show_percentage = false
	_apply_bar_style_to_dynamic(hp_b, HP_FILL)
	hp_row.add_child(hp_b)
	var hp_l := Label.new()
	hp_l.text = "%d/%d" % [enemy.get("current_hp"), enemy.stats.get_max_hp()]
	hp_l.custom_minimum_size = Vector2(44, 0)
	hp_l.add_theme_font_size_override("font_size", 11)
	hp_row.add_child(hp_l)

	var st_row := HBoxContainer.new()
	inner.add_child(st_row)
	var st_b := ProgressBar.new()
	st_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	st_b.custom_minimum_size = Vector2(0, 14)
	st_b.max_value = enemy.stats.max_stamina
	st_b.value = enemy.get("current_stamina")
	st_b.show_percentage = false
	_apply_bar_style_to_dynamic(st_b, STAMINA_FILL)
	st_row.add_child(st_b)
	var st_l := Label.new()
	st_l.text = "%d/%d" % [enemy.get("current_stamina"), enemy.stats.max_stamina]
	st_l.custom_minimum_size = Vector2(44, 0)
	st_l.add_theme_font_size_override("font_size", 11)
	st_row.add_child(st_l)

	var status_lbl := Label.new()
	status_lbl.text = ""
	status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_lbl.add_theme_font_size_override("font_size", 10)
	inner.add_child(status_lbl)

	return {"panel": panel, "hp_bar": hp_b, "hp_label": hp_l,
			"st_bar": st_b, "st_label": st_l, "status_label": status_lbl}


func _refresh_all() -> void:
	_update_player_bar()
	_update_all_enemy_panels()


func _class_line() -> String:
	var em: Node = get_node_or_null("/root/EncounterManager")
	var lv: int = player_ref.get("level")
	var s_str: int = player_ref.stats.str_stat
	var s_con: int = player_ref.stats.con
	if em == null:
		return "Knight  Lvl %d   STR %d  CON %d" % [lv, s_str, s_con]
	var next_i: int = lv + 1
	if next_i >= Encounter_Manager.XP_TO_LEVEL.size():
		return "Knight  Lvl %d (MAX)   STR %d  CON %d" % [lv, s_str, s_con]
	var cap: int = Encounter_Manager.XP_TO_LEVEL[next_i]
	return "Knight  Lvl %d (%d/%d)   STR %d  CON %d" % [lv, em.player_xp, cap, s_str, s_con]


func _update_player_bar() -> void:
	class_label.text = _class_line()
	gold_label.text = "💰 %d" % player_ref.get("gold")
	hp_bar.max_value = player_ref.stats.get_max_hp()
	hp_bar.value = player_ref.get("current_hp")
	hp_label.text = "%d/%d" % [player_ref.get("current_hp"), player_ref.stats.get_max_hp()]
	stamina_bar.max_value = player_ref.stats.max_stamina
	stamina_bar.value = player_ref.get("current_stamina")
	stamina_label.text = "%d/%d" % [player_ref.get("current_stamina"), player_ref.stats.max_stamina]


func _update_all_enemy_panels() -> void:
	for enemy in enemy_panel_data:
		var d: Dictionary = enemy_panel_data[enemy]
		d.hp_bar.max_value = enemy.stats.get_max_hp()
		d.hp_bar.value = enemy.get("current_hp")
		d.hp_label.text = "%d/%d" % [enemy.get("current_hp"), enemy.stats.get_max_hp()]

		d.st_bar.max_value = enemy.stats.max_stamina
		d.st_bar.value = enemy.get("current_stamina")
		d.st_label.text = "%d/%d" % [enemy.get("current_stamina"), enemy.stats.max_stamina]

		d.panel.modulate.a = 0.35 if not enemy.is_alive() else 1.0
		var effects = enemy.get("status_effects")
		if effects and not effects.is_empty():
			var names: Array[String] = []
			for e in effects:
				names.append(e.get_display_name())
			d.status_label.text = " | ".join(names)
		else:
			d.status_label.text = ""


func _on_fight_pressed() -> void:
	_set_action_bar_disabled(true)
	_open_skill_drawer()


func _open_skill_drawer() -> void:
	for c in skill_grid.get_children():
		c.queue_free()

	for skill in player_ref.call("get_available_skills"):
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(108, 56)
		if skill.cooldown_current > 0:
			btn.text = "%s\nCD: %d" % [skill.skill_name, skill.cooldown_current]
			btn.disabled = true
		else:
			btn.text = "%s\n%d ST" % [skill.skill_name, skill.stamina_cost]
			btn.disabled = not skill.can_use(player_ref.get("current_stamina"))
		var captured = skill
		btn.pressed.connect(func(): _on_skill_chosen(captured))

		skill_grid.add_child(btn)

	skill_drawer.visible = true
	skill_scroll.custom_minimum_size.y = 0.0
	_drawer_open = true
	var tw_o := create_tween()
	tw_o.tween_property(skill_scroll, "custom_minimum_size:y", DRAWER_OPEN_HEIGHT, DRAWER_TWEEN_SEC).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _close_skill_drawer() -> void:
	if not skill_drawer.visible and skill_scroll.custom_minimum_size.y <= 1.0:
		_drawer_open = false
		return
	_drawer_open = false
	if skill_scroll.custom_minimum_size.y <= 1.0:
		skill_drawer.visible = false
		return
	var tw_c := create_tween()
	tw_c.tween_property(skill_scroll, "custom_minimum_size:y", 0.0, DRAWER_TWEEN_SEC * 0.75).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await tw_c.finished
	skill_drawer.visible = false


func _on_drawer_back_pressed() -> void:
	await _close_skill_drawer()
	pending_skill = null
	_set_action_bar_disabled(false)


func _on_skill_chosen(skill) -> void:
	pending_skill = skill
	await _close_skill_drawer()
	_show_target_popup()


func _on_focus_pressed() -> void:
	_set_action_bar_disabled(true)
	combat_ref.call("player_use_focus")


func _on_block_pressed() -> void:
	_set_action_bar_disabled(true)
	combat_ref.call("player_use_block")


func _on_items_pressed() -> void:
	_show_items_popup()


func _build_items_popup() -> void:
	_items_popup = PanelContainer.new()
	_items_popup.visible = false
	_items_popup.layout_mode = 1
	_items_popup.anchors_preset = Control.PRESET_CENTER
	_items_popup.anchor_left = 0.5
	_items_popup.anchor_top = 0.5
	_items_popup.anchor_right = 0.5
	_items_popup.anchor_bottom = 0.5
	_items_popup.offset_left = -260.0
	_items_popup.offset_top = -170.0
	_items_popup.offset_right = 260.0
	_items_popup.offset_bottom = 170.0
	$Root.add_child(_items_popup)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 8)
	_items_popup.add_child(outer)

	var title := Label.new()
	title.text = "Inventory"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 16)
	outer.add_child(title)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(scroll)

	_items_list_vbox = VBoxContainer.new()
	_items_list_vbox.add_theme_constant_override("separation", 4)
	scroll.add_child(_items_list_vbox)

	var close_btn := Button.new()
	close_btn.text = "Close"
	close_btn.pressed.connect(_hide_items_popup)
	outer.add_child(close_btn)


func _show_items_popup() -> void:
	if _items_popup == null:
		return
	_set_action_bar_disabled(true)
	target_popup.visible = false
	if skill_drawer.visible or _drawer_open:
		_drawer_open = false
		skill_scroll.custom_minimum_size.y = 0.0
		skill_drawer.visible = false
	for child in _items_list_vbox.get_children():
		child.queue_free()

	var run_inventory: Node = get_node_or_null("/root/RunInventory")
	if run_inventory == null:
		var missing := Label.new()
		missing.text = "Inventory unavailable."
		_items_list_vbox.add_child(missing)
		_items_popup.visible = true
		return

	var rows: Array[Dictionary] = run_inventory.call("get_inventory_view")
	var any_items := false
	for row in rows:
		var item_id: String = String(row.get("item_id", ""))
		var qty: int = int(row.get("qty", 1))
		var item: ItemData = run_inventory.call("get_item", item_id)
		var is_consumable: bool = item != null and item.tags.has("food")
		if not is_consumable:
			continue
		var item_name: String = String(row.get("name", item_id))
		_items_list_vbox.add_child(_build_item_popup_row(item_name, qty))
		any_items = true

	if not any_items:
		var empty := Label.new()
		empty.text = "No consumables."
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_items_list_vbox.add_child(empty)

	_items_popup.visible = true


func _build_item_popup_row(item_name: String, qty: int) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)

	var lbl := Label.new()
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.text = "%s (x%d)" % [item_name, qty]
	lbl.clip_text = true
	lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	row.add_child(lbl)
	return row


func _hide_items_popup() -> void:
	if _items_popup == null:
		return
	_items_popup.visible = false
	if combat_ref and int(combat_ref.get("state")) == 0:
		_set_action_bar_disabled(false)


func _show_target_popup() -> void:
	for child in target_btns_vbox.get_children():
		child.queue_free()

	for enemy in combat_ref.get("enemies"):
		if not enemy.is_alive():
			continue
		var btn := Button.new()
		btn.text = enemy.entity_name
		btn.custom_minimum_size = Vector2(180, 42)
		var captured = enemy
		btn.pressed.connect(func(): _on_enemy_selected(captured))
		target_btns_vbox.add_child(btn)

	target_popup.visible = true


func _on_enemy_selected(enemy) -> void:
	var sk = pending_skill
	pending_skill = null
	target_popup.visible = false
	if sk == null:
		_set_action_bar_disabled(false)
		return
	combat_ref.call("player_execute_skill", sk, enemy)


func _on_target_back_pressed() -> void:
	target_popup.visible = false
	pending_skill = null
	_set_action_bar_disabled(true)
	_open_skill_drawer()


func _on_player_turn() -> void:
	_enemy_turn_context = false
	_set_action_bar_disabled(false)
	_update_turn_label()
	target_popup.visible = false
	_hide_items_popup()
	pending_skill = null
	if _drawer_open:
		_drawer_open = false
		skill_scroll.custom_minimum_size.y = 0.0
		skill_drawer.visible = false


func _on_enemy_turn() -> void:
	_enemy_turn_context = true
	_update_turn_label()
	_set_action_bar_disabled(true)
	target_popup.visible = false
	_hide_items_popup()
	if skill_drawer.visible or _drawer_open:
		_drawer_open = false
		skill_scroll.custom_minimum_size.y = 0.0
		skill_drawer.visible = false


func _on_combat_ended(_player_won: bool) -> void:
	_set_action_bar_disabled(true)
	target_popup.visible = false
	pending_skill = null
	if skill_drawer.visible:
		skill_drawer.visible = false
		skill_scroll.custom_minimum_size.y = 0.0
		_drawer_open = false


func _set_action_bar_disabled(val: bool) -> void:
	fight_btn.disabled = val
	items_btn.disabled = val
	focus_btn.disabled = val
	block_btn.disabled = val


func _on_action_banner(text: String) -> void:
	_banner_queue.append({
		"text": text,
		"from_enemy": _enemy_turn_context,
	})
	if not _banner_worker_running:
		_banner_worker_running = true
		_run_banner_queue()


func _run_banner_queue() -> void:
	while _banner_queue.size() > 0:
		var payload: Dictionary = _banner_queue.pop_front()
		var t: String = String(payload.get("text", ""))
		var from_enemy: bool = bool(payload.get("from_enemy", false))
		await _play_action_banner(t, from_enemy)
	_banner_worker_running = false


func _play_action_banner(text: String, from_enemy: bool) -> void:
	var vw: float = get_viewport().get_visible_rect().size.x
	banner_label.text = text

	action_banner.visible = true
	slide_panel.rotation = 0.0
	slide_panel.pivot_offset = Vector2.ZERO
	slide_panel.modulate = Color.WHITE

	await get_tree().process_frame

	var ph: float = action_banner.size.y
	# Top-left anchored control with explicit size so position.x slides the full-width bar.
	slide_panel.anchor_left = 0.0
	slide_panel.anchor_top = 0.0
	slide_panel.anchor_right = 0.0
	slide_panel.anchor_bottom = 0.0
	slide_panel.offset_left = 0.0
	slide_panel.offset_top = 0.0
	slide_panel.offset_right = 0.0
	slide_panel.offset_bottom = 0.0
	slide_panel.size = Vector2(vw, ph)
	var enter_x: float = vw if from_enemy else -vw
	var exit_x: float = -vw - 24.0 if from_enemy else vw + 24.0
	slide_panel.position = Vector2(enter_x, 0.0)

	var tw_in := create_tween()
	tw_in.tween_property(slide_panel, "position:x", 0.0, BANNER_PHASE_IN_SEC).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await tw_in.finished

	await get_tree().create_timer(BANNER_HOLD_CENTER_SEC).timeout

	var tw_out := create_tween()
	tw_out.tween_property(slide_panel, "position:x", exit_x, BANNER_PHASE_OUT_SEC).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await tw_out.finished

	action_banner.visible = false
	slide_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	slide_panel.offset_left = 0.0
	slide_panel.offset_top = 0.0
	slide_panel.offset_right = 0.0
	slide_panel.offset_bottom = 0.0
