extends Node

var music_player: AudioStreamPlayer
var ambient_player: AudioStreamPlayer
var voice_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer
var duck_tween: Tween
var music_tween: Tween
var ambient_tween: Tween
var music_enabled: bool = true
var voice_enabled: bool = true

const BASE_MUSIC_DB: float = -7.0
const DUCK_MUSIC_DB: float = -22.0

var streams: Dictionary = {}
var quote_cache: Dictionary = {}
var sabri_streams: Dictionary = {}
var custom_voice_banks: Dictionary = {}
var voice_queue: Array = [] # each entry: {"stream": AudioStream, "pitch": float}
var current_voice_pitch: float = 1.0
var current_music_pitch: float = 1.0
var current_base_music_db: float = BASE_MUSIC_DB

# Perfil sonoro distinto por rival / escenario
const AUDIO_PROFILES: Dictionary = {
	"pulpero":   {"voice_pitch": 0.86, "music_pitch": 1.00, "music_db": -7.0, "reverb": true},
	"payador":   {"voice_pitch": 0.92, "music_pitch": 0.92, "music_db": -7.5, "reverb": true},
	"matrero":   {"voice_pitch": 0.80, "music_pitch": 0.95, "music_db": -6.5, "reverb": true},
	"bruja":     {"voice_pitch": 1.00, "music_pitch": 0.86, "music_db": -6.5, "reverb": true},
	"mandinga":      {"voice_pitch": 0.71, "music_pitch": 0.82, "music_db": -6.0, "reverb": true},
	"tata":          {"voice_pitch": 0.66, "music_pitch": 0.76, "music_db": -5.5, "reverb": true},
	"online_sabri":  {"voice_pitch": 1.00, "music_pitch": 1.00, "music_db": -7.0, "reverb": false},
	"online_matias": {"voice_pitch": 1.00, "music_pitch": 1.00, "music_db": -7.0, "reverb": false},
	"gato_gaucho":   {"voice_pitch": 1.06, "music_pitch": 1.02, "music_db": -7.5, "reverb": false},
	"toro":          {"voice_pitch": 0.78, "music_pitch": 1.00, "music_db": -6.5, "reverb": false},
	"chueco":        {"voice_pitch": 1.04, "music_pitch": 1.02, "music_db": -7.0, "reverb": false},
	"quietito":      {"voice_pitch": 0.88, "music_pitch": 0.96, "music_db": -7.5, "reverb": false},
	"fachero":       {"voice_pitch": 0.95, "music_pitch": 1.00, "music_db": -7.0, "reverb": false},
	"manija":        {"voice_pitch": 1.14, "music_pitch": 1.06, "music_db": -6.8, "reverb": false},
	"mudo":          {"voice_pitch": 0.72, "music_pitch": 0.88, "music_db": -6.5, "reverb": true},
	"viejo":         {"voice_pitch": 0.82, "music_pitch": 0.94, "music_db": -7.0, "reverb": false},
	"pedro":         {"voice_pitch": 0.84, "music_pitch": 0.96, "music_db": -7.0, "reverb": false},
	"hernan":        {"voice_pitch": 0.98, "music_pitch": 1.00, "music_db": -7.0, "reverb": false},
	"maxi":          {"voice_pitch": 1.06, "music_pitch": 1.04, "music_db": -6.8, "reverb": false},
	"emanuel":       {"voice_pitch": 0.86, "music_pitch": 0.96, "music_db": -7.0, "reverb": false},
	"emi":           {"voice_pitch": 1.00, "music_pitch": 1.00, "music_db": -7.0, "reverb": false},
	"matias":        {"voice_pitch": 1.00, "music_pitch": 1.00, "music_db": -7.0, "reverb": false},
}

var voice_reverb_idx: int = -1
var voice_lpf_idx: int = -1
var voice_dist_idx: int = -1
var voice_lpf: AudioEffectLowPassFilter = null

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

	ambient_player = AudioStreamPlayer.new()
	ambient_player.bus = &"SFX"
	add_child(ambient_player)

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
		voice_lpf = lpf
		voice_lpf_idx = AudioServer.get_bus_effect_count(vbus) - 1
		var dist: AudioEffectDistortion = AudioEffectDistortion.new()
		dist.mode = AudioEffectDistortion.MODE_OVERDRIVE
		dist.pre_gain = 1.5
		dist.drive = 0.14
		dist.post_gain = -1.5
		AudioServer.add_bus_effect(vbus, dist)
		voice_dist_idx = AudioServer.get_bus_effect_count(vbus) - 1

	_preload_all()

func _load_mp3(path: String) -> AudioStream:
	if ResourceLoader.exists(path):
		return load(path)
	return null

