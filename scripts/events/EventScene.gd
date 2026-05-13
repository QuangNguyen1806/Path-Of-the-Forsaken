extends Node

const THEME_PATH := "res://resources/ui/game_theme.tres"
const LEFT_SPLIT_FRAC := 0.42

var _em: Node
var _root: Control
var _split: HSplitContainer
var _hero_texture: TextureRect
var _title: Label
var _body_scroll: ScrollContainer
var _body_label: Label
var _choices: VBoxContainer
var _banner: Label


func _ready() -> void:
	var music: Node = get_node_or_null("/root/MusicManager")
	if music and music.has_method("play_bgm"):
		music.call("play_bgm", "event_theme")
	_em = get_node_or_null("/root/EncounterManager")
	if _em == null:
		get_tree().change_scene_to_file("res://scenes/combat/CombatScene.tscn")
		return
	EventDebug.log(
		"EventScene",
		"_ready",
		{"active_event_id": _em.active_event_id, "active_event_step_id": _em.active_event_step_id, "encounter": _em.current_encounter, "label": _em.get_encounter_label()}
	)
	var t: Theme
	if ResourceLoader.exists(THEME_PATH):
		t = load(THEME_PATH) as Theme
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	if t:
		_root.theme = t

	var bg := ColorRect.new()
	bg.color = Color(0.09, 0.09, 0.1, 1.0)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(bg)

	var outer := MarginContainer.new()
	outer.set_anchors_preset(Control.PRESET_FULL_RECT)
	outer.add_theme_constant_override("margin_left", 16)
	outer.add_theme_constant_override("margin_right", 16)
	outer.add_theme_constant_override("margin_top", 14)
	outer.add_theme_constant_override("margin_bottom", 16)
	_root.add_child(outer)

	_split = HSplitContainer.new()
	_split.set_anchors_preset(Control.PRESET_FULL_RECT)
	_split.dragger_visibility = SplitContainer.DRAGGER_HIDDEN_COLLAPSED
	outer.add_child(_split)

	var left_wrap := MarginContainer.new()
	left_wrap.add_theme_constant_override("margin_right", 8)
	left_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_split.add_child(left_wrap)

	var left_panel := PanelContainer.new()
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var lp_style := StyleBoxFlat.new()
	lp_style.bg_color = Color(0.07, 0.075, 0.08, 1.0)
	lp_style.set_border_width_all(1)
	lp_style.border_color = Color(0.22, 0.24, 0.28, 1.0)
	lp_style.set_corner_radius_all(4)
	left_panel.add_theme_stylebox_override("panel", lp_style)
	left_wrap.add_child(left_panel)

	var aspect := AspectRatioContainer.new()
	aspect.ratio = 1.0
	aspect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	aspect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_panel.add_child(aspect)

	_hero_texture = TextureRect.new()
	_hero_texture.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hero_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hero_texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_hero_texture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	aspect.add_child(_hero_texture)

	var right := MarginContainer.new()
	right.add_theme_constant_override("margin_left", 8)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_stretch_ratio = 1.35
	_split.add_child(right)

	var right_col := VBoxContainer.new()
	right_col.add_theme_constant_override("separation", 12)
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(right_col)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 10)
	right_col.add_child(top_row)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_child(sp)
	var forest := Label.new()
	forest.text = _em.get_forest_corner_label()
	forest.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	forest.add_theme_font_size_override("font_size", 15)
	forest.add_theme_color_override("font_color", Color(0.88, 0.86, 0.82))
	top_row.add_child(forest)

	_title = Label.new()
	_title.add_theme_font_size_override("font_size", 26)
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title.add_theme_color_override("font_color", Color(0.96, 0.95, 0.92))
	right_col.add_child(_title)

	_body_scroll = ScrollContainer.new()
	_body_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_body_scroll.custom_minimum_size = Vector2(0, 120)
	right_col.add_child(_body_scroll)

	_body_label = Label.new()
	_body_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body_label.add_theme_font_size_override("font_size", 16)
	_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_label.add_theme_color_override("font_color", Color(0.9, 0.88, 0.84))
	_body_scroll.add_child(_body_label)

	_banner = Label.new()
	_banner.add_theme_color_override("font_color", Color(0.65, 0.88, 0.55))
	_banner.add_theme_font_size_override("font_size", 15)
	_banner.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_banner.visible = false
	right_col.add_child(_banner)

	_choices = VBoxContainer.new()
	_choices.add_theme_constant_override("separation", 8)
	_choices.size_flags_vertical = Control.SIZE_SHRINK_END
	right_col.add_child(_choices)

	get_viewport().size_changed.connect(_apply_split_offset)
	_apply_split_offset()
	_refresh_step()


