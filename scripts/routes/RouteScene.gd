extends Node

const THEME_PATH := "res://resources/ui/game_theme.tres"

## Card panel colors (left → right), similar to reference layout.
const CARD_BG_COLORS: Array[Color] = [
	Color(0.32, 0.38, 0.48, 1.0),
	Color(0.38, 0.18, 0.20, 1.0),
	Color(0.42, 0.48, 0.30, 1.0),
]

@onready var _em: Node = get_node_or_null("/root/EncounterManager")


func _ready() -> void:
	var music: Node = get_node_or_null("/root/MusicManager")
	if music and music.has_method("play_bgm"):
		music.call("play_bgm", "route_theme")
	EventDebug.log("RouteScene", "_ready (Where To Next?)")
	if _em == null:
		push_error("RouteScene: EncounterManager missing")
		get_tree().change_scene_to_file("res://scenes/combat/CombatScene.tscn")
		return
	var t: Theme
	if ResourceLoader.exists(THEME_PATH):
		t = load(THEME_PATH) as Theme
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	if t:
		root.theme = t
	var bg := ColorRect.new()
	bg.color = Color(0.14, 0.14, 0.15, 1.0)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 28)
	root.add_child(margin)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 16)
	margin.add_child(outer)
	# Top row: title center-ish + Forest label top-right
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	outer.add_child(top)
	var spacer_l := Control.new()
	spacer_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer_l)
	var title_box := VBoxContainer.new()
	title_box.add_theme_constant_override("separation", 6)
	top.add_child(title_box)
	var title := Label.new()
	title.text = "Where To Next?  (%s)" % _em.get_act_progress_label()
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color(0.92, 0.9, 0.86))
	title_box.add_child(title)
	var build_hint := Label.new()
	build_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	build_hint.add_theme_font_size_override("font_size", 13)
	build_hint.add_theme_color_override("font_color", Color(0.73, 0.84, 0.73))
	build_hint.text = _em.get_build_identity_banner() if _em and _em.has_method("get_build_identity_banner") else ""
	if build_hint.text.is_empty():
		build_hint.visible = false
	title_box.add_child(build_hint)
	var spacer_r := Control.new()
	spacer_r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer_r)
	var corner_forest := Label.new()
	corner_forest.text = _em.get_forest_corner_label()
	corner_forest.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	corner_forest.add_theme_font_size_override("font_size", 15)
	corner_forest.add_theme_color_override("font_color", Color(0.9, 0.88, 0.82))
	corner_forest.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	corner_forest.offset_left = -260.0
	corner_forest.offset_top = 12.0
	corner_forest.offset_right = -16.0
	corner_forest.offset_bottom = 36.0
	root.add_child(corner_forest)
	# Cards row
	var card_row := HBoxContainer.new()
	card_row.alignment = BoxContainer.ALIGNMENT_CENTER
	card_row.add_theme_constant_override("separation", 18)
	card_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(card_row)
	var offer: Array[Dictionary] = _em.sample_route_offer()
	var card_summary: Array = []
	for e in offer:
		card_summary.append({"id": e.get("event_id", ""), "title": e.get("title", "")})
	EventDebug.log("RouteScene", "sample_route_offer returned (summary)", card_summary)
	var offered_ids: Array[String] = []
	for ent in offer:
		offered_ids.append(String(ent.get("event_id", "")))
	for i in range(offer.size()):
		var ent: Dictionary = offer[i] as Dictionary
		var eid: String = String(ent.get("event_id", ""))
		var card := _make_route_card(ent, i)
		var hit := Button.new()
		hit.flat = true
		hit.focus_mode = Control.FOCUS_NONE
		hit.set_anchors_preset(Control.PRESET_FULL_RECT)
		hit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		hit.self_modulate = Color(1, 1, 1, 0.02)
		hit.pressed.connect(_on_card_chosen.bind(offered_ids, eid))
		card.add_child(hit)
		card_row.add_child(card)
	if offer.is_empty():
		EventDebug.log("RouteScene", "offer empty → finish_event_to_combat(forest_default) after delay")
		var w := Label.new()
		w.text = "The forest is empty — falling back to combat."
		outer.add_child(w)
		await get_tree().create_timer(0.4).timeout
		_em.finish_event_to_combat("forest_default")
		return
	var timer_lbl := Label.new()
	timer_lbl.text = "—"
	timer_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	timer_lbl.add_theme_font_size_override("font_size", 13)
	timer_lbl.add_theme_color_override("font_color", Color(0.55, 0.55, 0.58))
	outer.add_child(timer_lbl)


