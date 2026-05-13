extends Node

const THEME_PATH := "res://resources/ui/game_theme.tres"
const MAIN_MENU_SCENE_PATH := "res://scenes/main_menu/MainMenu.tscn"
const PRE_RUN_SCENE_PATH := "res://scenes/main_menu/PreRunSetup.tscn"


func _ready() -> void:
	var music: Node = get_node_or_null("/root/MusicManager")
	if music and music.has_method("play_bgm"):
		music.call("play_bgm", "death_theme")
	var theme: Theme
	if ResourceLoader.exists(THEME_PATH):
		theme = load(THEME_PATH) as Theme

	var run_stats: Node = get_node_or_null("/root/RunStats")
	var recap: Dictionary = run_stats.get_recap_dict() if run_stats and run_stats.has_method("get_recap_dict") else {}
	var coins_earned: int = run_stats.finalize_coin_payout(false) if run_stats and run_stats.has_method("finalize_coin_payout") else 0
	var em: Node = get_node_or_null("/root/EncounterManager")
	var active_flags: Array = em.get_public_flags() if em and em.has_method("get_public_flags") else []
	var meta: Node = get_node_or_null("/root/MetaProgression")
	if meta and meta.has_method("capture_run_echoes"):
		meta.call("capture_run_echoes", active_flags)

	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	if theme:
		root.theme = theme
	add_child(root)

	var bg := ColorRect.new()
	bg.color = Color(0.04, 0.045, 0.055, 1.0)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(700, 420)
	center.add_child(panel)

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.105, 0.12, 0.96)
	style.set_border_width_all(1)
	style.border_color = Color(0.35, 0.12, 0.12, 1.0)
	style.set_corner_radius_all(8)
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 20
	style.content_margin_bottom = 20
	panel.add_theme_stylebox_override("panel", style)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	panel.add_child(v)

	var title := Label.new()
	title.text = "YOU HAVE FALLEN"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color", Color(0.9, 0.2, 0.2))
	v.add_child(title)

	var sub := Label.new()
	sub.text = "The forsaken path claims another soul."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 18)
	sub.add_theme_color_override("font_color", Color(0.82, 0.78, 0.70))
	v.add_child(sub)

	var stats := Label.new()
	stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stats.add_theme_font_size_override("font_size", 18)
	stats.text = "Run identity: %s\nDamage dealt: %d\nHealed: %d\nFurthest: Act %d, Stage %d\nEnemies slain: %d\nLore shards: %d\nNotable flags: %s\nIn-run gold earned: %d\nForsaken coins earned: %d"
	stats.text = stats.text % [
		String(recap.get("run_title", "Nameless Wanderer")),
		int(recap.get("total_damage_dealt", 0)),
		int(recap.get("total_hp_healed", 0)),
		int(recap.get("furthest_act", 1)),
		int(recap.get("furthest_stage", 1)),
		int(recap.get("enemies_killed", 0)),
		int(recap.get("lore_shards_collected", 0)),
		", ".join(active_flags),
		int(recap.get("ingame_gold_earned", 0)),
		coins_earned,
	]
	v.add_child(stats)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	v.add_child(row)

	var menu_btn := Button.new()
	menu_btn.text = "Main Menu"
	menu_btn.custom_minimum_size = Vector2(180, 48)
	menu_btn.pressed.connect(_on_main_menu_pressed)
	row.add_child(menu_btn)

	var retry_btn := Button.new()
	retry_btn.text = "Try Again"
	retry_btn.custom_minimum_size = Vector2(180, 48)
	retry_btn.pressed.connect(_on_try_again_pressed)
	row.add_child(retry_btn)


func _on_main_menu_pressed() -> void:
	if ResourceLoader.exists(MAIN_MENU_SCENE_PATH):
		get_tree().change_scene_to_file(MAIN_MENU_SCENE_PATH)


func _on_try_again_pressed() -> void:
	if ResourceLoader.exists(PRE_RUN_SCENE_PATH):
		get_tree().change_scene_to_file(PRE_RUN_SCENE_PATH)
		return
	var em: Node = get_node_or_null("/root/EncounterManager")
	if em and em.has_method("start_run"):
		em.call("start_run")
