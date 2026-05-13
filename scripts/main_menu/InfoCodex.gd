extends Node

const THEME_PATH := "res://resources/ui/game_theme.tres"
const MAIN_MENU_SCENE_PATH := "res://scenes/main_menu/MainMenu.tscn"

var _tab_selector: OptionButton
var _body: RichTextLabel

const TAB_CONTENT := {
	"How to Play": "Fight through encounters, manage stamina, and choose routes between battles. Camp appears between combats unless disabled by modifiers.",
	"Classes": "Knight: the base class used for normal run starts.",
	"Subclasses": "Commander is a Knight subclass unlocked through event outcomes inside a run.",
	"Events": "Route events can grant loot, checks, combat setups, or shop branches. Outcomes are driven by EventLibrary data.",
	"Camp": "Auto-heal on camp entry, optional rest, crafting, and gear management before the next route choice.",
	"Items & Loot": "Loot tables drive combat rewards and crafting materials. Equipment grants persistent in-run stat bonuses.",
	"Perks": "Perks are permanent upgrades purchased with Forsaken Coins from the out-of-run shop.",
	"Enemies": "Enemy templates are sourced from EnemyPool tiers and route-event overrides.",
}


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
	bg.color = Color(0.06, 0.06, 0.08, 1.0)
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

	var title := Label.new()
	title.text = "Info Codex"
	title.add_theme_font_size_override("font_size", 32)
	v.add_child(title)

	_tab_selector = OptionButton.new()
	for tab in TAB_CONTENT.keys():
		_tab_selector.add_item(tab)
	_tab_selector.item_selected.connect(func(_idx: int):
		_play_sfx("ui_hover", -7.0)
		_refresh_tab()
	)
	v.add_child(_tab_selector)

	_body = RichTextLabel.new()
	_body.bbcode_enabled = true
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(_body)

	var back := Button.new()
	back.text = "Back to Main Menu"
	back.custom_minimum_size = Vector2(220, 44)
	back.pressed.connect(_on_back_pressed)
	v.add_child(back)

	_refresh_tab()


func _refresh_tab() -> void:
	var tab_name := _tab_selector.get_item_text(_tab_selector.selected)
	var text: String = String(TAB_CONTENT.get(tab_name, ""))
	if tab_name == "Enemies":
		text += "\n\nKnown enemy pool entries include:\n"
		var sample := EnemyPool.get_pool_for_tier(0)
		for e in sample:
			text += "- %s\n" % String((e as Dictionary).get("name", "Enemy"))
	if tab_name == "Perks":
		text += "\n\nAvailable perks:\n"
		for boon in BoonRegistry.get_all():
			text += "- %s (◈%d)\n" % [String(boon.get("name", "")), int(boon.get("cost", 0))]
	_body.text = "[b]%s[/b]\n\n%s" % [tab_name, text]


func _on_back_pressed() -> void:
	_play_sfx("ui_decline", -3.0)
	if ResourceLoader.exists(MAIN_MENU_SCENE_PATH):
		get_tree().change_scene_to_file(MAIN_MENU_SCENE_PATH)


func _play_sfx(key: String, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	var sfx: Node = get_node_or_null("/root/SfxManager")
	if sfx and sfx.has_method("play_sfx"):
		sfx.call("play_sfx", key, volume_db, pitch)
