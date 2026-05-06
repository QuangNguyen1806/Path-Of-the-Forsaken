# EnemySprite — draws different enemy types using Godot's 2D draw API.
# Attach as a child Node2D of an Enemy node.
# Set sprite_type before _ready:
#   thug | archer | goblin | orc | mage | troll | death_knight
#   assassin | colossus | boss | spider | skeleton | wolf | rock_golem | witch
extends Node2D

var sprite_type: String = "thug"
var idle_time: float = 0.0

func _process(delta: float) -> void:
	idle_time += delta
	queue_redraw()

func _draw() -> void:
	var bob = sin(idle_time * 2.2 + 0.8) * 3.0
	match sprite_type:
		"thug":        _draw_thug(bob)
		"archer":      _draw_archer(bob)
		"goblin":      _draw_goblin(bob)
		"orc":         _draw_orc(bob)
		"mage":        _draw_mage(bob)
		"troll":       _draw_troll(bob)
		"death_knight":_draw_death_knight(bob)
		"assassin":    _draw_assassin(bob)
		"colossus":    _draw_colossus(bob)
		"boss":        _draw_boss(bob)
		"spider":      _draw_spider(bob)
		"skeleton":    _draw_skeleton(bob)
		"wolf":        _draw_wolf(bob)
		"rock_golem":  _draw_rock_golem(bob)
		"witch":       _draw_witch(bob)
		"bandit_brute": _draw_bandit_brute(bob)
		"bandit_captain": _draw_bandit_captain(bob)
		"bandit_lancer": _draw_bandit_lancer(bob)
		"haunted_boss_ref": _draw_haunted_boss_ref(bob)
		"strange_man_ref": _draw_strange_man_ref(bob)
		"blood_oak_warden": _draw_blood_oak_warden(bob)
		"blood_oak_revenant": _draw_blood_oak_revenant(bob)
		"trapper_poacher": _draw_trapper_poacher(bob)
		"stream_wisp": _draw_stream_wisp(bob)
		"thorn_beast": _draw_thorn_beast(bob)
		"relic_enforcer": _draw_relic_enforcer(bob)
		"shrine_sentinel": _draw_shrine_sentinel(bob)
		"caravan_raider": _draw_caravan_raider(bob)
		"oath_champion": _draw_oath_champion(bob)
		"debt_collector": _draw_debt_collector(bob)
		"night_scout": _draw_night_scout(bob)
		"night_stalker": _draw_night_stalker(bob)
		_:             _draw_thug(bob)

# ── helpers ───────────────────────────────────────────────────────────────────
# Named fill_* to avoid collision with CanvasItem built-ins.

func fill_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var pts = PackedVector2Array()
	for i in 32:
		var angle = i * TAU / 32.0
		pts.append(center + Vector2(cos(angle)*radii.x, sin(angle)*radii.y))
	draw_colored_polygon(pts, color)

func fill_diamond(center: Vector2, w: float, h: float, color: Color) -> void:
	var pts = PackedVector2Array([
		center + Vector2(0,-h), center + Vector2(w,0),
		center + Vector2(0,h),  center + Vector2(-w,0)
	])
	draw_colored_polygon(pts, color)


# ── original enemy types ──────────────────────────────────────────────────────

func _draw_thug(bob: float) -> void:
	var brown      = Color(0.40, 0.25, 0.12)
	var dark_brown = Color(0.22, 0.14, 0.06)
	var skin       = Color(0.88, 0.70, 0.52)
	var shadow_c   = Color(0,0,0,0.15)
	var ox = -14.0; var oy = -50.0 + bob
	fill_ellipse(Vector2(ox+14,4), Vector2(18,6), shadow_c)
	draw_rect(Rect2(ox+4,  oy+68, 10,20), dark_brown)
	draw_rect(Rect2(ox+14, oy+68, 10,20), dark_brown)
	draw_rect(Rect2(ox+2,  oy+36, 24,34), brown)
	draw_rect(Rect2(ox-4,  oy+38,  8,22), brown)
	draw_rect(Rect2(ox+24, oy+38,  8,22), brown)
	draw_rect(Rect2(ox+36, oy+30,  4,40), dark_brown)
	draw_rect(Rect2(ox+33, oy+28, 10,10), dark_brown)
	draw_rect(Rect2(ox+8,  oy+26, 12,12), skin)
	draw_rect(Rect2(ox+6,  oy+14, 16,14), brown)

func _draw_archer(bob: float) -> void:
	var green      = Color(0.22, 0.42, 0.18)
	var dark_green = Color(0.14, 0.26, 0.10)
	var skin       = Color(0.90, 0.74, 0.56)
	var shadow_c   = Color(0,0,0,0.15)
	var ox = -12.0; var oy = -52.0 + bob
	fill_ellipse(Vector2(ox+12,4), Vector2(16,5), shadow_c)
	draw_rect(Rect2(ox+3,  oy+68, 9,20), dark_green)
	draw_rect(Rect2(ox+14, oy+68, 9,20), dark_green)
	draw_rect(Rect2(ox+2,  oy+36, 22,34), green)
	draw_rect(Rect2(ox-2,  oy+38,  6,20), green)
	draw_rect(Rect2(ox+22, oy+38,  6,20), green)
	var bow_pts = PackedVector2Array([
		Vector2(ox+32, oy+30), Vector2(ox+38, oy+50), Vector2(ox+32, oy+70)
	])
	draw_polyline(bow_pts, dark_green, 3)
	draw_line(Vector2(ox+33,oy+30), Vector2(ox+33,oy+70), Color(0.8,0.7,0.4), 1)
	draw_rect(Rect2(ox+6, oy+22, 14,14), skin)
	draw_rect(Rect2(ox+5, oy+12, 16,12), dark_green)

func _draw_goblin(bob: float) -> void:
	var goblin_green = Color(0.30, 0.55, 0.20)
	var dark_g       = Color(0.18, 0.32, 0.12)
	var yellow_eye   = Color(0.95, 0.88, 0.10)
	var shadow_c     = Color(0,0,0,0.14)
	var ox = -10.0; var oy = -40.0 + bob
	fill_ellipse(Vector2(ox+10,4), Vector2(14,5), shadow_c)
	draw_rect(Rect2(ox+2,  oy+52, 8,16), dark_g)
	draw_rect(Rect2(ox+12, oy+52, 8,16), dark_g)
	draw_rect(Rect2(ox+1,  oy+28,20,26), goblin_green)
	draw_rect(Rect2(ox-4,  oy+30, 6,16), goblin_green)
	draw_rect(Rect2(ox+20, oy+30, 6,16), goblin_green)
	fill_ellipse(Vector2(ox+10,oy+16), Vector2(12,11), goblin_green)
	draw_circle(Vector2(ox+5, oy+14), 3, yellow_eye)
	draw_circle(Vector2(ox+15, oy+14), 3, yellow_eye)
	draw_circle(Vector2(ox+5, oy+14), 1.5, dark_g)
	draw_circle(Vector2(ox+15, oy+14), 1.5, dark_g)
	var ear_l = PackedVector2Array([Vector2(ox-2,oy+12),Vector2(ox-10,oy+6),Vector2(ox+2,oy+18)])
	var ear_r = PackedVector2Array([Vector2(ox+22,oy+12),Vector2(ox+30,oy+6),Vector2(ox+18,oy+18)])
	draw_colored_polygon(ear_l, goblin_green)
	draw_colored_polygon(ear_r, goblin_green)

