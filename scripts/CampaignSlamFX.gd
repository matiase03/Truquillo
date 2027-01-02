extends RefCounted

# Fluid 60 FPS inked impact VFX & SFX for all 18 campaign characters (9 Postas + 9 Jefes).
# Preload with: const CampaignSlamFX = preload("res://scripts/CampaignSlamFX.gd")

const BASE_COLORS: Dictionary = {
	"pulpero":          Color(0.92, 0.68, 0.30),
	"caballero":        Color(0.84, 0.28, 0.38),
	"oficial_realista": Color(0.86, 0.26, 0.20),
	"patriota":         Color(0.42, 0.74, 0.94),
	"payador":          Color(0.94, 0.62, 0.24),
	"matrero":          Color(0.80, 0.88, 0.94),
	"bruja":            Color(0.58, 0.90, 0.44),
	"mandinga":         Color(1.00, 0.30, 0.14),
	"tata":             Color(0.92, 0.86, 0.74),
}

static func _accent_for(base_id: String, power: int) -> Color:
	if power == 14:
		return Color(0.86, 0.94, 1.00) # Ancho de Espadas: cold steel flash
	if power == 13:
		return Color(1.00, 0.76, 0.34) # Ancho de Bastos: burning quebracho amber
	if BASE_COLORS.has(base_id):
		return BASE_COLORS[base_id]
	return Color(0.96, 0.82, 0.56)

static func _load_tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		var t = load(path)
		if t is Texture2D:
			return t
	return null

static func _play_sfx(host: Node, path: String, vol_db: float = 1.5) -> void:
	if host == null or not ResourceLoader.exists(path):
		return
	var st = load(path)
	if st == null:
		return
	var p: AudioStreamPlayer = AudioStreamPlayer.new()
	p.stream = st
	p.volume_db = vol_db
	host.add_child(p)
	p.finished.connect(p.queue_free)
	p.play()

static func _spawn_particles(host: Node, fx_layer: Control, origin: Vector2, tint: Color, count: int, power_scale: float) -> void:
	if fx_layer == null:
		return
	for i in range(count):
		var dot: ColorRect = ColorRect.new()
		var sz: float = randf_range(5.0, 12.0) * power_scale
		dot.size = Vector2(sz, sz * randf_range(0.6, 1.5))
		dot.pivot_offset = dot.size * 0.5
		dot.color = tint if (i % 3 != 0) else Color(0.08, 0.05, 0.04, 0.95)
		dot.position = origin - dot.size * 0.5
		dot.rotation = randf_range(0.0, TAU)
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fx_layer.add_child(dot)

		var ang: float = randf_range(0.0, TAU)
		var dist: float = randf_range(85.0, 235.0) * power_scale
		var dest: Vector2 = origin + Vector2(cos(ang) * dist, sin(ang) * dist * 0.78 + randf_range(12.0, 52.0))
		var dur: float = randf_range(0.32, 0.62)
		var tw: Tween = host.create_tween().set_parallel(true)
		tw.tween_property(dot, "position", dest, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(dot, "rotation", dot.rotation + randf_range(-5.5, 5.5), dur)
		tw.tween_property(dot, "scale", Vector2(0.15, 0.15), dur).set_ease(Tween.EASE_IN)
		tw.tween_property(dot, "modulate:a", 0.0, dur).set_ease(Tween.EASE_IN)
		tw.chain().tween_callback(dot.queue_free)

static func _spawn_banner(host: Node, fx_layer: Control, text: String, tint: Color, vw: float, vh: float, y_pos: float) -> void:
	if fx_layer == null:
		return
	var lbl: Label = Label.new()
	lbl.text = text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.size = Vector2(vw, 68.0)
	lbl.position = Vector2(0.0, y_pos)
	lbl.pivot_offset = Vector2(vw * 0.5, 34.0)
	lbl.add_theme_font_size_override("font_size", 34)
	lbl.add_theme_color_override("font_color", tint)
	lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.02, 0.02, 0.96))
	lbl.add_theme_constant_override("outline_size", 9)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.scale = Vector2(0.45, 0.45)
	lbl.modulate.a = 0.0
	fx_layer.add_child(lbl)

	var tw: Tween = host.create_tween()
	tw.tween_property(lbl, "modulate:a", 1.0, 0.07)
	tw.parallel().tween_property(lbl, "scale", Vector2(1.12, 1.12), 0.10).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "scale", Vector2(1.0, 1.0), 0.09)
	tw.tween_interval(0.55)
	tw.tween_property(lbl, "scale", Vector2(1.24, 1.24), 0.22).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(lbl, "modulate:a", 0.0, 0.22)
	tw.tween_callback(lbl.queue_free)

