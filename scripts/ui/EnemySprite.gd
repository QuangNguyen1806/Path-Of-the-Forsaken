extends Node2D

var sprite_type: String = "thug"
var idle_time: float = 0.0
var _attack_pulse: float = 0.0
var _attack_skill_name: String = ""

const QUADRUPEDS := {
	"wolf": true,
	"thorn_beast": true,
}

const NON_HUMANOIDS := {
	"spider": true,
	"stream_wisp": true,
}

const SPRITE_ROLE_BY_TYPE := {
	"thug": "bandit",
	"archer": "archer",
	"goblin": "goblin",
	"skeleton": "skeleton",
	"orc": "orc",
	"mage": "mage",
	"troll": "troll",
	"rock_golem": "golem",
	"witch": "witch",
	"death_knight": "death_knight",
	"assassin": "assassin",
	"colossus": "colossus",
	"boss": "boss",
	"blood_oak_warden": "tree_guard",
	"blood_oak_revenant": "tree_revenant",
	"trapper_poacher": "poacher",
	"relic_enforcer": "enforcer",
	"shrine_sentinel": "sentinel",
	"caravan_raider": "raider",
	"oath_champion": "champion",
	"debt_collector": "collector",
	"night_scout": "scout",
	"night_stalker": "stalker",
	"bandit_captain": "captain",
	"bandit_brute": "brute",
	"bandit_lancer": "lancer",
	"haunted_boss_ref": "haunted_lord",
	"strange_man_ref": "strange_man",
}