func _preload_all() -> void:
	var keys: Array = [
		"bg_music", "ambient_pulperia", "music_payador", "music_matrero", "music_mandinga", "music_tata",
		"p_truco", "p_envido", "p_quiero", "p_noquiero",
		"voz_truco", "voz_envido", "voz_real", "voz_falta",
		"voz_retruco", "voz_vale4", "voz_quiero", "voz_noquiero",
		"voz_mazo", "voz_flor", "voz_apura1", "voz_apura2",
		"narra_intro", "narra_pulpero", "narra_payador", "narra_matrero", "narra_bruja", "narra_mandinga", "narra_tata", "pulpero_intro", "payador_intro", "matrero_intro", "bruja_intro", "mandinga_intro", "tata_intro"
	]
	for k in keys:
		var s: AudioStream = _load_mp3("res://assets/audio/%s.mp3" % str(k))
		if s != null:
			streams[k] = s
	_ensure_sabri_loaded()

func _set_voice_clean(clean: bool) -> void:
	var vbus: int = AudioServer.get_bus_index("Voices")
	if vbus == -1:
		return
	if voice_lpf != null:
		voice_lpf.cutoff_hz = 11000.0 if clean else 2900.0
	if voice_dist_idx != -1:
		AudioServer.set_bus_effect_enabled(vbus, voice_dist_idx, not clean)
	if clean and voice_reverb_idx != -1:
		AudioServer.set_bus_effect_enabled(vbus, voice_reverb_idx, false)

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
		start_ambient(-18.0)
	else:
		music_player.stop()
		stop_ambient()

func start_ambient(target_db: float = -10.0) -> void:
	if not music_enabled or ambient_player == null:
		return
	var s: AudioStream = streams.get("ambient_pulperia")
	if s == null:
		return
	if s is AudioStreamMP3:
		s.loop = true
	if ambient_player.stream != s:
		ambient_player.stream = s
	if not ambient_player.playing:
		ambient_player.volume_db = -36.0
		ambient_player.play()
	fade_ambient(target_db, 1.1)

func fade_ambient(target_db: float, dur: float = 0.8) -> void:
	if ambient_player == null:
		return
	if ambient_tween:
		ambient_tween.kill()
	ambient_tween = create_tween()
	ambient_tween.tween_property(ambient_player, "volume_db", target_db, dur)

func stop_ambient() -> void:
	if ambient_player == null:
		return
	if ambient_tween:
		ambient_tween.kill()
	ambient_player.stop()

func toggle_voice() -> void:
	voice_enabled = not voice_enabled
	if not voice_enabled:
		stop_voice()

func stop_voice() -> void:
	voice_queue.clear()
	voice_player.stop()
	_unduck_music()

func is_voice_busy() -> bool:
	return voice_player.playing or not voice_queue.is_empty()

func _enqueue_stream(s: AudioStream, pitch: float, interrupt: bool = false) -> void:
	if s == null or not voice_enabled:
		return
	if interrupt:
		stop_voice()
	elif voice_player.playing:
		# Sin cola larga: si ya habla, reemplazar en cola con máximo 1 clip reciente
		voice_queue.clear()
		voice_queue.append({"stream": s, "pitch": pitch})
		return
	voice_player.stream = s
	voice_player.pitch_scale = pitch
	_duck_music()
	voice_player.play()

func play_voice(key: String, pitch_override: float = -1.0, interrupt: bool = false) -> void:
	if not voice_enabled:
		return
	var s: AudioStream = streams.get(key)
	if s == null:
		if interrupt:
			stop_voice()
		return
	var pitch: float = 1.0
	if pitch_override > 0.0:
		pitch = pitch_override
	elif key.begins_with("p_") or key.begins_with("narra_") or key == "bruja_intro":
		pitch = 1.0
	else:
		pitch = current_voice_pitch
	_set_voice_clean(key.begins_with("p_") or key.begins_with("narra_"))
	var should_interrupt: bool = interrupt or key.begins_with("p_")
	_enqueue_stream(s, pitch, should_interrupt)

func play_quote(boss_id: String, text: String) -> float:
	if not voice_enabled or text.is_empty():
		return 0.0
	var path: String = "res://assets/audio/frases_shared/%s.mp3" % text.md5_text()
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
	var extra: float = 0.25 if voice_player.playing else 0.0
	var q_pitch: float = 1.0 if (boss_id == "curandera" or boss_id == "bruja" or boss_id == "lechuza") else current_voice_pitch
	_set_voice_clean(false)
	_enqueue_stream(s, q_pitch)
	return dur + extra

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
	if not voice_queue.is_empty() and voice_enabled:
		var item: Dictionary = voice_queue.pop_front()
		voice_player.stream = item["stream"]
		voice_player.pitch_scale = float(item["pitch"])
		voice_player.play()
		return
	_unduck_music()


func _ensure_sabri_loaded() -> void:
	if not sabri_streams.is_empty():
		return
	var sabri_keys: Array = [
		"apura_1", "apura_2", "apura_3",
		"carta_alta", "derrota", "envido_gana", "envido_pierde",
		"gana_baza_1", "gana_baza_2", "match_point",
		"p_envido", "p_envido_2", "p_noquiero",
		"p_quiero", "p_quiero_2", "p_truco", "p_truco_2",
		"pierde_baza_1", "pierde_baza_2",
		"sabri_intro", "sabri_intro_2", "victoria",
		"voz_falta", "voz_flor", "voz_mazo", "voz_real",
		"voz_retruco", "voz_vale4",
	]
	for k in sabri_keys:
		var path: String = "res://assets/audio/sabri/%s.mp3" % k
		if ResourceLoader.exists(path):
			sabri_streams[k] = load(path)

