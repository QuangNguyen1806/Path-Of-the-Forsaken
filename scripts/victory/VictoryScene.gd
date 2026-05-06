extends Node

const THEME_PATH := "res://resources/ui/game_theme.tres"


func _ready() -> void:
	var theme: Theme
	if ResourceLoader.exists(THEME_PATH):
		theme = load(THEME_PATH) as Theme

	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	if theme:
		root.theme = theme
	add_child(root)

	var bg := ColorRect.new()
	bg.color = Color(0.06, 0.065, 0.075, 1.0)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(620, 300)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.105, 0.12, 0.96)
	style.set_border_width_all(1)
	style.border_color = Color(0.35, 0.32, 0.22, 1.0)
	style.set_corner_radius_all(8)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 22
	style.content_margin_bottom = 22
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	panel.add_child(v)

	var title := Label.new()
	title.text = "Victory"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color(0.96, 0.9, 0.62, 1.0))
	v.add_child(title)

	var body := Label.new()
	body.text = "The Forsaken Lord falls. The road is quiet at last.\n\nFor now, your run is complete."
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_size_override("font_size", 18)
	body.add_theme_color_override("font_color", Color(0.9, 0.88, 0.84, 1.0))
	v.add_child(body)

	var restart := Button.new()
	restart.text = "Begin again"
	restart.custom_minimum_size = Vector2(0, 46)
	restart.pressed.connect(_on_restart_pressed)
	v.add_child(restart)


func _on_restart_pressed() -> void:
	var em: Node = get_node_or_null("/root/EncounterManager")
	if em and em.has_method("start_run"):
		em.call("start_run")