const PALETTE_BY_TYPE := {
	"thug": {"body": Color(0.42, 0.27, 0.17), "armor": Color(0.25, 0.16, 0.10), "accent": Color(0.70, 0.54, 0.24)},
	"archer": {"body": Color(0.28, 0.42, 0.20), "armor": Color(0.16, 0.24, 0.12), "accent": Color(0.72, 0.63, 0.35)},
	"goblin": {"body": Color(0.30, 0.56, 0.22), "armor": Color(0.18, 0.30, 0.12), "accent": Color(0.90, 0.85, 0.24)},
	"orc": {"body": Color(0.26, 0.48, 0.22), "armor": Color(0.20, 0.22, 0.26), "accent": Color(0.76, 0.28, 0.20)},
	"mage": {"body": Color(0.25, 0.18, 0.42), "armor": Color(0.14, 0.10, 0.25), "accent": Color(0.55, 0.28, 0.90)},
	"troll": {"body": Color(0.38, 0.52, 0.32), "armor": Color(0.24, 0.31, 0.20), "accent": Color(0.92, 0.42, 0.26)},
	"death_knight": {"body": Color(0.17, 0.20, 0.26), "armor": Color(0.10, 0.12, 0.16), "accent": Color(0.60, 0.20, 0.20)},
	"assassin": {"body": Color(0.16, 0.16, 0.20), "armor": Color(0.10, 0.10, 0.14), "accent": Color(0.80, 0.18, 0.16)},
	"colossus": {"body": Color(0.86, 0.82, 0.72), "armor": Color(0.58, 0.52, 0.42), "accent": Color(0.92, 0.90, 0.78)},
	"boss": {"body": Color(0.48, 0.12, 0.14), "armor": Color(0.14, 0.10, 0.14), "accent": Color(0.84, 0.68, 0.18)},
	"skeleton": {"body": Color(0.86, 0.82, 0.72), "armor": Color(0.58, 0.52, 0.42), "accent": Color(0.42, 0.82, 0.32)},
	"rock_golem": {"body": Color(0.50, 0.47, 0.42), "armor": Color(0.30, 0.27, 0.22), "accent": Color(0.96, 0.48, 0.10)},
	"witch": {"body": Color(0.14, 0.20, 0.16), "armor": Color(0.10, 0.14, 0.12), "accent": Color(0.30, 0.88, 0.46)},
	"bandit_brute": {"body": Color(0.56, 0.35, 0.24), "armor": Color(0.36, 0.22, 0.10), "accent": Color(0.80, 0.58, 0.22)},
	"bandit_captain": {"body": Color(0.22, 0.34, 0.66), "armor": Color(0.54, 0.56, 0.62), "accent": Color(0.84, 0.72, 0.28)},
	"bandit_lancer": {"body": Color(0.48, 0.30, 0.20), "armor": Color(0.36, 0.22, 0.08), "accent": Color(0.82, 0.74, 0.36)},
	"haunted_boss_ref": {"body": Color(0.18, 0.20, 0.24), "armor": Color(0.10, 0.12, 0.14), "accent": Color(0.30, 0.90, 0.44)},
	"strange_man_ref": {"body": Color(0.12, 0.14, 0.20), "armor": Color(0.08, 0.10, 0.14), "accent": Color(0.88, 0.92, 0.98)},
	"blood_oak_warden": {"body": Color(0.36, 0.20, 0.13), "armor": Color(0.22, 0.34, 0.18), "accent": Color(0.94, 0.26, 0.20)},
	"blood_oak_revenant": {"body": Color(0.28, 0.14, 0.10), "armor": Color(0.56, 0.18, 0.18), "accent": Color(0.98, 0.34, 0.26)},
	"trapper_poacher": {"body": Color(0.30, 0.27, 0.20), "armor": Color(0.42, 0.34, 0.22), "accent": Color(0.74, 0.78, 0.84)},
	"stream_wisp": {"body": Color(0.52, 0.86, 0.96), "armor": Color(0.40, 0.78, 0.96), "accent": Color(0.90, 0.98, 1.0)},
	"thorn_beast": {"body": Color(0.26, 0.30, 0.20), "armor": Color(0.36, 0.18, 0.20), "accent": Color(0.92, 0.80, 0.16)},
	"relic_enforcer": {"body": Color(0.12, 0.14, 0.18), "armor": Color(0.24, 0.16, 0.10), "accent": Color(0.42, 0.88, 0.74)},
	"shrine_sentinel": {"body": Color(0.52, 0.54, 0.58), "armor": Color(0.30, 0.34, 0.38), "accent": Color(0.78, 0.88, 1.0)},
	"caravan_raider": {"body": Color(0.38, 0.24, 0.14), "armor": Color(0.22, 0.16, 0.10), "accent": Color(0.96, 0.46, 0.18)},
	"oath_champion": {"body": Color(0.28, 0.30, 0.40), "armor": Color(0.60, 0.14, 0.16), "accent": Color(0.90, 0.82, 0.30)},
	"debt_collector": {"body": Color(0.16, 0.16, 0.18), "armor": Color(0.34, 0.34, 0.38), "accent": Color(0.72, 0.18, 0.16)},
	"night_scout": {"body": Color(0.14, 0.20, 0.16), "armor": Color(0.22, 0.26, 0.20), "accent": Color(0.86, 0.90, 0.70)},
	"night_stalker": {"body": Color(0.10, 0.12, 0.16), "armor": Color(0.22, 0.26, 0.32), "accent": Color(0.92, 0.30, 0.18)},
	"dragon": {"body": Color(0.34, 0.20, 0.16), "armor": Color(0.20, 0.12, 0.10), "accent": Color(0.98, 0.56, 0.20)},
	"wolf": {"body": Color(0.45, 0.42, 0.38), "armor": Color(0.25, 0.22, 0.18), "accent": Color(0.95, 0.80, 0.10)},
	"spider": {"body": Color(0.18, 0.12, 0.22), "armor": Color(0.12, 0.08, 0.16), "accent": Color(0.90, 0.20, 0.10)},
}


func _process(delta: float) -> void:
	idle_time += delta
	if _attack_pulse > 0.0:
		var decay: float = 3.2 if sprite_type == "dragon" else 5.0
		_attack_pulse = maxf(0.0, _attack_pulse - delta * decay)
		if _attack_pulse <= 0.0:
			_attack_skill_name = ""
	queue_redraw()


