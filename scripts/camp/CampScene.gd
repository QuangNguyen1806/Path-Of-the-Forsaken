# CampScene — shown between encounters.
#
# Scene tree expected layout:
#   CampScene (Node2D)                  ← attach this script
#   ├── Background (TextureRect or Node2D)  ← YOUR art goes here
#   ├── SpriteLayer (Node2D)            ← knight sleeping sprite anchor
#   │   └── KnightSleeping (Node2D)     ← created at runtime below
#   └── UI (CanvasLayer)
#       ├── StatsPanel (Panel)
#       │   ├── EncounterLabel (Label)
#       │   ├── HPLabel (Label)
#       │   └── GoldLabel (Label)
#       ├── ReadyButton (Button)
#       └── RestButton  (Button)         ← optional: partial heal
#
# If your scene tree uses different node names, adjust the @onready paths.
extends Node2D

# ── Tweak these to match where you want the knight to sleep in your scene ──
const KNIGHT_X     = 400   # screen x for the sleeping sprite
const KNIGHT_Y     = 460   # screen y (feet level)
const KNIGHT_SCALE = 2.0

# Partial heal on "Rest" (costs 0 gold, just rewards finishing the fight)
const REST_HEAL_PERCENT = 0.30

@onready var ui             = $UI
@onready var encounter_label = $UI/StatsPanel/EncounterLabel
@onready var hp_label        = $UI/StatsPanel/HPLabel
@onready var gold_label      = $UI/StatsPanel/GoldLabel
@onready var ready_btn       = $UI/ReadyButton
@onready var rest_btn        = $UI/RestButton

var _em   # EncounterManager singleton reference
var _rested: bool = false

func _ready() -> void:
	_em = Engine.get_singleton("EncounterManager") if Engine.has_singleton("EncounterManager") else null

	# ── Sleeping knight sprite ────────────────────────────────────────────────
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
		var max_hp = 65  # mirror of CombatScene default; update if you expose it
		encounter_label.text = "Next: %s" % _em.get_encounter_label()
		hp_label.text   = "HP: %d / %d" % [_em.player_hp_carry if _em.player_hp_carry >= 0 else max_hp, max_hp]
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
		return  # can only rest once per camp
	_rested = true
	rest_btn.disabled = true
	rest_btn.text = "Rested"

	if _em and _em.player_hp_carry >= 0:
		var max_hp  = 65
		var heal    = int(max_hp * REST_HEAL_PERCENT)
		_em.player_hp_carry = mini(_em.player_hp_carry + heal, max_hp)
		hp_label.text = "HP: %d / %d" % [_em.player_hp_carry, max_hp]