func _draw_orc(bob: float) -> void:
	var orc_skin   = Color(0.25, 0.50, 0.20)
	var armor_gray = Color(0.45, 0.45, 0.48)
	var dark_a     = Color(0.22, 0.22, 0.25)
	var red_eye    = Color(0.90, 0.20, 0.10)
	var shadow_c   = Color(0,0,0,0.18)
	var ox = -20.0; var oy = -64.0 + bob
	fill_ellipse(Vector2(ox+20,4), Vector2(24,7), shadow_c)
	draw_rect(Rect2(ox+5,  oy+84, 14,28), armor_gray)
	draw_rect(Rect2(ox+22, oy+84, 14,28), armor_gray)
	draw_rect(Rect2(ox+2,  oy+44, 36,42), armor_gray)
	draw_rect(Rect2(ox+2,  oy+44, 36, 6), dark_a)
	draw_rect(Rect2(ox-8,  oy+46, 12,30), orc_skin)
	draw_rect(Rect2(ox+36, oy+46, 12,30), orc_skin)
	draw_rect(Rect2(ox+50, oy+26,  6,48), dark_a)
	var axe = PackedVector2Array([
		Vector2(ox+50,oy+26), Vector2(ox+68,oy+32),
		Vector2(ox+66,oy+52), Vector2(ox+50,oy+50)
	])
	draw_colored_polygon(axe, armor_gray)
	fill_ellipse(Vector2(ox+20,oy+28), Vector2(16,14), orc_skin)
	draw_circle(Vector2(ox+13,oy+26), 3, red_eye)
	draw_circle(Vector2(ox+27,oy+26), 3, red_eye)
	draw_rect(Rect2(ox+13,oy+36, 4,8), Color.WHITE)
	draw_rect(Rect2(ox+23,oy+36, 4,8), Color.WHITE)

func _draw_mage(bob: float) -> void:
	var robe      = Color(0.28, 0.16, 0.48)
	var robe_dark = Color(0.16, 0.08, 0.28)
	var skin      = Color(0.88, 0.74, 0.60)
	var magic     = Color(0.55, 0.20, 0.90, 0.85 + sin(idle_time*4)*0.15)
	var shadow_c  = Color(0,0,0,0.14)
	var ox = -12.0; var oy = -58.0 + bob
	fill_ellipse(Vector2(ox+12,4), Vector2(16,5), shadow_c)
	var robe_pts = PackedVector2Array([
		Vector2(ox+12,oy+36), Vector2(ox+28,oy+36),
		Vector2(ox+32,oy+88), Vector2(ox-4, oy+88)
	])
	draw_colored_polygon(robe_pts, robe)
	draw_polyline(robe_pts, robe_dark, 2)
	draw_rect(Rect2(ox-4, oy+38, 8,24), robe)
	draw_rect(Rect2(ox+20,oy+38, 8,24), robe)
	draw_rect(Rect2(ox+32,oy+18, 4,70), robe_dark)
	draw_circle(Vector2(ox+34,oy+14), 8, magic)
	draw_circle(Vector2(ox+34,oy+14), 4, Color.WHITE)
	draw_rect(Rect2(ox+6,oy+20, 14,18), skin)
	var hat = PackedVector2Array([
		Vector2(ox+2,oy+22), Vector2(ox+22,oy+22), Vector2(ox+14,oy+2)
	])
	draw_colored_polygon(hat, robe_dark)

func _draw_troll(bob: float) -> void:
	var troll_skin = Color(0.38, 0.50, 0.30)
	var dark_t     = Color(0.20, 0.28, 0.16)
	var red_e      = Color(0.85, 0.15, 0.10)
	var shadow_c   = Color(0,0,0,0.20)
	var ox = -24.0; var oy = -70.0 + bob
	fill_ellipse(Vector2(ox+24,4), Vector2(28,8), shadow_c)
	draw_rect(Rect2(ox+6,  oy+92, 18,30), dark_t)
	draw_rect(Rect2(ox+28, oy+92, 18,30), dark_t)
	draw_rect(Rect2(ox+2,  oy+44, 44,50), troll_skin)
	draw_rect(Rect2(ox-14, oy+46, 18,40), troll_skin)
	draw_rect(Rect2(ox+44, oy+46, 18,40), troll_skin)
	fill_ellipse(Vector2(ox-6,oy+90), Vector2(12,10), dark_t)
	fill_ellipse(Vector2(ox+54,oy+90), Vector2(12,10), dark_t)
	fill_ellipse(Vector2(ox+24,oy+28), Vector2(20,18), troll_skin)
	draw_circle(Vector2(ox+16,oy+26), 4, red_e)
	draw_circle(Vector2(ox+32,oy+26), 4, red_e)
	var h1 = PackedVector2Array([Vector2(ox+12,oy+14),Vector2(ox+4,oy+0),Vector2(ox+18,oy+16)])
	var h2 = PackedVector2Array([Vector2(ox+36,oy+14),Vector2(ox+44,oy+0),Vector2(ox+30,oy+16)])
	draw_colored_polygon(h1, dark_t)
	draw_colored_polygon(h2, dark_t)

func _draw_death_knight(bob: float) -> void:
	var dark_steel = Color(0.18, 0.20, 0.24)
	var glow       = Color(0.40, 0.80, 0.30, 0.9 + sin(idle_time*3)*0.1)
	var red_trim   = Color(0.70, 0.10, 0.10)
	var shadow_c   = Color(0,0,0,0.22)
	var ox = -20.0; var oy = -62.0 + bob
	fill_ellipse(Vector2(ox+20,4), Vector2(24,7), shadow_c)
	draw_rect(Rect2(ox+6,  oy+80, 12,24), dark_steel)
	draw_rect(Rect2(ox+22, oy+80, 12,24), dark_steel)
	draw_rect(Rect2(ox+4,  oy+42, 32,40), dark_steel)
	draw_rect(Rect2(ox+4,  oy+42, 32, 5), red_trim)
	draw_rect(Rect2(ox-4,  oy+44, 10,28), dark_steel)
	draw_rect(Rect2(ox+34, oy+44, 10,28), dark_steel)
	draw_rect(Rect2(ox+48, oy+24, 5,60), dark_steel)
	draw_rect(Rect2(ox+40, oy+54, 22, 5), red_trim)
	fill_diamond(Vector2(ox+50,oy+20), 8, 14, glow)
	draw_rect(Rect2(ox+8,  oy+10, 24,30), dark_steel)
	draw_rect(Rect2(ox+10, oy+24, 20, 6), Color(0,0,0,0.8))
	draw_circle(Vector2(ox+14,oy+27), 3, glow)
	draw_circle(Vector2(ox+26,oy+27), 3, glow)
	draw_rect(Rect2(ox+8,  oy+10, 24, 5), red_trim)

