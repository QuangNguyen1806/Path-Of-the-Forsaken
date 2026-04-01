# EnemySprite — draws different enemy types using Godot's 2D draw API.
# Attach as a child Node2D of an Enemy node.
# Set sprite_type before _ready: "thug", "archer", "goblin", "orc",
#   "mage", "troll", "death_knight", "assassin", "colossus", "boss"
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
		_:             _draw_thug(bob)

# -------- helpers --------

func draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var pts = PackedVector2Array()
	for i in 32:
		var angle = i * TAU / 32.0
		pts.append(center + Vector2(cos(angle)*radii.x, sin(angle)*radii.y))
	draw_colored_polygon(pts, color)

func draw_diamond(center: Vector2, w: float, h: float, color: Color) -> void:
	var pts = PackedVector2Array([
		center + Vector2(0,-h), center + Vector2(w,0),
		center + Vector2(0,h),  center + Vector2(-w,0)
	])
	draw_colored_polygon(pts, color)

# -------- enemy types --------

func _draw_thug(bob: float) -> void:
	var brown      = Color(0.40, 0.25, 0.12)
	var dark_brown = Color(0.22, 0.14, 0.06)
	var skin       = Color(0.88, 0.70, 0.52)
	var shadow_c   = Color(0,0,0,0.15)
	var ox = -14.0; var oy = -50.0 + bob
	draw_ellipse(Vector2(ox+14,24), Vector2(18,6), shadow_c)
	draw_rect(Rect2(ox+4,  oy+68, 10,20), dark_brown)
	draw_rect(Rect2(ox+14, oy+68, 10,20), dark_brown)
	draw_rect(Rect2(ox+2,  oy+36, 24,34), brown)
	draw_rect(Rect2(ox-4,  oy+38,  8,22), brown)
	draw_rect(Rect2(ox+24, oy+38,  8,22), brown)
	draw_rect(Rect2(ox+36, oy+30,  4,40), dark_brown)  # club
	draw_rect(Rect2(ox+33, oy+28, 10,10), dark_brown)
	draw_rect(Rect2(ox+8,  oy+26, 12,12), skin)         # head
	draw_rect(Rect2(ox+6,  oy+14, 16,14), brown)        # hair/hood

func _draw_archer(bob: float) -> void:
	var green      = Color(0.22, 0.42, 0.18)
	var dark_green = Color(0.14, 0.26, 0.10)
	var skin       = Color(0.90, 0.74, 0.56)
	var shadow_c   = Color(0,0,0,0.15)
	var ox = -12.0; var oy = -52.0 + bob
	draw_ellipse(Vector2(ox+12,24), Vector2(16,5), shadow_c)
	draw_rect(Rect2(ox+3,  oy+68, 9,20), dark_green)
	draw_rect(Rect2(ox+14, oy+68, 9,20), dark_green)
	draw_rect(Rect2(ox+2,  oy+36, 22,34), green)
	draw_rect(Rect2(ox-2,  oy+38,  6,20), green)
	draw_rect(Rect2(ox+22, oy+38,  6,20), green)
	# Bow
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
	draw_ellipse(Vector2(ox+10,20), Vector2(14,5), shadow_c)
	draw_rect(Rect2(ox+2,  oy+52, 8,16), dark_g)
	draw_rect(Rect2(ox+12, oy+52, 8,16), dark_g)
	draw_rect(Rect2(ox+1,  oy+28,20,26), goblin_green)
	draw_rect(Rect2(ox-4,  oy+30, 6,16), goblin_green)
	draw_rect(Rect2(ox+20, oy+30, 6,16), goblin_green)
	# Big head
	draw_ellipse(Vector2(ox+10,oy+16), Vector2(12,11), goblin_green)
	# Eyes
	draw_circle(Vector2(ox+5, oy+14), 3, yellow_eye)
	draw_circle(Vector2(ox+15, oy+14), 3, yellow_eye)
	draw_circle(Vector2(ox+5, oy+14), 1.5, dark_g)
	draw_circle(Vector2(ox+15, oy+14), 1.5, dark_g)
	# Ears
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
	draw_ellipse(Vector2(ox+20,28), Vector2(24,7), shadow_c)
	# Big legs
	draw_rect(Rect2(ox+5,  oy+84, 14,28), armor_gray)
	draw_rect(Rect2(ox+22, oy+84, 14,28), armor_gray)
	# Bulky torso
	draw_rect(Rect2(ox+2,  oy+44, 36,42), armor_gray)
	draw_rect(Rect2(ox+2,  oy+44, 36, 6), dark_a)
	# Arms
	draw_rect(Rect2(ox-8,  oy+46, 12,30), orc_skin)
	draw_rect(Rect2(ox+36, oy+46, 12,30), orc_skin)
	# Axe
	draw_rect(Rect2(ox+50, oy+26,  6,48), dark_a)
	var axe = PackedVector2Array([
		Vector2(ox+50,oy+26), Vector2(ox+68,oy+32),
		Vector2(ox+66,oy+52), Vector2(ox+50,oy+50)
	])
	draw_colored_polygon(axe, armor_gray)
	# Head
	draw_ellipse(Vector2(ox+20,oy+28), Vector2(16,14), orc_skin)
	# Eyes
	draw_circle(Vector2(ox+13,oy+26), 3, red_eye)
	draw_circle(Vector2(ox+27,oy+26), 3, red_eye)
	# Tusks
	draw_rect(Rect2(ox+13,oy+36, 4,8), Color.WHITE)
	draw_rect(Rect2(ox+23,oy+36, 4,8), Color.WHITE)

