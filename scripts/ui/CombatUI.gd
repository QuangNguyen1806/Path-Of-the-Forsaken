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

var _encounter_label: Label
var _encounter_meta_label: Label
var player_ref: Node
var _active_actor_ref: Node
var combat_ref: Node
var pending_skill = null
var enemy_panel_data: Dictionary = {}
var _ally_panel_data: Dictionary = {}
var _enemy_intents_by_enemy: Dictionary = {}

var _drawer_open: bool = false
var _banner_queue: Array[Dictionary] = []
var _banner_worker_running: bool = false
var _enemy_turn_context: bool = false
var _items_popup: PanelContainer
var _items_list_vbox: VBoxContainer

var _log_toggle: Button
var _log_panel: PanelContainer
var _log_text: TextEdit
var _combat_log_open: bool = false
var _keybinds_enabled: bool = true
var _keybind_toggle: Button
var _keybind_panel: PanelContainer
var _keybind_checkbox: CheckBox
var _journal_toggle: Button
var _journal_label: Label
var _journal_open: bool = false


func init(player, combat) -> void:
	player_ref = player
	_active_actor_ref = player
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
	class_label.add_theme_color_override("font_color", Color.BLACK)
	gold_label.add_theme_color_override("font_color", Color.BLACK)
	hp_label.add_theme_color_override("font_color", Color.BLACK)
	stamina_label.add_theme_color_override("font_color", Color.BLACK)
	_build_encounter_label()

	turn_sidebar.clip_contents = true
	turn_sidebar.size_flags_vertical = Control.SIZE_SHRINK_BEGIN

	get_viewport().size_changed.connect(_layout_combat_proportions)
	_layout_combat_proportions()

	combat_ref.connect("entities_updated", _refresh_all)
	combat_ref.connect("action_banner", _on_action_banner)
	combat_ref.connect("player_turn_started", _on_player_turn)
	combat_ref.connect("enemy_turn_started", _on_enemy_turn)
	combat_ref.connect("combat_ended", _on_combat_ended)
	combat_ref.connect("log_message", _on_combat_log_message)
	if combat_ref.has_signal("encounter_info_changed"):
		combat_ref.connect("encounter_info_changed", _on_encounter_info_changed)
	if combat_ref.has_signal("ally_turn_started"):
		combat_ref.connect("ally_turn_started", _on_ally_turn)
	if combat_ref.has_signal("ally_turn_ended"):
		combat_ref.connect("ally_turn_ended", _on_ally_turn_ended)
	if combat_ref.has_signal("enemy_intents_changed"):
		combat_ref.connect("enemy_intents_changed", _on_enemy_intents_changed)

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
	_build_combat_log_ui()
	_build_keybind_settings_ui()
	_build_flag_journal_ui()

	_build_enemy_panels()
	_refresh_all()
	_update_turn_label()
	_set_action_bar_disabled(true)


func _unhandled_input(event: InputEvent) -> void:
	if not _keybinds_enabled:
		return
	if event is not InputEventKey:
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	match key_event.keycode:
		KEY_1:
			_handle_skill_or_attack_hotkey(1)
		KEY_2:
			if skill_drawer.visible or _drawer_open:
				_handle_skill_or_attack_hotkey(2)
			else:
				_handle_items_hotkey()
		KEY_3:
			if skill_drawer.visible or _drawer_open:
				_handle_skill_or_attack_hotkey(3)
			else:
				_handle_focus_hotkey()
		KEY_4:
			if skill_drawer.visible or _drawer_open:
				_handle_skill_or_attack_hotkey(4)
			else:
				_handle_block_hotkey()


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
	gold_label.add_theme_font_size_override("font_size", maxi(18, int(vy * 0.03)))
	turn_label.add_theme_font_size_override("font_size", maxi(17, int(vy * 0.028)))
	banner_label.add_theme_font_size_override("font_size", maxi(18, int(vy * 0.030)))
	if _encounter_label:
		_encounter_label.add_theme_font_size_override("font_size", maxi(14, int(vy * 0.022)))
	if _encounter_meta_label:
		_encounter_meta_label.add_theme_font_size_override("font_size", maxi(12, int(vy * 0.018)))

	# Keep the bottom stack from shrinking below ~10% vh (reference dock size).
	bottom_section.custom_minimum_size.y = float(dock_h)

	slide_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	slide_panel.offset_left = 0.0
	slide_panel.offset_top = 0.0
	slide_panel.offset_right = 0.0
	slide_panel.offset_bottom = 0.0