func _draw_assassin(bob: float) -> void:
	var black      = Color(0.10, 0.10, 0.12)
	var dark_gray  = Color(0.20, 0.20, 0.24)
	var red_e      = Color(0.85, 0.10, 0.10)
	var blade_c    = Color(0.65, 0.68, 0.72)
	var shadow_c   = Color(0,0,0,0.18)
	var ox = -14.0; var oy = -54.0 + bob
	fill_ellipse(Vector2(ox+14,4), Vector2(17,6), shadow_c)
	draw_rect(Rect2(ox+3,  oy+68, 10,22), black)
	draw_rect(Rect2(ox+16, oy+68, 10,22), black)
	draw_rect(Rect2(ox+2,  oy+36, 24,34), black)
	draw_rect(Rect2(ox-2,  oy+38,  7,24), dark_gray)
	draw_rect(Rect2(ox+24, oy+38,  7,24), dark_gray)
	draw_rect(Rect2(ox-10, oy+40,  3,28), blade_c)
	draw_rect(Rect2(ox+36, oy+40,  3,28), blade_c)
	draw_rect(Rect2(ox-13, oy+44,  9, 3), dark_gray)
	draw_rect(Rect2(ox+33, oy+44,  9, 3), dark_gray)
	fill_ellipse(Vector2(ox+14,oy+22), Vector2(12,11), dark_gray)
	draw_rect(Rect2(ox+5, oy+24, 18, 6), black)
	draw_circle(Vector2(ox+9, oy+27), 2, red_e)
	draw_circle(Vector2(ox+19,oy+27), 2, red_e)

func _draw_colossus(bob: float) -> void:
	var bone      = Color(0.88, 0.84, 0.72)
	var bone_dark = Color(0.55, 0.50, 0.40)
	var marrow    = Color(0.92, 0.88, 0.78)
	var shadow_c  = Color(0,0,0,0.22)
	var ox = -28.0; var oy = -78.0 + bob
	fill_ellipse(Vector2(ox+28,4), Vector2(34,9), shadow_c)
	draw_rect(Rect2(ox+8,  oy+96, 20,32), bone_dark)
	draw_rect(Rect2(ox+30, oy+96, 20,32), bone_dark)
	draw_rect(Rect2(ox+4,  oy+46, 48,52), bone)
	for i in 4:
		draw_line(Vector2(ox+4,oy+54+i*10), Vector2(ox+52,oy+54+i*10), bone_dark, 2)
	draw_line(Vector2(ox+28,oy+46), Vector2(ox+28,oy+98), bone_dark, 3)
	draw_rect(Rect2(ox-18, oy+48, 24,38), bone)
	draw_rect(Rect2(ox+52, oy+48, 24,38), bone)
	fill_ellipse(Vector2(ox-8, oy+94), Vector2(18,14), bone_dark)
	fill_ellipse(Vector2(ox+64,oy+94), Vector2(18,14), bone_dark)
	fill_ellipse(Vector2(ox+28,oy+28), Vector2(22,20), bone)
	fill_ellipse(Vector2(ox+18,oy+28), Vector2(8,6), Color(0,0,0,0.9))
	fill_ellipse(Vector2(ox+38,oy+28), Vector2(8,6), Color(0,0,0,0.9))
	fill_ellipse(Vector2(ox+18,oy+28), Vector2(5,4), marrow)
	fill_ellipse(Vector2(ox+38,oy+28), Vector2(5,4), marrow)

func _draw_boss(bob: float) -> void:
	var crimson    = Color(0.70, 0.05, 0.05)
	var black_a    = Color(0.08, 0.06, 0.10)
	var glow_r     = Color(0.90, 0.20, 0.10, 0.8 + sin(idle_time*2)*0.2)
	var gold_b     = Color(0.85, 0.68, 0.10)
	var shadow_c   = Color(0,0,0,0.30)
	var ox = -28.0; var oy = -80.0 + bob
	fill_ellipse(Vector2(ox+28,4), Vector2(34,9), shadow_c)
	var cape = PackedVector2Array([
		Vector2(ox+4,oy+36), Vector2(ox+52,oy+36),
		Vector2(ox+60,oy+110), Vector2(ox-4,oy+110)
	])
	draw_colored_polygon(cape, crimson)
	draw_rect(Rect2(ox+8,  oy+90, 16,30), black_a)
	draw_rect(Rect2(ox+28, oy+90, 16,30), black_a)
	draw_rect(Rect2(ox+4,  oy+42, 44,50), black_a)
	draw_rect(Rect2(ox+4,  oy+42, 44, 6), crimson)
	draw_rect(Rect2(ox+20, oy+42,  4,50), crimson)
	draw_rect(Rect2(ox-6,  oy+44, 12,34), black_a)
	draw_rect(Rect2(ox+46, oy+44, 12,34), black_a)
	draw_rect(Rect2(ox+60, oy+14,  8,80), black_a)
	draw_rect(Rect2(ox+48, oy+58, 32, 8), crimson)
	fill_diamond(Vector2(ox+64,oy+10), 12, 18, glow_r)
	var sp1 = PackedVector2Array([Vector2(ox-6,oy+44),Vector2(ox-18,oy+32),Vector2(ox+6,oy+46)])
	var sp2 = PackedVector2Array([Vector2(ox+58,oy+44),Vector2(ox+70,oy+32),Vector2(ox+46,oy+46)])
	draw_colored_polygon(sp1, crimson)
	draw_colored_polygon(sp2, crimson)
	draw_rect(Rect2(ox+8,  oy+8, 36,34), black_a)
	draw_rect(Rect2(ox+8,  oy+8, 36, 6), crimson)
	draw_rect(Rect2(ox+10, oy+24, 32, 7), Color(0,0,0,0.9))
	draw_circle(Vector2(ox+18,oy+27), 4, glow_r)
	draw_circle(Vector2(ox+34,oy+27), 4, glow_r)
	for i in 5:
		var sx = ox + 10 + i * 8
		var spike = PackedVector2Array([Vector2(sx,oy+8),Vector2(sx+3,oy-4),Vector2(sx+6,oy+8)])
		draw_colored_polygon(spike, gold_b)

# ── new enemy sprites ─────────────────────────────────────────────────────────

