# CampScene — shown between every encounter.
extends Node2D

const KNIGHT_X     = 400
const KNIGHT_Y     = 460
const KNIGHT_SCALE = 2.0

const CAMP_AUTO_HEAL_PERCENT = 0.15
const REST_HEAL_PERCENT = 0.15

@onready var encounter_label = $UI/StatsPanel/EncounterLabel
@onready var hp_label        = $UI/StatsPanel/HPLabel
@onready var gold_label      = $UI/StatsPanel/GoldLabel
@onready var heal_popup      = $UI/HealPopup
@onready var ready_btn       = $UI/ReadyButton
@onready var rest_btn        = $UI/RestButton

var _em
var _rested: bool = false

var _stat_panel: Panel = null
var _points_label: Label = null
var _con_label: Label = null
var _pow_label: Label = null

func _ready() -> void:
	print("[CampScene] _ready() START — camp scene is loading!")

	# ── Background check ───────────────────────────────────────────────────────
	print("[CampScene] Direct children of CampScene root:")
	for child in get_children():
		print("  - ", child.name, " (", child.get_class(), ")")

	var bg = get_node_or_null("Intermission")
	if bg:
		print("[CampScene] 'Intermission' (background) node FOUND")
		print("[CampScene] Intermission.texture = ", bg.texture)
		print("[CampScene] Intermission.visible  = ", bg.visible)
		if bg.texture == null:
			print("[CampScene] WARNING: Intermission background has NO texture assigned! Camp background will be invisible.")
		else:
			print("[CampScene] Intermission texture path = ", bg.texture.resource_path)
		# Fix: force the TextureRect to fill the viewport
		var vp_size = get_viewport().get_visible_rect().size
		bg.size = vp_size
		bg.position = Vector2.ZERO
		bg.stretch_mode = TextureRect.STRETCH_SCALE
	else:
		print("[CampScene] ERROR: 'Intermission' background node NOT FOUND in scene tree!")

	# ── EncounterManager check ─────────────────────────────────────────────────
	print("[CampScene] Checking EncounterManager autoload...")
	_em = get_node_or_null("/root/EncounterManager")
	if _em:
		print("[CampScene] EncounterManager FOUND → current_encounter=", _em.current_encounter,
			" | player_level=", _em.player_level,
			" | player_hp_carry=", _em.player_hp_carry,
			" | player_gold=", _em.player_gold,
			" | unspent_points=", _em.unspent_points)
	else:
		print("[CampScene] ERROR: EncounterManager NOT FOUND — labels will not update and buttons won't work!")

	# ── @onready node checks ───────────────────────────────────────────────────
	print("[CampScene] Checking @onready UI nodes...")
	print("  encounter_label = ", encounter_label)
	print("  hp_label        = ", hp_label)
	print("  gold_label      = ", gold_label)
	print("  heal_popup      = ", heal_popup)
	print("  ready_btn       = ", ready_btn)
	print("  rest_btn        = ", rest_btn)

	if encounter_label == null: print("[CampScene] ERROR: $UI/StatsPanel/EncounterLabel NOT FOUND")
	if hp_label        == null: print("[CampScene] ERROR: $UI/StatsPanel/HPLabel NOT FOUND")
	if gold_label      == null: print("[CampScene] ERROR: $UI/StatsPanel/GoldLabel NOT FOUND")
	if heal_popup      == null: print("[CampScene] ERROR: $UI/HealPopup NOT FOUND")
	if ready_btn       == null: print("[CampScene] ERROR: $UI/ReadyButton NOT FOUND")
	if rest_btn        == null: print("[CampScene] ERROR: $UI/RestButton NOT FOUND")

	# ── Healing logic ──────────────────────────────────────────────────────────
	var max_hp = _get_effective_max_hp()
	print("[CampScene] Effective max_hp = ", max_hp)

	var healed_amount: int = 0
	if _em:
		var hp_now = _em.player_hp_carry if _em.player_hp_carry >= 0 else max_hp
		var heal   = int(max_hp * CAMP_AUTO_HEAL_PERCENT)
		healed_amount = mini(heal, max_hp - hp_now)
		print("[CampScene] hp_now=", hp_now, " | auto_heal=", heal, " | healed_amount=", healed_amount)
		if healed_amount > 0:
			_em.player_hp_carry = hp_now + healed_amount
			print("[CampScene] player_hp_carry updated to ", _em.player_hp_carry)

	_refresh_labels()

	heal_popup.visible = false
	if healed_amount > 0:
		heal_popup.text    = "+%d HP" % healed_amount
		heal_popup.visible = true
		_fade_out_popup()

	_build_stat_panel()

	# ── Sprite layer check ─────────────────────────────────────────────────────
	print("[CampScene] Checking SpriteLayer node...")
	var sprite_layer = $SpriteLayer if has_node("SpriteLayer") else self
	print("[CampScene] sprite_layer = ", sprite_layer.name)

	var anchor = Node2D.new()
	anchor.position = Vector2(KNIGHT_X, KNIGHT_Y)
	anchor.scale    = Vector2(KNIGHT_SCALE, KNIGHT_SCALE)
	sprite_layer.add_child(anchor)

	print("[CampScene] Loading KnightSleepingSprite.gd...")
	var sleeping_script = load("res://scripts/ui/KnightSleepingSprite.gd")
	if sleeping_script:
		print("[CampScene] KnightSleepingSprite.gd loaded OK")
		anchor.add_child(sleeping_script.new())
	else:
		print("[CampScene] ERROR: KnightSleepingSprite.gd failed to load!")

	ready_btn.pressed.connect(_on_ready_pressed)
	rest_btn.pressed.connect(_on_rest_pressed)
	print("[CampScene] Buttons connected")
	print("[CampScene] _ready() END")