func _apply_split_offset() -> void:
	if _split == null:
		return
	var w: float = get_viewport().get_visible_rect().size.x
	_split.split_offset = clampi(int(w * LEFT_SPLIT_FRAC), 280, maxi(320, int(w * 0.55)))


func _refresh_step() -> void:
	var eid: String = String(_em.active_event_id)
	var data: Dictionary = EventLibrary.get_event_data(eid)
	var sid: String = String(_em.active_event_step_id)
	var steps: Dictionary = data.get("steps", {})
	if not steps.has(sid):
		sid = String(data.get("start", "a"))
		_em.active_event_step_id = sid
	if not steps.has(sid):
		EventDebug.log("EventScene", "invalid step id — fallback combat", {"requested_step": sid, "available": steps.keys()})
		_em.finish_event_to_combat("forest_default")
		return
	var st: Dictionary = steps[sid]
	EventDebug.log(
		"EventScene",
		"show step",
		{
			"event_id": eid,
			"step_id": sid,
			"title": st.get("title", ""),
			"choice_count": (st.get("choices", []) as Array).size(),
		}
	)
	var img_path: String = String(st.get("image", ""))
	var step_texture := _load_png_texture(img_path)
	if step_texture == null:
		_hero_texture.texture = null
		_hero_texture.modulate = Color(0.15, 0.16, 0.18, 1.0)
	else:
		_hero_texture.texture = step_texture
		_hero_texture.modulate = Color.WHITE

	_title.text = String(st.get("title", "Event"))
	_body_label.text = String(st.get("body", ""))
	if _body_label.text.find("{echo_line}") >= 0:
		var meta: Node = get_node_or_null("/root/MetaProgression")
		var echo_line: String = meta.get_echo_line() if meta and meta.has_method("get_echo_line") else "A cracked marker mutters: \"The road remembers more than it admits.\""
		_body_label.text = _body_label.text.replace("{echo_line}", echo_line)
	var seen_count: int = int(_em.call("get_event_seen_count", eid)) if _em.has_method("get_event_seen_count") else 0
	if bool(_em.get("fast_mode_enabled")) and seen_count > 1 and _body_label.text.length() > 220:
		_body_label.text = _body_label.text.substr(0, 220) + "..."
	var vw: float = get_viewport().get_visible_rect().size.x
	_body_label.custom_minimum_size.x = maxi(260, int(vw * (1.0 - LEFT_SPLIT_FRAC) - 120))

	for c in _choices.get_children():
		c.queue_free()
	var chs: Array = st.get("choices", [])
	for ch in chs:
		var cdict: Dictionary = ch
		var req_flag: String = String(cdict.get("requires_flag", ""))
		if not req_flag.is_empty() and (not _em.has_method("has_flag") or not bool(_em.call("has_flag", req_flag))):
			continue
		var forbid_flag: String = String(cdict.get("requires_not_flag", ""))
		if not forbid_flag.is_empty() and _em.has_method("has_flag") and bool(_em.call("has_flag", forbid_flag)):
			continue
		var btn := Button.new()
		btn.text = String(cdict.get("label", "…"))
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.custom_minimum_size = Vector2(0, 44)
		btn.pressed.connect(_on_choice.bind(cdict))
		_choices.add_child(btn)
	_hide_banner()


func _hide_banner() -> void:
	_banner.visible = false
	_banner.text = ""


func _load_png_texture(path: String) -> Texture2D:
	if path.is_empty():
		return null
	var img := Image.new()
	var err := img.load(ProjectSettings.globalize_path(path))
	if err == OK:
		return ImageTexture.create_from_image(img)
	return load(path) as Texture2D