func play_attack_animation() -> void:
	_attack_skill_name = ""
	_attack_pulse = 1.0


func play_attack_animation_for_skill(skill_name: String) -> void:
	_attack_skill_name = skill_name.to_lower()
	_attack_pulse = 1.0


func _draw() -> void:
	var bob: float = sin(idle_time * 2.2 + 0.8) * 2.5
	var lunge: float = _attack_pulse * 12.0
	var palette: Dictionary = PALETTE_BY_TYPE.get(sprite_type, PALETTE_BY_TYPE["thug"])

	if sprite_type == "dragon":
		_draw_dragon(bob, palette)
		return
	if NON_HUMANOIDS.has(sprite_type):
		_draw_orb_or_spider(bob, lunge, palette)
		return
	if QUADRUPEDS.has(sprite_type):
		_draw_quadruped(bob, lunge, palette)
		return
	_draw_humanoid(bob, lunge, palette)


func _draw_dragon(bob: float, palette: Dictionary) -> void:
	var body: Color = palette.get("body", Color(0.34, 0.20, 0.16))
	var armor: Color = palette.get("armor", Color(0.20, 0.12, 0.10))
	var accent: Color = palette.get("accent", Color(0.98, 0.56, 0.20))
	var shadow := Color(0, 0, 0, 0.2)
	var pulse: float = clampf(_attack_pulse, 0.0, 1.0)
	var phase: float = 1.0 - pulse
	var strike: float = sin(phase * PI)
	var breath: float = sin(idle_time * 1.8) * 2.0
	var wing_drift: float = sin(idle_time * 1.5) * 3.0
	var tail_sway: float = sin(idle_time * 1.7) * 6.0

	var body_lunge: float = strike * 8.0
	var head_lunge: float = strike * 10.0
	var claw_swing: float = 0.0
	var tail_whip: float = 0.0
	var fire_cone: float = 0.0
	var jaw_open: float = 1.5 + pulse * 1.5
	match _attack_skill_name:
		"dragon bite":
			head_lunge += strike * 18.0
			jaw_open += strike * 7.0
		"dragon claw combo":
			body_lunge += strike * 10.0
			claw_swing = sin(phase * PI * 2.8) * 8.0
		"dragon tail slam":
			tail_whip = sin(phase * PI * 1.8) * 18.0
			body_lunge += strike * 6.0
		"dragon fire breath":
			head_lunge += strike * 8.0
			jaw_open += strike * 10.0
			fire_cone = clampf(1.0 - abs(phase - 0.55) * 2.5, 0.0, 1.0) * (0.65 + pulse * 0.35)
		_:
			body_lunge += pulse * 4.0

	var ox := -70.0 + body_lunge
	var oy := -42.0 + bob
	fill_ellipse(Vector2(ox + 62, 8), Vector2(70, 9), shadow)

	# Tail connected to torso.
	var tail := PackedVector2Array([
		Vector2(ox + 14, oy + 34),
		Vector2(ox - 6 + tail_sway * 0.25 + tail_whip * 0.15, oy + 22),
		Vector2(ox - 24 + tail_sway * 0.55 + tail_whip * 0.45, oy + 12),
		Vector2(ox - 46 + tail_sway * 0.85 + tail_whip * 0.85, oy + 6),
	])
	draw_polyline(tail, armor, 8)
	draw_polyline(tail, body, 5)

	# Torso and underbelly.
	fill_ellipse(Vector2(ox + 52, oy + 28 + breath * 0.3), Vector2(44, 20), body)
	fill_ellipse(Vector2(ox + 58, oy + 33 + breath * 0.3), Vector2(26, 10), armor.darkened(0.1))

	# Hind legs connected to rear torso.
	draw_rect(Rect2(ox + 32, oy + 38, 10, 22), armor)
	draw_rect(Rect2(ox + 58, oy + 38, 10, 22), armor)
	draw_rect(Rect2(ox + 30, oy + 58, 14, 6), armor.darkened(0.2))
	draw_rect(Rect2(ox + 56, oy + 58, 14, 6), armor.darkened(0.2))

	# Neck connected from chest to head.
	var neck := PackedVector2Array([
		Vector2(ox + 74, oy + 18),
		Vector2(ox + 96 + head_lunge * 0.55, oy + 8),
		Vector2(ox + 100 + head_lunge * 0.72, oy - 5),
	])
	draw_polyline(neck, armor, 10)
	draw_polyline(neck, body, 7)

	# Head and jaw.
	fill_ellipse(Vector2(ox + 110 + head_lunge, oy - 6), Vector2(18, 12), body)
	var jaw := PackedVector2Array([
		Vector2(ox + 108 + head_lunge, oy + 1),
		Vector2(ox + 132 + head_lunge, oy + 5 + jaw_open),
		Vector2(ox + 114 + head_lunge, oy + 9 + jaw_open * 0.5),
	])
	draw_colored_polygon(jaw, armor)
	draw_line(Vector2(ox + 121 + head_lunge, oy - 10), Vector2(ox + 132 + head_lunge, oy - 18), armor, 3)
	draw_line(Vector2(ox + 116 + head_lunge, oy - 11), Vector2(ox + 124 + head_lunge, oy - 20), armor, 3)

	# Wings connected to shoulder.
	var wing_l := PackedVector2Array([
		Vector2(ox + 58, oy + 10),
		Vector2(ox + 35, oy - 20 - wing_drift),
		Vector2(ox + 12, oy - 34 - wing_drift * 0.75),
		Vector2(ox + 42, oy + 4),
	])
	var wing_r := PackedVector2Array([
		Vector2(ox + 76, oy + 10),
		Vector2(ox + 95, oy - 14 + wing_drift),
		Vector2(ox + 116, oy - 28 + wing_drift * 0.75),
		Vector2(ox + 88, oy + 6),
	])
	draw_colored_polygon(wing_l, armor)
	draw_colored_polygon(wing_r, armor)

	# Front legs / claws.
	var front_y: float = oy + 36 + claw_swing * 0.45
	draw_rect(Rect2(ox + 84, front_y, 10, 22), armor)
	draw_rect(Rect2(ox + 96, front_y + claw_swing * 0.35, 10, 22), armor)
	draw_rect(Rect2(ox + 82, front_y + 22, 12, 5), accent.darkened(0.25))
	draw_rect(Rect2(ox + 94, front_y + 22, 12, 5), accent.darkened(0.25))

	draw_circle(Vector2(ox + 116 + head_lunge, oy - 9), 2.2, accent)

	if fire_cone > 0.02:
		var flame: Color = accent.lightened(0.2)
		var flame_inner: Color = Color(1.0, 0.92, 0.45, 0.95)
		var mouth := Vector2(ox + 132 + head_lunge, oy + 1)
		var tip := Vector2(ox + 132 + head_lunge + 52.0 * fire_cone, oy - 2)
		var spread: float = 9.0 + 12.0 * fire_cone
		var cone := PackedVector2Array([mouth, tip + Vector2(0, -spread), tip + Vector2(0, spread)])
		draw_colored_polygon(cone, flame)
		var inner := PackedVector2Array([mouth + Vector2(1, 0), tip + Vector2(-12, -spread * 0.45), tip + Vector2(-12, spread * 0.45)])
		draw_colored_polygon(inner, flame_inner)

