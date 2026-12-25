extends Node

var music_player: AudioStreamPlayer
var voice_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer
var duck_tween: Tween
var music_tween: Tween
var music_enabled: bool = true
var voice_enabled: bool = true

const BASE_MUSIC_DB: float = -7.0
const DUCK_MUSIC_DB: float = -22.0

var streams: Dictionary = {}
var quote_cache: Dictionary = {}
var pending_quote: AudioStream = null
var current_voice_pitch: float = 1.0
var current_music_pitch: float = 1.0
var current_base_music_db: float = BASE_MUSIC_DB

# Perfil sonoro distinto por rival / escenario
const AUDIO_PROFILES: Dictionary = {
	"pulpero":   {"voice_pitch": 0.86, "music_pitch": 1.00, "music_db": -7.0, "reverb": true},
	"payador":   {"voice_pitch": 0.92, "music_pitch": 0.92, "music_db": -7.5, "reverb": true},
	"matrero":   {"voice_pitch": 0.80, "music_pitch": 0.95, "music_db": -6.5, "reverb": true},
	"mandinga":  {"voice_pitch": 0.71, "music_pitch": 0.82, "music_db": -6.0, "reverb": true},
	"tata":      {"voice_pitch": 0.66, "music_pitch": 0.76, "music_db": -5.5, "reverb": true},
}

var voice_reverb_idx: int = -1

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

	# Agregar efecto de reverb sutil al bus Voices (se prende solo en jefes sobrenaturales)
	var vbus: int = AudioServer.get_bus_index("Voices")
	if vbus != -1:
		var rev: AudioEffectReverb = AudioEffectReverb.new()
		rev.room_size = 0.45
		rev.damping = 0.55
		rev.wet = 0.24
		rev.dry = 0.92
		AudioServer.add_bus_effect(vbus, rev)
		voice_reverb_idx = AudioServer.get_bus_effect_count(vbus) - 1
		AudioServer.set_bus_effect_enabled(vbus, voice_reverb_idx, false)
		# Filtro low-pass cálido para oscurecer las voces (menos "citadinas" / TTS brillante)
		var lpf: AudioEffectLowPassFilter = AudioEffectLowPassFilter.new()
		lpf.cutoff_hz = 2900.0
		lpf.resonance = 0.25
		AudioServer.add_bus_effect(vbus, lpf)
		var dist: AudioEffectDistortion = AudioEffectDistortion.new()
		dist.mode = AudioEffectDistortion.MODE_OVERDRIVE
		dist.pre_gain = 1.5
		dist.drive = 0.14
		dist.post_gain = -1.5
		AudioServer.add_bus_effect(vbus, dist)

	_preload_all()

func _load_mp3(path: String) -> AudioStream:
	if ResourceLoader.exists(path):
		return load(path)
	return null

func _preload_all() -> void:
	var keys: Array = [
		"bg_music", "music_payador", "music_matrero", "music_mandinga", "music_tata",
		"p_truco", "p_envido", "p_quiero", "p_noquiero",
		"voz_truco", "voz_envido", "voz_real", "voz_falta",
		"voz_retruco", "voz_vale4", "voz_quiero", "voz_noquiero",
		"voz_mazo", "voz_flor", "voz_apura1", "voz_apura2",
		"pulpero_intro", "payador_intro", "matrero_intro", "mandinga_intro", "tata_intro"
	]
	for k in keys:
		var s: AudioStream = _load_mp3("res://assets/audio/%s.mp3" % str(k))
		if s != null:
			streams[k] = s