func _stat_value(kind: String) -> int:
	var s: int = int(_em.player_power)
	var co: int = int(_em.player_con)
	var meta: Node = get_node_or_null("/root/MetaProgression")
	if meta and meta.has_method("get_run_start_bonuses"):
		var boons: Dictionary = meta.get_run_start_bonuses()
		var bonus: int = int(boons.get("check_bonus_flat", 0))
		if bonus > 0 and String(_em.player_class) == "Knight":
			s += bonus
			co += bonus
	match kind:
		"STR":
			return s
		"CON":
			return co
		"MAX":
			return maxi(s, co)
		"SUM":
			return s + co
		_:
			return s


func _on_choice(choice: Dictionary) -> void:
	var sfx: Node = get_node_or_null("/root/SfxManager")
	if sfx and sfx.has_method("play_sfx"):
		sfx.call("play_sfx", "ui_confirm", -4.0)
	EventDebug.log("EventScene", "player choice (raw dict)", choice)
	_apply_choice_metadata(choice)
	if choice.has("counter_key"):
		var ckey: String = String(choice.get("counter_key", ""))
		var threshold: int = int(choice.get("counter_threshold", 1))
		var now: int = _em.get_counter(ckey) if _em.has_method("get_counter") else 0
		var next_step: String = String(choice.get("counter_below_next", "")) if now < threshold else String(choice.get("counter_at_least_next", ""))
		if not next_step.is_empty():
			_em.active_event_step_id = next_step
			_refresh_step()
			return
	if choice.has("roll_chance"):
		var chance: float = clampf(float(choice.get("roll_chance", 0.5)), 0.0, 1.0)
		var passed: bool = randf() < chance
		var next_key: String = "roll_pass_next" if passed else "roll_fail_next"
		var roll_next: String = String(choice.get(next_key, ""))
		if not roll_next.is_empty():
			_em.active_event_step_id = roll_next
			_refresh_step()
			return
	if choice.has("check"):
		var k: String = String(choice.get("check", "STR"))
		var th: int = int(choice.get("threshold", 0))
		var v: int = _stat_value(k)
		var pass_: bool = v >= th
		_em.note_seen_check(String(_em.active_event_id), k, th, pass_)
		var next_key: String = "pass_next" if pass_ else "fail_next"
		EventDebug.log(
			"EventScene",
			"skill check",
			{
				"check": k,
				"value": v,
				"threshold": th,
				"result": "PASS" if pass_ else "FAIL",
				"next_step": String(choice.get(next_key, "")),
			}
		)
		if pass_:
			_em.active_event_step_id = String(choice.get("pass_next", ""))
		else:
			_em.active_event_step_id = String(choice.get("fail_next", ""))
		_refresh_step()
		return
	if choice.has("next") and not String(choice.get("next", "")).is_empty():
		var nxt: String = String(choice["next"])
		EventDebug.log("EventScene", "branch next step", {"step_id": nxt})
		_em.active_event_step_id = nxt
		_refresh_step()
		return
	if not choice.has("outcome"):
		EventDebug.log("EventScene", "no outcome on choice → default forest_default combat")
		_em.finish_event_to_combat("forest_default")
		return
	var before_state: Dictionary = _capture_resource_state()
	var o: String = String(choice.get("outcome", ""))
	var ri: Node = get_node_or_null("/root/RunInventory")
	match o:
		"combat":
			var fk: String = String(choice.get("fight_key", "forest_default"))
			EventDebug.log("EventScene", "outcome: combat (finish_event_to_combat)", {"fight_key": fk})
			_em.finish_event_to_combat(fk)
		"shop":
			if _em.has_method("is_shop_disabled") and _em.is_shop_disabled():
				_show_banner("No Shop modifier is active.")
				_em.finish_event_to_combat(String(choice.get("post_shop_fight", "forest_default")))
				return
			var pre: String = String(choice.get("shop_preset", "mixed"))
			var listings: Array = EventLibrary.shop_listing_for_preset(pre)
			var post: String = String(choice.get("post_shop_fight", ""))
			var shop_title: String = String(choice.get("shop_title", "Shop"))
			var shop_bg: String = String(choice.get("shop_bg", "res://resources/assets/background/bg_shop.png"))
			EventDebug.log("EventScene", "outcome: shop", {"shop_preset": pre, "post_shop_fight": post, "listings": listings})
			_em.begin_event_shop(listings, post, shop_title, shop_bg)
		"loot":
			EventDebug.log("EventScene", "outcome: loot", choice)
			_apply_loot(choice)
			_emit_choice_delta_toast(before_state)
			_after_loot(choice, ri)
		"chest_loot":
			_grant_chest_loot(choice)
			_emit_choice_delta_toast(before_state)
		"full_heal":
			var mhp0: int = _em.get_effective_max_hp_for_run()
			var pre_hp_full: int = int(_em.player_hp_carry) if int(_em.player_hp_carry) >= 0 else mhp0
			_em.player_hp_carry = mhp0
			var rs0: Node = get_node_or_null("/root/RunStats")
			if rs0 and rs0.has_method("record_healed"):
				rs0.call("record_healed", maxi(0, mhp0 - pre_hp_full))
			EventDebug.log("EventScene", "outcome: full_heal", {"set_hp_carry_to": mhp0, "then_combat": choice.get("then_combat", "")})
			_emit_choice_delta_toast(before_state)
			_then_combat(choice)
		"matrix_blue":
			var mhp_blue: int = _em.get_effective_max_hp_for_run()
			var pre_hp_blue: int = int(_em.player_hp_carry) if int(_em.player_hp_carry) >= 0 else mhp_blue
			_em.player_hp_carry = mhp_blue
			var rs1: Node = get_node_or_null("/root/RunStats")
			if rs1 and rs1.has_method("record_healed"):
				rs1.call("record_healed", maxi(0, mhp_blue - pre_hp_blue))
			_em.unspent_points += 1
			_show_banner("You feel particularly refreshed.")
			_show_loot_toast("Full heal, +1 stat point")
			EventDebug.log("EventScene", "outcome: matrix_blue", {"set_hp_carry_to": mhp_blue, "unspent_points_now": _em.unspent_points})
			_emit_choice_delta_toast(before_state)
			_em.active_event_step_id = String(choice.get("next_step", "blue"))
			_refresh_step()
		"subclass_commander":
			_em.player_class = "Commander"
			_show_banner("Subclass changed: Commander")
			_show_loot_toast("Knight promoted to Commander")
			EventDebug.log("EventScene", "outcome: subclass_commander", {"player_class": _em.player_class})
			_emit_choice_delta_toast(before_state)
			_then_combat({"then_combat": ""})
		"subclass_fey":
			_em.unspent_points += 1
			var max_hp: int = _em.get_effective_max_hp_for_run()
			var hp_now: int = int(_em.player_hp_carry) if int(_em.player_hp_carry) >= 0 else max_hp
			var heal_amt: int = 8
			_em.player_hp_carry = mini(max_hp, hp_now + heal_amt)
			_show_banner("The pact sharpens your instincts (+1 point, +8 HP).")
			_show_loot_toast("+1 stat point, +8 HP")
			var rs_fey: Node = get_node_or_null("/root/RunStats")
			if rs_fey and rs_fey.has_method("record_healed"):
				rs_fey.call("record_healed", mini(heal_amt, max_hp - hp_now))
			_emit_choice_delta_toast(before_state)
			_then_combat({"then_combat": "forest_soft"})
		"sword_pull":
			_resolve_sword_pull()
			_emit_choice_delta_toast(before_state)
		"heal_carry":
			var mhp1: int = _em.get_effective_max_hp_for_run()
			var h: int = int(_em.player_hp_carry) if int(_em.player_hp_carry) >= 0 else mhp1
			var add: int = int(choice.get("amount", 0))
			_em.player_hp_carry = clampi(h + add, 1, mhp1)
			if add > 0:
				var rs2: Node = get_node_or_null("/root/RunStats")
				if rs2 and rs2.has_method("record_healed"):
					rs2.call("record_healed", add)
			var sign_text := "+%d HP (carry)" % add if add >= 0 else "%d HP (carry)" % add
			_show_banner(sign_text)
			EventDebug.log("EventScene", "outcome: heal_carry", {"add": add, "new_carry": int(_em.player_hp_carry), "max": mhp1})
			_emit_choice_delta_toast(before_state)
			_then_combat(choice)
		"add_xp":
			var xpa: int = int(choice.get("xp", 0))
			_em.add_xp(xpa)
			_show_banner("+%d XP" % xpa)
			EventDebug.log("EventScene", "outcome: add_xp", {"amount": xpa, "then_combat": choice.get("then_combat", "")})
			_emit_choice_delta_toast(before_state)
			_then_combat(choice)
		"lore_shard":
			var shard_id: String = String(choice.get("shard_id", ""))
			var lore_text: String = String(choice.get("lore_text", ""))
			var xp_gain: int = int(choice.get("xp", 0))
			if xp_gain > 0:
				_em.add_xp(xp_gain)
			var rs_lore: Node = get_node_or_null("/root/RunStats")
			if rs_lore and rs_lore.has_method("record_lore_shard"):
				rs_lore.call("record_lore_shard", shard_id, lore_text)
			_show_banner("Memory shard recorded.")
			_show_loot_toast("+Lore: %s" % shard_id)
			_emit_choice_delta_toast(before_state)
			if choice.has("next_step") and not String(choice.get("next_step", "")).is_empty():
				_em.active_event_step_id = String(choice.get("next_step", ""))
				_refresh_step()
				return
			_then_combat(choice)
		"add_points":
			_em.unspent_points += 1
			_show_banner("+1 unspent point")
			EventDebug.log("EventScene", "outcome: add_points", {"unspent_points_now": _em.unspent_points})
			_emit_choice_delta_toast(before_state)
			_then_combat(choice)
		"run_end":
			EventDebug.log("EventScene", "outcome: run_end (game over / restart flow)")
			_run_end_flow(String(choice.get("end_message", "Reality unravels. The road forgets you.")))
		"pay_gold":
			var cost: int = int(choice.get("cost", 0))
			if int(_em.player_gold) >= cost:
				_em.player_gold -= cost
				EventDebug.log("EventScene", "pay_gold: paid", {"cost": cost, "gold_left": _em.player_gold, "pass_next": choice.get("pass_next", "")})
				_em.active_event_step_id = String(choice.get("pass_next", ""))
			else:
				EventDebug.log("EventScene", "pay_gold: cannot afford", {"need": cost, "have": _em.player_gold, "fail_next": choice.get("fail_next", "")})
				_em.active_event_step_id = String(choice.get("fail_next", ""))
			_emit_choice_delta_toast(before_state)
			_refresh_step()
		"gold_gain":
			var ga: int = int(choice.get("amount", 0))
			_em.player_gold += ga
			var rs3: Node = get_node_or_null("/root/RunStats")
			if rs3 and rs3.has_method("record_gold_gain"):
				rs3.call("record_gold_gain", ga)
			_show_banner("+%d gold" % ga)
			EventDebug.log("EventScene", "outcome: gold_gain", {"amount": ga, "gold_now": _em.player_gold, "then_combat": choice.get("then_combat", "")})
			_emit_choice_delta_toast(before_state)
			_then_combat(choice)
		_:
			EventDebug.log("EventScene", "outcome: default (_) → forest_default combat", o)
			_em.finish_event_to_combat("forest_default")