func _build_encounter_label() -> void:
	var em: Node = get_node_or_null("/root/EncounterManager")
	_encounter_label = Label.new()
	_encounter_label.text = em.get_forest_corner_label() if em else "Forest - —"
	_encounter_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_encounter_label.add_theme_color_override("font_color", Color.WHITE)
	_encounter_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
	_encounter_label.add_theme_constant_override("shadow_offset_x", 1)
	_encounter_label.add_theme_constant_override("shadow_offset_y", 1)
	_encounter_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_encounter_label.offset_left = -300.0
	_encounter_label.offset_top = 34.0
	_encounter_label.offset_right = -16.0
	_encounter_label.offset_bottom = 60.0
	_encounter_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$Root.add_child(_encounter_label)
	_encounter_meta_label = Label.new()
	_encounter_meta_label.text = combat_ref.get_encounter_brief() if combat_ref and combat_ref.has_method("get_encounter_brief") else ""
	_encounter_meta_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_encounter_meta_label.add_theme_color_override("font_color", Color(0.86, 0.92, 0.98))
	_encounter_meta_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	_encounter_meta_label.add_theme_constant_override("shadow_offset_x", 1)
	_encounter_meta_label.add_theme_constant_override("shadow_offset_y", 1)
	_encounter_meta_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_encounter_meta_label.offset_left = -380.0
	_encounter_meta_label.offset_top = 58.0
	_encounter_meta_label.offset_right = -16.0
	_encounter_meta_label.offset_bottom = 78.0
	$Root.add_child(_encounter_meta_label)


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
	var intent_lbl := Label.new()
	intent_lbl.text = "Intent: -"
	intent_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	intent_lbl.add_theme_font_size_override("font_size", 10)
	intent_lbl.add_theme_color_override("font_color", Color(0.95, 0.86, 0.58))
	inner.add_child(intent_lbl)

	return {"panel": panel, "name_label": name_lbl, "hp_bar": hp_b, "hp_label": hp_l,
			"st_bar": st_b, "st_label": st_l, "status_label": status_lbl, "intent_label": intent_lbl}


func _refresh_all() -> void:
	_update_active_actor_bar()
	_update_all_enemy_panels()
	_update_ally_panel()
	_refresh_flag_journal()


func _class_line() -> String:
	var em: Node = get_node_or_null("/root/EncounterManager")
	var lv: int = player_ref.get("level")
	var s_str: int = player_ref.stats.str_stat
	var s_con: int = player_ref.stats.con
	var player_class_name: String = String(player_ref.get("entity_name"))
	if em == null:
		return "%s  Lvl %d   STR %d  CON %d" % [player_class_name, lv, s_str, s_con]
	var next_i: int = lv + 1
	if next_i >= Encounter_Manager.XP_TO_LEVEL.size():
		return "%s  Lvl %d (MAX)   STR %d  CON %d" % [player_class_name, lv, s_str, s_con]
	var cap: int = Encounter_Manager.XP_TO_LEVEL[next_i]
	return "%s  Lvl %d (%d/%d)   STR %d  CON %d" % [player_class_name, lv, em.player_xp, cap, s_str, s_con]


func _active_actor_line(actor: Node) -> String:
	if actor == player_ref:
		return _class_line()
	return "%s   STR %d  CON %d" % [actor.entity_name, actor.stats.str_stat, actor.stats.con]


func _update_active_actor_bar() -> void:
	var actor := _active_actor_ref if _active_actor_ref != null else player_ref
	class_label.text = _active_actor_line(actor)
	gold_label.text = "GOLD: %d" % player_ref.get("gold")
	hp_bar.max_value = actor.stats.get_max_hp()
	hp_bar.value = actor.get("current_hp")
	hp_label.text = "%d/%d" % [actor.get("current_hp"), actor.stats.get_max_hp()]
	stamina_bar.max_value = actor.stats.max_stamina
	stamina_bar.value = actor.get("current_stamina")
	stamina_label.text = "%d/%d" % [actor.get("current_stamina"), actor.stats.max_stamina]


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
		var intent_payload: Dictionary = _enemy_intents_by_enemy.get(enemy, {})
		if intent_payload.is_empty():
			d.intent_label.text = "Intent: Attack"
		else:
			var skill_name: String = String(intent_payload.get("skill_name", "Attack"))
			var dmg_mult: float = float(intent_payload.get("damage_multiplier", 1.0))
			d.intent_label.text = "Intent: %s (x%.2f)" % [skill_name, dmg_mult]


