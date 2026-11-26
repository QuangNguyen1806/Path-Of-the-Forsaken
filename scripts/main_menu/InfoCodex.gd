extends Node

const THEME_PATH := "res://resources/ui/game_theme.tres"
const MAIN_MENU_SCENE_PATH := "res://scenes/main_menu/MainMenu.tscn"

var _tab_selector: OptionButton
var _body: RichTextLabel

const TAB_CONTENT := {
	"How to Play": "A run is three acts of five stops. Each stop offers three route cards, then a fight, then camp. Boss stops offer only the boss. After the third boss, the Ashen Dragon blocks the gate. Win that fight to finish the campaign.\n\nIn combat, spend stamina on skills, block to cut incoming damage, and focus to recover. Equipment, STR, and CON carry between fights. Death ends the run and still pays Forsaken Coins.",
	"Classes": "Knight starts every run. Strike and Stab are available early. Double Trouble unlocks at level 3. Devastating Strike unlocks at level 5.\n\nCommander replaces those later skills with summons. The King of the Forest event in Act III can grant that path.",
	"Campaign": "Act I is the Wilds. Bandit crews, roadside bargains, and a forced bandit boss. Their soul crafts into one of three pieces.\n\nAct II is the haunted wood. The cursed ring, if you took it, comes due. The Haunted Sovereign waits at the end of the act.\n\nAct III is the last gate. The Strange Man, the Accord, and the people you spared or abandoned all show up again. The Ashen Dragon is the finale.",
	"Events": "Route cards are shops, risks, story beats, and straight fights. Skill checks use STR or CON. Flags such as the cursed ring, the exile, and the weeping knight change which later cards can appear. Boss cards never show up in a normal offer of three.",
	"Camp": "Camp heals a little on arrival. Spend stat points, craft, and equip gear, then choose the night: rest for more healing, scavenge for materials, or keep watch for gold and a sturdier next fight. Ironclad Oath skips camp.",
	"Items & Loot": "Fights drop gold, materials, and gear. Each mandatory boss also drops one soul. A soul crafts into exactly one item, and the three lines cover different slots: weapons, helmets, chest, leggings, boots, and accessories.",
	"Perks": "Perks are permanent upgrades purchased with Forsaken Coins from the out-of-run shop. Coins come from finished runs, win or loss, and scale with the modifiers you picked.",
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
