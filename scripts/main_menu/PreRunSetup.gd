extends Node

const THEME_PATH := "res://resources/ui/game_theme.tres"
const MAIN_MENU_SCENE_PATH := "res://scenes/main_menu/MainMenu.tscn"

var _class_picker: OptionButton
var _challenge_box: VBoxContainer
var _ease_box: VBoxContainer
var _preview_label: Label
var _selected_mods: Array[String] = []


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

	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.07, 0.08, 1.0)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	root.add_child(margin)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	margin.add_child(v)

	var title := Label.new()
	title.text = "Pre-Run Setup"
	title.add_theme_font_size_override("font_size", 34)
	v.add_child(title)

	var class_row := HBoxContainer.new()
	class_row.add_theme_constant_override("separation", 8)
	v.add_child(class_row)
	var class_label := Label.new()
	class_label.text = "Class:"
	class_label.custom_minimum_size = Vector2(120, 0)
	class_row.add_child(class_label)
	_class_picker = OptionButton.new()
	_class_picker.custom_minimum_size = Vector2(220, 36)
	_class_picker.item_selected.connect(func(_idx: int): _play_sfx("ui_hover", -7.0))
	class_row.add_child(_class_picker)
	_populate_classes()

	var mods := HBoxContainer.new()
	mods.add_theme_constant_override("separation", 24)
	mods.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(mods)

	_challenge_box = VBoxContainer.new()
	_challenge_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mods.add_child(_challenge_box)
	var challenge_title := Label.new()
	challenge_title.text = "Challenge Modifiers"
	challenge_title.add_theme_font_size_override("font_size", 22)
	_challenge_box.add_child(challenge_title)

	_ease_box = VBoxContainer.new()
	_ease_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mods.add_child(_ease_box)
	var ease_title := Label.new()
	ease_title.text = "Ease Modifiers"
	ease_title.add_theme_font_size_override("font_size", 22)
	_ease_box.add_child(ease_title)

	_build_modifiers()

	_preview_label = Label.new()
	_preview_label.add_theme_font_size_override("font_size", 18)
	v.add_child(_preview_label)
	_refresh_preview()

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	v.add_child(buttons)

	var back := Button.new()
	back.text = "Back"
	back.custom_minimum_size = Vector2(180, 44)
	back.pressed.connect(_on_back_pressed)
	buttons.add_child(back)

	var start := Button.new()
	start.text = "Confirm & Begin"
	start.custom_minimum_size = Vector2(240, 44)
	start.pressed.connect(_on_start_pressed)
	buttons.add_child(start)


func _populate_classes() -> void:
	_class_picker.clear()
	_class_picker.add_item("Knight")


func _build_modifiers() -> void:
	var run_cfg: Node = get_node_or_null("/root/RunConfig")
	if run_cfg == null:
		return
	for d in run_cfg.call("get_challenge_modifiers"):
		_challenge_box.add_child(_make_mod_row(d))
	for d2 in run_cfg.call("get_ease_modifiers"):
		_ease_box.add_child(_make_mod_row(d2))


func _make_mod_row(d: Dictionary) -> Control:
	var wrap := VBoxContainer.new()
	wrap.add_theme_constant_override("separation", 2)

	var c := CheckBox.new()
	var name: String = String(d.get("name", d.get("id", "")))
	var desc: String = String(d.get("description", ""))
	var pct: float = float(d.get("coin_mult", 0.0)) * 100.0
	var sign := "+" if pct >= 0.0 else ""
	c.text = "%s (%s%d%%)" % [name, sign, int(round(pct))]
	c.set_meta("mod_id", String(d.get("id", "")))
	c.toggled.connect(_on_mod_toggled.bind(c))
	wrap.add_child(c)

	var details := Label.new()
	details.text = "  %s" % desc
	details.add_theme_font_size_override("font_size", 12)
	details.add_theme_color_override("font_color", Color(0.72, 0.72, 0.72))
	wrap.add_child(details)
	return wrap


func _on_mod_toggled(enabled: bool, box: CheckBox) -> void:
	_play_sfx("ui_confirm" if enabled else "ui_decline", -6.0)
	var mod_id: String = String(box.get_meta("mod_id", ""))
	if mod_id.is_empty():
		return
	if enabled:
		if not mod_id in _selected_mods:
			_selected_mods.append(mod_id)
	else:
		_selected_mods.erase(mod_id)
	_refresh_preview()


func _refresh_preview() -> void:
	var run_cfg: Node = get_node_or_null("/root/RunConfig")
	if run_cfg == null:
		return
	run_cfg.call("set_selected_modifiers", _selected_mods)
	var preview: Dictionary = run_cfg.call("get_coin_percent_preview")
	var challenge_pct: int = int(round(float(preview.get("challenge", 0.0)) * 100.0))
	var ease_pct: int = int(round(float(preview.get("ease", 0.0)) * 100.0))
	var estimate: int = int(round(100.0 * float(run_cfg.call("get_coin_multiplier"))))
	_preview_label.text = "Base coins: 100 | Challenge bonus: +%d%% | Ease penalty: %d%% | Estimated: %d"
	_preview_label.text = _preview_label.text % [challenge_pct, ease_pct, estimate]


func _on_back_pressed() -> void:
	_play_sfx("ui_decline", -3.0)
	if ResourceLoader.exists(MAIN_MENU_SCENE_PATH):
		get_tree().change_scene_to_file(MAIN_MENU_SCENE_PATH)


func _on_start_pressed() -> void:
	_play_sfx("ui_confirm", -2.0)
	var run_cfg: Node = get_node_or_null("/root/RunConfig")
	if run_cfg:
		run_cfg.call("set_selected_class", _class_picker.get_item_text(_class_picker.selected))
		run_cfg.call("set_selected_modifiers", _selected_mods)
	var em: Node = get_node_or_null("/root/EncounterManager")
	if em and em.has_method("start_run"):
		em.start_run()


func _play_sfx(key: String, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	var sfx: Node = get_node_or_null("/root/SfxManager")
	if sfx and sfx.has_method("play_sfx"):
		sfx.call("play_sfx", key, volume_db, pitch)