func _draw_spider(bob: float) -> void:
	# Low, wide, 8-legged silhouette
	var body_c  = Color(0.18, 0.12, 0.22)
	var leg_c   = Color(0.12, 0.08, 0.16)
	var eye_c   = Color(0.90, 0.20, 0.10)
	var shadow_c = Color(0,0,0,0.18)
	var ox = -18.0; var oy = -22.0 + bob
	fill_ellipse(Vector2(ox+18, 4), Vector2(22,5), shadow_c)
	# 4 legs each side
	for i in 4:
		var lx = ox + 4 + i * 4
		draw_line(Vector2(lx, oy+16), Vector2(lx - 14, oy+28), leg_c, 2)
		draw_line(Vector2(ox+32-i*4, oy+16), Vector2(ox+46-i*4, oy+28), leg_c, 2)
	# Abdomen
	fill_ellipse(Vector2(ox+18, oy+20), Vector2(18,12), body_c)
	# Head
	fill_ellipse(Vector2(ox+18, oy+9), Vector2(10,8), body_c)
	# Eyes (4 pairs)
	for i in 4:
		draw_circle(Vector2(ox+10+i*4, oy+8), 2, eye_c)

func _draw_skeleton(bob: float) -> void:
	var bone     = Color(0.88, 0.84, 0.72)
	var dark_b   = Color(0.55, 0.50, 0.40)
	var eye_glow = Color(0.50, 0.85, 0.30)
	var shadow_c = Color(0,0,0,0.14)
	var ox = -12.0; var oy = -52.0 + bob
	fill_ellipse(Vector2(ox+12, 4), Vector2(16,5), shadow_c)
	# Legs (thin)
	draw_rect(Rect2(ox+4,  oy+66, 6,22), bone)
	draw_rect(Rect2(ox+16, oy+66, 6,22), bone)
	# Pelvis
	draw_rect(Rect2(ox+2,  oy+58,20, 8), dark_b)
	# Ribcage (narrow)
	draw_rect(Rect2(ox+4,  oy+36,16,24), bone)
	for i in 3:
		draw_line(Vector2(ox+4,oy+40+i*6), Vector2(ox+20,oy+40+i*6), dark_b, 1)
	draw_line(Vector2(ox+12,oy+36), Vector2(ox+12,oy+60), dark_b, 2)
	# Arms (bone sticks)
	draw_rect(Rect2(ox-4,  oy+38, 6,20), bone)
	draw_rect(Rect2(ox+22, oy+38, 6,20), bone)
	# Sword
	draw_rect(Rect2(ox+30, oy+26, 3,44), dark_b)
	draw_rect(Rect2(ox+26, oy+42, 11,3), bone)
	# Skull
	fill_ellipse(Vector2(ox+12, oy+24), Vector2(10,9), bone)
	draw_circle(Vector2(ox+8,  oy+23), 3, eye_glow)
	draw_circle(Vector2(ox+16, oy+23), 3, eye_glow)
	# Jaw
	draw_rect(Rect2(ox+6, oy+30, 12,4), bone)

func _draw_wolf(bob: float) -> void:
	# Quadruped silhouette viewed from side
	var fur      = Color(0.45, 0.42, 0.38)
	var fur_dark = Color(0.25, 0.22, 0.18)
	var eye_c    = Color(0.95, 0.80, 0.10)
	var shadow_c = Color(0,0,0,0.18)
	var ox = -22.0; var oy = -28.0 + bob
	fill_ellipse(Vector2(ox+22, 4), Vector2(26,6), shadow_c)
	# 4 legs
	draw_rect(Rect2(ox+6,  oy+28, 8,18), fur_dark)
	draw_rect(Rect2(ox+14, oy+28, 8,18), fur_dark)
	draw_rect(Rect2(ox+24, oy+28, 8,18), fur_dark)
	draw_rect(Rect2(ox+32, oy+28, 8,18), fur_dark)
	# Body
	fill_ellipse(Vector2(ox+22, oy+22), Vector2(22,12), fur)
	# Neck + head
	draw_rect(Rect2(ox+2, oy+10, 12,14), fur)
	fill_ellipse(Vector2(ox+5, oy+8), Vector2(11,8), fur)
	# Snout
	draw_rect(Rect2(ox-4, oy+10, 12,6), fur_dark)
	# Eye
	draw_circle(Vector2(ox+4, oy+6), 2, eye_c)
	# Ears
	var ear1 = PackedVector2Array([Vector2(ox+4,oy+2),Vector2(ox,oy-6),Vector2(ox+10,oy+2)])
	var ear2 = PackedVector2Array([Vector2(ox+12,oy+2),Vector2(ox+10,oy-5),Vector2(ox+18,oy+2)])
	draw_colored_polygon(ear1, fur_dark)
	draw_colored_polygon(ear2, fur)
	# Tail (arc)
	var tail = PackedVector2Array([
		Vector2(ox+42,oy+18), Vector2(ox+52,oy+10), Vector2(ox+54,oy+2), Vector2(ox+50,oy+4)
	])
	draw_polyline(tail, fur_dark, 4)

func _draw_rock_golem(bob: float) -> void:
	var rock      = Color(0.50, 0.47, 0.42)
	var rock_dark = Color(0.28, 0.26, 0.22)
	var rock_hi   = Color(0.68, 0.65, 0.60)
	var lava_glow = Color(0.95, 0.45, 0.05, 0.9 + sin(idle_time*1.5)*0.1)
	var shadow_c  = Color(0,0,0,0.25)
	var ox = -26.0; var oy = -72.0 + bob
	fill_ellipse(Vector2(ox+26, 4), Vector2(32,9), shadow_c)
	# Stubby legs
	draw_rect(Rect2(ox+8,  oy+88, 18,26), rock_dark)
	draw_rect(Rect2(ox+28, oy+88, 18,26), rock_dark)
	# Massive blocky body
	draw_rect(Rect2(ox+2,  oy+42, 50,48), rock)
	draw_rect(Rect2(ox+2,  oy+42, 50, 4), rock_hi)  # highlight edge
	# Cracks
	draw_line(Vector2(ox+16,oy+50), Vector2(ox+22,oy+70), rock_dark, 2)
	draw_line(Vector2(ox+34,oy+55), Vector2(ox+28,oy+75), rock_dark, 2)
	# Lava vein
	draw_line(Vector2(ox+20,oy+52), Vector2(ox+30,oy+72), lava_glow, 2)
	# Boulder arms
	draw_rect(Rect2(ox-14, oy+44, 18,32), rock)
	draw_rect(Rect2(ox+50, oy+44, 18,32), rock)
	fill_ellipse(Vector2(ox-6,  oy+82), Vector2(16,13), rock_dark)
	fill_ellipse(Vector2(ox+58, oy+82), Vector2(16,13), rock_dark)
	# Head (rough boulder)
	draw_rect(Rect2(ox+8,  oy+12, 36,32), rock)
	draw_rect(Rect2(ox+10, oy+12, 32, 4), rock_hi)
	# Lava eyes
	draw_rect(Rect2(ox+12, oy+24, 8,6), lava_glow)
	draw_rect(Rect2(ox+32, oy+24, 8,6), lava_glow)

