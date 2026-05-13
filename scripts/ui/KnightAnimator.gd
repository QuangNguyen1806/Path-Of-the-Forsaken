extends Node2D

const BLOCK_MIN_VISIBLE_SEC := 0.55

var animation: String = "idle"

var _dead_locked: bool = false
var _block_hold: bool = false
var _queued_skill_name: String = ""
var _block_started_ms: int = 0
var _state_time: float = 0.0
var _facing: float = 1.0
var _attack_kick: float = 0.0
var _hurt_kick: float = 0.0


func _ready() -> void:
	play_idle()


func _process(delta: float) -> void:
	_state_time += delta
	if _attack_kick > 0.0:
		_attack_kick = maxf(0.0, _attack_kick - delta * 4.5)
	if _hurt_kick > 0.0:
		_hurt_kick = maxf(0.0, _hurt_kick - delta * 7.5)
	queue_redraw()


func _draw() -> void:
	var bob: float = sin(_state_time * 3.2) * 2.2 if not _dead_locked else 0.0
	var lean: float = _attack_kick * 18.0 * _facing - _hurt_kick * 10.0
	var root := Vector2(0.0, bob)

	var steel := Color(0.58, 0.63, 0.70)
	var steel_dark := Color(0.28, 0.33, 0.40)
	var gold := Color(0.84, 0.70, 0.20)
	var skin := Color(0.91, 0.77, 0.62)

	# Body is intentionally connected (head->torso->hips->legs, shoulders->arms).
	var torso := Rect2(root + Vector2(-16.0 + lean * 0.2, -34.0), Vector2(32.0, 40.0))
	var neck := Rect2(root + Vector2(-5.0 + lean * 0.25, -42.0), Vector2(10.0, 8.0))
	var head := Rect2(root + Vector2(-12.0 + lean * 0.35, -66.0), Vector2(24.0, 24.0))
	var hip := Rect2(root + Vector2(-14.0 + lean * 0.15, 6.0), Vector2(28.0, 8.0))

	var leg_l := Rect2(root + Vector2(-12.0 + lean * 0.1, 14.0), Vector2(10.0, 24.0))
	var leg_r := Rect2(root + Vector2(2.0 + lean * 0.1, 14.0), Vector2(10.0, 24.0))

	var shield_arm := Rect2(root + Vector2(-24.0 + lean * 0.15, -30.0), Vector2(8.0, 24.0))
	var sword_arm := Rect2(root + Vector2(16.0 + lean * 0.15, -30.0), Vector2(8.0, 24.0))

	draw_rect(leg_l, steel_dark)
	draw_rect(leg_r, steel_dark)
	draw_rect(hip, steel_dark)
	draw_rect(torso, steel)
	draw_rect(neck, skin)
	draw_rect(head, steel)

	draw_rect(shield_arm, steel)
	draw_rect(sword_arm, steel)

	# Shield connected to left arm.
	var shield := Rect2(root + Vector2(-40.0 + lean * 0.1, -30.0), Vector2(16.0, 26.0))
	draw_rect(shield, steel_dark)
	draw_rect(Rect2(shield.position + Vector2(6.0, 9.0), Vector2(4.0, 8.0)), gold)

	# Sword connected to right arm.
	var sword_hilt := Rect2(root + Vector2(22.0 + lean * 0.35, -14.0), Vector2(12.0, 4.0))
	var sword_blade := Rect2(root + Vector2(28.0 + lean * 0.5, -44.0), Vector2(3.0, 32.0))
	draw_rect(sword_hilt, gold)
	draw_rect(sword_blade, steel_dark)

	# Helmet details.
	draw_rect(Rect2(head.position + Vector2(0.0, 0.0), Vector2(24.0, 4.0)), gold)
	draw_rect(Rect2(head.position + Vector2(3.0, 10.0), Vector2(18.0, 4.0)), steel_dark)

	if _block_hold and not _dead_locked:
		# Raise shield and brace.
		var block_overlay := Rect2(root + Vector2(-46.0, -40.0), Vector2(22.0, 36.0))
		draw_rect(block_overlay, Color(0.35, 0.42, 0.55, 0.7))

	if _dead_locked:
		# Draw fallen silhouette.
		var fallen := Rect2(Vector2(-30.0, 22.0), Vector2(52.0, 12.0))
		draw_rect(fallen, Color(0.22, 0.24, 0.28))


func play_idle() -> void:
	if _dead_locked:
		return
	_block_hold = false
	animation = "idle"
	_queued_skill_name = ""


func play_block_hold() -> void:
	if _dead_locked:
		return
	_block_hold = true
	animation = "defend"
	_block_started_ms = Time.get_ticks_msec()


func clear_block_hold() -> void:
	if _dead_locked or not _block_hold:
		return
	var elapsed_sec: float = float(Time.get_ticks_msec() - _block_started_ms) / 1000.0
	if elapsed_sec < BLOCK_MIN_VISIBLE_SEC:
		await get_tree().create_timer(BLOCK_MIN_VISIBLE_SEC - elapsed_sec).timeout
	_block_hold = false
	animation = "idle"


func play_hurt_once() -> void:
	if _dead_locked or _block_hold:
		return
	animation = "hurt"
	_hurt_kick = 1.0
	await get_tree().create_timer(0.12).timeout
	if not _dead_locked and not _block_hold:
		animation = "idle"


func play_dead_hold_last_frame() -> void:
	_dead_locked = true
	_block_hold = false
	animation = "dead"
	_attack_kick = 0.0
	_hurt_kick = 0.0


func face_toward(direction_x: float) -> void:
	if direction_x < 0.0:
		_facing = -1.0
	elif direction_x > 0.0:
		_facing = 1.0
	scale.x = abs(scale.x) * _facing


func play_skill_animation(skill_name: String) -> void:
	if _dead_locked:
		return
	if _block_hold:
		_block_hold = false
	animation = "attack"
	_attack_kick = 1.0

	match skill_name:
		"Double Trouble":
			await _attack_burst(0.09)
			await _attack_burst(0.09)
		"Devastating Strike":
			await _attack_burst(0.16)
		"Stab":
			await _attack_burst(0.08)
		_:
			await _attack_burst(0.10)

	if not _dead_locked and not _block_hold:
		animation = "idle"
		if not _queued_skill_name.is_empty():
			var queued := _queued_skill_name
			_queued_skill_name = ""
			await play_skill_animation(queued)


func _attack_burst(duration: float) -> void:
	_attack_kick = 1.0
	await get_tree().create_timer(duration).timeout


func is_dead_locked() -> bool:
	return _dead_locked
