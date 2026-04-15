extends AnimatedSprite2D

const SHEETS := {
	"idle": {"path": "res://resources/assets/sprites/knight/Idle.png", "frames": 4, "fps": 4.0, "loop": true},
	"attack_1": {"path": "res://resources/assets/sprites/knight/Attack 1.png", "frames": 5, "fps": 6.0, "loop": false},
	"attack_2": {"path": "res://resources/assets/sprites/knight/Attack 2.png", "frames": 5, "fps": 6.0, "loop": false},
	"attack_3": {"path": "res://resources/assets/sprites/knight/Attack 3.png", "frames": 4, "fps": 6.0, "loop": false},
	"run_attack": {"path": "res://resources/assets/sprites/knight/Run+Attack.png", "frames": 5, "fps": 6.0, "loop": false},
	"defend": {"path": "res://resources/assets/sprites/knight/Defend.png", "frames": 4, "fps": 4.0, "loop": false},
	"hurt": {"path": "res://resources/assets/sprites/knight/Hurt.png", "frames": 2, "fps": 5.0, "loop": false},
	"dead": {"path": "res://resources/assets/sprites/knight/Dead.png", "frames": 5, "fps": 4.0, "loop": false},
}

var _locked: bool = false
var _dead_locked: bool = false
var _block_hold: bool = false


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	centered = true
	offset = Vector2(0.0, -43.0)
	_build_sprite_frames()
	play_idle()


func play_idle() -> void:
	if _dead_locked:
		return
	_block_hold = false
	_locked = false
	if animation != "idle" or not is_playing():
		play("idle")


func play_block_hold() -> void:
	if _dead_locked:
		return
	_block_hold = true
	_locked = true
	play("defend")
	await animation_finished
	if _dead_locked:
		return
	stop()
	frame = maxi(0, sprite_frames.get_frame_count("defend") - 1)


func clear_block_hold() -> void:
	_block_hold = false
	if not _dead_locked:
		play_idle()


func play_hurt_once() -> void:
	if _dead_locked or _locked:
		return
	_locked = true
	play("hurt")
	await animation_finished
	if _dead_locked:
		return
	_locked = false
	if _block_hold:
		stop()
		frame = maxi(0, sprite_frames.get_frame_count("defend") - 1)
	else:
		play("idle")


func play_dead_hold_last_frame() -> void:
	_dead_locked = true
	_block_hold = false
	_locked = true
	play("dead")
	await animation_finished
	stop()
	frame = maxi(0, sprite_frames.get_frame_count("dead") - 1)


func face_toward(direction_x: float) -> void:
	if direction_x < 0.0:
		flip_h = true
	elif direction_x > 0.0:
		flip_h = false


func play_skill_animation(skill_name: String) -> void:
	if _dead_locked:
		return
	if _locked and not _block_hold:
		return
	_block_hold = false
	match skill_name:
		"Stab":
			await _play_once("attack_3")
		"Double Trouble":
			await _play_once("attack_1")
			if not _dead_locked:
				await _play_once("attack_2")
		"Devastating Strike":
			await _play_once("run_attack")
		_:
			await _play_once("attack_2")
	if not _dead_locked and not _block_hold:
		play("idle")


func _play_once(anim: String) -> void:
	_locked = true
	play(anim)
	await animation_finished
	_locked = false


func _build_sprite_frames() -> void:
	var frames := SpriteFrames.new()
	for anim_name in SHEETS.keys():
		var cfg: Dictionary = SHEETS[anim_name]
		var texture := load(String(cfg["path"])) as Texture2D
		if texture == null:
			push_warning("KnightAnimator: missing texture for %s" % anim_name)
			continue
		frames.add_animation(anim_name)
		frames.set_animation_speed(anim_name, float(cfg["fps"]))
		frames.set_animation_loop(anim_name, bool(cfg["loop"]))
		if anim_name == "idle":
			# Keep idle perfectly stable: use one centered frame from the 5-slice idle sheet.
			var idle_slice_count := 5
			var idle_frame_w: int = int(texture.get_width() / idle_slice_count)
			var idle_pick_index := 0
			var idle_atlas := AtlasTexture.new()
			idle_atlas.atlas = texture
			idle_atlas.region = Rect2(idle_pick_index * idle_frame_w, 0, idle_frame_w, texture.get_height())
			frames.add_frame(anim_name, idle_atlas)
			continue
		var count: int = maxi(1, int(cfg["frames"]))
		var frame_w: int = int(texture.get_width() / count)
		var frame_h: int = texture.get_height()
		for i in range(count):
			var atlas := AtlasTexture.new()
			atlas.atlas = texture
			atlas.region = Rect2(i * frame_w, 0, frame_w, frame_h)
			frames.add_frame(anim_name, atlas)
	sprite_frames = frames