func _update_ally_panel() -> void:
	var ally = combat_ref.get("ally") if combat_ref != null else null
	if ally == null or not ally.is_alive():
		if not _ally_panel_data.is_empty():
			var old_panel: Control = _ally_panel_data.get("panel")
			if old_panel:
				old_panel.queue_free()
			var old_title: Control = _ally_panel_data.get("title")
			if old_title:
				old_title.queue_free()
			_ally_panel_data.clear()
		return

	if _ally_panel_data.is_empty():
		var title := Label.new()
		title.text = "Summon"
		title.add_theme_font_size_override("font_size", 13)
		title.add_theme_color_override("font_color", Color(0.75, 0.9, 0.75))
		enemy_area.add_child(title)
		var data: Dictionary = _create_enemy_panel(ally)
		data["title"] = title
		enemy_area.add_child(data.panel)
		_ally_panel_data = data

	var d: Dictionary = _ally_panel_data
	d.name_label.text = ally.entity_name
	d.hp_bar.max_value = ally.stats.get_max_hp()
	d.hp_bar.value = ally.get("current_hp")
	d.hp_label.text = "%d/%d" % [ally.get("current_hp"), ally.stats.get_max_hp()]
	d.st_bar.max_value = ally.stats.max_stamina
	d.st_bar.value = ally.get("current_stamina")
	d.st_label.text = "%d/%d" % [ally.get("current_stamina"), ally.stats.max_stamina]
	d.panel.modulate.a = 1.0


func _on_fight_pressed() -> void:
	_set_action_bar_disabled(true)
	_open_skill_drawer()


func _open_skill_drawer() -> void:
	for c in skill_grid.get_children():
		c.queue_free()
	skill_grid.columns = 4

	var actor := _active_actor_ref if _active_actor_ref != null else player_ref
	for skill in actor.call("get_available_skills"):
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(108, 56)
		if skill.cooldown_current > 0:
			btn.text = "%s\nCD: %d" % [skill.skill_name, skill.cooldown_current]
			btn.disabled = true
		else:
			btn.text = "%s\n%d ST" % [skill.skill_name, skill.stamina_cost]
			btn.disabled = not skill.can_use(actor.get("current_stamina"))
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
	if int(skill.target_type) == SkillData.TargetType.SELF:
		pending_skill = null
		_set_action_bar_disabled(true)
		combat_ref.call("player_execute_skill", skill, player_ref)
		return
	_show_target_popup()


func _on_focus_pressed() -> void:
	_set_action_bar_disabled(true)
	combat_ref.call("player_use_focus")


func _on_block_pressed() -> void:
	_set_action_bar_disabled(true)
	combat_ref.call("player_use_block")


func _on_items_pressed() -> void:
	_show_items_popup()


func _handle_skill_or_attack_hotkey(slot: int) -> void:
	if combat_ref == null:
		return
	var state_now := int(combat_ref.get("state"))
	if state_now != 0 and state_now != 3:  # AWAITING_PLAYER or AWAITING_ALLY
		return
	if target_popup.visible:
		return
	if skill_drawer.visible or _drawer_open:
		var skill_name := _skill_name_for_hotkey(slot)
		if skill_name.is_empty():
			return
		var selected_skill = _find_available_skill(skill_name)
		if selected_skill != null:
			_on_skill_chosen(selected_skill)
		return
	if not fight_btn.disabled:
		_on_fight_pressed()


func _skill_name_for_hotkey(slot: int) -> String:
	match slot:
		1:
			return "Strike"
		2:
			return "Stab"
		3:
			return "Double Trouble"
		4:
			return "Devastating Strike"
		_:
			return ""


func _handle_items_hotkey() -> void:
	if combat_ref == null or int(combat_ref.get("state")) != 0:
		return
	if target_popup.visible:
		return
	if not items_btn.disabled:
		_on_items_pressed()


func _handle_focus_hotkey() -> void:
	if combat_ref == null or int(combat_ref.get("state")) != 0:
		return
	if not focus_btn.disabled:
		_on_focus_pressed()


func _handle_block_hotkey() -> void:
	if combat_ref == null or int(combat_ref.get("state")) != 0:
		return
	if not block_btn.disabled:
		_on_block_pressed()