func _draw_humanoid(bob: float, lunge: float, palette: Dictionary) -> void:
	var body: Color = palette.get("body", Color(0.4, 0.3, 0.2))
	var armor: Color = palette.get("armor", Color(0.2, 0.2, 0.2))
	var accent: Color = palette.get("accent", Color(0.9, 0.8, 0.3))
	var skin := Color(0.82, 0.66, 0.50)
	var shadow := Color(0, 0, 0, 0.16)
	var role: String = String(SPRITE_ROLE_BY_TYPE.get(sprite_type, "bandit"))
	var motion: Dictionary = _motion_profile(role)
	var build: Dictionary = _build_profile(role)
	var lunge_mul: float = float(motion.get("lunge", 1.0))
	var bob_mul: float = float(motion.get("bob", 1.0))
	var arm_swing: float = sin(idle_time * float(motion.get("arm_freq", 2.5))) * float(motion.get("arm_amp", 2.0))
	var attack_swing: float = _attack_pulse * float(motion.get("attack_arm", 5.0))

	var head_w: float = float(build.get("head_w", 18.0))
	var head_h: float = float(build.get("head_h", 18.0))
	var torso_w: float = float(build.get("torso_w", 28.0))
	var torso_h: float = float(build.get("torso_h", 30.0))
	var leg_h: float = float(build.get("leg_h", 22.0))
	var leg_w: float = float(build.get("leg_w", 10.0))
	var arm_w: float = float(build.get("arm_w", 8.0))
	var arm_h: float = float(build.get("arm_h", 20.0))
	var stance: float = float(build.get("stance", 14.0))
	var hunch: float = float(build.get("hunch", 0.0))
	var has_helmet: bool = bool(build.get("helmet", false))
	var has_ears: bool = bool(build.get("ears", false))
	var eye_glow: bool = bool(build.get("eye_glow", false))
	var mask: bool = bool(build.get("mask", false))
	var ox := -18.0 + lunge * lunge_mul
	var oy := -60.0 + bob * bob_mul + hunch

	fill_ellipse(Vector2(ox + 18, 4), Vector2(22 + stance * 0.15, 6), shadow)

	# Connected skeleton: head->neck->torso->hips->legs and shoulders->arms.
	draw_rect(Rect2(ox + 7, oy + 72, leg_w, leg_h), armor) # leg L
	draw_rect(Rect2(ox + 7 + stance, oy + 72, leg_w, leg_h), armor) # leg R
	draw_rect(Rect2(ox + 6, oy + 64, torso_w - 2, 8), armor) # hips
	draw_rect(Rect2(ox + 4, oy + 34, torso_w, torso_h), body) # torso
	draw_rect(Rect2(ox + torso_w * 0.38, oy + 27, 8, 7), skin) # neck
	draw_rect(Rect2(ox + (torso_w - head_w) * 0.5 + 4, oy + 9, head_w, head_h), body) # head

	draw_rect(Rect2(ox - 2, oy + 38 + arm_swing, arm_w, arm_h), armor) # arm L
	draw_rect(Rect2(ox + torso_w - 2, oy + 38 - arm_swing - attack_swing, arm_w, arm_h), armor) # arm R

	if has_ears:
		draw_rect(Rect2(ox + 7, oy + 11, 3, 8), accent)
		draw_rect(Rect2(ox + 26, oy + 11, 3, 8), accent)
	if has_helmet:
		draw_rect(Rect2(ox + 10, oy + 8, head_w - 2, 4), accent)
	if mask:
		draw_rect(Rect2(ox + 10, oy + 15, head_w - 2, 4), armor.darkened(0.35))
	if eye_glow:
		draw_rect(Rect2(ox + 13, oy + 15, 3, 2), accent)
		draw_rect(Rect2(ox + 20, oy + 15, 3, 2), accent)

	_draw_role_gear(role, ox, oy, armor, accent, body, attack_swing)


