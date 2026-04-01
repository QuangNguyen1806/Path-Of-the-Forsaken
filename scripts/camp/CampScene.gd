# CampScene — shown between every encounter.
#
# Scene tree (CampScene.tscn):
#   CampScene        (Node2D)      ← this script
#   ├── Intermission (TextureRect)  ← YOUR camp background art (set Texture in Inspector)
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

# 15% auto-heal on camp entry (no player action needed)
const CAMP_AUTO_HEAL_PERCENT = 0.15
# Manual rest heals an extra 15% (once per camp, button press)
const REST_HEAL_PERCENT = 0.15
const MAX_HP = 65

@onready var encounter_label = $UI/StatsPanel/EncounterLabel
@onready var hp_label        = $UI/StatsPanel/HPLabel
@onready var gold_label      = $UI/StatsPanel/GoldLabel
@onready var heal_popup      = $UI/HealPopup
@onready var ready_btn       = $UI/ReadyButton
@onready var rest_btn        = $UI/RestButton

var _em
var _rested: bool = false

func _ready() -> void:
	_em = Engine.get_singleton("EncounterManager") if Engine.has_singleton("EncounterManager") else null

	# ── Auto-heal 15% on camp entry ─────────────────────────────────────────────
	var healed_amount: int = 0
	if _em:
		var hp_now = _em.player_hp_carry if _em.player_hp_carry >= 0 else MAX_HP
		var heal   = int(MAX_HP * CAMP_AUTO_HEAL_PERCENT)
		healed_amount = mini(heal, MAX_HP - hp_now)   # don't overheal
		if healed_amount > 0:
			_em.player_hp_carry = hp_now + healed_amount

	# ── Stats panel ───────────────────────────────────────────────────────────
	if _em:
		encounter_label.text = "Next: %s" % _em.get_encounter_label()
		hp_label.text   = "HP: %d / %d" % [_em.player_hp_carry, MAX_HP]
		gold_label.text = "Gold: %d" % _em.player_gold

	# ── Heal popup ──────────────────────────────────────────────────────────────
	# Shows a green "+X HP" label bottom-left for 2 seconds then fades out.
	heal_popup.visible = false
	if healed_amount > 0:
		heal_popup.text    = "+%d HP" % healed_amount
		heal_popup.visible = true
		_fade_out_popup()

	# ── Sleeping knight ────────────────────────────────────────────────────────────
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

func _fade_out_popup() -> void:
	# Wait 1.5s fully visible, then tween alpha to 0 over 0.8s
	await get_tree().create_timer(1.5).timeout
	var tween = create_tween()
	tween.tween_property(heal_popup, "modulate:a", 0.0, 0.8)
	await tween.finished
	heal_popup.visible = false
	heal_popup.modulate.a = 1.0  # reset for next time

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
		var hp_now = _em.player_hp_carry
		var heal   = int(MAX_HP * REST_HEAL_PERCENT)
		var actual = mini(heal, MAX_HP - hp_now)
		if actual > 0:
			_em.player_hp_carry = hp_now + actual
			hp_label.text = "HP: %d / %d" % [_em.player_hp_carry, MAX_HP]
			# Show popup again for manual rest
			heal_popup.text    = "+%d HP" % actual
			heal_popup.modulate.a = 1.0
			heal_popup.visible = true
			_fade_out_popup()