func _show_banner(s: String) -> void:
	_banner.text = s
	_banner.visible = true


func _show_loot_toast(s: String) -> void:
	var toast: Node = get_node_or_null("/root/LootToast")
	if toast and toast.has_method("show_message"):
		toast.call("show_message", s)


func _show_red_toast(s: String) -> void:
	var toast: Node = get_node_or_null("/root/LootToast")
	if toast and toast.has_method("show_message"):
		toast.call("show_message", s, Color(0.96, 0.34, 0.28), Color(0.18, 0.04, 0.035, 0.94), Color(0.82, 0.22, 0.18, 0.95))


func _show_mixed_toast(gains: Array[String], losses: Array[String]) -> void:
	var toast: Node = get_node_or_null("/root/LootToast")
	if toast == null:
		return
	if toast.has_method("show_mixed_message"):
		toast.call("show_mixed_message", gains, losses)
	else:
		var fallback: String = "Gain: %s | Lost: %s" % [", ".join(gains), ", ".join(losses)]
		toast.call("show_message", fallback)


func _capture_resource_state() -> Dictionary:
	var max_hp: int = _em.get_effective_max_hp_for_run()
	var hp_now: int = int(_em.player_hp_carry) if int(_em.player_hp_carry) >= 0 else max_hp
	var ri: Node = get_node_or_null("/root/RunInventory")
	var inv: Dictionary = {}
	var mats: Dictionary = {}
	if ri:
		inv = (ri.get("inventory_items") as Dictionary).duplicate(true)
		mats = (ri.get("materials") as Dictionary).duplicate(true)
	return {
		"gold": int(_em.player_gold),
		"hp": hp_now,
		"xp": int(_em.player_xp),
		"points": int(_em.unspent_points),
		"inv": inv,
		"mats": mats,
	}


