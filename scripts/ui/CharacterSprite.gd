# CharacterSprite — draws the Knight using Godot's 2D draw API.
# No external assets needed. Attach as a child of the PlayerNode.
extends Node2D

var idle_time: float = 0.0

func _process(delta: float) -> void:
	idle_time += delta
	queue_redraw()

func _draw() -> void:
	var bob = sin(idle_time * 2.5) * 3.0  # gentle idle bob

	# ---- Colors ----
	var steel      = Color(0.55, 0.60, 0.66)
	var steel_dark = Color(0.30, 0.34, 0.40)
	var skin       = Color(0.92, 0.76, 0.60)
	var gold_trim  = Color(0.85, 0.70, 0.20)
	var shadow_c   = Color(0.0, 0.0, 0.0, 0.18)

	var ox = -22.0
	var oy = -60.0 + bob

	# Shadow
	fill_ellipse(Vector2(ox + 22, 28), Vector2(26, 8), shadow_c)

	# Legs
	draw_rect(Rect2(ox + 8,  oy + 80, 12, 26), steel_dark)
	draw_rect(Rect2(ox + 24, oy + 80, 12, 26), steel_dark)
	# Boots
	draw_rect(Rect2(ox + 7,  oy + 104, 14, 8), steel_dark)
	draw_rect(Rect2(ox + 23, oy + 104, 14, 8), steel_dark)

	# Body / Chest armour
	draw_rect(Rect2(ox + 6, oy + 44, 32, 38), steel)
	# Breast plate centre line
	draw_line(Vector2(ox+22, oy+44), Vector2(ox+22, oy+82), steel_dark, 2)
	# Gold trim on chest
	draw_rect(Rect2(ox + 6, oy + 44, 32, 5), gold_trim)

	# Arms
	draw_rect(Rect2(ox + -2, oy + 46, 10, 28), steel)
	draw_rect(Rect2(ox + 36, oy + 46, 10, 28), steel)
	# Gauntlets
	draw_rect(Rect2(ox + -3, oy + 72, 12, 10), steel_dark)
	draw_rect(Rect2(ox + 35, oy + 72, 12, 10), steel_dark)

	# Sword (right side)
	draw_rect(Rect2(ox + 50, oy + 40, 4, 50), steel_dark)    # blade
	draw_rect(Rect2(ox + 44, oy + 60, 16, 4), gold_trim)     # guard
	draw_rect(Rect2(ox + 51, oy + 35, 2, 8),  gold_trim)     # pommel tip

	# Shield (left side)
	draw_rect(Rect2(ox + -20, oy + 44, 20, 30), steel)
	draw_rect(Rect2(ox + -20, oy + 44, 20, 30), steel_dark, false, 2)
	draw_circle(Vector2(ox - 10, oy + 59), 5, gold_trim)

	# Neck
	draw_rect(Rect2(ox + 16, oy + 38, 12, 8), skin)

	# Head / Helmet
	draw_rect(Rect2(ox + 10, oy + 10, 24, 30), steel)
	# Visor slit
	draw_rect(Rect2(ox + 12, oy + 22, 20, 5), steel_dark)
	# Helmet crest
	draw_rect(Rect2(ox + 19, oy + 4, 6, 10), gold_trim)
	# Helmet trim
	draw_rect(Rect2(ox + 10, oy + 10, 24, 5), gold_trim)

func fill_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var pts = PackedVector2Array()
	for i in 32:
		var angle = i * TAU / 32.0
		pts.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(pts, color)