func _get_effective_max_hp() -> int:
	var base: int = 65
	if _em:
		base += _em.player_con * 5
	return base

func _refresh_labels() -> void:
	print("[CampScene] _refresh_labels() called")
	if not _em:
		print("[CampScene] _refresh_labels: no EncounterManager — skipping")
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
	print("[CampScene] Labels refreshed → encounter_label='", encounter_label.text,
		"' hp='", hp_label.text, "' gold='", gold_label.text, "'")

func _build_stat_panel() -> void:
	print("[CampScene] _build_stat_panel() called")
	if not _em:
		print("[CampScene] _build_stat_panel: no EncounterManager — skipping")
		return

	var ui_layer = $UI
	if not ui_layer:
		print("[CampScene] ERROR: $UI not found in _build_stat_panel!")
		return

	_stat_panel = Panel.new()
	_stat_panel.custom_minimum_size = Vector2(340, 0)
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
	print("[CampScene] _build_stat_panel() done")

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
	print("[CampScene] _on_spend_con() called — unspent_points=", _em.unspent_points if _em else "NO EM")
	if not _em or _em.unspent_points <= 0:
		return
	_em.unspent_points -= 1
	_em.player_con += 1
	if _em.player_hp_carry >= 0:
		_em.player_hp_carry = mini(_em.player_hp_carry + 5, _get_effective_max_hp())
	_refresh_stat_panel()
	_refresh_labels()

func _on_spend_power() -> void:
	print("[CampScene] _on_spend_power() called — unspent_points=", _em.unspent_points if _em else "NO EM")
	if not _em or _em.unspent_points <= 0:
		return
	_em.unspent_points -= 1
	_em.player_power += 1
	_refresh_stat_panel()
	_refresh_labels()

func _fade_out_popup() -> void:
	await get_tree().create_timer(1.5).timeout
	var tween = create_tween()
	tween.tween_property(heal_popup, "modulate:a", 0.0, 0.8)
	await tween.finished
	heal_popup.visible = false
	heal_popup.modulate.a = 1.0

func _on_ready_pressed() -> void:
	print("[CampScene] _on_ready_pressed() called")
	var em = get_node_or_null("/root/EncounterManager")
	if em:
		print("[CampScene] Calling em.continue_after_camp()")
		em.continue_after_camp()
	else:
		print("[CampScene] No EncounterManager — fallback to direct scene change")
		get_tree().change_scene_to_file("res://scenes/combat/CombatScene.tscn")

func _on_rest_pressed() -> void:
	print("[CampScene] _on_rest_pressed() called — _rested=", _rested)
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
		print("[CampScene] Rest heal → hp_now=", hp_now, " heal=", heal, " actual=", actual)
		if actual > 0:
			_em.player_hp_carry = hp_now + actual
			_refresh_labels()
			heal_popup.text       = "+%d HP" % actual
			heal_popup.modulate.a = 1.0
			heal_popup.visible    = true
			_fade_out_popup()
