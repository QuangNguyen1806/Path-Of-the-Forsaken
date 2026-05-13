extends Node

const TRACKS := {
	"menu_theme": "res://resources/audio/music/menu_theme.ogg",
	"route_theme": "res://resources/audio/music/route_theme.ogg",
	"event_theme": "res://resources/audio/music/event_theme.ogg",
	"camp_theme": "res://resources/audio/music/camp_theme.ogg",
	"combat_theme": "res://resources/audio/music/combat_theme.ogg",
	"boss_act1_theme": "res://resources/audio/music/boss_act1_theme.mp3",
	"boss_act2_theme": "res://resources/audio/music/boss_act2_theme.mp3",
	"boss_final_theme": "res://resources/audio/music/boss_final_theme.mp3",
	"boss_final_phase1_theme": "res://resources/audio/music/boss_final_phase1_theme.ogg",
	"boss_final_phase2_theme": "res://resources/audio/music/boss_final_phase2_theme.ogg",
	"victory_theme": "res://resources/audio/music/victory_theme.ogg",
	"death_theme": "res://resources/audio/music/death_theme.ogg",
}

var _player: AudioStreamPlayer
var _current_key: String = ""


func _ready() -> void:
	_player = AudioStreamPlayer.new()
	_player.name = "BGM"
	_player.bus = "Master"
	_player.volume_db = -8.0
	add_child(_player)


func play_bgm(key: String) -> void:
	if key.is_empty():
		return
	if key == _current_key and _player and _player.playing:
		return
	var path: String = String(TRACKS.get(key, ""))
	if path.is_empty():
		push_warning("MusicManager: unknown key '%s'" % key)
		return
	if not ResourceLoader.exists(path):
		push_warning("MusicManager: missing track '%s'" % path)
		return
	var stream: AudioStream = load(path) as AudioStream
	if stream == null:
		push_warning("MusicManager: failed to load '%s'" % path)
		return
	_player.stream = stream
	_player.play()
	_current_key = key


func stop_bgm() -> void:
	if _player and _player.playing:
		_player.stop()
	_current_key = ""


func get_current_key() -> String:
	return _current_key
