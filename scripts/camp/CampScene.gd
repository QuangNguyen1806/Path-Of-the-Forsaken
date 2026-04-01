# CampScene — runs between combat encounters.
# Wire this script to your CampScene.tscn root node.
extends Node2D

var player_hp: int   = 0
var player_max_hp: int = 65
var player_gold: int = 0
var player_level: int = 1
var encounter_num: int = 0

# UI node references — set these @onready in your scene or build them in _ready
var hp_label: Label
var gold_label: Label
var encounter_label: Label
var log_label: Label
var heal_btn: Button
var upgrade_str_btn: Button
var upgrade_con_btn: Button
var upgrade_dex_btn: Button
var continue_btn: Button

const HEAL_COST: int        = 10
const UPGRADE_STR_COST: int = 15
const UPGRADE_CON_COST: int = 15
const UPGRADE_DEX_COST: int = 15
const HEAL_AMOUNT_PCT: float = 0.35   # heal 35% max HP

func _ready() -> void:
	# Load state from EncounterManager
	if Engine.has_singleton("EncounterManager"):
		var em = Engine.get_singleton("EncounterManager")
		player_hp      = em.player_hp_carry
		player_gold    = em.player_gold
		player_level   = em.player_level
		encounter_num  = em.current_encounter
		var overrides  = em.player_stats_overrides
		player_max_hp  = overrides.get("max_hp", 65) + overrides.get("con_bonus", 0) * 8

	_build_ui()
	_refresh_ui()

func _build_ui() -> void:
	# Procedural UI build — no scene file needed
	var bg_script = load("res://scripts/ui/BackgroundGenerator.gd")
	if bg_script:
		var bg = bg_script.new()
		bg.encounter_index = encounter_num
		bg.is_camp = true
		add_child(bg)
		move_child(bg, 0)

	var canvas = CanvasLayer.new()
	add_child(canvas)

	var center = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(center)

	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(480, 520)
	center.add_child(panel)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)

	var margin = MarginContainer.new()
	for side in ["left","right","top","bottom"]:
		margin.add_theme_constant_override("margin_" + side, 20)
	margin.add_child(vbox)
	panel.add_child(margin)

	# Title
	var title = Label.new()
	title.text = "⛺  Camp — Rest & Prepare"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	vbox.add_child(title)

	# Encounter counter
	encounter_label = Label.new()
	encounter_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(encounter_label)

	# Separator
	vbox.add_child(HSeparator.new())

	# Stats
	hp_label = Label.new()
	vbox.add_child(hp_label)
	gold_label = Label.new()
	vbox.add_child(gold_label)

	vbox.add_child(HSeparator.new())

	# Action label
	var action_title = Label.new()
	action_title.text = "🛖  Camp Actions"
	action_title.add_theme_font_size_override("font_size", 16)
	vbox.add_child(action_title)

	# Heal button
	heal_btn = Button.new()
	heal_btn.custom_minimum_size = Vector2(0, 44)
	heal_btn.pressed.connect(_on_heal)
	vbox.add_child(heal_btn)

	# Upgrade buttons grid
	var grid = GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	vbox.add_child(grid)

	upgrade_str_btn = Button.new()
	upgrade_str_btn.custom_minimum_size = Vector2(0, 44)
	upgrade_str_btn.text = "⚔ +STR\n(%d 💰)" % UPGRADE_STR_COST
	upgrade_str_btn.pressed.connect(_on_upgrade_str)
	grid.add_child(upgrade_str_btn)

	upgrade_con_btn = Button.new()
	upgrade_con_btn.custom_minimum_size = Vector2(0, 44)
	upgrade_con_btn.text = "🛡 +CON\n(%d 💰)" % UPGRADE_CON_COST
	upgrade_con_btn.pressed.connect(_on_upgrade_con)
	grid.add_child(upgrade_con_btn)

	upgrade_dex_btn = Button.new()
	upgrade_dex_btn.custom_minimum_size = Vector2(0, 44)
	upgrade_dex_btn.text = "🎯 +DEX\n(%d 💰)" % UPGRADE_DEX_COST
	upgrade_dex_btn.pressed.connect(_on_upgrade_dex)
	grid.add_child(upgrade_dex_btn)

	vbox.add_child(HSeparator.new())

	# Log
	log_label = Label.new()
	log_label.text = "Choose your actions wisely, Knight."
	log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(log_label)

	# Continue button
	continue_btn = Button.new()
	continue_btn.text = "Continue →"
	continue_btn.custom_minimum_size = Vector2(0, 52)
	continue_btn.add_theme_font_size_override("font_size", 18)
	continue_btn.pressed.connect(_on_continue)
	vbox.add_child(continue_btn)