func _emit_choice_delta_toast(before_state: Dictionary) -> void:
	var after_state: Dictionary = _capture_resource_state()
	var gains: Array[String] = []
	var losses: Array[String] = []
	_add_numeric_delta(gains, losses, "gold", int(after_state.get("gold", 0)) - int(before_state.get("gold", 0)), "gold")
	_add_numeric_delta(gains, losses, "HP", int(after_state.get("hp", 0)) - int(before_state.get("hp", 0)), "HP")
	_add_numeric_delta(gains, losses, "XP", int(after_state.get("xp", 0)) - int(before_state.get("xp", 0)), "XP")
	_add_numeric_delta(gains, losses, "point", int(after_state.get("points", 0)) - int(before_state.get("points", 0)), "point")
	_add_item_deltas(gains, losses, before_state.get("inv", {}), after_state.get("inv", {}))
	_add_item_deltas(gains, losses, before_state.get("mats", {}), after_state.get("mats", {}))
	if gains.is_empty() and losses.is_empty():
		return
	if not gains.is_empty() and losses.is_empty():
		_show_loot_toast(", ".join(gains))
	elif gains.is_empty() and not losses.is_empty():
		_show_red_toast(", ".join(losses))
	else:
		_show_mixed_toast(gains, losses)


func _add_numeric_delta(gains: Array[String], losses: Array[String], label: String, delta: int, unit_label: String) -> void:
	if delta == 0:
		return
	var unit: String = unit_label
	if abs(delta) != 1 and unit_label == "point":
		unit = "points"
	if delta > 0:
		gains.append("+%d %s" % [delta, unit])
	else:
		losses.append("%d %s" % [delta, unit])


