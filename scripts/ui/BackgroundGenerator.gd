# BackgroundGenerator — draws a layered parallax background in pure GDScript.
# Spawn as a child of your scene and move_child(bg, 0) to put it behind everything.
# Set encounter_index (0-6) for different palettes. Set is_camp=true for the camp tint.
extends Node2D

var encounter_index: int = 0
var is_camp: bool = false

func _ready() -> void:
	z_index = -100

# No _process needed — static background.
func _draw() -> void:
	var vp = get_viewport_rect()
	var W = vp.size.x
	var H = vp.size.y

	# Pick palette by encounter
	var palettes = [
		# 0 forest day
		{"sky_top": Color(0.40,0.62,0.90), "sky_bot": Color(0.72,0.86,1.00),
		 "mtn": Color(0.38,0.48,0.34), "mtn2": Color(0.26,0.36,0.22),
		 "ground": Color(0.22,0.40,0.16), "ground2": Color(0.30,0.52,0.20)},
		# 1 dusk
		{"sky_top": Color(0.18,0.12,0.30), "sky_bot": Color(0.80,0.38,0.18),
		 "mtn": Color(0.28,0.18,0.28), "mtn2": Color(0.18,0.10,0.20),
		 "ground": Color(0.15,0.10,0.10), "ground2": Color(0.22,0.14,0.12)},
		# 2 cavern
		{"sky_top": Color(0.08,0.08,0.12), "sky_bot": Color(0.12,0.10,0.18),
		 "mtn": Color(0.18,0.14,0.22), "mtn2": Color(0.10,0.08,0.14),
		 "ground": Color(0.14,0.10,0.12), "ground2": Color(0.20,0.14,0.16)},
		# 3 snow
		{"sky_top": Color(0.55,0.65,0.82), "sky_bot": Color(0.88,0.92,1.00),
		 "mtn": Color(0.80,0.86,0.92), "mtn2": Color(0.66,0.72,0.82),
		 "ground": Color(0.90,0.94,1.00), "ground2": Color(0.75,0.80,0.88)},
		# 4 volcanic
		{"sky_top": Color(0.10,0.06,0.04), "sky_bot": Color(0.40,0.16,0.06),
		 "mtn": Color(0.22,0.10,0.06), "mtn2": Color(0.14,0.06,0.04),
		 "ground": Color(0.18,0.08,0.04), "ground2": Color(0.30,0.12,0.06)},
		# 5 twilight
		{"sky_top": Color(0.12,0.06,0.20), "sky_bot": Color(0.55,0.22,0.50),
		 "mtn": Color(0.20,0.10,0.26), "mtn2": Color(0.12,0.06,0.16),
		 "ground": Color(0.10,0.06,0.12), "ground2": Color(0.16,0.08,0.18)},
		# 6 boss void
		{"sky_top": Color(0.04,0.02,0.06), "sky_bot": Color(0.16,0.04,0.04),
		 "mtn": Color(0.20,0.04,0.04), "mtn2": Color(0.12,0.02,0.02),
		 "ground": Color(0.10,0.02,0.02), "ground2": Color(0.18,0.04,0.04)},
	]

	var idx = clamp(encounter_index, 0, palettes.size()-1)
	var p = palettes[idx]
	if is_camp:
		# Slightly darken / warm everything for camp
		for key in p:
			p[key] = p[key].darkened(0.15)

	# Sky gradient (two rects approximate a gradient)
	draw_rect(Rect2(0, 0, W, H*0.5), p["sky_top"])
	draw_rect(Rect2(0, H*0.35, W, H*0.3), p["sky_bot"])

	# Stars (dark scenes)
	if p["sky_top"].get_luminance() < 0.25:
		var rng = RandomNumberGenerator.new()
		rng.seed = encounter_index * 1337
		for i in 60:
			var sx = rng.randf_range(0, W)
			var sy = rng.randf_range(0, H * 0.55)
			var sr = rng.randf_range(0.8, 2.2)
			draw_circle(Vector2(sx, sy), sr, Color(1,1,1, rng.randf_range(0.4,0.9)))

	# Far mountains
	var mtn_pts = PackedVector2Array()
	mtn_pts.append(Vector2(0, H))
	var rng2 = RandomNumberGenerator.new()
	rng2.seed = encounter_index * 999 + 1
	var x_step = W / 10.0
	for i in 11:
		var mx = i * x_step
		var my = H * rng2.randf_range(0.28, 0.52)
		mtn_pts.append(Vector2(mx, my))
	mtn_pts.append(Vector2(W, H))
	draw_colored_polygon(mtn_pts, p["mtn"])

	# Near mountains / hills
	var hill_pts = PackedVector2Array()
	hill_pts.append(Vector2(0, H))
	var rng3 = RandomNumberGenerator.new()
	rng3.seed = encounter_index * 777 + 2
	for i in 11:
		var hx = i * x_step
		var hy = H * rng3.randf_range(0.46, 0.62)
		hill_pts.append(Vector2(hx, hy))
	hill_pts.append(Vector2(W, H))
	draw_colored_polygon(hill_pts, p["mtn2"])

	# Ground
	draw_rect(Rect2(0, H*0.62, W, H*0.38), p["ground"])
	# Ground highlight strip
	draw_rect(Rect2(0, H*0.62, W, H*0.04), p["ground2"])

	# Atmospheric fog at horizon
	var fog = p["sky_bot"]
	fog.a = 0.22
	draw_rect(Rect2(0, H*0.50, W, H*0.14), fog)