func _refresh_ui() -> void:
	hp_label.text    = "❤  HP: %d / %d" % [player_hp, player_max_hp]
	gold_label.text  = "💰 Gold: %d" % player_gold
	encounter_label.text = "Next up: Encounter %d / 7" % (encounter_num + 1)

	heal_btn.text     = "💊 Rest & Heal 35%% HP  (%d 💰)" % HEAL_COST
	heal_btn.disabled = player_gold < HEAL_COST or player_hp >= player_max_hp
	upgrade_str_btn.disabled = player_gold < UPGRADE_STR_COST
	upgrade_con_btn.disabled = player_gold < UPGRADE_CON_COST
	upgrade_dex_btn.disabled = player_gold < UPGRADE_DEX_COST

# ---- actions ----

func _on_heal() -> void:
	player_gold -= HEAL_COST
	var heal_amt = int(player_max_hp * HEAL_AMOUNT_PCT)
	player_hp = mini(player_hp + heal_amt, player_max_hp)
	_push_log("You rest at the camp. Recovered %d HP." % heal_amt)
	_save_back()
	_refresh_ui()

func _on_upgrade_str() -> void:
	player_gold -= UPGRADE_STR_COST
	_push_log("Your arms grow stronger. +2 base damage.")
	if Engine.has_singleton("EncounterManager"):
		var em = Engine.get_singleton("EncounterManager")
		em.player_stats_overrides["str_bonus"] = em.player_stats_overrides.get("str_bonus", 0) + 2
	_save_back()
	_refresh_ui()

func _on_upgrade_con() -> void:
	player_gold -= UPGRADE_CON_COST
	_push_log("Your constitution hardens. +8 max HP.")
	if Engine.has_singleton("EncounterManager"):
		var em = Engine.get_singleton("EncounterManager")
		em.player_stats_overrides["con_bonus"] = em.player_stats_overrides.get("con_bonus", 0) + 1
	player_max_hp += 8
	_save_back()
	_refresh_ui()

func _on_upgrade_dex() -> void:
	player_gold -= UPGRADE_DEX_COST
	_push_log("Your reflexes sharpen. +5% block chance.")
	if Engine.has_singleton("EncounterManager"):
		var em = Engine.get_singleton("EncounterManager")
		em.player_stats_overrides["dex_bonus"] = em.player_stats_overrides.get("dex_bonus", 0) + 1
	_save_back()
	_refresh_ui()

func _on_continue() -> void:
	_save_back()
	if Engine.has_singleton("EncounterManager"):
		Engine.get_singleton("EncounterManager").continue_after_camp()

func _save_back() -> void:
	if Engine.has_singleton("EncounterManager"):
		var em = Engine.get_singleton("EncounterManager")
		em.player_hp_carry = player_hp
		em.player_gold     = player_gold

# Apply stat overrides to a fresh CharacterStats before combat
static func apply_overrides(stats: CharacterStats) -> void:
	if not Engine.has_singleton("EncounterManager"):
		return
	var overrides = Engine.get_singleton("EncounterManager").player_stats_overrides
	stats.base_damage  += overrides.get("str_bonus", 0)
	stats.max_hp       += overrides.get("con_bonus", 0) * 8
	stats.block_chance += overrides.get("dex_bonus", 0) * 0.05

func _push_log(msg: String) -> void:
	log_label.text = msg
