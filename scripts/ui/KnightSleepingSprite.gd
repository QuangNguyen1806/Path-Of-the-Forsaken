# KnightSleepingSprite — drawn sprite of the knight lying down asleep.
# Attach to any Node2D. The sprite draws relative to (0,0) with feet at
# the bottom-right (knight lies horizontally, head to the left).
#
# The ZZZ bubbles float upward and loop forever.
extends Node2D

var _t: float = 0.0

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()

func _draw() -> void:
	# ── body (horizontal, lying on right side) ────────────────────────────────
	var armor     = Color(0.30, 0.32, 0.38)
	var armor_hi  = Color(0.45, 0.48, 0.55)
	var skin      = Color(0.88, 0.72, 0.54)
	var dark_a    = Color(0.16, 0.17, 0.20)
	var gold_trim = Color(0.80, 0.65, 0.15)

	# torso — wide horizontal rectangle
	draw_rect(Rect2(-48, -14, 60, 22), armor)
	draw_rect(Rect2(-48, -14, 60,  4), armor_hi)   # shoulder highlight
	draw_rect(Rect2(-48, -14,  4, 22), dark_a)      # left edge shadow

	# legs (pointing right, slightly bent)
	draw_rect(Rect2(10, -10, 30, 12), armor)
	draw_rect(Rect2(36,  -6, 16, 10), armor)        # lower leg
	draw_rect(Rect2(50,  -4, 10,  8), dark_a)       # boot

	# arm resting on ground
	draw_rect(Rect2(-20,  6, 32, 10), armor)
	draw_rect(Rect2(  8,  8, 12,  8), skin)         # gauntlet gap / hand

	# head (helmet) lying on left
	draw_rect(Rect2(-68, -18, 24, 22), armor)
	draw_rect(Rect2(-68, -18, 24,  5), armor_hi)    # visor brow
	draw_rect(Rect2(-64, -12, 16,  6), dark_a)      # visor slit
	draw_rect(Rect2(-68, -18,  4, 22), dark_a)      # left shadow

	# gold trim on pauldron
	draw_rect(Rect2(-52, -18, 12,  4), gold_trim)

	# ground shadow
	var shadow_pts = PackedVector2Array()
	for i in 24:
		var a = i * TAU / 24.0
		shadow_pts.append(Vector2(-10 + cos(a)*62, 10 + sin(a)*8))
	draw_colored_polygon(shadow_pts, Color(0, 0, 0, 0.18))

	# ── ZZZ bubbles ───────────────────────────────────────────────────────────
	_draw_zzz()

func _draw_zzz() -> void:
	# Three Z's at staggered offsets, drifting upward in a loop
	var base_x = -55.0
	var base_y = -22.0

	for i in 3:
		var offset  = fmod(_t * 28.0 + i * 22.0, 66.0)   # 0..66 px upward loop
		var alpha   = 1.0 - (offset / 66.0)               # fade out as it rises
		var scale_f = 0.5 + (offset / 66.0) * 0.8         # grows as it rises
		var col     = Color(0.75, 0.90, 1.00, alpha * 0.85)
		var cx      = base_x - i * 8.0
		var cy      = base_y - offset

		# Draw a simple block-letter Z using lines
		var s = scale_f * 7.0
		draw_line(Vector2(cx - s, cy - s), Vector2(cx + s, cy - s), col, 2.0)  # top
		draw_line(Vector2(cx + s, cy - s), Vector2(cx - s, cy + s), col, 2.0)  # diagonal
		draw_line(Vector2(cx - s, cy + s), Vector2(cx + s, cy + s), col, 2.0)  # bottom
