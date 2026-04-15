extends AnimatedSprite2D

const DEBUG_ANIM := true
const BLOCK_MIN_VISIBLE_SEC := 0.55

const SHEETS := {
	# Idle intentionally slower than action animations.
	"idle": {"path": "res://resources/assets/sprites/knight/Idle.png", "frames": 4, "fps": 4.0, "loop": true},
	"attack_1": {"path": "res://resources/assets/sprites/knight/Attack 1.png", "frames": 5, "frame_w": 86, "fps": 12.0, "loop": false},
	"attack_2": {"path": "res://resources/assets/sprites/knight/Attack 2.png", "frames": 5, "frame_w": 86, "fps": 12.0, "loop": false},
	"attack_3": {"path": "res://resources/assets/sprites/knight/Attack 3.png", "frames": 4, "frame_w": 100, "fps": 12.0, "loop": false},
	"run_attack": {"path": "res://resources/assets/sprites/knight/Run+Attack.png", "frames": 5, "frame_w": 92, "fps": 12.0, "loop": false},
	# Defend sheet is best sliced as 5x80 (not 4x100) to avoid left-right tearing.
	"defend": {"path": "res://resources/assets/sprites/knight/Defend.png", "frames": 5, "frame_w": 80, "fps": 8.0, "loop": true},
	"hurt": {"path": "res://resources/assets/sprites/knight/Hurt.png", "frames": 2, "frame_w": 70, "fps": 10.0, "loop": false},
	"dead": {"path": "res://resources/assets/sprites/knight/Dead.png", "frames": 5, "frame_w": 96, "fps": 8.0, "loop": false},
}

# Explicit regions for stable idle frames extracted from the idle sheet.
const IDLE_REGIONS: Array[Rect2i] = [
	Rect2i(24, 0, 43, 86),
	Rect2i(91, 0, 43, 86),
	Rect2i(158, 0, 43, 86),
	Rect2i(225, 0, 43, 86),
]

const DEFEND_REGIONS: Array[Rect2i] = [
	Rect2i(27, 0, 43, 86),
	Rect2i(103, 0, 43, 86),
	Rect2i(179, 0, 43, 86),
	Rect2i(255, 0, 43, 86),
	Rect2i(331, 0, 43, 86),
]

var _locked: bool = false
var _dead_locked: bool = false
var _block_hold: bool = false
var _queued_skill_name: String = ""
var _block_started_ms: int = 0
var _pending_clear_block: bool = false


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	centered = true
	offset = Vector2(0.0, -43.0)
	_build_sprite_frames()
	animation_finished.connect(_on_animation_finished)
	_anim_log("ready -> frames built")
	play_idle()


func play_idle() -> void:
	if _dead_locked:
		return
	_block_hold = false
	_locked = false
	_queued_skill_name = ""
	_anim_log("play_idle()")
	if animation != "idle" or not is_playing():
		play("idle")


func play_block_hold() -> void:
	if _dead_locked:
		return
	_anim_log("play_block_hold() start")
	_block_hold = true
	_locked = false
	_pending_clear_block = false
	_block_started_ms = Time.get_ticks_msec()
	play("defend")
	_anim_log("play_block_hold() loop defend for enemy round")


func clear_block_hold() -> void:
	if _dead_locked:
		return
	if _block_hold:
		var elapsed_sec: float = float(Time.get_ticks_msec() - _block_started_ms) / 1000.0
		if elapsed_sec < BLOCK_MIN_VISIBLE_SEC:
			_pending_clear_block = true
			var wait_sec := BLOCK_MIN_VISIBLE_SEC - elapsed_sec
			_anim_log("clear_block_hold() deferred for %.2fs" % wait_sec)
			await get_tree().create_timer(wait_sec).timeout
			if not _pending_clear_block:
				return
	_anim_log("clear_block_hold()")
	_block_hold = false
	_locked = false
	_pending_clear_block = false
	if not _dead_locked:
		play_idle()