func _find_available_skill(skill_name: String):
	var actor := _active_actor_ref if _active_actor_ref != null else player_ref
	for skill in actor.call("get_available_skills"):
		if String(skill.skill_name).to_lower() != skill_name.to_lower():
			continue
		if skill.cooldown_current > 0:
			return null
		if not skill.can_use(actor.get("current_stamina")):
			return null
		return skill
	return null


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
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)

	_items_list_vbox = VBoxContainer.new()
	_items_list_vbox.add_theme_constant_override("separation", 4)
	_items_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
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
		var heals: bool = item != null and item.is_consumable() and (item.heal_flat > 0 or item.heal_percent_of_max > 0.0)
		if not heals:
			continue
		var item_name: String = String(row.get("name", item_id))
		_items_list_vbox.add_child(_build_item_popup_row(item_id, item_name, qty, item))
		any_items = true

	if not any_items:
		var empty := Label.new()
		empty.text = "No healing items."
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_items_list_vbox.add_child(empty)

	_items_popup.visible = true


func _build_item_popup_row(item_id: String, item_name: String, qty: int, item: ItemData) -> Control:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(460, 42)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 6)

	var use_btn := Button.new()
	use_btn.text = item_name
	use_btn.custom_minimum_size = Vector2(390, 42)
	use_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	use_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	use_btn.clip_text = true
	use_btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var captured_id: String = item_id
	var captured_data: ItemData = item
	use_btn.pressed.connect(func(): _on_use_consumable(captured_id, captured_data))
	row.add_child(use_btn)

	var qty_label := Label.new()
	qty_label.text = "x%d" % qty
	qty_label.custom_minimum_size = Vector2(46, 42)
	qty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	qty_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	qty_label.add_theme_font_size_override("font_size", 14)
	qty_label.add_theme_color_override("font_color", Color(0.9, 0.88, 0.78))
	row.add_child(qty_label)
	return row


func _on_use_consumable(item_id: String, item: ItemData) -> void:
	if combat_ref == null or item == null:
		return
	if int(combat_ref.get("state")) != 0:  # not AWAITING_PLAYER
		return
	var ri: Node = get_node_or_null("/root/RunInventory")
	if ri == null:
		return
	# `combat_ref` is the CombatManager (see CombatScene _ready).
	if combat_ref.has_method("player_use_consumable_item"):
		if combat_ref.call("player_use_consumable_item", item, ri):
			_hide_items_popup()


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
	_set_action_bar_disabled(true)
	if int(combat_ref.get("state")) == 3:  # AWAITING_ALLY
		combat_ref.call("ally_execute_skill", sk, enemy)
	else:
		combat_ref.call("player_execute_skill", sk, enemy)


func _on_target_back_pressed() -> void:
	target_popup.visible = false
	pending_skill = null
	_set_action_bar_disabled(true)
	_open_skill_drawer()


func _on_player_turn() -> void:
	_active_actor_ref = player_ref
	_enemy_turn_context = false
	_set_action_bar_disabled(false)
	_update_turn_label()
	_update_active_actor_bar()
	_update_ally_panel()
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


func _on_ally_turn(ally) -> void:
	_active_actor_ref = ally
	_enemy_turn_context = false
	_update_turn_label()
	_update_active_actor_bar()
	_update_ally_panel()
	_set_action_bar_disabled(false)
	items_btn.disabled = true
	focus_btn.disabled = true
	block_btn.disabled = true
	target_popup.visible = false
	_hide_items_popup()
	pending_skill = null
	if skill_drawer.visible or _drawer_open:
		_drawer_open = false
		skill_scroll.custom_minimum_size.y = 0.0
		skill_drawer.visible = false


func _on_ally_turn_ended() -> void:
	_active_actor_ref = player_ref
	_update_active_actor_bar()


func _on_combat_ended(_player_won: bool) -> void:
	_set_action_bar_disabled(true)
	target_popup.visible = false
	pending_skill = null
	if skill_drawer.visible:
		skill_drawer.visible = false
		skill_scroll.custom_minimum_size.y = 0.0
		_drawer_open = false
	if _log_panel:
		_combat_log_open = false
		_log_panel.visible = false
		_log_toggle.text = "Log"


