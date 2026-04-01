# CampScene — shown between every encounter.
#
# Scene tree expected (CampScene.tscn):
#   CampScene        (Node2D)      ← this script
#   ├── Intermission (TextureRect)  ← camp background (Texture set in Inspector)
#   ├── SpriteLayer  (Node2D)       ← sleeping knight spawns here
#   └── UI           (CanvasLayer)
#       ├── StatsPanel   (Panel)
#       │   ├── EncounterLabel (Label)
#       │   ├── HPLabel        (Label)
#       │   └── GoldLabel      (Label)
#       ├── HealPopup    (Label)     ← bottom-left green fade popup
#       ├── ReadyButton  (Button)
#       └── RestButton   (Button)
extends Node2D

const KNIGHT_X     = 400
const KNIGHT_Y     = 460
const KNIGHT_SCALE = 2.0

# 15% auto-heal on camp entry
const CAMP_AUTO_HEAL_PERCENT = 0.15
# Manual rest heals an extra 15% (once per camp, button press)
const REST_HEAL_PERCENT = 0.15

@onready var encounter_label = $UI/StatsPanel/EncounterLabel
@onready var hp_label        = $UI/StatsPanel/HPLabel
@onready var gold_label      = $UI/StatsPanel/GoldLabel
@onready var heal_popup      = $UI/HealPopup
@onready var ready_btn       = $UI/ReadyButton
@onready var rest_btn        = $UI/RestButton

var _em
var _rested: bool = false

# Stat panel nodes (built dynamically)
var _stat_panel: Panel = null
var _points_label: Label = null
var _con_label: Label = null
var _pow_label: Label = null

func _ready() -> void:
	_em = Engine.get_singleton("EncounterManager") if Engine.has_singleton("EncounterManager") else null

	var max_hp = _get_effective_max_hp()

	# ── Auto-heal 15% on camp entry ─────────────────────────────────────────────
	var healed_amount: int = 0
	if _em:
		var hp_now = _em.player_hp_carry if _em.player_hp_carry >= 0 else max_hp
		var heal   = int(max_hp * CAMP_AUTO_HEAL_PERCENT)
		healed_amount = mini(heal, max_hp - hp_now)
		if healed_amount > 0:
			_em.player_hp_carry = hp_now + healed_amount

	# ── Refresh stats panel ───────────────────────────────────────────────────
	_refresh_labels()

	# ── Heal popup ──────────────────────────────────────────────────────────────
	heal_popup.visible = false
	if healed_amount > 0:
		heal_popup.text    = "+%d HP" % healed_amount
		heal_popup.visible = true
		_fade_out_popup()

	# ── Stat allocation panel ──────────────────────────────────────────────────
	_build_stat_panel()

	# ── Sleeping knight ────────────────────────────────────────────────────────
	var sprite_layer = $SpriteLayer if has_node("SpriteLayer") else self
	var anchor = Node2D.new()
	anchor.position = Vector2(KNIGHT_X, KNIGHT_Y)
	anchor.scale    = Vector2(KNIGHT_SCALE, KNIGHT_SCALE)
	sprite_layer.add_child(anchor)
	var sleeping_script = load("res://scripts/ui/KnightSleepingSprite.gd")
	if sleeping_script:
		anchor.add_child(sleeping_script.new())

	# ── Button wiring ───────────────────────────────────────────────────────────
	ready_btn.pressed.connect(_on_ready_pressed)
	rest_btn.pressed.connect(_on_rest_pressed)

# ── Returns effective max HP including CON investment ─────────────────────────
func _get_effective_max_hp() -> int:
	var base: int = 65
	if _em:
		base += _em.player_con * 5
	return base

# ── Refresh the three stat labels ─────────────────────────────────────────────
func _refresh_labels() -> void:
	if not _em:
		return
	var max_hp = _get_effective_max_hp()
	var hp_now = _em.player_hp_carry if _em.player_hp_carry >= 0 else max_hp
	encounter_label.text = "Next: %s" % _em.get_encounter_label()
	hp_label.text = "HP: %d / %d" % [hp_now, max_hp]
	var xp_next = _em.xp_to_next_level()
	var xp_str  = "%d to next level" % xp_next if xp_next > 0 else "MAX LEVEL"
	gold_label.text = "Gold: %d  |  Lvl: %d  |  XP: %d (%s)" % [
		_em.player_gold, _em.player_level, _em.player_xp, xp_str
	]