func _draw_witch(bob: float) -> void:
	var robe      = Color(0.12, 0.18, 0.14)
	var robe_hi   = Color(0.22, 0.38, 0.24)
	var skin      = Color(0.74, 0.78, 0.58)
	var magic     = Color(0.30, 0.90, 0.40, 0.80 + sin(idle_time*3.5)*0.2)
	var shadow_c  = Color(0,0,0,0.14)
	var ox = -13.0; var oy = -62.0 + bob
	fill_ellipse(Vector2(ox+13, 4), Vector2(17,5), shadow_c)
	# Robe
	var robe_pts = PackedVector2Array([
		Vector2(ox+13,oy+38), Vector2(ox+30,oy+38),
		Vector2(ox+36,oy+92), Vector2(ox-6, oy+92)
	])
	draw_colored_polygon(robe_pts, robe)
	draw_polyline(robe_pts, robe_hi, 1)
	# Arms
	draw_rect(Rect2(ox-4, oy+40, 8,22), robe)
	draw_rect(Rect2(ox+22,oy+40, 8,22), robe)
	# Staff
	draw_rect(Rect2(ox+34,oy+22, 4,70), robe)
	# Orb at top
	draw_circle(Vector2(ox+36,oy+18), 10, magic)
	draw_circle(Vector2(ox+36,oy+18),  5, Color(0.8,1.0,0.8,0.9))
	# Head
	fill_ellipse(Vector2(ox+13,oy+28), Vector2(11,9), skin)
	# Witch hat
	var brim = PackedVector2Array([
		Vector2(ox+0,oy+21), Vector2(ox+26,oy+21),
		Vector2(ox+24,oy+18), Vector2(ox+2,oy+18)
	])
	draw_colored_polygon(brim, robe)
	var hat = PackedVector2Array([
		Vector2(ox+4,oy+18), Vector2(ox+22,oy+18), Vector2(ox+13,oy-2)
	])
	draw_colored_polygon(hat, robe)
	# Glowing eyes
	draw_circle(Vector2(ox+9,  oy+27), 2, magic)
	draw_circle(Vector2(ox+17, oy+27), 2, magic)


func _draw_bandit_brute(bob: float) -> void:
	var skin      = Color(0.50, 0.32, 0.22)
	var gold      = Color(0.80, 0.56, 0.20)
	var gold_dark = Color(0.44, 0.28, 0.08)
	var steel     = Color(0.68, 0.72, 0.78)
	var shadow_c  = Color(0, 0, 0, 0.18)
	var ox = -24.0; var oy = -70.0 + bob
	fill_ellipse(Vector2(ox + 24, 4), Vector2(28, 8), shadow_c)
	draw_rect(Rect2(ox + 6, oy + 88, 14, 24), gold_dark)
	draw_rect(Rect2(ox + 24, oy + 88, 14, 24), gold_dark)
	draw_rect(Rect2(ox + 4, oy + 46, 36, 44), gold)
	draw_rect(Rect2(ox - 8, oy + 48, 12, 30), gold)
	draw_rect(Rect2(ox + 40, oy + 48, 12, 30), gold)
	fill_ellipse(Vector2(ox + 6, oy + 68), Vector2(11, 14), gold_dark)
	draw_rect(Rect2(ox + 52, oy + 28, 6, 54), gold_dark)
	var blade := PackedVector2Array([
		Vector2(ox+54, oy+26), Vector2(ox+70, oy+32),
		Vector2(ox+66, oy+76), Vector2(ox+50, oy+70)
	])
	draw_colored_polygon(blade, steel)
	fill_ellipse(Vector2(ox + 22, oy + 28), Vector2(15, 13), skin)
	draw_circle(Vector2(ox + 16, oy + 28), 2, Color(0.94, 0.88, 0.74))
	draw_circle(Vector2(ox + 27, oy + 28), 2, Color(0.94, 0.88, 0.74))


func _draw_bandit_captain(bob: float) -> void:
	var cloth     = Color(0.20, 0.34, 0.68)
	var chain     = Color(0.54, 0.56, 0.62)
	var leather   = Color(0.28, 0.18, 0.12)
	var skin      = Color(0.60, 0.42, 0.30)
	var steel     = Color(0.76, 0.80, 0.88)
	var shadow_c  = Color(0, 0, 0, 0.18)
	var ox = -22.0; var oy = -74.0 + bob
	fill_ellipse(Vector2(ox + 22, 4), Vector2(24, 7), shadow_c)
	draw_rect(Rect2(ox + 7, oy + 88, 12, 24), leather)
	draw_rect(Rect2(ox + 23, oy + 88, 12, 24), leather)
	draw_rect(Rect2(ox + 5, oy + 46, 32, 44), chain)
	draw_rect(Rect2(ox + 5, oy + 58, 32, 14), cloth)
	draw_rect(Rect2(ox - 5, oy + 48, 10, 28), chain)
	draw_rect(Rect2(ox + 37, oy + 48, 10, 28), chain)
	draw_rect(Rect2(ox + 49, oy + 30, 4, 54), leather)
	var sword := PackedVector2Array([
		Vector2(ox+51, oy+26), Vector2(ox+60, oy+28),
		Vector2(ox+57, oy+78), Vector2(ox+48, oy+76)
	])
	draw_colored_polygon(sword, steel)
	fill_ellipse(Vector2(ox + 21, oy + 29), Vector2(14, 12), skin)
	draw_rect(Rect2(ox + 9, oy + 18, 24, 8), cloth)
	draw_circle(Vector2(ox + 16, oy + 29), 2, Color(0.93, 0.87, 0.72))
	draw_circle(Vector2(ox + 26, oy + 29), 2, Color(0.93, 0.87, 0.72))


func _draw_bandit_lancer(bob: float) -> void:
	var skin      = Color(0.44, 0.28, 0.20)
	var bronze    = Color(0.72, 0.46, 0.16)
	var bronze_d  = Color(0.36, 0.22, 0.08)
	var spear     = Color(0.78, 0.82, 0.88)
	var shadow_c  = Color(0, 0, 0, 0.17)
	var ox = -18.0; var oy = -64.0 + bob
	fill_ellipse(Vector2(ox + 18, 4), Vector2(20, 6), shadow_c)
	draw_rect(Rect2(ox + 5, oy + 82, 10, 23), bronze_d)
	draw_rect(Rect2(ox + 18, oy + 82, 10, 23), bronze_d)
	draw_rect(Rect2(ox + 3, oy + 44, 26, 39), bronze)
	draw_rect(Rect2(ox - 4, oy + 46, 8, 24), bronze)
	draw_rect(Rect2(ox + 29, oy + 46, 8, 24), bronze)
	draw_rect(Rect2(ox + 38, oy + 14, 3, 72), spear)
	var spear_head := PackedVector2Array([
		Vector2(ox+39, oy+8), Vector2(ox+45, oy+17), Vector2(ox+33, oy+17)
	])
	draw_colored_polygon(spear_head, spear)
	fill_ellipse(Vector2(ox + 16, oy + 27), Vector2(12, 11), skin)
	draw_circle(Vector2(ox + 11, oy + 27), 2, Color(0.92, 0.86, 0.72))
	draw_circle(Vector2(ox + 21, oy + 27), 2, Color(0.92, 0.86, 0.72))