func _draw_mage(bob: float) -> void:
	var robe      = Color(0.28, 0.16, 0.48)
	var robe_dark = Color(0.16, 0.08, 0.28)
	var skin      = Color(0.88, 0.74, 0.60)
	var magic     = Color(0.55, 0.20, 0.90, 0.85 + sin(idle_time*4)*0.15)
	var shadow_c  = Color(0,0,0,0.14)
	var ox = -12.0; var oy = -58.0 + bob
	draw_ellipse(Vector2(ox+12,26), Vector2(16,5), shadow_c)
	# Robe (triangular)
	var robe_pts = PackedVector2Array([
		Vector2(ox+12,oy+36), Vector2(ox+28,oy+36),
		Vector2(ox+32,oy+88), Vector2(ox-4, oy+88)
	])
	draw_colored_polygon(robe_pts, robe)
	draw_polyline(robe_pts, robe_dark, 2)
	# Arms
	draw_rect(Rect2(ox-4, oy+38, 8,24), robe)
	draw_rect(Rect2(ox+20,oy+38, 8,24), robe)
	# Staff
	draw_rect(Rect2(ox+32,oy+18, 4,70), robe_dark)
	draw_circle(Vector2(ox+34,oy+14), 8, magic)
	draw_circle(Vector2(ox+34,oy+14), 4, Color.WHITE)
	# Head
	draw_rect(Rect2(ox+6,oy+20, 14,18), skin)
	# Hat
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
	draw_ellipse(Vector2(ox+24,30), Vector2(28,8), shadow_c)
	# Massive legs
	draw_rect(Rect2(ox+6,  oy+92, 18,30), dark_t)
	draw_rect(Rect2(ox+28, oy+92, 18,30), dark_t)
	# Huge torso
	draw_rect(Rect2(ox+2,  oy+44, 44,50), troll_skin)
	# Arms — very wide
	draw_rect(Rect2(ox-14, oy+46, 18,40), troll_skin)
	draw_rect(Rect2(ox+44, oy+46, 18,40), troll_skin)
	# Fists
	draw_ellipse(Vector2(ox-6,oy+90), Vector2(12,10), dark_t)
	draw_ellipse(Vector2(ox+54,oy+90), Vector2(12,10), dark_t)
	# Big head
	draw_ellipse(Vector2(ox+24,oy+28), Vector2(20,18), troll_skin)
	draw_circle(Vector2(ox+16,oy+26), 4, red_e)
	draw_circle(Vector2(ox+32,oy+26), 4, red_e)
	# Horns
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
	draw_ellipse(Vector2(ox+20,26), Vector2(24,7), shadow_c)
	draw_rect(Rect2(ox+6,  oy+80, 12,24), dark_steel)
	draw_rect(Rect2(ox+22, oy+80, 12,24), dark_steel)
	draw_rect(Rect2(ox+4,  oy+42, 32,40), dark_steel)
	draw_rect(Rect2(ox+4,  oy+42, 32, 5), red_trim)
	draw_rect(Rect2(ox-4,  oy+44, 10,28), dark_steel)
	draw_rect(Rect2(ox+34, oy+44, 10,28), dark_steel)
	# Death sword
	draw_rect(Rect2(ox+48, oy+24, 5,60), dark_steel)
	draw_rect(Rect2(ox+40, oy+54, 22, 5), red_trim)
	draw_diamond(Vector2(ox+50,oy+20), 8, 14, glow)
	# Skull helmet
	draw_rect(Rect2(ox+8,  oy+10, 24,30), dark_steel)
	draw_rect(Rect2(ox+10, oy+24, 20, 6), Color(0,0,0,0.8))  # eye slit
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
	draw_ellipse(Vector2(ox+14,24), Vector2(17,6), shadow_c)
	draw_rect(Rect2(ox+3,  oy+68, 10,22), black)
	draw_rect(Rect2(ox+16, oy+68, 10,22), black)
	draw_rect(Rect2(ox+2,  oy+36, 24,34), black)
	draw_rect(Rect2(ox-2,  oy+38,  7,24), dark_gray)
	draw_rect(Rect2(ox+24, oy+38,  7,24), dark_gray)
	# Dual daggers
	draw_rect(Rect2(ox-10, oy+40,  3,28), blade_c)
	draw_rect(Rect2(ox+36, oy+40,  3,28), blade_c)
	draw_rect(Rect2(ox-13, oy+44,  9, 3), dark_gray)
	draw_rect(Rect2(ox+33, oy+44,  9, 3), dark_gray)
	# Head with mask
	draw_ellipse(Vector2(ox+14,oy+22), Vector2(12,11), dark_gray)
	draw_rect(Rect2(ox+5, oy+24, 18, 6), black)   # mask
	draw_circle(Vector2(ox+9, oy+27), 2, red_e)
	draw_circle(Vector2(ox+19,oy+27), 2, red_e)

