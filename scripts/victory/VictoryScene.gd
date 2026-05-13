extends Node

const THEME_PATH := "res://resources/ui/game_theme.tres"
const MAIN_MENU_SCENE_PATH := "res://scenes/main_menu/MainMenu.tscn"
const PRE_RUN_SCENE_PATH := "res://scenes/main_menu/PreRunSetup.tscn"


func _ready() -> void:
	var music: Node = get_node_or_null("/root/MusicManager")
	if music and music.has_method("play_bgm"):
		music.call("play_bgm", "victory_theme")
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
	var run_stats: Node = get_node_or_null("/root/RunStats")
	var coins_earned: int = run_stats.finalize_coin_payout(true) if run_stats and run_stats.has_method("finalize_coin_payout") else 0
	var recap: Dictionary = run_stats.get_recap_dict() if run_stats and run_stats.has_method("get_recap_dict") else {}
	var em: Node = get_node_or_null("/root/EncounterManager")
	var flags: Array = em.get_public_flags() if em and em.has_method("get_public_flags") else []
	var meta: Node = get_node_or_null("/root/MetaProgression")
	if meta and meta.has_method("capture_run_echoes"):
		meta.call("capture_run_echoes", flags)
	body.text = "The Ashen Dragon falls. The final gate is broken.\n\nRun identity: %s\nDamage dealt: %d\nEnemies defeated: %d\nLore shards: %d\nNotable flags: %s\nForsaken Coins earned: %d"
	body.text = body.text % [
		String(recap.get("run_title", "Nameless Wanderer")),
		int(recap.get("total_damage_dealt", 0)),
		int(recap.get("enemies_killed", 0)),
		int(recap.get("lore_shards_collected", 0)),
		", ".join(flags),
		coins_earned
	]
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_size_override("font_size", 18)
	body.add_theme_color_override("font_color", Color(0.9, 0.88, 0.84, 1.0))
	v.add_child(body)

	var restart := Button.new()
	restart.text = "Try Again"
	restart.custom_minimum_size = Vector2(0, 46)
	restart.pressed.connect(_on_restart_pressed)
	v.add_child(restart)

	var main_menu := Button.new()
	main_menu.text = "Main Menu"
	main_menu.custom_minimum_size = Vector2(0, 46)
	main_menu.pressed.connect(_on_main_menu_pressed)
	v.add_child(main_menu)


func _on_restart_pressed() -> void:
	var run_cfg: Node = get_node_or_null("/root/RunConfig")
	if run_cfg and run_cfg.has_method("reset_for_new_run"):
		run_cfg.call("reset_for_new_run")
	if ResourceLoader.exists(PRE_RUN_SCENE_PATH):
		get_tree().change_scene_to_file(PRE_RUN_SCENE_PATH)
		return
	var em: Node = get_node_or_null("/root/EncounterManager")
	if em and em.has_method("start_run"):
		em.call("start_run")


func _on_main_menu_pressed() -> void:
	if ResourceLoader.exists(MAIN_MENU_SCENE_PATH):
		get_tree().change_scene_to_file(MAIN_MENU_SCENE_PATH)