func _draw_haunted_boss_ref(bob: float) -> void:
	var robe      = Color(0.10, 0.12, 0.14)
	var robe_hi   = Color(0.18, 0.20, 0.24)
	var skin      = Color(0.42, 0.46, 0.34)
	var moon      = Color(0.70, 0.80, 0.95, 0.22)
	var curse     = Color(0.26, 0.92, 0.36, 0.8 + sin(idle_time * 3.8) * 0.18)
	var shadow_c  = Color(0, 0, 0, 0.20)
	var ox = -20.0; var oy = -78.0 + bob
	fill_ellipse(Vector2(ox + 20, 4), Vector2(24, 8), shadow_c)
	var robe_pts := PackedVector2Array([
		Vector2(ox+20, oy+38), Vector2(ox+46, oy+38),
		Vector2(ox+54, oy+102), Vector2(ox-10, oy+102)
	])
	draw_colored_polygon(robe_pts, robe)
	draw_polyline(robe_pts, robe_hi, 1.5)
	draw_rect(Rect2(ox + 46, oy + 26, 4, 72), robe_hi)
	draw_circle(Vector2(ox + 48, oy + 20), 10, curse)
	draw_circle(Vector2(ox + 48, oy + 20), 5, Color(0.82, 1.0, 0.86, 0.9))
	fill_ellipse(Vector2(ox + 20, oy + 28), Vector2(14, 12), skin)
	draw_rect(Rect2(ox + 8, oy + 26, 24, 5), robe)
	draw_circle(Vector2(ox + 14, oy + 28), 2.5, curse)
	draw_circle(Vector2(ox + 24, oy + 28), 2.5, curse)
	draw_circle(Vector2(ox + 66, oy + 8), 14, moon)


func _draw_strange_man_ref(bob: float) -> void:
	var coat      = Color(0.08, 0.10, 0.14)
	var coat_hi   = Color(0.16, 0.18, 0.24)
	var skin      = Color(0.78, 0.72, 0.64)
	var steel     = Color(0.76, 0.82, 0.90)
	var shadow_c  = Color(0, 0, 0, 0.18)
	var ox = -18.0; var oy = -82.0 + bob
	fill_ellipse(Vector2(ox + 18, 4), Vector2(22, 7), shadow_c)
	draw_rect(Rect2(ox + 6, oy + 94, 10, 26), coat)
	draw_rect(Rect2(ox + 19, oy + 94, 10, 26), coat)
	var coat_pts := PackedVector2Array([
		Vector2(ox+3, oy+44), Vector2(ox+33, oy+44),
		Vector2(ox+44, oy+104), Vector2(ox-8, oy+104)
	])
	draw_colored_polygon(coat_pts, coat)
	draw_polyline(coat_pts, coat_hi, 1.5)
	draw_rect(Rect2(ox - 4, oy + 48, 9, 30), coat_hi)
	draw_rect(Rect2(ox + 31, oy + 48, 9, 30), coat_hi)
	draw_rect(Rect2(ox - 18, oy + 54, 3, 54), steel)
	var blade_tip := PackedVector2Array([
		Vector2(ox-16, oy+50), Vector2(ox-12, oy+56), Vector2(ox-20, oy+56)
	])
	draw_colored_polygon(blade_tip, steel)
	fill_ellipse(Vector2(ox + 18, oy + 30), Vector2(12, 11), skin)
	draw_rect(Rect2(ox + 6, oy + 18, 24, 8), coat_hi)
	draw_circle(Vector2(ox + 14, oy + 30), 2, Color(0.90, 0.92, 0.98))
	draw_circle(Vector2(ox + 22, oy + 30), 2, Color(0.90, 0.92, 0.98))


func _draw_blood_oak_warden(bob: float) -> void:
	var bark = Color(0.38, 0.20, 0.13)
	var moss = Color(0.22, 0.38, 0.18)
	var rune = Color(0.92, 0.22, 0.18, 0.85 + sin(idle_time * 2.4) * 0.12)
	var shadow_c = Color(0, 0, 0, 0.18)
	var ox = -22.0; var oy = -72.0 + bob
	fill_ellipse(Vector2(ox + 22, 4), Vector2(24, 7), shadow_c)
	draw_rect(Rect2(ox + 7, oy + 88, 12, 24), bark)
	draw_rect(Rect2(ox + 23, oy + 88, 12, 24), bark)
	draw_rect(Rect2(ox + 4, oy + 46, 34, 44), bark)
	draw_rect(Rect2(ox - 4, oy + 50, 10, 30), bark)
	draw_rect(Rect2(ox + 36, oy + 50, 10, 30), bark)
	draw_rect(Rect2(ox + 8, oy + 58, 26, 10), moss)
	draw_rect(Rect2(ox + 13, oy + 22, 18, 18), bark)
	draw_rect(Rect2(ox + 20, oy + 52, 2, 22), rune)
	draw_rect(Rect2(ox + 15, oy + 54, 12, 2), rune)


func _draw_blood_oak_revenant(bob: float) -> void:
	var bark = Color(0.30, 0.14, 0.10)
	var thorn = Color(0.58, 0.16, 0.16)
	var rune = Color(0.98, 0.30, 0.24, 0.88 + sin(idle_time * 2.8) * 0.1)
	var shadow_c = Color(0, 0, 0, 0.22)
	var ox = -24.0; var oy = -76.0 + bob
	fill_ellipse(Vector2(ox + 24, 4), Vector2(28, 8), shadow_c)
	draw_rect(Rect2(ox + 6, oy + 90, 14, 24), bark)
	draw_rect(Rect2(ox + 24, oy + 90, 14, 24), bark)
	draw_rect(Rect2(ox + 3, oy + 44, 38, 48), bark)
	draw_rect(Rect2(ox - 8, oy + 48, 11, 33), bark)
	draw_rect(Rect2(ox + 41, oy + 48, 11, 33), bark)
	var spike_l := PackedVector2Array([Vector2(ox+2,oy+56), Vector2(ox-8,oy+50), Vector2(ox+4,oy+66)])
	var spike_r := PackedVector2Array([Vector2(ox+42,oy+56), Vector2(ox+52,oy+50), Vector2(ox+40,oy+66)])
	draw_colored_polygon(spike_l, thorn)
	draw_colored_polygon(spike_r, thorn)
	draw_rect(Rect2(ox + 14, oy + 20, 20, 20), bark)
	draw_rect(Rect2(ox + 22, oy + 50, 2, 28), rune)
	draw_rect(Rect2(ox + 17, oy + 55, 12, 2), rune)


