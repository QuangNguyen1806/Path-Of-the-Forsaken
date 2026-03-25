extends CanvasLayer

@onready var player_name_label = $Root/PlayerPanel/Margin/VBox/PlayerNameLabel
@onready var gold_label        = $Root/PlayerPanel/Margin/VBox/GoldLabel
@onready var hp_bar            = $Root/PlayerPanel/Margin/VBox/HPRow/HPBar
@onready var hp_label          = $Root/PlayerPanel/Margin/VBox/HPRow/HPLabel
@onready var stamina_bar       = $Root/PlayerPanel/Margin/VBox/StaminaRow/StaminaBar
@onready var stamina_label     = $Root/PlayerPanel/Margin/VBox/StaminaRow/StaminaLabel

@onready var enemy_area        = $Root/EnemyArea
@onready var skill_panel       = $Root/SkillPanel
@onready var skills_hbox       = $Root/SkillPanel/VBox/SkillsHBox
@onready var skill_back_btn    = $Root/SkillPanel/VBox/BackButton

@onready var fight_btn         = $Root/BottomBar/FightButton
@onready var items_btn         = $Root/BottomBar/ItemsButton
@onready var focus_btn         = $Root/BottomBar/FocusButton
@onready var block_btn         = $Root/BottomBar/BlockButton

@onready var target_popup      = $Root/EnemyTargetPopup
@onready var target_btns_vbox  = $Root/EnemyTargetPopup/VBox/TargetButtonsVBox
@onready var target_back_btn   = $Root/EnemyTargetPopup/VBox/BackButton

@onready var log_vbox          = $Root/CombatLog/ScrollContainer/LogVBox
@onready var log_scroll        = $Root/CombatLog/ScrollContainer

var player_ref
var combat_ref
var pending_target = null
var enemy_panel_data: Dictionary = {}

const MAX_LOG_LINES = 50

func init(player, combat) -> void:
	player_ref = player
	combat_ref = combat

	combat_ref.connect("entities_updated",    _refresh_all)
	combat_ref.connect("log_message",         _add_log)
	combat_ref.connect("player_turn_started", _on_player_turn)
	combat_ref.connect("enemy_turn_started",  _on_enemy_turn)
	combat_ref.connect("combat_ended",        _on_combat_ended)

	fight_btn.pressed.connect(_on_fight_pressed)
	items_btn.pressed.connect(_on_items_pressed)
	focus_btn.pressed.connect(_on_focus_pressed)
	block_btn.pressed.connect(_on_block_pressed)
	skill_back_btn.pressed.connect(_on_skill_back_pressed)
	target_back_btn.pressed.connect(_on_target_back_pressed)

	skill_panel.visible  = false
	target_popup.visible = false

	_build_enemy_panels()
	_refresh_all()
	_set_action_bar_disabled(true)

# --- ENEMY PANELS ---

func _build_enemy_panels() -> void:
	for child in enemy_area.get_children():
		child.queue_free()
	enemy_panel_data.clear()

	for enemy in combat_ref.get("enemies"):
		var data = _create_enemy_panel(enemy)
		enemy_area.add_child(data.panel)
		enemy_panel_data[enemy] = data

func _create_enemy_panel(enemy) -> Dictionary:
	var panel = PanelContainer.new()
	panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN  # ← stops vertical stretch

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)  # ← tight rows
	panel.add_child(vbox)

	# add a small margin inside
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_bottom", 6)
	vbox.add_child(margin)

	var inner = VBoxContainer.new()
	inner.add_theme_constant_override("separation", 4)
	margin.add_child(inner)

	var name_lbl = Label.new()
	name_lbl.text = enemy.entity_name
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inner.add_child(name_lbl)

	var hp_row = HBoxContainer.new()
	inner.add_child(hp_row)
	var hp_bar = ProgressBar.new()
	hp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hp_bar.custom_minimum_size = Vector2(0, 20)
	hp_bar.max_value = enemy.stats.get_max_hp()
	hp_bar.value = enemy.get("current_hp")
	hp_bar.show_percentage = false
	hp_row.add_child(hp_bar)
	var hp_lbl = Label.new()
	hp_lbl.text = "%d/%d" % [enemy.get("current_hp"), enemy.stats.get_max_hp()]
	hp_lbl.custom_minimum_size = Vector2(55, 0)
	hp_row.add_child(hp_lbl)

	var st_row = HBoxContainer.new()
	inner.add_child(st_row)
	var st_bar = ProgressBar.new()
	st_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	st_bar.custom_minimum_size = Vector2(0, 20)
	st_bar.max_value = enemy.stats.max_stamina
	st_bar.value = enemy.get("current_stamina")
	st_bar.show_percentage = false
	st_row.add_child(st_bar)
	var st_lbl = Label.new()
	st_lbl.text = "%d/%d" % [enemy.get("current_stamina"), enemy.stats.max_stamina]
	st_lbl.custom_minimum_size = Vector2(30, 0)
	st_row.add_child(st_lbl)

	var status_lbl = Label.new()
	status_lbl.text = ""
	status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inner.add_child(status_lbl)

	return {"panel": panel, "hp_bar": hp_bar, "hp_label": hp_lbl,
			"st_bar": st_bar, "st_label": st_lbl, "status_label": status_lbl}