static func play_card_impact(
	host: Node,
	stage_root: Control,
	fx_layer: Control,
	card_center: Vector2,
	power: int,
	base_id: String,
	is_rival: bool,
	vw: float,
	vh: float
) -> void:
	if host == null or fx_layer == null or power < 11:
		return

	var is_ancho: bool = power >= 13
	var tint: Color = _accent_for(base_id, power)
	var base_tint: Color = BASE_COLORS.get(base_id, Color(0.95, 0.80, 0.52))

	# 1. Signature epic impact SFX
	if power == 14:
		_play_sfx(host, "res://assets/audio/fx/ancho_espadas.mp3", 3.0)
	elif power == 13:
		_play_sfx(host, "res://assets/audio/fx/ancho_bastos.mp3", 3.0)
	else:
		_play_sfx(host, "res://assets/audio/fx/slam_7.mp3", 1.5)

	# 2. Brief screen flash overlay
	var flash: ColorRect = ColorRect.new()
	flash.size = Vector2(vw, vh)
	flash.position = Vector2.ZERO
	flash.color = Color(tint.r, tint.g, tint.b, 0.34 if is_ancho else 0.16)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx_layer.add_child(flash)
	var ftw: Tween = host.create_tween()
	ftw.tween_property(flash, "modulate:a", 0.0, 0.28 if is_ancho else 0.16).set_ease(Tween.EASE_OUT)
	ftw.tween_callback(flash.queue_free)

	# 3. Camera zoom kick + strong directional shake
	if stage_root != null:
		stage_root.pivot_offset = Vector2(vw * 0.5, vh * 0.5)
		var orig_pos: Vector2 = stage_root.position
		var sk: float = 15.0 if is_ancho else 8.5
		var ztw: Tween = host.create_tween()
		ztw.tween_property(stage_root, "scale", Vector2(1.055 if is_ancho else 1.028, 1.055 if is_ancho else 1.028), 0.05).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		ztw.parallel().tween_property(stage_root, "position", orig_pos + Vector2(randf_range(-sk, sk), sk * 0.7), 0.04)
		ztw.tween_property(stage_root, "position", orig_pos + Vector2(-sk * 0.75, -sk * 0.5), 0.045)
		if is_ancho:
			ztw.tween_property(stage_root, "position", orig_pos + Vector2(sk * 0.45, sk * 0.35), 0.045)
			ztw.tween_property(stage_root, "position", orig_pos + Vector2(-sk * 0.25, -sk * 0.2), 0.045)
		ztw.tween_property(stage_root, "position", orig_pos, 0.08)
		ztw.parallel().tween_property(stage_root, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	# 4. Splintered wood crack right under the slammed card (for Anchos)
	if is_ancho:
		var crack_tex: Texture2D = _load_tex("res://assets/layers/fx_table_crack.webp")
		if crack_tex != null:
			var crack: TextureRect = TextureRect.new()
			crack.texture = crack_tex
			crack.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			crack.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			crack.size = Vector2(280.0, 220.0)
			crack.pivot_offset = crack.size * 0.5
			crack.position = card_center - crack.size * 0.5
			crack.rotation_degrees = randf_range(-25.0, 25.0)
			crack.modulate = Color(1, 1, 1, 0.90)
			crack.mouse_filter = Control.MOUSE_FILTER_IGNORE
			fx_layer.add_child(crack)
			var ctw: Tween = host.create_tween()
			ctw.tween_interval(0.95)
			ctw.tween_property(crack, "modulate:a", 0.0, 0.70)
			ctw.tween_callback(crack.queue_free)

	# 5. Radial calligraphic ink burst
	var burst_tex: Texture2D = _load_tex("res://assets/layers/fx_ink_burst.webp")
	if burst_tex != null:
		var burst: TextureRect = TextureRect.new()
		burst.texture = burst_tex
		burst.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		burst.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var bsz: float = 380.0 if is_ancho else 260.0
		burst.size = Vector2(bsz, bsz)
		burst.pivot_offset = burst.size * 0.5
		burst.position = card_center - burst.size * 0.5
		burst.scale = Vector2(0.24, 0.24)
		burst.rotation_degrees = randf_range(-180.0, 180.0)
		burst.modulate = tint
		burst.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fx_layer.add_child(burst)
		var btw: Tween = host.create_tween().set_parallel(true)
		btw.tween_property(burst, "scale", Vector2(1.42 if is_ancho else 1.12, 1.42 if is_ancho else 1.12), 0.34 if is_ancho else 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		btw.tween_property(burst, "modulate:a", 0.0, 0.34 if is_ancho else 0.24).set_ease(Tween.EASE_IN)
		btw.chain().tween_callback(burst.queue_free)

	# 6. Dynamic radial ink speedlines (Ancho only!)
	if is_ancho:
		var sl_tex: Texture2D = _load_tex("res://assets/layers/fx_speedlines.webp")
		if sl_tex != null:
			var sl: TextureRect = TextureRect.new()
			sl.texture = sl_tex
			sl.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			sl.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			var ssz: float = maxf(vw, vh) * 0.96
			sl.size = Vector2(ssz, ssz)
			sl.pivot_offset = sl.size * 0.5
			sl.position = Vector2(vw * 0.5, vh * 0.44) - sl.size * 0.5
			sl.scale = Vector2(0.76, 0.76)
			sl.modulate = Color(base_tint.r, base_tint.g, base_tint.b, 0.75)
			sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			fx_layer.add_child(sl)
			var stw: Tween = host.create_tween().set_parallel(true)
			stw.tween_property(sl, "scale", Vector2(1.18, 1.18), 0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			stw.tween_property(sl, "modulate:a", 0.0, 0.36).set_ease(Tween.EASE_IN)
			stw.chain().tween_callback(sl.queue_free)

	# 7. Flying ink droplets & sparks
	_spawn_particles(host, fx_layer, card_center, tint, 22 if is_ancho else 12, 1.15 if is_ancho else 0.80)

	# 8. Dramatic brief banner (never blocks hand cards!)
	var by: float = (vh * 0.30) if is_rival else (vh * 0.52)
	if power == 14:
		_spawn_banner(host, fx_layer, "¡ANCHO DE ESPADAS!", tint, vw, vh, by)
	elif power == 13:
		_spawn_banner(host, fx_layer, "¡ANCHO DE BASTOS!", tint, vw, vh, by)
	else:
		_spawn_banner(host, fx_layer, "¡SIETE BRAVO!", tint, vw, vh, by)

static func play_truco_boom(host: Node, stage_root: Control, fx_layer: Control, base_id: String, vw: float, vh: float) -> void:
	if host == null:
		return
	_play_sfx(host, "res://assets/audio/fx/truco_boom.mp3", 2.4)
	var tint: Color = BASE_COLORS.get(base_id, Color(0.96, 0.76, 0.36))
	if fx_layer != null:
		var sl_tex: Texture2D = _load_tex("res://assets/layers/fx_speedlines.webp")
		if sl_tex != null:
			var sl: TextureRect = TextureRect.new()
			sl.texture = sl_tex
			sl.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			sl.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			var ssz: float = maxf(vw, vh) * 0.90
			sl.size = Vector2(ssz, ssz)
			sl.pivot_offset = sl.size * 0.5
			sl.position = Vector2(vw * 0.5, vh * 0.36) - sl.size * 0.5
			sl.scale = Vector2(0.82, 0.82)
			sl.modulate = Color(tint.r, tint.g, tint.b, 0.58)
			sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			fx_layer.add_child(sl)
			var stw: Tween = host.create_tween().set_parallel(true)
			stw.tween_property(sl, "scale", Vector2(1.16, 1.16), 0.34).set_ease(Tween.EASE_OUT)
			stw.tween_property(sl, "modulate:a", 0.0, 0.34)
			stw.chain().tween_callback(sl.queue_free)
	if stage_root != null:
		stage_root.pivot_offset = Vector2(vw * 0.5, vh * 0.5)
		var tw: Tween = host.create_tween()
		tw.tween_property(stage_root, "scale", Vector2(1.028, 1.028), 0.06)
		tw.tween_property(stage_root, "scale", Vector2.ONE, 0.20).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

static func play_boss_intro(host: Node, fx_layer: Control, base_id: String, vw: float, vh: float) -> void:
	if host == null:
		return
	_play_sfx(host, "res://assets/audio/fx/boss_intro_hit.mp3", 2.0)
	if fx_layer == null:
		return
	var tint: Color = BASE_COLORS.get(base_id, Color(0.92, 0.30, 0.20))
	var fl: ColorRect = ColorRect.new()
	fl.size = Vector2(vw, vh)
	fl.position = Vector2.ZERO
	fl.color = Color(tint.r * 0.45, tint.g * 0.25, tint.b * 0.25, 0.32)
	fl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx_layer.add_child(fl)
	var tw: Tween = host.create_tween()
	tw.tween_property(fl, "modulate:a", 0.0, 0.65).set_ease(Tween.EASE_OUT)
	tw.tween_callback(fl.queue_free)