func _draw_quadruped(bob: float, lunge: float, palette: Dictionary) -> void:
	var body: Color = palette.get("body", Color(0.4, 0.4, 0.4))
	var armor: Color = palette.get("armor", Color(0.2, 0.2, 0.2))
	var accent: Color = palette.get("accent", Color(0.95, 0.8, 0.15))
	var shadow := Color(0, 0, 0, 0.18)
	var is_thorn: bool = sprite_type == "thorn_beast"
	var ox := -24.0 + lunge * (0.8 if is_thorn else 1.0)
	var oy := -34.0 + bob * (0.75 if is_thorn else 1.0)
	fill_ellipse(Vector2(ox + 24, 4), Vector2(28, 7), shadow)

	# Connected body.
	draw_rect(Rect2(ox + 10, oy + 18, 28, 14), body)
	draw_rect(Rect2(ox + 2, oy + 12, 10, 12), body) # neck/head connector
	draw_rect(Rect2(ox - 2, oy + 10, 10, 8), armor) # snout
	draw_rect(Rect2(ox + 9, oy + 10, 4, 3), accent) # eye

	draw_rect(Rect2(ox + 10, oy + 32, 6, 16), armor)
	draw_rect(Rect2(ox + 18, oy + 32, 6, 16), armor)
	draw_rect(Rect2(ox + 26, oy + 32, 6, 16), armor)
	draw_rect(Rect2(ox + 34, oy + 32, 6, 16), armor)
	draw_line(Vector2(ox + 38, oy + 20), Vector2(ox + 50, oy + (20 if is_thorn else 12)), armor, 3)
	if is_thorn:
		draw_line(Vector2(ox + 14, oy + 16), Vector2(ox + 9, oy + 8), accent, 2)
		draw_line(Vector2(ox + 22, oy + 15), Vector2(ox + 19, oy + 6), accent, 2)
		draw_line(Vector2(ox + 30, oy + 16), Vector2(ox + 32, oy + 7), accent, 2)
		draw_line(Vector2(ox + 44, oy + 16), Vector2(ox + 49, oy + 8), accent, 2)


