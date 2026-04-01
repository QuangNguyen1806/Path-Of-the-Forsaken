# CampScene — shown between encounters.
#
# Expected scene tree (build this in the editor):
#
#   CampScene (Node2D)               ← attach this script
#   ├── Intermission (TextureRect)   ← YOUR camp background art
#   │     Layout: Full Rect, Stretch Mode: Scale
#   │     Set its Texture to your bg_camp.png in the Inspector
#   ├── SpriteLayer  (Node2D)        ← sleeping knight spawns here at runtime
#   └── UI           (CanvasLayer)
#       ├── StatsPanel   (Panel)
#       │   ├── EncounterLabel (Label)
#       │   ├── HPLabel        (Label)
#       │   └── GoldLabel      (Label)
#       ├── ReadyButton  (Button)    ← "Ready for Battle"
#       └── RestButton   (Button)   ← "Rest (heal 30%)"
extends Node2D

# ── Tweak to place the sleeping knight over your camp art ──────────────────
const KNIGHT_X     = 400   # horizontal centre of the sleeping sprite
const KNIGHT_Y     = 460   # y where the body rests (match your ground line)
const KNIGHT_SCALE = 2.0

# One-time rest heals this fraction of max HP (no cost)
const REST_HEAL_PERCENT = 0.30

@onready var encounter_label = $UI/StatsPanel/EncounterLabel
@onready var hp_label        = $UI/StatsPanel/HPLabel
@onready var gold_label      = $UI/StatsPanel/GoldLabel
@onready var ready_btn       = $UI/ReadyButton
@onready var rest_btn        = $UI/RestButton

var _em           # EncounterManager autoload reference
var _rested: bool = false

func _ready() -> void:
	_em = Engine.get_singleton("EncounterManager") if Engine.has_singleton("EncounterManager") else null

	# ── Sleeping knight sprite ────────────────────────────────────────────────
	# Spawned onto SpriteLayer so it sits on top of the Intermission background
	# but under the UI CanvasLayer.
	var sprite_layer = $SpriteLayer if has_node("SpriteLayer") else self
	var anchor = Node2D.new()
	anchor.position = Vector2(KNIGHT_X, KNIGHT_Y)
	anchor.scale    = Vector2(KNIGHT_SCALE, KNIGHT_SCALE)
	sprite_layer.add_child(anchor)

	var sleeping_script = load("res://scripts/ui/KnightSleepingSprite.gd")
	if sleeping_script:
		anchor.add_child(sleeping_script.new())

	# ── Stats panel ───────────────────────────────────────────────────────────
	if _em:
		var max_hp = 65
		encounter_label.text = "Next: %s" % _em.get_encounter_label()
		var hp_now = _em.player_hp_carry if _em.player_hp_carry >= 0 else max_hp
		hp_label.text   = "HP: %d / %d" % [hp_now, max_hp]
		gold_label.text = "Gold: %d" % _em.player_gold

	# ── Button wiring ─────────────────────────────────────────────────────────
	ready_btn.pressed.connect(_on_ready_pressed)
	rest_btn.pressed.connect(_on_rest_pressed)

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

	if _em and _em.player_hp_carry >= 0:
		var max_hp = 65
		var healed = int(max_hp * REST_HEAL_PERCENT)
		_em.player_hp_carry = mini(_em.player_hp_carry + healed, max_hp)
		hp_label.text = "HP: %d / %d" % [_em.player_hp_carry, max_hp]