func _build_keybind_settings_ui() -> void:
	var dock := VBoxContainer.new()
	dock.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	dock.anchor_left = 1.0
	dock.anchor_right = 1.0
	dock.anchor_top = 0.0
	dock.anchor_bottom = 0.0
	dock.offset_left = -370.0
	dock.offset_right = -304.0
	dock.offset_top = 8.0
	dock.offset_bottom = 102.0
	dock.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	dock.add_theme_constant_override("separation", 4)
	$Root.add_child(dock)

	_keybind_toggle = Button.new()
	_keybind_toggle.text = "Keys"
	_keybind_toggle.tooltip_text = "Toggle keybind settings"
	_keybind_toggle.custom_minimum_size = Vector2(58, 30)
	_keybind_toggle.flat = true
	_keybind_toggle.pressed.connect(_on_keybind_toggle_pressed)
	dock.add_child(_keybind_toggle)

	_keybind_panel = PanelContainer.new()
	_keybind_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.09, 0.11, 0.94)
	style.set_border_width_all(1)
	style.border_color = Color(0.28, 0.32, 0.38, 1.0)
	style.set_corner_radius_all(6)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	_keybind_panel.add_theme_stylebox_override("panel", style)
	dock.add_child(_keybind_panel)

	var panel_v := VBoxContainer.new()
	panel_v.add_theme_constant_override("separation", 4)
	_keybind_panel.add_child(panel_v)

	_keybind_checkbox = CheckBox.new()
	_keybind_checkbox.text = "Enable 1-4"
	_keybind_checkbox.button_pressed = _keybinds_enabled
	_keybind_checkbox.toggled.connect(_on_keybinds_toggled)
	panel_v.add_child(_keybind_checkbox)

	var help := Label.new()
	help.text = "1 Fight/Strike\nAttack menu: 2 Stab, 3 Double, 4 Devastate\nOutside: 2 Items, 3 Focus, 4 Block"
	help.add_theme_font_size_override("font_size", 11)
	help.add_theme_color_override("font_color", Color(0.84, 0.84, 0.82))
	panel_v.add_child(help)


func _on_keybind_toggle_pressed() -> void:
	if _keybind_panel:
		_keybind_panel.visible = not _keybind_panel.visible


func _on_keybinds_toggled(enabled: bool) -> void:
	_keybinds_enabled = enabled


func _build_combat_log_ui() -> void:
	var dock := Control.new()
	dock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dock.set_anchors_preset(Control.PRESET_FULL_RECT)
	dock.anchor_left = 0.0
	dock.anchor_top = 0.0
	dock.anchor_right = 1.0
	dock.anchor_bottom = 1.0
	dock.offset_left = 0.0
	dock.offset_top = 0.0
	dock.offset_right = 0.0
	dock.offset_bottom = 0.0
	$Root.add_child(dock)

	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_STOP
	col.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	col.anchor_left = 1.0
	col.anchor_right = 1.0
	col.anchor_top = 0.0
	col.anchor_bottom = 0.0
	col.offset_left = -292.0
	col.offset_right = -10.0
	col.offset_top = 8.0
	col.offset_bottom = 300.0
	col.add_theme_constant_override("separation", 6)
	col.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	dock.add_child(col)

	_log_toggle = Button.new()
	_log_toggle.text = "Log"
	_log_toggle.tooltip_text = "Open or close the combat log"
	_log_toggle.custom_minimum_size = Vector2(52, 30)
	_log_toggle.size_flags_horizontal = Control.SIZE_SHRINK_END
	_log_toggle.flat = true
	_log_toggle.pressed.connect(_on_log_toggle_pressed)
	col.add_child(_log_toggle)

	_log_panel = PanelContainer.new()
	_log_panel.visible = false
	_log_panel.custom_minimum_size = Vector2(280, 260)
	var pstyle := StyleBoxFlat.new()
	pstyle.bg_color = Color(0.08, 0.09, 0.11, 0.94)
	pstyle.set_corner_radius_all(6)
	pstyle.set_border_width_all(1)
	pstyle.border_color = Color(0.28, 0.32, 0.38, 1.0)
	_log_panel.add_theme_stylebox_override("panel", pstyle)

	var pm := MarginContainer.new()
	pm.add_theme_constant_override("margin_left", 8)
	pm.add_theme_constant_override("margin_right", 8)
	pm.add_theme_constant_override("margin_top", 6)
	pm.add_theme_constant_override("margin_bottom", 6)
	_log_panel.add_child(pm)

	_log_text = TextEdit.new()
	_log_text.editable = false
	_log_text.context_menu_enabled = false
	_log_text.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_log_text.scroll_fit_content_height = false
	_log_text.custom_minimum_size = Vector2(0, 232)
	_log_text.add_theme_font_size_override("font_size", 13)
	var te_bg := StyleBoxFlat.new()
	te_bg.bg_color = Color(0.05, 0.055, 0.07, 1.0)
	te_bg.set_corner_radius_all(4)
	_log_text.add_theme_stylebox_override("normal", te_bg)
	_log_text.add_theme_color_override("font_color", Color(0.88, 0.86, 0.82))
	pm.add_child(_log_text)
	col.add_child(_log_panel)

	_log_text.text = ""