func _draw_orb_or_spider(bob: float, lunge: float, palette: Dictionary) -> void:
	var body: Color = palette.get("body", Color(0.45, 0.86, 0.95))
	var armor: Color = palette.get("armor", Color(0.20, 0.2, 0.2))
	var accent: Color = palette.get("accent", Color(0.95, 0.2, 0.2))
	var ox := -16.0 + lunge
	var oy := -42.0 + bob
	var shadow := Color(0, 0, 0, 0.18)
	fill_ellipse(Vector2(ox + 16, 6), Vector2(20, 6), shadow)

	if sprite_type == "spider":
		for i in 4:
			var lx := ox + 4 + i * 4
			draw_line(Vector2(lx, oy + 18), Vector2(lx - 12, oy + 30), armor, 2)
			draw_line(Vector2(ox + 28 - i * 4, oy + 18), Vector2(ox + 40 - i * 4, oy + 30), armor, 2)
		fill_ellipse(Vector2(ox + 16, oy + 20), Vector2(16, 10), body)
		fill_ellipse(Vector2(ox + 16, oy + 10), Vector2(9, 7), body)
		for i in 4:
			draw_circle(Vector2(ox + 10 + i * 4, oy + 10), 1.8, accent)
		return

	# Wisp-like connected orb/tail.
	fill_ellipse(Vector2(ox + 16, oy + 24), Vector2(11, 14), body)
	fill_ellipse(Vector2(ox + 16, oy + 14), Vector2(8, 9), body)
	fill_ellipse(Vector2(ox + 16, oy + 18), Vector2(4, 5), accent.lightened(0.4))
	var tail := PackedVector2Array([
		Vector2(ox + 16, oy + 37), Vector2(ox + 10, oy + 48), Vector2(ox + 19, oy + 58), Vector2(ox + 14, oy + 66)
	])
	draw_polyline(tail, body, 4)


func fill_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var pts := PackedVector2Array()
	for i in 24:
		var angle := float(i) * TAU / 24.0
		pts.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(pts, color)


