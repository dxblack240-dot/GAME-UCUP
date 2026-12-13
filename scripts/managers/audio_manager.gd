extends Node

var _bgm_player: AudioStreamPlayer
var _sfx_players: Dictionary = {}
var _current_bgm: String = ""

const BGM_PATHS: Dictionary = {
	"forest": "res://assets/audio/bgm_forest.wav",
	"cave": "res://assets/audio/bgm_cave.wav",
	"castle": "res://assets/audio/bgm_castle.wav",
	"boss": "res://assets/audio/bgm_boss.wav",
}

const SFX_PATHS: Dictionary = {
	"walk": "res://assets/audio/sfx_walk.wav",
	"jump": "res://assets/audio/sfx_jump.wav",
	"land": "res://assets/audio/sfx_land.wav",
	"attack": "res://assets/audio/sfx_attack.wav",
	"coin": "res://assets/audio/sfx_coin.wav",
	"enemy_hit": "res://assets/audio/sfx_enemy_hit.wav",
	"hurt": "res://assets/audio/sfx_hurt.wav",
	"victory": "res://assets/audio/sfx_victory.wav",
}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.bus = &"Music"
	add_child(_bgm_player)

	for sfx_key: String in SFX_PATHS.keys():
		var player := AudioStreamPlayer.new()
		player.bus = &"SFX"
		player.max_polyphony = 4
		var stream: AudioStream = load(SFX_PATHS[sfx_key]) as AudioStream
		player.stream = stream
		add_child(player)
		_sfx_players[sfx_key] = player

	apply_saved_volumes()

func apply_saved_volumes() -> void:
	set_music_volume(float(SaveManager.data.get("music_volume", 0.75)))
	set_sfx_volume(float(SaveManager.data.get("sfx_volume", 0.85)))

func set_music_volume(value_0_to_1: float) -> void:
	var bus: int = AudioServer.get_bus_index(&"Music")
	if bus == -1:
		return
	var clamped: float = clampf(value_0_to_1, 0.0, 1.0)
	AudioServer.set_bus_mute(bus, clamped <= 0.001)
	if clamped > 0.001:
		AudioServer.set_bus_volume_linear(bus, clamped)
	SaveManager.data["music_volume"] = clamped

func set_sfx_volume(value_0_to_1: float) -> void:
	var bus: int = AudioServer.get_bus_index(&"SFX")
	if bus == -1:
		return
	var clamped: float = clampf(value_0_to_1, 0.0, 1.0)
	AudioServer.set_bus_mute(bus, clamped <= 0.001)
	if clamped > 0.001:
		AudioServer.set_bus_volume_linear(bus, clamped)
	SaveManager.data["sfx_volume"] = clamped

func play_bgm(track_key: String) -> void:
	if _current_bgm == track_key and _bgm_player.playing:
		return
	if not BGM_PATHS.has(track_key):
		return
	var stream := load(BGM_PATHS[track_key]) as AudioStreamWAV
	if stream:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = int(stream.get_length() * stream.mix_rate)
		_bgm_player.stream = stream
		_bgm_player.play()
		_current_bgm = track_key

func stop_bgm() -> void:
	_bgm_player.stop()
	_current_bgm = ""

func play_sfx(sfx_key: String, pitch_jitter: float = 0.06) -> void:
	var player: AudioStreamPlayer = _sfx_players.get(sfx_key, null) as AudioStreamPlayer
	if player and player.stream:
		player.pitch_scale = randf_range(1.0 - pitch_jitter, 1.0 + pitch_jitter)
		player.play()