# ── Stat allocation panel (dynamically built, always visible at camp) ──────────
func _build_stat_panel() -> void:
	if not _em:
		return

	var ui_layer = $UI

	_stat_panel = Panel.new()
	_stat_panel.custom_minimum_size = Vector2(340, 0)
	# Position top-left under the existing StatsPanel (which ends around y=140)
	_stat_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_stat_panel.position = Vector2(20, 150)
	ui_layer.add_child(_stat_panel)

	var margin = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 12)
	_stat_panel.add_child(margin)

	var inner = VBoxContainer.new()
	inner.add_theme_constant_override("separation", 10)
	margin.add_child(inner)

	var title = Label.new()
	title.text = "── Stat Allocation ──"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 15)
	inner.add_child(title)

	_points_label = Label.new()
	_points_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_points_label.add_theme_font_size_override("font_size", 14)
	inner.add_child(_points_label)

	# ── Constitution row ────────────────────────────────────────────────────────
	var con_row = HBoxContainer.new()
	con_row.add_theme_constant_override("separation", 8)
	inner.add_child(con_row)

	_con_label = Label.new()
	_con_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_con_label.add_theme_font_size_override("font_size", 14)
	con_row.add_child(_con_label)

	var con_btn = Button.new()
	con_btn.text = "+ CON"
	con_btn.custom_minimum_size = Vector2(80, 32)
	con_row.add_child(con_btn)
	con_btn.pressed.connect(_on_spend_con)

	var con_desc = Label.new()
	con_desc.text = "Constitution: +5 Max HP  |  +2% Block Reduction"
	con_desc.add_theme_font_size_override("font_size", 11)
	con_desc.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
	inner.add_child(con_desc)

	# ── Power row ────────────────────────────────────────────────────────────────
	var pow_row = HBoxContainer.new()
	pow_row.add_theme_constant_override("separation", 8)
	inner.add_child(pow_row)

	_pow_label = Label.new()
	_pow_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pow_label.add_theme_font_size_override("font_size", 14)
	pow_row.add_child(_pow_label)

	var pow_btn = Button.new()
	pow_btn.text = "+ POW"
	pow_btn.custom_minimum_size = Vector2(80, 32)
	pow_row.add_child(pow_btn)
	pow_btn.pressed.connect(_on_spend_power)

	var pow_desc = Label.new()
	pow_desc.text = "Power: +2 Base Damage per point"
	pow_desc.add_theme_font_size_override("font_size", 11)
	pow_desc.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
	inner.add_child(pow_desc)

	_refresh_stat_panel()

func _refresh_stat_panel() -> void:
	if not _em or not _stat_panel:
		return
	var pts = _em.unspent_points
	if pts > 0:
		_points_label.text = "Unspent Points: %d  ← Spend them!" % pts
		_points_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
	else:
		_points_label.text = "No unspent points"
		_points_label.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
	_con_label.text = "CON %d  (+%d HP, +%.0f%% BDR)" % [
		_em.player_con, _em.player_con * 5, _em.player_con * 2.0
	]
	_pow_label.text = "POW %d  (+%d Damage)" % [
		_em.player_power, _em.player_power * 2
	]

func _on_spend_con() -> void:
	if not _em or _em.unspent_points <= 0:
		return
	_em.unspent_points -= 1
	_em.player_con += 1
	# Give the player the bonus 5 HP immediately (don't just raise the ceiling)
	if _em.player_hp_carry >= 0:
		_em.player_hp_carry = mini(_em.player_hp_carry + 5, _get_effective_max_hp())
	_refresh_stat_panel()
	_refresh_labels()

func _on_spend_power() -> void:
	if not _em or _em.unspent_points <= 0:
		return
	_em.unspent_points -= 1
	_em.player_power += 1
	_refresh_stat_panel()
	_refresh_labels()

# ── Utilities ─────────────────────────────────────────────────────────────────

func _fade_out_popup() -> void:
	await get_tree().create_timer(1.5).timeout
	var tween = create_tween()
	tween.tween_property(heal_popup, "modulate:a", 0.0, 0.8)
	await tween.finished
	heal_popup.visible = false
	heal_popup.modulate.a = 1.0

func _on_ready_pressed() -> void:
	if _em:
		_em.continue_after_camp()
	else:
		get_tree().change_scene_to_file("res://scenes/combat/CombatScene.tscn")

func _on_rest_pressed() -> void:
	if _rested:
		return
	_rested = true
	rest_btn.disabled = true
	rest_btn.text = "Rested"

	if _em:
		var max_hp = _get_effective_max_hp()
		var hp_now = _em.player_hp_carry
		var heal   = int(max_hp * REST_HEAL_PERCENT)
		var actual = mini(heal, max_hp - hp_now)
		if actual > 0:
			_em.player_hp_carry = hp_now + actual
			_refresh_labels()
			heal_popup.text       = "+%d HP" % actual
			heal_popup.modulate.a = 1.0
			heal_popup.visible    = true
			_fade_out_popup()