func set_rival_profile(rival_id: String, is_boss: bool = true) -> void:
	var prof: Dictionary = AUDIO_PROFILES.get(rival_id, AUDIO_PROFILES["pulpero"])
	var vp: float = float(prof["voice_pitch"])
	var mp: float = float(prof["music_pitch"])
	var has_own_track: bool = streams.has("music_" + rival_id)
	if has_own_track:
		mp = 1.00
	if not is_boss:
		# Las postas tienen un tono distinto al jefe de su capítulo
		vp = 1.12 if rival_id == "mandinga" else (vp + 0.08)
		mp = 0.92 if has_own_track else minf(1.06, mp + 0.04)
	current_voice_pitch = vp
	current_music_pitch = mp
	current_base_music_db = float(prof["music_db"])

	var vbus: int = AudioServer.get_bus_index("Voices")
	if vbus != -1 and voice_reverb_idx != -1:
		var use_rev: bool = bool(prof["reverb"]) and is_boss
		AudioServer.set_bus_effect_enabled(vbus, voice_reverb_idx, use_rev)

	var target_track: String = "music_" + rival_id
	var desired: AudioStream = streams.get(target_track)
	if desired == null:
		desired = streams.get("bg_music")
	if music_player != null:
		if desired != null and music_player.stream != desired:
			if desired is AudioStreamMP3:
				desired.loop = true
			music_player.stream = desired
			music_player.volume_db = current_base_music_db
			if music_enabled:
				music_player.play()
		if music_tween:
			music_tween.kill()
		music_tween = create_tween()
		music_tween.tween_property(music_player, "pitch_scale", current_music_pitch, 0.65)

func start_music() -> void:
	if not music_enabled:
		return
	if music_player.stream == null:
		var s: AudioStream = streams.get("bg_music")
		if s == null:
			return
		if s is AudioStreamMP3:
			s.loop = true
		music_player.stream = s
	music_player.volume_db = current_base_music_db
	music_player.pitch_scale = current_music_pitch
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
	pending_quote = null
	voice_player.stop()
	_unduck_music()

func play_voice(key: String, pitch_override: float = -1.0) -> void:
	if not voice_enabled:
		return
	var s: AudioStream = streams.get(key)
	if s == null:
		return
	voice_player.stop()
	voice_player.stream = s
	# La voz del protagonista (p_*) siempre mantiene su tono natural (1.0)
	if pitch_override > 0.0:
		voice_player.pitch_scale = pitch_override
	elif key.begins_with("p_"):
		voice_player.pitch_scale = 1.0
	else:
		voice_player.pitch_scale = current_voice_pitch
	pending_quote = null
	_duck_music()
	voice_player.play()

func play_quote(boss_id: String, text: String) -> float:
	if not voice_enabled or text.is_empty():
		return 0.0
	var path: String = "res://assets/audio/frases/%s/%s.mp3" % [boss_id, text.md5_text()]
	var s: AudioStream = null
	if quote_cache.has(path):
		s = quote_cache[path]
	elif ResourceLoader.exists(path):
		s = load(path)
		quote_cache[path] = s
	else:
		quote_cache[path] = null
		return 0.0
	if s == null:
		return 0.0
	var dur: float = s.get_length()
	if voice_player.playing:
		pending_quote = s
		return dur + 0.65
	voice_player.stream = s
	voice_player.pitch_scale = 1.0
	_duck_music()
	voice_player.play()
	return dur

func play_card_snap() -> void:
	var gen: AudioStreamGenerator = AudioStreamGenerator.new()
	gen.mix_rate = 22050.0
	gen.buffer_length = 0.08
	sfx_player.stream = gen
	sfx_player.play()
	var pb: AudioStreamGeneratorPlayback = sfx_player.get_stream_playback() as AudioStreamGeneratorPlayback
	if pb == null:
		return
	var frames: int = int(22050.0 * 0.06)
	for i in range(frames):
		var env: float = exp(-float(i) / (22050.0 * 0.012))
		var v: float = (randf() * 2.0 - 1.0) * env * 0.35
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
	duck_tween.tween_property(music_player, "volume_db", current_base_music_db, 0.45)

func _on_voice_finished() -> void:
	if pending_quote != null and voice_enabled:
		var nxt: AudioStream = pending_quote
		pending_quote = null
		voice_player.stream = nxt
		voice_player.pitch_scale = 1.0
		voice_player.play()
		return
	_unduck_music()