func _add_item_deltas(gains: Array[String], losses: Array[String], before_map: Dictionary, after_map: Dictionary) -> void:
	var keys: Dictionary = {}
	for k in before_map.keys():
		keys[String(k)] = true
	for k in after_map.keys():
		keys[String(k)] = true
	var ri: Node = get_node_or_null("/root/RunInventory")
	for item_id in keys.keys():
		var b: int = int(before_map.get(item_id, 0))
		var a: int = int(after_map.get(item_id, 0))
		var d: int = a - b
		if d == 0:
			continue
		var name: String = String(item_id)
		if ri and ri.has_method("get_item_name"):
			name = String(ri.call("get_item_name", String(item_id)))
		if d > 0:
			gains.append("+%d %s" % [d, name] if d > 1 else "+%s" % name)
		else:
			losses.append("%d %s" % [d, name] if abs(d) > 1 else "-%s" % name)


func _apply_choice_metadata(choice: Dictionary) -> void:
	var grant_flag: String = String(choice.get("grants_flag", ""))
	if not grant_flag.is_empty():
		_em.set_flag(grant_flag)
	var grant_flags: Array = choice.get("grants_flags", [])
	for f in grant_flags:
		var flag_id: String = String(f)
		if not flag_id.is_empty():
			_em.set_flag(flag_id)
	var clear_flag: String = String(choice.get("clears_flag", ""))
	if not clear_flag.is_empty():
		_em.clear_flag(clear_flag)
	var counter_key: String = String(choice.get("counter_delta_key", ""))
	if not counter_key.is_empty():
		_em.increment_counter(counter_key, int(choice.get("counter_delta_value", 1)))
	var arena_mod: String = String(choice.get("arena_modifier", ""))
	if not arena_mod.is_empty():
		_em.set_current_battle_mod(arena_mod)