func _motion_profile(role: String) -> Dictionary:
	match role:
		"goblin":
			return {"bob": 1.45, "lunge": 1.15, "arm_freq": 4.3, "arm_amp": 3.0, "attack_arm": 8.0}
		"archer":
			return {"bob": 0.7, "lunge": 0.8, "arm_freq": 2.0, "arm_amp": 1.4, "attack_arm": 5.0}
		"mage", "witch":
			return {"bob": 1.25, "lunge": 0.75, "arm_freq": 1.8, "arm_amp": 1.2, "attack_arm": 4.0}
		"troll", "golem", "colossus":
			return {"bob": 0.55, "lunge": 0.65, "arm_freq": 1.3, "arm_amp": 0.8, "attack_arm": 3.6}
		"assassin", "stalker":
			return {"bob": 1.15, "lunge": 1.35, "arm_freq": 3.2, "arm_amp": 2.4, "attack_arm": 9.0}
		"lancer":
			return {"bob": 0.8, "lunge": 1.55, "arm_freq": 2.2, "arm_amp": 1.4, "attack_arm": 6.5}
		"death_knight", "boss", "haunted_lord":
			return {"bob": 0.6, "lunge": 0.95, "arm_freq": 1.4, "arm_amp": 0.8, "attack_arm": 4.8}
		_:
			return {"bob": 1.0, "lunge": 1.0, "arm_freq": 2.5, "arm_amp": 2.0, "attack_arm": 5.0}


func _build_profile(role: String) -> Dictionary:
	match role:
		"goblin":
			return {"head_w": 14.0, "head_h": 14.0, "torso_w": 22.0, "torso_h": 24.0, "leg_h": 17.0, "leg_w": 8.0, "arm_w": 6.0, "arm_h": 16.0, "stance": 12.0, "hunch": 7.0, "ears": true}
		"archer":
			return {"head_w": 16.0, "head_h": 16.0, "torso_w": 24.0, "torso_h": 29.0, "leg_h": 21.0, "leg_w": 9.0, "arm_w": 7.0, "arm_h": 19.0, "stance": 13.0}
		"mage", "witch":
			return {"head_w": 17.0, "head_h": 18.0, "torso_w": 24.0, "torso_h": 33.0, "leg_h": 20.0, "leg_w": 9.0, "arm_w": 7.0, "arm_h": 21.0, "stance": 13.0}
		"troll", "brute":
			return {"head_w": 19.0, "head_h": 18.0, "torso_w": 34.0, "torso_h": 35.0, "leg_h": 24.0, "leg_w": 12.0, "arm_w": 10.0, "arm_h": 24.0, "stance": 16.0}
		"golem", "colossus":
			return {"head_w": 18.0, "head_h": 17.0, "torso_w": 36.0, "torso_h": 36.0, "leg_h": 25.0, "leg_w": 12.0, "arm_w": 11.0, "arm_h": 23.0, "stance": 16.0, "mask": true}
		"assassin", "stalker", "scout":
			return {"head_w": 15.0, "head_h": 16.0, "torso_w": 22.0, "torso_h": 28.0, "leg_h": 22.0, "leg_w": 8.0, "arm_w": 6.0, "arm_h": 18.0, "stance": 12.0, "mask": true}
		"skeleton":
			return {"head_w": 16.0, "head_h": 16.0, "torso_w": 21.0, "torso_h": 26.0, "leg_h": 23.0, "leg_w": 7.0, "arm_w": 6.0, "arm_h": 20.0, "stance": 12.0, "eye_glow": true}
		"death_knight":
			return {"head_w": 18.0, "head_h": 18.0, "torso_w": 30.0, "torso_h": 33.0, "leg_h": 24.0, "leg_w": 10.0, "arm_w": 9.0, "arm_h": 22.0, "stance": 14.0, "helmet": true, "eye_glow": true}
		"orc":
			return {"head_w": 19.0, "head_h": 17.0, "torso_w": 30.0, "torso_h": 31.0, "leg_h": 23.0, "leg_w": 10.0, "arm_w": 9.0, "arm_h": 22.0, "stance": 14.0}
		"captain", "champion", "boss", "haunted_lord", "strange_man":
			return {"head_w": 18.0, "head_h": 18.0, "torso_w": 30.0, "torso_h": 34.0, "leg_h": 24.0, "leg_w": 10.0, "arm_w": 9.0, "arm_h": 22.0, "stance": 14.0, "helmet": true}
		_:
			return {"head_w": 18.0, "head_h": 18.0, "torso_w": 28.0, "torso_h": 30.0, "leg_h": 22.0, "leg_w": 10.0, "arm_w": 8.0, "arm_h": 20.0, "stance": 14.0, "helmet": true}