func _draw_trapper_poacher(bob: float) -> void:
	var coat = Color(0.28, 0.26, 0.18)
	var hide = Color(0.46, 0.36, 0.22)
	var skin = Color(0.74, 0.58, 0.44)
	var steel = Color(0.74, 0.78, 0.84)
	var shadow_c = Color(0, 0, 0, 0.16)
	var ox = -16.0; var oy = -60.0 + bob
	fill_ellipse(Vector2(ox + 16, 4), Vector2(18, 6), shadow_c)
	draw_rect(Rect2(ox + 4, oy + 72, 10, 20), coat)
	draw_rect(Rect2(ox + 17, oy + 72, 10, 20), coat)
	draw_rect(Rect2(ox + 2, oy + 38, 26, 36), hide)
	draw_rect(Rect2(ox - 4, oy + 40, 8, 22), coat)
	draw_rect(Rect2(ox + 28, oy + 40, 8, 22), coat)
	draw_rect(Rect2(ox + 36, oy + 26, 3, 50), steel)
	draw_rect(Rect2(ox + 33, oy + 46, 10, 3), hide)
	fill_ellipse(Vector2(ox + 15, oy + 28), Vector2(12, 10), skin)
	draw_rect(Rect2(ox + 5, oy + 18, 20, 7), coat)


func _draw_stream_wisp(bob: float) -> void:
	var body = Color(0.52, 0.86, 0.96, 0.80 + sin(idle_time * 3.5) * 0.18)
	var core = Color(0.84, 0.98, 1.0, 0.85)
	var glow = Color(0.40, 0.78, 0.96, 0.25)
	var ox = -14.0; var oy = -52.0 + bob
	fill_ellipse(Vector2(ox + 14, 10), Vector2(20, 8), glow)
	fill_ellipse(Vector2(ox + 14, oy + 34), Vector2(12, 16), body)
	fill_ellipse(Vector2(ox + 14, oy + 20), Vector2(8, 10), body)
	fill_ellipse(Vector2(ox + 14, oy + 26), Vector2(4, 5), core)
	var tail := PackedVector2Array([
		Vector2(ox+14, oy+50), Vector2(ox+6, oy+62), Vector2(ox+18, oy+72), Vector2(ox+12, oy+80)
	])
	draw_polyline(tail, body, 5)


func _draw_thorn_beast(bob: float) -> void:
	var fur = Color(0.24, 0.28, 0.18)
	var thorn = Color(0.36, 0.18, 0.20)
	var eye = Color(0.92, 0.78, 0.12)
	var shadow_c = Color(0, 0, 0, 0.20)
	var ox = -24.0; var oy = -32.0 + bob
	fill_ellipse(Vector2(ox + 24, 4), Vector2(28, 7), shadow_c)
	draw_rect(Rect2(ox + 8, oy + 32, 8, 20), fur)
	draw_rect(Rect2(ox + 18, oy + 32, 8, 20), fur)
	draw_rect(Rect2(ox + 30, oy + 32, 8, 20), fur)
	draw_rect(Rect2(ox + 40, oy + 32, 8, 20), fur)
	fill_ellipse(Vector2(ox + 24, oy + 24), Vector2(24, 14), fur)
	fill_ellipse(Vector2(ox + 6, oy + 12), Vector2(12, 9), fur)
	draw_rect(Rect2(ox - 2, oy + 14, 12, 6), thorn)
	draw_circle(Vector2(ox + 5, oy + 10), 2, eye)
	for i in 4:
		var sx = ox + 12 + i * 8
		var spike := PackedVector2Array([Vector2(sx,oy+10), Vector2(sx+4,oy-2), Vector2(sx+8,oy+10)])
		draw_colored_polygon(spike, thorn)


func _draw_relic_enforcer(bob: float) -> void:
	var hood = Color(0.10, 0.12, 0.15)
	var trim = Color(0.62, 0.54, 0.26)
	var skin = Color(0.66, 0.56, 0.44)
	var case_c = Color(0.24, 0.16, 0.10)
	var rune = Color(0.40, 0.86, 0.72, 0.75 + sin(idle_time * 3.0) * 0.15)
	var shadow_c = Color(0, 0, 0, 0.18)
	var ox = -18.0; var oy = -72.0 + bob
	fill_ellipse(Vector2(ox + 18, 4), Vector2(22, 7), shadow_c)
	draw_rect(Rect2(ox + 5, oy + 86, 11, 24), hood)
	draw_rect(Rect2(ox + 20, oy + 86, 11, 24), hood)
	draw_rect(Rect2(ox + 3, oy + 44, 30, 43), hood)
	draw_rect(Rect2(ox + 3, oy + 44, 30, 4), trim)
	draw_rect(Rect2(ox - 5, oy + 48, 8, 28), hood)
	draw_rect(Rect2(ox + 33, oy + 48, 8, 28), hood)
	draw_rect(Rect2(ox + 41, oy + 52, 15, 24), case_c)
	draw_rect(Rect2(ox + 44, oy + 58, 9, 10), rune)
	fill_ellipse(Vector2(ox + 18, oy + 29), Vector2(12, 11), skin)
	draw_rect(Rect2(ox + 8, oy + 17, 20, 8), hood)


func _draw_shrine_sentinel(bob: float) -> void:
	var stone = Color(0.50, 0.52, 0.56)
	var crack = Color(0.26, 0.30, 0.34)
	var rune = Color(0.74, 0.86, 1.0, 0.86 + sin(idle_time * 3.2) * 0.1)
	var shadow_c = Color(0, 0, 0, 0.22)
	var ox = -22.0; var oy = -74.0 + bob
	fill_ellipse(Vector2(ox + 22, 4), Vector2(26, 8), shadow_c)
	draw_rect(Rect2(ox + 7, oy + 88, 12, 24), stone)
	draw_rect(Rect2(ox + 23, oy + 88, 12, 24), stone)
	draw_rect(Rect2(ox + 4, oy + 44, 36, 46), stone)
	draw_rect(Rect2(ox - 6, oy + 48, 10, 30), stone)
	draw_rect(Rect2(ox + 40, oy + 48, 10, 30), stone)
	draw_line(Vector2(ox+14,oy+52), Vector2(ox+20,oy+74), crack, 2)
	draw_line(Vector2(ox+28,oy+50), Vector2(ox+24,oy+72), crack, 2)
	draw_rect(Rect2(ox + 13, oy + 22, 18, 20), stone)
	draw_rect(Rect2(ox + 21, oy + 54, 2, 18), rune)
	draw_rect(Rect2(ox + 17, oy + 58, 10, 2), rune)