func _resolve_sword_pull() -> void:
	if _stat_value("STR") >= 4:
		var ri: Node = get_node_or_null("/root/RunInventory")
		if ri:
			ri.call("apply_loot", [{"item_id": "excalibur", "qty": 1}], false)
		_show_banner("You retrieved Excalibur.")
		EventDebug.log("EventScene", "sword_pull success", {"str": _stat_value("STR")})
		_em.active_event_step_id = "p_win"
	else:
		var max_hp: int = _em.get_effective_max_hp_for_run()
		var current_hp: int = int(_em.player_hp_carry) if int(_em.player_hp_carry) >= 0 else max_hp
		var damage: int = 8
		_em.player_hp_carry = maxi(1, current_hp - damage)
		_show_banner("You hurt yourself trying to pull the sword.")
		_show_red_toast("-%d HP" % damage)
		EventDebug.log("EventScene", "sword_pull fail", {"str": _stat_value("STR"), "damage": damage, "hp_now": _em.player_hp_carry})
		_em.active_event_step_id = "p_lose"
	_refresh_step()


func _grant_chest_loot(choice: Dictionary) -> void:
	var ri: Node = get_node_or_null("/root/RunInventory")
	var gold_gain: int = randi_range(12, 28)
	_em.player_gold += gold_gain
	var rs: Node = get_node_or_null("/root/RunStats")
	if rs and rs.has_method("record_gold_gain"):
		rs.call("record_gold_gain", gold_gain)
	var possible: Array[Dictionary] = [
		{"item_id": "iron_fragment", "qty": 2},
		{"item_id": "slime_gel", "qty": 2},
		{"item_id": "goblin_leather", "qty": 1},
		{"item_id": "bandit_cloth", "qty": 1},
		{"item_id": "minor_healing_potion", "qty": 1},
	]
	possible.shuffle()
	var drops: Array = [possible[0], possible[1]]
	var loot_summary: String = ""
	if ri:
		loot_summary = String(ri.call("apply_loot", drops, false))
	var toast_parts: PackedStringArray = ["+%d gold" % gold_gain]
	if not loot_summary.is_empty():
		toast_parts.append(loot_summary)
	_show_loot_toast(", ".join(toast_parts))
	_show_banner("The chest spills coins and supplies into your pack.")
	EventDebug.log("EventScene", "outcome: chest_loot", {"gold": gold_gain, "drops": drops})
	var next_step: String = String(choice.get("next_step", "open"))
	if not next_step.is_empty():
		_em.active_event_step_id = next_step
		_refresh_step()


func _apply_loot(choice: Dictionary) -> void:
	var ri: Node = get_node_or_null("/root/RunInventory")
	if ri == null:
		EventDebug.log("EventScene", "apply_loot: no RunInventory")
		return
	var arr: Array = choice.get("loot", [])
	EventDebug.log("EventScene", "apply_loot", arr)
	ri.call("apply_loot", arr, false)


func _after_loot(choice: Dictionary, _ri) -> void:
	_then_combat(choice)


func _then_combat(choice: Dictionary) -> void:
	if _em and _em.has_method("has_flag") and bool(_em.call("has_flag", "skip_next_combat")):
		_em.clear_flag("skip_next_combat")
		_show_banner("You avoid one ambush tonight.")
		_em.next_encounter_or_camp()
		return
	var fk: String = String(choice.get("then_combat", "forest_default"))
	EventDebug.log("EventScene", "_then_combat → finish_event_to_combat", {"fight_key": fk, "from_choice": choice})
	_em.finish_event_to_combat(fk)


func _run_end_flow(message: String = "Reality unravels. The road forgets you.") -> void:
	_title.text = "The End"
	_body_label.text = message
	_hero_texture.texture = null
	_hero_texture.modulate = Color(0.08, 0.08, 0.09, 1.0)
	for c in _choices.get_children():
		c.queue_free()
	var b := Button.new()
	b.text = "Begin again"
	b.custom_minimum_size = Vector2(0, 44)
	b.pressed.connect(_on_run_end_restart)
	_choices.add_child(b)


func _on_run_end_restart() -> void:
	EventDebug.log("EventScene", "run_end: Begin again → start_run()")
	_em.start_run()