func _on_log_toggle_pressed() -> void:
	_combat_log_open = not _combat_log_open
	_log_panel.visible = _combat_log_open
	_log_toggle.text = "Hide" if _combat_log_open else "Log"


func _on_combat_log_message(msg: String) -> void:
	if _log_text == null:
		return
	var line: String = String(msg)
	if _log_text.text.is_empty():
		_log_text.text = line
	else:
		_log_text.text += "\n" + line
	_scroll_combat_log_to_end.call_deferred()


func _scroll_combat_log_to_end() -> void:
	if _log_text == null:
		return
	var sb: ScrollBar = _log_text.get_v_scroll_bar()
	if sb:
		_log_text.scroll_vertical = int(sb.max_value)


func _on_encounter_info_changed(text: String) -> void:
	if _encounter_meta_label:
		_encounter_meta_label.text = text


func _on_enemy_intents_changed(intents: Array) -> void:
	_enemy_intents_by_enemy.clear()
	for payload in intents:
		var row: Dictionary = payload as Dictionary
		var enemy = row.get("enemy")
		if enemy != null:
			_enemy_intents_by_enemy[enemy] = row
	_update_all_enemy_panels()


func _build_flag_journal_ui() -> void:
	var wrap := VBoxContainer.new()
	wrap.set_anchors_preset(Control.PRESET_TOP_LEFT)
	wrap.offset_left = 10.0
	wrap.offset_top = 10.0
	wrap.offset_right = 260.0
	wrap.offset_bottom = 160.0
	wrap.add_theme_constant_override("separation", 4)
	$Root.add_child(wrap)
	_journal_toggle = Button.new()
	_journal_toggle.text = "Journal"
	_journal_toggle.flat = true
	_journal_toggle.custom_minimum_size = Vector2(82, 28)
	_journal_toggle.pressed.connect(func():
		_journal_open = not _journal_open
		_journal_label.visible = _journal_open
		_journal_toggle.text = "Hide Journal" if _journal_open else "Journal"
	)
	wrap.add_child(_journal_toggle)
	_journal_label = Label.new()
	_journal_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_journal_label.add_theme_font_size_override("font_size", 11)
	_journal_label.add_theme_color_override("font_color", Color(0.82, 0.86, 0.9))
	_journal_label.visible = false
	wrap.add_child(_journal_label)


func _refresh_flag_journal() -> void:
	if _journal_label == null:
		return
	var em: Node = get_node_or_null("/root/EncounterManager")
	if em == null or not em.has_method("get_public_flags"):
		_journal_label.text = "No journal entries yet."
		return
	var flags: Array = em.get_public_flags()
	if flags.is_empty():
		_journal_label.text = "No notable trail marks yet."
	else:
		_journal_label.text = "Trail marks: %s" % ", ".join(flags)


func _set_action_bar_disabled(val: bool) -> void:
	fight_btn.disabled = val
	var ally_turn := combat_ref != null and int(combat_ref.get("state")) == 3
	items_btn.disabled = val or ally_turn
	focus_btn.disabled = val or ally_turn
	block_btn.disabled = val or ally_turn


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
	var em: Node = get_node_or_null("/root/EncounterManager")
	var speed_mult: float = 0.55 if em and bool(em.get("fast_mode_enabled")) else 1.0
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
	tw_in.tween_property(slide_panel, "position:x", 0.0, BANNER_PHASE_IN_SEC * speed_mult).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await tw_in.finished

	await get_tree().create_timer(BANNER_HOLD_CENTER_SEC * speed_mult).timeout

	var tw_out := create_tween()
	tw_out.tween_property(slide_panel, "position:x", exit_x, BANNER_PHASE_OUT_SEC * speed_mult).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await tw_out.finished

	action_banner.visible = false
	slide_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	slide_panel.offset_left = 0.0
	slide_panel.offset_top = 0.0
	slide_panel.offset_right = 0.0
	slide_panel.offset_bottom = 0.0
