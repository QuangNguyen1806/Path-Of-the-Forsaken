# CampScene — between encounters. GUI placeholders for stash/inventory/equipment.
extends Node

const DEBUG_SCENES := false
const CAMP_AUTO_HEAL_PERCENT := 0.15
const REST_HEAL_PERCENT := 0.15
const COMBAT_MAX_ENERGY := 6
const INV_PLACEHOLDERS: PackedStringArray = [
	"Simple Sword", "Simple Bow", "Simple Dagger", "Simple Tome",
	"Simple Gauntlets",
]

@export_group("Layout (fractions of viewport)")
@export var knight_x_fraction: float = 400.0 / 1280.0
@export var knight_y_fraction: float = 460.0 / 720.0
@export var base_sprite_scale: float = 2.0
@export var design_ref_min_size: float = 720.0
@export var sprite_scale_min: float = 1.0
@export var sprite_scale_max: float = 3.5

@onready var encounter_label: Label = $UI/Root/MainChrome/MainHBox/StashColumn/SV1/EncounterLabel
@onready var equip_grid: GridContainer = $UI/Root/MainChrome/MainHBox/RightColumn/EquipmentPanel/EV1/EquipGrid
@onready var inv_list: VBoxContainer = $UI/Root/MainChrome/MainHBox/InventoryColumn/IV1/InvScroll/InvList
@onready var line_hp: Label = $UI/Root/MainChrome/MainHBox/RightColumn/StatsPanel/StatsVBox/StatsBody/LineHP
@onready var line_energy: Label = $UI/Root/MainChrome/MainHBox/RightColumn/StatsPanel/StatsVBox/StatsBody/LineEnergy
@onready var line_level: Label = $UI/Root/MainChrome/MainHBox/RightColumn/StatsPanel/StatsVBox/StatsBody/LineLevel
@onready var line_str: Label = $UI/Root/MainChrome/MainHBox/RightColumn/StatsPanel/StatsVBox/StatsBody/LineSTR
@onready var line_con: Label = $UI/Root/MainChrome/MainHBox/RightColumn/StatsPanel/StatsVBox/StatsBody/LineCON
@onready var invest_btn: Button = $UI/Root/MainChrome/MainHBox/RightColumn/StatsPanel/StatsVBox/InvestButton

@onready var main_chrome: MarginContainer = $UI/Root/MainChrome
@onready var bottom_full: HBoxContainer = $UI/Root/BottomFull
@onready var bottom_minimal: HBoxContainer = $UI/Root/BottomMinimal
@onready var hide_btn: Button = $UI/Root/BottomFull/HideButton
@onready var show_btn: Button = $UI/Root/BottomMinimal/ShowButton
@onready var ready_btn: Button = $UI/Root/BottomFull/ReadyButton
@onready var ready_btn_min: Button = $UI/Root/BottomMinimal/ReadyButtonMin
@onready var rest_btn: Button = $UI/Root/BottomFull/RestButton
@onready var heal_popup: Label = $UI/Root/HealPopup

@onready var invest_dim: ColorRect = $UI/Root/InvestDim
@onready var invest_panel: PanelContainer = $UI/Root/InvestPanel
@onready var points_label: Label = $UI/Root/InvestPanel/IV/PointsLabel
@onready var str_label: Label = $UI/Root/InvestPanel/IV/StrRow/StrLabel
@onready var str_spend_btn: Button = $UI/Root/InvestPanel/IV/StrRow/StrButton
@onready var con_label: Label = $UI/Root/InvestPanel/IV/ConRow/ConLabel
@onready var con_spend_btn: Button = $UI/Root/InvestPanel/IV/ConRow/ConButton
@onready var invest_confirm_btn: Button = $UI/Root/InvestPanel/IV/ConfirmButton

var _em: Node
var _rested: bool = false
var _knight_anchor: Node2D


func _ready() -> void:
	_log("[CampScene] _ready()")

	get_viewport().size_changed.connect(_on_viewport_resized)

	_em = get_node_or_null("/root/EncounterManager")

	_populate_inv_placeholders()
	_populate_equipment_slots()

	var max_hp := _get_effective_max_hp()
	var healed_amount: int = 0
	if _em:
		var hp_now: int = _em.player_hp_carry if _em.player_hp_carry >= 0 else max_hp
		var heal: int = int(max_hp * CAMP_AUTO_HEAL_PERCENT)
		healed_amount = mini(heal, max_hp - hp_now)
		if healed_amount > 0:
			_em.player_hp_carry = hp_now + healed_amount

	_refresh_labels()

	heal_popup.visible = false
	if healed_amount > 0:
		heal_popup.text = "+%d HP" % healed_amount
		heal_popup.visible = true
		_fade_out_popup()

	var sprite_layer: Node2D = $Stage/SpriteLayer
	_knight_anchor = Node2D.new()
	sprite_layer.add_child(_knight_anchor)
	var sleeping_script: Script = load("res://scripts/ui/KnightSleepingSprite.gd") as Script
	if sleeping_script:
		_knight_anchor.add_child(sleeping_script.new())
	else:
		push_error("CampScene: KnightSleepingSprite.gd failed to load")

	_layout_stage()

	ready_btn.pressed.connect(_on_ready_pressed)
	ready_btn_min.pressed.connect(_on_ready_pressed)
	rest_btn.pressed.connect(_on_rest_pressed)
	hide_btn.pressed.connect(_on_hide_pressed)
	show_btn.pressed.connect(_on_show_pressed)
	invest_btn.pressed.connect(_open_invest_menu)
	invest_confirm_btn.pressed.connect(_close_invest_menu)
	str_spend_btn.pressed.connect(_on_spend_str)
	con_spend_btn.pressed.connect(_on_spend_con)
	invest_dim.gui_input.connect(_on_invest_dim_input)