func _draw_caravan_raider(bob: float) -> void:
	var cloth = Color(0.36, 0.22, 0.12)
	var leather = Color(0.22, 0.16, 0.10)
	var skin = Color(0.72, 0.56, 0.42)
	var arrow = Color(0.76, 0.80, 0.86)
	var fire = Color(0.94, 0.42, 0.14, 0.75 + sin(idle_time * 4.0) * 0.2)
	var shadow_c = Color(0, 0, 0, 0.17)
	var ox = -18.0; var oy = -66.0 + bob
	fill_ellipse(Vector2(ox + 18, 4), Vector2(20, 6), shadow_c)
	draw_rect(Rect2(ox + 5, oy + 82, 10, 22), leather)
	draw_rect(Rect2(ox + 18, oy + 82, 10, 22), leather)
	draw_rect(Rect2(ox + 3, oy + 44, 26, 39), cloth)
	draw_rect(Rect2(ox - 4, oy + 46, 8, 25), cloth)
	draw_rect(Rect2(ox + 29, oy + 46, 8, 25), cloth)
	draw_line(Vector2(ox+37,oy+24), Vector2(ox+48,oy+72), arrow, 2)
	draw_line(Vector2(ox+34,oy+36), Vector2(ox+43,oy+36), leather, 2)
	fill_ellipse(Vector2(ox + 16, oy + 28), Vector2(12, 10), skin)
	draw_circle(Vector2(ox + 44, oy + 20), 5, fire)


func _draw_oath_champion(bob: float) -> void:
	var armor = Color(0.24, 0.26, 0.34)
	var tabard = Color(0.58, 0.12, 0.14)
	var sigil = Color(0.90, 0.82, 0.28)
	var steel = Color(0.78, 0.82, 0.90)
	var skin = Color(0.70, 0.60, 0.50)
	var shadow_c = Color(0, 0, 0, 0.20)
	var ox = -22.0; var oy = -76.0 + bob
	fill_ellipse(Vector2(ox + 22, 4), Vector2(25, 8), shadow_c)
	draw_rect(Rect2(ox + 7, oy + 88, 12, 24), armor)
	draw_rect(Rect2(ox + 23, oy + 88, 12, 24), armor)
	draw_rect(Rect2(ox + 5, oy + 44, 33, 45), armor)
	draw_rect(Rect2(ox + 5, oy + 56, 33, 13), tabard)
	draw_rect(Rect2(ox - 5, oy + 48, 10, 29), armor)
	draw_rect(Rect2(ox + 38, oy + 48, 10, 29), armor)
	draw_rect(Rect2(ox + 49, oy + 30, 4, 52), armor)
	var blade := PackedVector2Array([
		Vector2(ox+51,oy+26), Vector2(ox+61,oy+28), Vector2(ox+58,oy+76), Vector2(ox+48,oy+74)
	])
	draw_colored_polygon(blade, steel)
	fill_ellipse(Vector2(ox + 21, oy + 28), Vector2(13, 11), skin)
	draw_rect(Rect2(ox + 14, oy + 61, 15, 4), sigil)
	draw_rect(Rect2(ox + 19, oy + 56, 5, 14), sigil)


func _draw_debt_collector(bob: float) -> void:
	var coat = Color(0.14, 0.14, 0.16)
	var plate = Color(0.34, 0.34, 0.38)
	var wax = Color(0.72, 0.16, 0.14)
	var chain = Color(0.62, 0.60, 0.54)
	var skin = Color(0.64, 0.56, 0.48)
	var shadow_c = Color(0, 0, 0, 0.18)
	var ox = -20.0; var oy = -78.0 + bob
	fill_ellipse(Vector2(ox + 20, 4), Vector2(23, 7), shadow_c)
	draw_rect(Rect2(ox + 6, oy + 90, 10, 25), coat)
	draw_rect(Rect2(ox + 20, oy + 90, 10, 25), coat)
	draw_rect(Rect2(ox + 3, oy + 46, 30, 44), coat)
	draw_rect(Rect2(ox + 3, oy + 46, 30, 5), plate)
	draw_rect(Rect2(ox - 4, oy + 50, 8, 28), coat)
	draw_rect(Rect2(ox + 33, oy + 50, 8, 28), coat)
	draw_line(Vector2(ox+40,oy+52), Vector2(ox+52,oy+76), chain, 2)
	draw_rect(Rect2(ox + 43, oy + 56, 10, 12), wax)
	fill_ellipse(Vector2(ox + 18, oy + 31), Vector2(12, 11), skin)
	draw_rect(Rect2(ox + 8, oy + 19, 20, 8), coat)


func _draw_night_scout(bob: float) -> void:
	var cloak = Color(0.12, 0.18, 0.14)
	var leather = Color(0.20, 0.24, 0.18)
	var skin = Color(0.66, 0.56, 0.46)
	var eye = Color(0.86, 0.88, 0.70)
	var shadow_c = Color(0, 0, 0, 0.16)
	var ox = -16.0; var oy = -62.0 + bob
	fill_ellipse(Vector2(ox + 16, 4), Vector2(18, 6), shadow_c)
	draw_rect(Rect2(ox + 5, oy + 78, 9, 22), leather)
	draw_rect(Rect2(ox + 17, oy + 78, 9, 22), leather)
	draw_rect(Rect2(ox + 3, oy + 42, 24, 37), cloak)
	draw_rect(Rect2(ox - 3, oy + 45, 7, 23), cloak)
	draw_rect(Rect2(ox + 27, oy + 45, 7, 23), cloak)
	fill_ellipse(Vector2(ox + 15, oy + 29), Vector2(11, 10), skin)
	draw_rect(Rect2(ox + 6, oy + 20, 18, 7), cloak)
	draw_circle(Vector2(ox + 11, oy + 30), 2, eye)
	draw_circle(Vector2(ox + 18, oy + 30), 2, eye)


func _draw_night_stalker(bob: float) -> void:
	var cloak = Color(0.08, 0.10, 0.12)
	var edge = Color(0.20, 0.24, 0.30)
	var steel = Color(0.74, 0.80, 0.90)
	var eye = Color(0.92, 0.30, 0.18)
	var shadow_c = Color(0, 0, 0, 0.22)
	var ox = -20.0; var oy = -78.0 + bob
	fill_ellipse(Vector2(ox + 20, 4), Vector2(24, 8), shadow_c)
	draw_rect(Rect2(ox + 6, oy + 90, 10, 24), cloak)
	draw_rect(Rect2(ox + 20, oy + 90, 10, 24), cloak)
	var coat_pts := PackedVector2Array([
		Vector2(ox+3, oy+44), Vector2(ox+33, oy+44),
		Vector2(ox+45, oy+104), Vector2(ox-9, oy+104)
	])
	draw_colored_polygon(coat_pts, cloak)
	draw_polyline(coat_pts, edge, 1.5)
	draw_rect(Rect2(ox - 18, oy + 54, 3, 56), steel)
	var tip := PackedVector2Array([Vector2(ox-16,oy+50), Vector2(ox-12,oy+56), Vector2(ox-20,oy+56)])
	draw_colored_polygon(tip, steel)
	draw_rect(Rect2(ox + 7, oy + 18, 22, 8), edge)
	draw_rect(Rect2(ox + 11, oy + 30, 14, 4), Color(0, 0, 0, 0.85))
	draw_circle(Vector2(ox + 14, oy + 32), 2, eye)
	draw_circle(Vector2(ox + 22, oy + 32), 2, eye)