func _make_route_card(entry: Dictionary, card_index: int) -> Control:
	var run_cfg: Node = get_node_or_null("/root/RunConfig")
	var guided_path_enabled: bool = run_cfg and run_cfg.has_method("has_modifier") and bool(run_cfg.call("has_modifier", "guided_path"))
	var wrap := Control.new()
	wrap.custom_minimum_size = Vector2(268, 440)
	wrap.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	var style := StyleBoxFlat.new()
	var cidx: int = card_index % CARD_BG_COLORS.size()
	style.bg_color = CARD_BG_COLORS[cidx]
	style.border_color = Color(0.08, 0.08, 0.09, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	panel.add_theme_stylebox_override("panel", style)
	wrap.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	panel.add_child(v)
	var title0 := Label.new()
	title0.text = String(entry.get("title", "?"))
	title0.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title0.add_theme_font_size_override("font_size", 20)
	title0.add_theme_color_override("font_color", Color(0.96, 0.95, 0.92))
	v.add_child(title0)
	var tag := Label.new()
	var category: String = String(entry.get("category", "story"))
	tag.text = "%s - %s" % [category.capitalize(), _risk_blurb_for_category(category)]
	tag.add_theme_font_size_override("font_size", 12)
	tag.add_theme_color_override("font_color", Color(0.82, 0.86, 0.9))
	v.add_child(tag)
	var checks := EventLibrary.get_event_checks(String(entry.get("event_id", "")))
	var met: PackedStringArray = []
	var all_checks: PackedStringArray = []
	for c in checks:
		var check_kind: String = String((c as Dictionary).get("check", ""))
		var threshold: int = int((c as Dictionary).get("threshold", 0))
		all_checks.append("%s %d" % [check_kind, threshold])
		if _player_meets_check(check_kind, threshold):
			met.append("%s %d ready" % [check_kind, threshold])
	if guided_path_enabled and not all_checks.is_empty():
		var check_lbl := Label.new()
		check_lbl.text = "Checks: %s" % ", ".join(all_checks)
		check_lbl.add_theme_font_size_override("font_size", 11)
		check_lbl.add_theme_color_override("font_color", Color(0.86, 0.86, 0.66))
		v.add_child(check_lbl)
	elif not met.is_empty():
		var check_lbl := Label.new()
		check_lbl.text = "Checks: %s" % ", ".join(met)
		check_lbl.add_theme_font_size_override("font_size", 11)
		check_lbl.add_theme_color_override("font_color", Color(0.68, 0.9, 0.66))
		v.add_child(check_lbl)
	var preview_panel := PanelContainer.new()
	preview_panel.custom_minimum_size = Vector2(0, 148)
	preview_panel.clip_contents = true
	var preview_style := StyleBoxFlat.new()
	preview_style.bg_color = Color(0.08, 0.09, 0.11, 0.92)
	preview_style.set_corner_radius_all(4)
	preview_panel.add_theme_stylebox_override("panel", preview_style)
	var preview_path: String = String(entry.get("preview", ""))
	var preview_texture := _load_png_texture(preview_path)
	if preview_texture != null:
		var preview := TextureRect.new()
		preview.custom_minimum_size = Vector2(0, 148)
		preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		preview.size_flags_vertical = Control.SIZE_EXPAND_FILL
		preview.texture = preview_texture
		preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
		preview_panel.add_child(preview)
	else:
		var preview_lbl := Label.new()
		preview_lbl.text = "Preview\nUnavailable"
		preview_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		preview_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		preview_lbl.add_theme_font_size_override("font_size", 15)
		preview_lbl.add_theme_color_override("font_color", Color(0.65, 0.68, 0.72))
		preview_panel.add_child(preview_lbl)
	v.add_child(preview_panel)
	var blurb := Label.new()
	var blurb_text: String = String(entry.get("blurb", "")).strip_edges()
	if blurb_text.is_empty():
		# Safety fallback so cards never show a generic repeated sentence.
		blurb_text = "A unique event tied to %s." % String(entry.get("title", "this path"))
	blurb.text = blurb_text
	blurb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	blurb.add_theme_font_size_override("font_size", 14)
	blurb.add_theme_color_override("font_color", Color(0.88, 0.86, 0.82))
	blurb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(blurb)
	return wrap


func _load_png_texture(path: String) -> Texture2D:
	if path.is_empty():
		return null
	var img := Image.new()
	var err := img.load(ProjectSettings.globalize_path(path))
	if err == OK:
		return ImageTexture.create_from_image(img)
	return load(path) as Texture2D


func _on_card_chosen(offered_ids: Array, picked: String) -> void:
	var _em: Node = get_node_or_null("/root/EncounterManager")
	if _em == null:
		return
	var sfx: Node = get_node_or_null("/root/SfxManager")
	if sfx and sfx.has_method("play_sfx"):
		sfx.call("play_sfx", "ui_confirm", -3.0)
	EventDebug.log("RouteScene", "card pressed", {"picked_event_id": picked, "offered": offered_ids})
	var oa: Array[String] = []
	for s in offered_ids:
		oa.append(String(s))
	_em.commit_route_selection(oa, picked)
	_em.go_to_event_scene()


func _risk_blurb_for_category(category: String) -> String:
	match category:
		"shop":
			return "low risk"
		"scavenge":
			return "medium risk"
		"risk":
			return "high variance"
		"rest":
			return "recovery tradeoff"
		"boss":
			return "mandatory challenge"
		_:
			return "unknown risk"




func _player_meets_check(kind: String, threshold: int) -> bool:
	if _em == null:
		return false
	match kind:
		"STR":
			return int(_em.player_power) >= threshold
		"CON":
			return int(_em.player_con) >= threshold
		_:
			return false
