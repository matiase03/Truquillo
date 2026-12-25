extends Node

var music_player: AudioStreamPlayer
var voice_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer
var duck_tween: Tween
var music_enabled := true
var voice_enabled := true

const BASE_MUSIC_DB := -7.0
const DUCK_MUSIC_DB := -22.0

var streams := {}

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.bus = &"Music"
	add_child(music_player)

	voice_player = AudioStreamPlayer.new()
	voice_player.bus = &"Voices"
	voice_player.finished.connect(_on_voice_finished)
	add_child(voice_player)

	sfx_player = AudioStreamPlayer.new()
	sfx_player.bus = &"SFX"
	add_child(sfx_player)

	_preload_all()

func _load_mp3(path: String) -> AudioStream:
	if ResourceLoader.exists(path):
		return load(path)
	return null

func _preload_all() -> void:
	var keys := [
		"bg_music",
		"p_truco", "p_envido", "p_quiero", "p_noquiero",
		"voz_truco", "voz_envido", "voz_real", "voz_falta",
		"voz_retruco", "voz_vale4", "voz_quiero", "voz_noquiero",
		"voz_mazo", "voz_flor", "voz_apura1", "voz_apura2",
		"pulpero_intro", "payador_intro", "matrero_intro", "mandinga_intro", "tata_intro"
	]
	for k in keys:
		var s := _load_mp3("res://assets/audio/%s.mp3" % k)
		if s != null:
			streams[k] = s

func start_music() -> void:
	if not music_enabled:
		return
	var s: AudioStream = streams.get("bg_music")
	if s == null:
		return
	if s is AudioStreamMP3:
		s.loop = true
	music_player.stream = s
	music_player.volume_db = BASE_MUSIC_DB
	if not music_player.playing:
		music_player.play()

func toggle_music() -> void:
	music_enabled = not music_enabled
	if music_enabled:
		start_music()
	else:
		music_player.stop()

func toggle_voice() -> void:
	voice_enabled = not voice_enabled
	if not voice_enabled:
		stop_voice()

func stop_voice() -> void:
	voice_player.stop()
	_unduck_music()

func play_voice(key: String) -> void:
	if not voice_enabled:
		return
	var s: AudioStream = streams.get(key)
	if s == null:
		return
	voice_player.stop()
	voice_player.stream = s
	_duck_music()
	voice_player.play()

func play_card_snap() -> void:
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = 22050.0
	gen.buffer_length = 0.08
	sfx_player.stream = gen
	sfx_player.play()
	var pb := sfx_player.get_stream_playback() as AudioStreamGeneratorPlayback
	if pb == null:
		return
	var frames := int(22050.0 * 0.06)
	for i in range(frames):
		var env := exp(-float(i) / (22050.0 * 0.012))
		var v := (randf() * 2.0 - 1.0) * env * 0.35
		pb.push_frame(Vector2(v, v))

func _duck_music() -> void:
	if duck_tween:
		duck_tween.kill()
	duck_tween = create_tween()
	duck_tween.tween_property(music_player, "volume_db", DUCK_MUSIC_DB, 0.14)

func _unduck_music() -> void:
	if duck_tween:
		duck_tween.kill()
	duck_tween = create_tween()
	duck_tween.tween_property(music_player, "volume_db", BASE_MUSIC_DB, 0.45)

func _on_voice_finished() -> void:
	_unduck_music()
