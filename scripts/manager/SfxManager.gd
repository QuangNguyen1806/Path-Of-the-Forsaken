extends Node

const SFX := {
	"ui_hover": "res://resources/audio/sfx/ui_hover.wav",
	"ui_confirm": "res://resources/audio/sfx/ui_confirm.wav",
	"ui_decline": "res://resources/audio/sfx/ui_decline.wav",
	"ui_buy_sell": "res://resources/audio/sfx/ui_buy_sell.wav",
	"ui_use_item": "res://resources/audio/sfx/ui_use_item.wav",
	"combat_start": "res://resources/audio/sfx/combat_start.wav",
	"combat_slash": "res://resources/audio/sfx/combat_slash.wav",
	"combat_hit": "res://resources/audio/sfx/combat_hit.wav",
	"combat_block": "res://resources/audio/sfx/combat_block.wav",
	"combat_enemy_death": "res://resources/audio/sfx/combat_enemy_death.wav",
	"combat_evade": "res://resources/audio/sfx/combat_evade.wav",
	"heal": "res://resources/audio/sfx/heal.wav",
	"buff": "res://resources/audio/sfx/buff.wav",
	"debuff": "res://resources/audio/sfx/debuff.wav",
	"magic_charge": "res://resources/audio/sfx/magic_charge.wav",
	"magic_fire": "res://resources/audio/sfx/magic_fire.wav",
}

const POOL_SIZE := 8

var _players: Array[AudioStreamPlayer] = []
var _next_player: int = 0


func _ready() -> void:
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.name = "SFX_%d" % i
		p.bus = "Master"
		add_child(p)
		_players.append(p)


func play_sfx(key: String, volume_db: float = 0.0, pitch_scale: float = 1.0) -> void:
	if key.is_empty():
		return
	var path: String = String(SFX.get(key, ""))
	if path.is_empty():
		push_warning("SfxManager: unknown key '%s'" % key)
		return
	if not ResourceLoader.exists(path):
		push_warning("SfxManager: missing file '%s'" % path)
		return
	var stream: AudioStream = load(path) as AudioStream
	if stream == null:
		push_warning("SfxManager: failed loading '%s'" % path)
		return
	if _players.is_empty():
		return
	var player: AudioStreamPlayer = _players[_next_player % _players.size()]
	_next_player += 1
	player.stop()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = clampf(pitch_scale, 0.5, 2.0)
	player.play()