# --- REFRESH ---

func _refresh_all() -> void:
	_update_player_bar()
	_update_all_enemy_panels()

func _update_player_bar() -> void:
	player_name_label.text = "Knight  Lvl %d" % player_ref.get("level")
	gold_label.text = "💰 %d" % player_ref.get("gold")
	hp_bar.max_value  = player_ref.stats.get_max_hp()
	hp_bar.value      = player_ref.get("current_hp")
	hp_label.text     = "%d/%d" % [player_ref.get("current_hp"), player_ref.stats.get_max_hp()]
	stamina_bar.max_value = player_ref.stats.max_stamina
	stamina_bar.value     = player_ref.get("current_stamina")
	stamina_label.text    = "%d/%d" % [player_ref.get("current_stamina"), player_ref.stats.max_stamina]

func _update_all_enemy_panels() -> void:
	for enemy in enemy_panel_data:
		var d = enemy_panel_data[enemy]
		d.hp_bar.max_value = enemy.stats.get_max_hp()
		d.hp_bar.value     = enemy.get("current_hp")
		d.hp_label.text    = "%d/%d" % [enemy.get("current_hp"), enemy.stats.get_max_hp()]

		d.st_bar.max_value = enemy.stats.max_stamina
		d.st_bar.value     = enemy.get("current_stamina")
		d.st_label.text    = "%d/%d" % [enemy.get("current_stamina"), enemy.stats.max_stamina]

		d.panel.modulate.a = 0.35 if not enemy.is_alive() else 1.0
		var effects = enemy.get("status_effects")
		if effects and not effects.is_empty():
			var names = []
			for e in effects: names.append(e.get_display_name())
			d.status_label.text = " | ".join(names)
		else:
			d.status_label.text = ""


# --- ACTION BUTTONS ---

func _on_fight_pressed() -> void:
	_set_action_bar_disabled(true)
	_show_target_popup()

func _on_focus_pressed() -> void:
	_set_action_bar_disabled(true)
	combat_ref.call("player_use_focus")

func _on_block_pressed() -> void:
	_set_action_bar_disabled(true)
	combat_ref.call("player_use_block")

func _on_items_pressed() -> void:
	_add_log("Items — coming soon!")

# --- TARGET POPUP ---

func _show_target_popup() -> void:
	for child in target_btns_vbox.get_children():
		child.queue_free()

	for enemy in combat_ref.get("enemies"):
		if not enemy.is_alive():
			continue
		var btn = Button.new()
		btn.text = enemy.entity_name
		btn.custom_minimum_size = Vector2(180, 42)
		var captured = enemy
		btn.pressed.connect(func(): _on_enemy_selected(captured))
		target_btns_vbox.add_child(btn)

	target_popup.visible = true

func _on_enemy_selected(enemy) -> void:
	pending_target = enemy
	target_popup.visible = false
	_show_skill_panel()

func _on_target_back_pressed() -> void:
	target_popup.visible = false
	pending_target = null
	_set_action_bar_disabled(false)

# --- SKILL PANEL ---

func _show_skill_panel() -> void:
	for child in skills_hbox.get_children():
		child.queue_free()

	for skill in player_ref.call("get_available_skills"):
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(130, 55)
		if skill.cooldown_current > 0:
			btn.text     = "%s\nCD: %d" % [skill.skill_name, skill.cooldown_current]
			btn.disabled = true
		else:
			btn.text     = "%s\n(%d ST)" % [skill.skill_name, skill.stamina_cost]
			btn.disabled = not skill.can_use(player_ref.get("current_stamina"))
		var captured = skill
		btn.pressed.connect(func(): _on_skill_pressed(captured))
		skills_hbox.add_child(btn)

	skill_panel.visible = true

func _on_skill_pressed(skill) -> void:
	skill_panel.visible = false
	if pending_target == null:
		_set_action_bar_disabled(false)
		return
	var target = pending_target
	pending_target = null
	combat_ref.call("player_execute_skill", skill, target)

func _on_skill_back_pressed() -> void:
	skill_panel.visible = false
	pending_target = null
	_show_target_popup()

# --- TURN SIGNALS ---

func _on_player_turn() -> void:
	_set_action_bar_disabled(false)
	skill_panel.visible  = false
	target_popup.visible = false
	pending_target       = null

func _on_enemy_turn() -> void:
	_set_action_bar_disabled(true)
	skill_panel.visible  = false
	target_popup.visible = false

func _on_combat_ended(player_won: bool) -> void:
	_set_action_bar_disabled(true)
	skill_panel.visible  = false
	target_popup.visible = false
	_add_log("=== %s ===" % ("VICTORY!" if player_won else "DEFEATED..."))

func _set_action_bar_disabled(val: bool) -> void:
	fight_btn.disabled = val
	items_btn.disabled = val
	focus_btn.disabled = val
	block_btn.disabled = val

# --- LOG ---

func _add_log(text: String) -> void:
	var lbl = Label.new()
	lbl.text = text
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_vbox.add_child(lbl)
	if log_vbox.get_child_count() > MAX_LOG_LINES:
		log_vbox.get_child(0).queue_free()
	await get_tree().process_frame
	log_scroll.scroll_vertical = int(log_scroll.get_v_scroll_bar().max_value)