func _draw_colossus(bob: float) -> void:
	var bone      = Color(0.88, 0.84, 0.72)
	var bone_dark = Color(0.55, 0.50, 0.40)
	var marrow    = Color(0.92, 0.88, 0.78)
	var shadow_c  = Color(0,0,0,0.22)
	var ox = -28.0; var oy = -78.0 + bob
	draw_ellipse(Vector2(ox+28,34), Vector2(34,9), shadow_c)
	# Thick legs
	draw_rect(Rect2(ox+8,  oy+96, 20,32), bone_dark)
	draw_rect(Rect2(ox+30, oy+96, 20,32), bone_dark)
	# Ribcage torso
	draw_rect(Rect2(ox+4,  oy+46, 48,52), bone)
	for i in 4:
		draw_line(Vector2(ox+4,oy+54+i*10), Vector2(ox+52,oy+54+i*10), bone_dark, 2)
	draw_line(Vector2(ox+28,oy+46), Vector2(ox+28,oy+98), bone_dark, 3)
	# Wide arms with giant fists
	draw_rect(Rect2(ox-18, oy+48, 24,38), bone)
	draw_rect(Rect2(ox+52, oy+48, 24,38), bone)
	draw_ellipse(Vector2(ox-8, oy+94), Vector2(18,14), bone_dark)
	draw_ellipse(Vector2(ox+64,oy+94), Vector2(18,14), bone_dark)
	# Skull head
	draw_ellipse(Vector2(ox+28,oy+28), Vector2(22,20), bone)
	draw_ellipse(Vector2(ox+18,oy+28), Vector2(8,6), Color(0,0,0,0.9))
	draw_ellipse(Vector2(ox+38,oy+28), Vector2(8,6), Color(0,0,0,0.9))
	draw_ellipse(Vector2(ox+18,oy+28), Vector2(5,4), marrow)
	draw_ellipse(Vector2(ox+38,oy+28), Vector2(5,4), marrow)

func _draw_boss(bob: float) -> void:
	var crimson    = Color(0.70, 0.05, 0.05)
	var black_a    = Color(0.08, 0.06, 0.10)
	var glow_r     = Color(0.90, 0.20, 0.10, 0.8 + sin(idle_time*2)*0.2)
	var gold_b     = Color(0.85, 0.68, 0.10)
	var shadow_c   = Color(0,0,0,0.30)
	var ox = -28.0; var oy = -80.0 + bob
	draw_ellipse(Vector2(ox+28,36), Vector2(34,9), shadow_c)
	# Cape
	var cape = PackedVector2Array([
		Vector2(ox+4,oy+36), Vector2(ox+52,oy+36),
		Vector2(ox+60,oy+110), Vector2(ox-4,oy+110)
	])
	draw_colored_polygon(cape, crimson)
	# Legs
	draw_rect(Rect2(ox+8,  oy+90, 16,30), black_a)
	draw_rect(Rect2(ox+28, oy+90, 16,30), black_a)
	# Armoured torso
	draw_rect(Rect2(ox+4,  oy+42, 44,50), black_a)
	draw_rect(Rect2(ox+4,  oy+42, 44, 6), crimson)
	draw_rect(Rect2(ox+20, oy+42,  4,50), crimson)
	# Huge arms
	draw_rect(Rect2(ox-6,  oy+44, 12,34), black_a)
	draw_rect(Rect2(ox+46, oy+44, 12,34), black_a)
	# Great sword
	draw_rect(Rect2(ox+60, oy+14,  8,80), black_a)
	draw_rect(Rect2(ox+48, oy+58, 32, 8), crimson)  # crossguard
	draw_diamond(Vector2(ox+64,oy+10), 12, 18, glow_r)
	# Shoulder spikes
	var sp1 = PackedVector2Array([Vector2(ox-6,oy+44),Vector2(ox-18,oy+32),Vector2(ox+6,oy+46)])
	var sp2 = PackedVector2Array([Vector2(ox+58,oy+44),Vector2(ox+70,oy+32),Vector2(ox+46,oy+46)])
	draw_colored_polygon(sp1, crimson)
	draw_colored_polygon(sp2, crimson)
	# Helmet
	draw_rect(Rect2(ox+8,  oy+8, 36,34), black_a)
	draw_rect(Rect2(ox+8,  oy+8, 36, 6), crimson)
	draw_rect(Rect2(ox+10, oy+24, 32, 7), Color(0,0,0,0.9))
	draw_circle(Vector2(ox+18,oy+27), 4, glow_r)
	draw_circle(Vector2(ox+34,oy+27), 4, glow_r)
	# Crown spikes
	for i in 5:
		var sx = ox + 10 + i * 8
		var spike = PackedVector2Array([Vector2(sx,oy+8),Vector2(sx+3,oy-4),Vector2(sx+6,oy+8)])
		draw_colored_polygon(spike, gold_b)
