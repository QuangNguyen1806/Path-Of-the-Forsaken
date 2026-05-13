extends Node

const THEME_PATH := "res://resources/ui/game_theme.tres"
const PRE_RUN_SCENE_PATH := "res://scenes/main_menu/PreRunSetup.tscn"
const PERK_SHOP_SCENE_PATH := "res://scenes/boon_shop/BoonShop.tscn"
const INFO_CODEX_SCENE_PATH := "res://scenes/main_menu/InfoCodex.tscn"

var _coin_label: Label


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
	bg.color = Color(0.05, 0.08, 0.06, 1.0)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)

	var top := HBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 16
	top.offset_right = -16
	top.offset_top = 16
	top.offset_bottom = 60
	root.add_child(top)

	var filler := Control.new()
	filler.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(filler)

	_coin_label = Label.new()
	_coin_label.add_theme_font_size_override("font_size", 20)
	top.add_child(_coin_label)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)

	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(420, 420)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 14)
	center.add_child(v)

	var title := Label.new()
	title.text = "PATH OF THE FORSAKEN"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	v.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "The road remembers."
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 20)
	subtitle.add_theme_color_override("font_color", Color(0.70, 0.88, 0.70))
	v.add_child(subtitle)

	v.add_child(_make_menu_button("Start Game", _on_start_game_pressed))
	v.add_child(_make_menu_button("Perk Shop", _on_shop_pressed))
	v.add_child(_make_menu_button("Info", _on_info_pressed))
	v.add_child(_make_menu_button("Quit", _on_quit_pressed))

	var meta: Node = get_node_or_null("/root/MetaProgression")
	if meta and meta.has_signal("meta_changed"):
		meta.connect("meta_changed", _refresh_coin_label)
	_refresh_coin_label()


func _make_menu_button(text_value: String, on_press: Callable) -> Button:
	var b := Button.new()
	b.text = text_value
	b.custom_minimum_size = Vector2(280, 54)
	b.add_theme_font_size_override("font_size", 24)
	b.pressed.connect(on_press)
	return b


func _refresh_coin_label() -> void:
	var meta: Node = get_node_or_null("/root/MetaProgression")
	var coins: int = int(meta.get("forsaken_coins")) if meta else 0
	_coin_label.text = "◈ %d" % coins


func _on_start_game_pressed() -> void:
	if ResourceLoader.exists(PRE_RUN_SCENE_PATH):
		get_tree().change_scene_to_file(PRE_RUN_SCENE_PATH)


func _on_shop_pressed() -> void:
	if ResourceLoader.exists(PERK_SHOP_SCENE_PATH):
		get_tree().change_scene_to_file(PERK_SHOP_SCENE_PATH)


func _on_info_pressed() -> void:
	if ResourceLoader.exists(INFO_CODEX_SCENE_PATH):
		get_tree().change_scene_to_file(INFO_CODEX_SCENE_PATH)


func _on_quit_pressed() -> void:
	get_tree().quit()
