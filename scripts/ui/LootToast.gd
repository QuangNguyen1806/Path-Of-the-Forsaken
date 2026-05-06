extends CanvasLayer

## Short green loot summary when RunInventory gains items (combat drops, events, etc.).
const HOLD_SEC := 2.6
const FADE_SEC := 0.42

var _panel: PanelContainer
var _label: Label
var _fade_tween: Tween
var _panel_style: StyleBoxFlat


func _ready() -> void:
	layer = 75
	process_mode = Node.PROCESS_MODE_ALWAYS

	_panel = PanelContainer.new()
	_panel.visible = false
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.anchor_left = 0.0
	_panel.anchor_top = 1.0
	_panel.anchor_right = 0.0
	_panel.anchor_bottom = 1.0
	_panel.offset_left = 12.0
	_panel.offset_right = 400.0
	_panel.offset_top = -96.0
	_panel.offset_bottom = -14.0
	_panel_style = StyleBoxFlat.new()
	_panel_style.bg_color = Color(0.06, 0.12, 0.08, 0.94)
	_panel_style.set_corner_radius_all(8)
	_panel_style.set_border_width_all(1)
	_panel_style.border_color = Color(0.28, 0.72, 0.42, 0.95)
	_panel.add_theme_stylebox_override("panel", _panel_style)
	add_child(_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	_panel.add_child(margin)

	_label = Label.new()
	_label.custom_minimum_size = Vector2(320, 0)
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.add_theme_color_override("font_color", Color(0.62, 0.96, 0.74, 1.0))
	_label.add_theme_font_size_override("font_size", 15)
	margin.add_child(_label)

	var ri: Node = get_node_or_null("/root/RunInventory")
	if ri and ri.has_signal("loot_received"):
		ri.loot_received.connect(_on_loot_received)

	get_viewport().size_changed.connect(_on_viewport_resized)
	_on_viewport_resized()


func _on_viewport_resized() -> void:
	var w: float = get_viewport().get_visible_rect().size.x
	_panel.offset_right = mini(440.0, w * 0.52)


func _on_loot_received(summary: String) -> void:
	if String(summary).is_empty():
		return
	show_message(summary)


func show_message(
	summary: String,
	font_color: Color = Color(0.62, 0.96, 0.74, 1.0),
	bg_color: Color = Color(0.06, 0.12, 0.08, 0.94),
	border_color: Color = Color(0.28, 0.72, 0.42, 0.95)
) -> void:
	if String(summary).is_empty():
		return
	_panel_style.bg_color = bg_color
	_panel_style.border_color = border_color
	_label.add_theme_color_override("font_color", font_color)
	_label.text = String(summary)
	_panel.visible = true
	_panel.modulate = Color(1, 1, 1, 1)
	if _fade_tween != null:
		_fade_tween.kill()
	_fade_tween = create_tween()
	_fade_tween.tween_interval(HOLD_SEC)
	_fade_tween.tween_property(_panel, "modulate:a", 0.0, FADE_SEC)
	_fade_tween.tween_callback(func(): _panel.visible = false)