func _draw_role_gear(role: String, ox: float, oy: float, armor: Color, accent: Color, body: Color, attack_swing: float) -> void:
	match role:
		"goblin", "assassin", "stalker", "scout":
			# Dagger
			draw_rect(Rect2(ox + 34, oy + 44 - attack_swing, 3, 18), armor)
			draw_rect(Rect2(ox + 32, oy + 49 - attack_swing, 7, 3), accent)
		"archer":
			# Bow + short quiver
			draw_line(Vector2(ox + 36, oy + 33), Vector2(ox + 36, oy + 66), accent, 2)
			draw_arc(Vector2(ox + 30, oy + 49), 8.0, -1.2, 1.2, 12, armor, 2.0)
			draw_rect(Rect2(ox - 10, oy + 34, 6, 15), armor)
		"lancer":
			draw_rect(Rect2(ox + 36, oy + 24 - attack_swing * 0.5, 3, 44), armor)
			draw_rect(Rect2(ox + 38, oy + 20 - attack_swing * 0.5, 9, 4), accent)
		"mage", "witch":
			# Staff and robe trim
			draw_rect(Rect2(ox + 36, oy + 26, 3, 42), armor)
			draw_circle(Vector2(ox + 37, oy + 24), 3.5, accent)
			draw_rect(Rect2(ox + 8, oy + 57, 20, 4), accent.darkened(0.25))
		"troll", "brute":
			# Club
			draw_rect(Rect2(ox + 36, oy + 34, 4, 30), armor)
			fill_ellipse(Vector2(ox + 40, oy + 31), Vector2(7, 5), accent.darkened(0.35))
		"golem", "colossus":
			# Heavy shoulders
			draw_rect(Rect2(ox + 2, oy + 31, 10, 6), armor.darkened(0.2))
			draw_rect(Rect2(ox + 24, oy + 31, 10, 6), armor.darkened(0.2))
		"death_knight", "boss", "captain", "champion", "haunted_lord":
			# Sword + shield
			draw_rect(Rect2(ox + 36, oy + 27 - attack_swing * 0.3, 3, 41), armor)
			draw_rect(Rect2(ox + 31, oy + 44 - attack_swing * 0.3, 11, 3), accent)
			draw_rect(Rect2(ox - 12, oy + 37, 10, 18), armor)
		"skeleton":
			draw_rect(Rect2(ox + 36, oy + 30, 2, 38), accent.darkened(0.4))
			draw_rect(Rect2(ox + 33, oy + 45, 8, 2), accent)
		"strange_man":
			draw_rect(Rect2(ox + 8, oy + 33, 22, 2), armor.darkened(0.25))
			draw_rect(Rect2(ox + 36, oy + 31, 3, 32), accent)
		"tree_guard", "tree_revenant":
			draw_line(Vector2(ox - 4, oy + 60), Vector2(ox - 14, oy + 46), armor, 3)
			draw_line(Vector2(ox + 38, oy + 60), Vector2(ox + 50, oy + 48), armor, 3)
		"poacher", "enforcer", "sentinel", "raider", "collector":
			draw_rect(Rect2(ox + 36, oy + 32 - attack_swing * 0.2, 3, 34), armor)
			draw_rect(Rect2(ox + 32, oy + 47 - attack_swing * 0.2, 9, 3), accent)
		_:
			draw_rect(Rect2(ox + 36, oy + 30, 3, 40), armor)
			draw_rect(Rect2(ox + 32, oy + 46, 10, 3), accent)