func play_hurt_once() -> void:
	_anim_log("play_hurt_once() request [locked=%s block=%s dead=%s]" % [_locked, _block_hold, _dead_locked])
	if _dead_locked or _locked or _block_hold:
		_anim_log("play_hurt_once() skipped")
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
	_anim_log("play_hurt_once() finished")
	_consume_queued_skill_if_possible()


func play_dead_hold_last_frame() -> void:
	_anim_log("play_dead_hold_last_frame()")
	_dead_locked = true
	_block_hold = false
	_locked = true
	_queued_skill_name = ""
	_pending_clear_block = false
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
	_anim_log("play_skill_animation(%s) request [locked=%s block=%s dead=%s]" % [skill_name, _locked, _block_hold, _dead_locked])
	if _dead_locked:
		return
	if _locked:
		_queued_skill_name = skill_name
		_anim_log("queued skill '%s' while locked" % skill_name)
		return
	_block_hold = false
	await _play_skill_sequence(skill_name)
	while not _queued_skill_name.is_empty() and not _dead_locked:
		var queued := _queued_skill_name
		_queued_skill_name = ""
		_anim_log("dequeued skill '%s'" % queued)
		await _play_skill_sequence(queued)
	if not _dead_locked and not _block_hold:
		play("idle")


func _play_skill_sequence(skill_name: String) -> void:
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


func _play_once(anim: String) -> void:
	_anim_log("_play_once(%s) start" % anim)
	_locked = true
	play(anim)
	await animation_finished
	_locked = false
	_anim_log("_play_once(%s) finished" % anim)
	_consume_queued_skill_if_possible()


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
			_build_idle_frames(frames, texture)
			_anim_log("built idle frames=%d" % frames.get_frame_count("idle"))
			continue
		if anim_name == "defend":
			_build_region_frames(frames, "defend", texture, DEFEND_REGIONS)
			_anim_log("built defend frames=%d (region-sliced)" % frames.get_frame_count("defend"))
			continue
		var count: int = maxi(1, int(cfg["frames"]))
		var frame_w: int = int(cfg.get("frame_w", texture.get_width() / count))
		var frame_h: int = texture.get_height()
		for i in range(count):
			var atlas := AtlasTexture.new()
			atlas.atlas = texture
			atlas.region = Rect2(i * frame_w, 0, frame_w, frame_h)
			frames.add_frame(anim_name, atlas)
		_anim_log("built %s frames=%d frame_w=%d tex_w=%d" % [anim_name, count, frame_w, texture.get_width()])
	sprite_frames = frames


func _build_idle_frames(frames: SpriteFrames, texture: Texture2D) -> void:
	_build_region_frames(frames, "idle", texture, IDLE_REGIONS)


func _build_region_frames(frames: SpriteFrames, anim_name: String, texture: Texture2D, regions: Array[Rect2i]) -> void:
	var source: Image = texture.get_image()
	for region in regions:
		var frame_img := Image.create(86, 86, false, Image.FORMAT_RGBA8)
		frame_img.fill(Color(0, 0, 0, 0))
		var crop: Image = source.get_region(region)
		var dst_x: int = maxi(0, int((86 - region.size.x) / 2))
		frame_img.blit_rect(crop, Rect2i(0, 0, region.size.x, region.size.y), Vector2i(dst_x, 0))
		var tex := ImageTexture.create_from_image(frame_img)
		frames.add_frame(anim_name, tex)


func _on_animation_finished() -> void:
	_anim_log("animation_finished -> %s [locked=%s block=%s dead=%s]" % [animation, _locked, _block_hold, _dead_locked])


func _anim_log(msg: String) -> void:
	if DEBUG_ANIM:
		print("[KnightAnim] ", msg)


func _consume_queued_skill_if_possible() -> void:
	if _dead_locked or _block_hold or _locked:
		return
	if _queued_skill_name.is_empty():
		return
	var queued := _queued_skill_name
	_queued_skill_name = ""
	_anim_log("consume queued skill -> %s" % queued)
	play_skill_animation(queued)
