extends Node

const THEME_PATH := "res://resources/ui/game_theme.tres"
const PRE_RUN_SCENE_PATH := "res://scenes/main_menu/PreRunSetup.tscn"
const PERK_SHOP_SCENE_PATH := "res://scenes/boon_shop/BoonShop.tscn"
const INFO_CODEX_SCENE_PATH := "res://scenes/main_menu/InfoCodex.tscn"
const MAIN_MENU_BG_PATH := "res://resources/assets/background/Path_Of_The_Forsaken.png"

var _coin_label: Label


func _ready() -> void:
	var music: Node = get_node_or_null("/root/MusicManager")
	if music and music.has_method("play_bgm"):
		music.call("play_bgm", "menu_theme")
	var theme: Theme
	if ResourceLoader.exists(THEME_PATH):
		theme = load(THEME_PATH) as Theme

	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	if theme:
		root.theme = theme
	add_child(root)

	var bg_tex: Texture2D = load(MAIN_MENU_BG_PATH) as Texture2D if ResourceLoader.exists(MAIN_MENU_BG_PATH) else null
	if bg_tex:
		var bg_img := TextureRect.new()
		bg_img.set_anchors_preset(Control.PRESET_FULL_RECT)
		bg_img.texture = bg_tex
		bg_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg_img.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(bg_img)
	else:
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
	b.mouse_entered.connect(_play_hover_sfx)
	return b


func _refresh_coin_label() -> void:
	var meta: Node = get_node_or_null("/root/MetaProgression")
	var coins: int = int(meta.get("forsaken_coins")) if meta else 0
	_coin_label.text = "◈ %d" % coins


func _on_start_game_pressed() -> void:
	_play_confirm_sfx()
	if ResourceLoader.exists(PRE_RUN_SCENE_PATH):
		get_tree().change_scene_to_file(PRE_RUN_SCENE_PATH)


func _on_shop_pressed() -> void:
	_play_confirm_sfx()
	if ResourceLoader.exists(PERK_SHOP_SCENE_PATH):
		get_tree().change_scene_to_file(PERK_SHOP_SCENE_PATH)


func _on_info_pressed() -> void:
	_play_confirm_sfx()
	if ResourceLoader.exists(INFO_CODEX_SCENE_PATH):
		get_tree().change_scene_to_file(INFO_CODEX_SCENE_PATH)


func _on_quit_pressed() -> void:
	_play_decline_sfx()
	get_tree().quit()


func _play_hover_sfx() -> void:
	var sfx: Node = get_node_or_null("/root/SfxManager")
	if sfx and sfx.has_method("play_sfx"):
		sfx.call("play_sfx", "ui_hover", -6.0)


func _play_confirm_sfx() -> void:
	var sfx: Node = get_node_or_null("/root/SfxManager")
	if sfx and sfx.has_method("play_sfx"):
		sfx.call("play_sfx", "ui_confirm", -2.0)


func _play_decline_sfx() -> void:
	var sfx: Node = get_node_or_null("/root/SfxManager")
	if sfx and sfx.has_method("play_sfx"):
		sfx.call("play_sfx", "ui_decline", -2.0)
