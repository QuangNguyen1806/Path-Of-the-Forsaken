extends Node

const THEME_PATH := "res://resources/ui/game_theme.tres"
const MAIN_MENU_SCENE_PATH := "res://scenes/main_menu/MainMenu.tscn"
const PERK_SHOP_BG_PATH := "res://resources/assets/background/perk_shop.png"

var _coin_label: Label
var _list: VBoxContainer
var _category_tabs: OptionButton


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

	var bg_tex: Texture2D = load(PERK_SHOP_BG_PATH) as Texture2D if ResourceLoader.exists(PERK_SHOP_BG_PATH) else null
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
		bg.color = Color(0.06, 0.07, 0.09, 1.0)
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		root.add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	root.add_child(margin)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	margin.add_child(v)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	v.add_child(top)

	var title := Label.new()
	title.text = "Perk Shop"
	title.add_theme_font_size_override("font_size", 32)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)

	_coin_label = Label.new()
	_coin_label.add_theme_font_size_override("font_size", 22)
	top.add_child(_coin_label)

	var filter_row := HBoxContainer.new()
	filter_row.add_theme_constant_override("separation", 8)
	v.add_child(filter_row)
	var filter_label := Label.new()
	filter_label.text = "Category:"
	filter_row.add_child(filter_label)
	_category_tabs = OptionButton.new()
	_category_tabs.add_item("All")
	_category_tabs.add_item("Combat")
	_category_tabs.add_item("Survival")
	_category_tabs.add_item("Meta")
	_category_tabs.item_selected.connect(func(_idx: int):
		_play_sfx("ui_hover", -7.0)
		_refresh_list()
	)
	filter_row.add_child(_category_tabs)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(scroll)

	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 8)
	scroll.add_child(_list)

	var back := Button.new()
	back.text = "Back to Main Menu"
	back.custom_minimum_size = Vector2(220, 44)
	back.pressed.connect(_on_back_pressed)
	v.add_child(back)

	var meta: Node = get_node_or_null("/root/MetaProgression")
	if meta and meta.has_signal("meta_changed"):
		meta.connect("meta_changed", _refresh_list)
	_refresh_list()


func _refresh_list() -> void:
	_refresh_coin_label()
	for child in _list.get_children():
		child.queue_free()

	var selected_category := _category_tabs.get_item_text(_category_tabs.selected)
	for boon in BoonRegistry.get_all():
		var category: String = String(boon.get("category", ""))
		if selected_category != "All" and category != selected_category:
			continue
		_list.add_child(_build_boon_row(boon))


func _refresh_coin_label() -> void:
	var meta: Node = get_node_or_null("/root/MetaProgression")
	var coins: int = int(meta.get("forsaken_coins")) if meta else 0
	_coin_label.text = "◈ %d" % coins


func _build_boon_row(boon: Dictionary) -> Control:
	var meta: Node = get_node_or_null("/root/MetaProgression")
	var boon_id: String = String(boon.get("id", ""))
	var owned: bool = meta and meta.has_method("has_boon") and bool(meta.call("has_boon", boon_id))
	var cost: int = int(boon.get("cost", 0))
	var affordable: bool = meta and int(meta.get("forsaken_coins")) >= cost

	var panel := PanelContainer.new()
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	panel.add_child(row)

	var text_col := VBoxContainer.new()
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text_col)

	var name := Label.new()
	name.text = "%s  ◈%d" % [String(boon.get("name", boon_id)), cost]
	name.add_theme_font_size_override("font_size", 18)
	text_col.add_child(name)

	var desc := Label.new()
	desc.text = String(boon.get("description", ""))
	desc.add_theme_font_size_override("font_size", 14)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_col.add_child(desc)

	var buy := Button.new()
	buy.custom_minimum_size = Vector2(120, 40)
	if owned:
		buy.text = "Owned ✓"
		buy.disabled = true
	else:
		buy.text = "Purchase"
		buy.disabled = not affordable
		buy.pressed.connect(_on_buy_pressed.bind(boon_id))
	row.add_child(buy)
	return panel


func _on_buy_pressed(boon_id: String) -> void:
	var meta: Node = get_node_or_null("/root/MetaProgression")
	if meta and meta.has_method("purchase_boon"):
		var before_coins: int = int(meta.get("forsaken_coins"))
		meta.call("purchase_boon", boon_id)
		var after_coins: int = int(meta.get("forsaken_coins"))
		_play_sfx("ui_buy_sell" if after_coins < before_coins else "ui_decline", -4.0)
	_refresh_list()


func _on_back_pressed() -> void:
	_play_sfx("ui_decline", -3.0)
	if ResourceLoader.exists(MAIN_MENU_SCENE_PATH):
		get_tree().change_scene_to_file(MAIN_MENU_SCENE_PATH)


func _play_sfx(key: String, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	var sfx: Node = get_node_or_null("/root/SfxManager")
	if sfx and sfx.has_method("play_sfx"):
		sfx.call("play_sfx", key, volume_db, pitch)