func _on_viewport_resized() -> void:
	_layout_stage()


func _layout_stage() -> void:
	var size: Vector2 = get_viewport().get_visible_rect().size
	var scale_f: float = clampf(
		base_sprite_scale * minf(size.x, size.y) / design_ref_min_size,
		sprite_scale_min,
		sprite_scale_max
	)
	if _knight_anchor:
		_knight_anchor.position = Vector2(size.x * knight_x_fraction, size.y * knight_y_fraction)
		_knight_anchor.scale = Vector2(scale_f, scale_f)


func _populate_inv_placeholders() -> void:
	for s in INV_PLACEHOLDERS:
		var lbl := Label.new()
		lbl.text = "• %s  (placeholder)" % s
		lbl.add_theme_font_size_override("font_size", 13)
		inv_list.add_child(lbl)


func _populate_equipment_slots() -> void:
	for i in 8:
		var b := Button.new()
		b.text = "—"
		b.custom_minimum_size = Vector2(44, 44)
		b.disabled = true
		b.tooltip_text = "Equipment slot (placeholder)"
		equip_grid.add_child(b)


func _get_effective_max_hp() -> int:
	var base: int = 65
	if _em:
		base += _em.player_con * 5
	return base


func _refresh_labels() -> void:
	if not _em:
		encounter_label.text = "Next: —"
		line_hp.text = "Health: —"
		line_energy.text = "Energy: %d / %d (each battle)" % [COMBAT_MAX_ENERGY, COMBAT_MAX_ENERGY]
		line_level.text = "Level: —"
		line_str.text = "STR: —"
		line_con.text = "CON: —"
		invest_btn.text = "Invest Points (0)"
		invest_btn.disabled = true
		return

	var max_hp := _get_effective_max_hp()
	var hp_now: int = _em.player_hp_carry if _em.player_hp_carry >= 0 else max_hp
	encounter_label.text = "Next: %s" % _em.get_encounter_label()

	line_hp.text = "Health: %d / %d" % [hp_now, max_hp]
	line_energy.text = "Energy: %d / %d (each battle)" % [COMBAT_MAX_ENERGY, COMBAT_MAX_ENERGY]

	var xp_next: int = _em.xp_to_next_level()
	var xp_note: String = "%d XP to next" % xp_next if xp_next > 0 else "MAX"
	line_level.text = "Level: %d  (%s)  Gold: %d" % [_em.player_level, xp_note, _em.player_gold]

	line_str.text = "STR: %d  (+%d damage)" % [_em.player_power, _em.player_power * 2]
	line_con.text = "CON: %d  (+%d max HP)" % [_em.player_con, _em.player_con * 5]

	var pts: int = _em.unspent_points
	invest_btn.text = "Invest Points (%d)" % pts
	invest_btn.disabled = pts <= 0


func _on_hide_pressed() -> void:
	if invest_panel.visible:
		_close_invest_menu()
	main_chrome.visible = false
	bottom_full.visible = false
	bottom_minimal.visible = true


func _on_show_pressed() -> void:
	main_chrome.visible = true
	bottom_full.visible = true
	bottom_minimal.visible = false


func _open_invest_menu() -> void:
	if not _em or _em.unspent_points <= 0:
		return
	_refresh_invest_panel()
	invest_dim.visible = true
	invest_panel.visible = true


func _close_invest_menu() -> void:
	invest_dim.visible = false
	invest_panel.visible = false


func _on_invest_dim_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_close_invest_menu()


func _refresh_invest_panel() -> void:
	if not _em:
		return
	var pts: int = _em.unspent_points
	points_label.text = "Points: %d" % pts
	str_label.text = "STR %d  (+2 damage per point)" % _em.player_power
	con_label.text = "CON %d  (+5 max HP per point)" % _em.player_con
	str_spend_btn.disabled = pts <= 0
	con_spend_btn.disabled = pts <= 0


func _on_spend_str() -> void:
	if not _em or _em.unspent_points <= 0:
		return
	_em.unspent_points -= 1
	_em.player_power += 1
	_refresh_invest_panel()
	_refresh_labels()


func _on_spend_con() -> void:
	if not _em or _em.unspent_points <= 0:
		return
	_em.unspent_points -= 1
	_em.player_con += 1
	if _em.player_hp_carry >= 0:
		_em.player_hp_carry = mini(_em.player_hp_carry + 5, _get_effective_max_hp())
	_refresh_invest_panel()
	_refresh_labels()


func _fade_out_popup() -> void:
	await get_tree().create_timer(1.5).timeout
	var tween := create_tween()
	tween.tween_property(heal_popup, "modulate:a", 0.0, 0.8)
	await tween.finished
	heal_popup.visible = false
	heal_popup.modulate.a = 1.0


func _on_ready_pressed() -> void:
	var em: Node = get_node_or_null("/root/EncounterManager")
	if em:
		em.continue_after_camp()
	else:
		get_tree().change_scene_to_file("res://scenes/combat/CombatScene.tscn")


func _on_rest_pressed() -> void:
	if _rested:
		return
	_rested = true
	rest_btn.disabled = true
	rest_btn.text = "Rested"

	if _em:
		var max_hp := _get_effective_max_hp()
		var hp_now: int = _em.player_hp_carry
		var heal: int = int(max_hp * REST_HEAL_PERCENT)
		var actual: int = mini(heal, max_hp - hp_now)
		if actual > 0:
			_em.player_hp_carry = hp_now + actual
			_refresh_labels()
			heal_popup.text = "+%d HP" % actual
			heal_popup.modulate.a = 1.0
			heal_popup.visible = true
			_fade_out_popup()


func _log(msg: String) -> void:
	if DEBUG_SCENES:
		print(msg)