func play_sabri(key: String, interrupt: bool = false) -> bool:
	if not voice_enabled:
		return false
	_ensure_sabri_loaded()
	var pick_key: String = key
	if key == "voz_truco":
		pick_key = "p_truco"
	elif key == "voz_envido":
		pick_key = "p_envido"
	elif key == "voz_quiero":
		pick_key = "p_quiero"
	elif key == "voz_noquiero":
		pick_key = "p_noquiero"
	if pick_key == "p_truco":
		pick_key = "p_truco" if randf() < 0.55 else "p_truco_2"
	elif pick_key == "p_envido":
		pick_key = "p_envido" if randf() < 0.55 else "p_envido_2"
	elif pick_key == "p_quiero":
		pick_key = "p_quiero" if randf() < 0.60 else "p_quiero_2"
	elif key == "sabri_intro":
		pick_key = "sabri_intro" if randf() < 0.50 else "sabri_intro_2"
	elif key == "apura":
		var ap: Array = ["apura_1", "apura_2", "apura_3"]
		pick_key = str(ap[randi() % ap.size()])
	elif key == "gana_baza":
		pick_key = "gana_baza_1" if randf() < 0.50 else "gana_baza_2"
	elif key == "pierde_baza":
		pick_key = "pierde_baza_1" if randf() < 0.50 else "pierde_baza_2"
	var s: AudioStream = sabri_streams.get(pick_key)
	if s == null:
		return false
	_set_voice_clean(true)
	_enqueue_stream(s, 1.0, interrupt)
	return true


func _normalize_voice_char_id(char_id: String) -> String:
	var cid: String = char_id.strip_edges().to_lower()
	if cid.begins_with("online_"):
		cid = cid.substr(7)
	return cid

func _ensure_char_voice_loaded(char_id: String) -> Dictionary:
	var cid: String = _normalize_voice_char_id(char_id)
	if cid.is_empty():
		return {}
	if cid == "sabri":
		_ensure_sabri_loaded()
		return sabri_streams
	if custom_voice_banks.has(cid):
		return custom_voice_banks[cid]
	var bank: Dictionary = {}
	var keys: Array = [
		"intro", cid + "_intro", "intro_2", cid + "_intro_2",
		"p_truco", "p_truco_2", "p_envido", "p_envido_2",
		"p_quiero", "p_quiero_2", "p_noquiero",
		"voz_retruco", "voz_retruco_2", "voz_vale4", "voz_vale4_2", "voz_real", "voz_real_2", "voz_falta", "voz_falta_2", "voz_flor", "voz_flor_2", "voz_mazo", "voz_mazo_2", "p_noquiero_2", "carta_alta_2",
		"gana_baza", "gana_baza_1", "gana_baza_2",
		"pierde_baza", "pierde_baza_1", "pierde_baza_2",
		"carta_alta", "apura", "apura_1", "apura_2", "apura_3",
		"envido_gana", "envido_pierde", "match_point", "victoria", "derrota",
	]
	for k in keys:
		var path: String = "res://assets/audio/%s/%s.mp3" % [cid, k]
		if ResourceLoader.exists(path):
			bank[k] = load(path)
	custom_voice_banks[cid] = bank
	return bank

func play_char_voice(char_id: String, key: String, interrupt: bool = false) -> bool:
	if not voice_enabled:
		return false
	var cid: String = _normalize_voice_char_id(char_id)
	if cid.is_empty():
		return false
	if cid == "sabri":
		return play_sabri(key, interrupt)
	var bank: Dictionary = _ensure_char_voice_loaded(cid)
	if bank.is_empty():
		return false
	var pick_key: String = key
	if key == "voz_truco":
		pick_key = "p_truco"
	elif key == "voz_envido":
		pick_key = "p_envido"
	elif key == "voz_quiero":
		pick_key = "p_quiero"
	elif key == "voz_noquiero":
		pick_key = "p_noquiero"
	elif key == "char_intro" or key == "sabri_intro":
		pick_key = cid + "_intro" if bank.has(cid + "_intro") else "intro"

	var candidates: Array = []
	if bank.has(pick_key):
		candidates.append(pick_key)
	for suf in ["_1", "_2", "_3"]:
		if bank.has(pick_key + suf):
			candidates.append(pick_key + suf)
	if candidates.is_empty():
		return false
	var chosen: String = str(candidates[randi() % candidates.size()])
	var s: AudioStream = bank.get(chosen)
	if s == null:
		return false
	_set_voice_clean(true)
	_enqueue_stream(s, 1.0, interrupt)
	return true
