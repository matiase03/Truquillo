extends CanvasLayer

signal emote_selected(emote_id: String)

const SHEET_COLS: int = 4
const SHEET_ROWS: int = 3
const SHEET_CELL: int = 192
const SHEET_FPS: float = 10.0

const EMOTES: Array = [
	{"id": "pombero_pregunta",       "label": "¿?",        "color": Color(0.76, 0.84, 0.42)},
	{"id": "lobizon_furia",          "label": "Furia",     "color": Color(0.95, 0.30, 0.24)},
	{"id": "luz_mala",               "label": "Dudoso",    "color": Color(0.68, 0.94, 0.48)},
	{"id": "gaucho_mate",            "label": "Matecito",  "color": Color(0.46, 0.82, 0.42)},
	{"id": "mandinga_risa",          "label": "Jaja",      "color": Color(0.98, 0.78, 0.28)},
	{"id": "granadero_silencio",     "label": "Shhh",      "color": Color(0.46, 0.72, 0.88)},
	{"id": "bruja_al_mazo",          "label": "Al mazo",   "color": Color(0.66, 0.56, 0.50)},
	{"id": "tata_miedo",             "label": "Miedo",     "color": Color(0.76, 0.56, 0.98)},
	{"id": "familiar_puteando",      "label": "¡LPM!",     "color": Color(0.94, 0.18, 0.22)},
	{"id": "payador_festejando",     "label": "Festejo",   "color": Color(0.98, 0.68, 0.24)},
	{"id": "dama_saludando",         "label": "Hola",      "color": Color(0.38, 0.86, 0.72)},
	{"id": "gaucho_llorando",        "label": "Llorando",  "color": Color(0.38, 0.68, 0.98)},
	{"id": "pulpero_sospecha",       "label": "Ojo...",    "color": Color(0.88, 0.64, 0.36)},
	{"id": "matrero_ancho",          "label": "¡ANCHO!",   "color": Color(1.00, 0.45, 0.16)},
	{"id": "lechuza_mal_aguero",     "label": "Mufa",      "color": Color(0.74, 0.78, 0.86)},
	{"id": "gaucho_bostezo",         "label": "Zzz...",    "color": Color(0.72, 0.66, 0.56)},
	{"id": "gaucho_mentiroso",       "label": "Chamuyo",   "color": Color(0.82, 0.48, 0.34)},
	{"id": "almamula_shock",         "label": "¡Salté!",   "color": Color(0.96, 0.46, 0.30)},
	{"id": "gaucho_facon",           "label": "A casa",    "color": Color(0.92, 0.28, 0.32)},
	{"id": "patriota_aplauso",       "label": "Bravo",     "color": Color(0.42, 0.76, 0.94)},
	{"id": "diablo_menor_chamuyo",   "label": "Te hice",   "color": Color(0.98, 0.58, 0.26)},
	{"id": "viuda_burla",            "label": "Burla",     "color": Color(0.72, 0.52, 0.68)},
	{"id": "caballero_brindis",      "label": "Salud",     "color": Color(0.88, 0.28, 0.38)},
	{"id": "oficial_realista_furia", "label": "¡VAMOS!",   "color": Color(0.98, 0.42, 0.22)},
	{"id": "parroquiano_ok",         "label": "OK",        "color": Color(0.56, 0.90, 0.46)},
]

var _root: Control
var _backdrop: Control
var _picker: PanelContainer
var _sfx_player: AudioStreamPlayer
var _tex_cache: Dictionary = {}
var _frames_cache: Dictionary = {}
var _last_send_msec: int = 0
var _enabled: bool = false

func _ready() -> void:
	layer = 92
	_root = Control.new()
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	_backdrop = Control.new()
	_backdrop.visible = false
	_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_backdrop.gui_input.connect(_on_backdrop_input)
	_root.add_child(_backdrop)

	_picker = PanelContainer.new()
	_picker.visible = false
	var psb: StyleBoxFlat = StyleBoxFlat.new()
	psb.bg_color = Color(0.11, 0.07, 0.06, 0.95)
	psb.border_color = Color(0.84, 0.64, 0.38, 0.90)
	psb.set_border_width_all(2)
	psb.set_corner_radius_all(14)
	psb.content_margin_left = 10
	psb.content_margin_right = 10
	psb.content_margin_top = 10
	psb.content_margin_bottom = 10
	_picker.add_theme_stylebox_override("panel", psb)
	_root.add_child(_picker)

	var grid: GridContainer = GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	_picker.add_child(grid)

	for e in EMOTES:
		var eid: String = str(e["id"])
		var btn: Button = Button.new()
		btn.custom_minimum_size = Vector2(82, 78)
		btn.text = ""
		var bsb: StyleBoxFlat = StyleBoxFlat.new()
		bsb.bg_color = Color(0.20, 0.13, 0.11, 0.96)
		bsb.border_color = e["color"]
		bsb.set_border_width_all(1)
		bsb.set_corner_radius_all(10)
		var bsb_h: StyleBoxFlat = bsb.duplicate()
		bsb_h.bg_color = Color(0.32, 0.21, 0.17, 0.98)
		btn.add_theme_stylebox_override("normal", bsb)
		btn.add_theme_stylebox_override("hover", bsb_h)
		btn.add_theme_stylebox_override("pressed", bsb_h)

		var vb: VBoxContainer = VBoxContainer.new()
		vb.set_anchors_preset(Control.PRESET_FULL_RECT)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 1)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(vb)

		var tr: TextureRect = TextureRect.new()
		tr.texture = _get_icon_tex(eid)
		tr.custom_minimum_size = Vector2(50, 50)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(tr)

		var lbl: Label = Label.new()
		lbl.text = str(e["label"])
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", Color(0.96, 0.91, 0.83))
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(lbl)

		btn.pressed.connect(func(): _on_emote_btn(eid))
		grid.add_child(btn)

	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.volume_db = 2.0
	add_child(_sfx_player)

	_layout()
	if get_viewport() != null and not get_viewport().size_changed.is_connected(_layout):
		get_viewport().size_changed.connect(_layout)

func _get_icon_tex(eid: String) -> Texture2D:
	if _tex_cache.has(eid):
		return _tex_cache[eid]
	var path: String = "res://assets/emotes/%s.webp" % eid
	if ResourceLoader.exists(path):
		var tex = load(path)
		if tex is Texture2D:
			_tex_cache[eid] = tex
			return tex
	return null

func _get_sprite_frames(eid: String) -> SpriteFrames:
	if _frames_cache.has(eid):
		return _frames_cache[eid]
	var sheet_path: String = "res://assets/emotes/anim_%s.webp" % eid
	if not ResourceLoader.exists(sheet_path):
		return null
	var sheet_tex = load(sheet_path)
	if not (sheet_tex is Texture2D):
		return null
	var sf: SpriteFrames = SpriteFrames.new()
	sf.add_animation("play")
	sf.set_animation_speed("play", SHEET_FPS)
	sf.set_animation_loop("play", true)
	for r in range(SHEET_ROWS):
		for c in range(SHEET_COLS):
			var at: AtlasTexture = AtlasTexture.new()
			at.atlas = sheet_tex
			at.region = Rect2(c * SHEET_CELL, r * SHEET_CELL, SHEET_CELL, SHEET_CELL)
			sf.add_frame("play", at)
	_frames_cache[eid] = sf
	return sf

func _layout() -> void:
	if _root == null:
		return
	var vp: Vector2 = Vector2(720, 1280)
	if get_viewport() != null:
		var r: Rect2 = get_viewport().get_visible_rect()
		if r.size.x > 10.0 and r.size.y > 10.0:
			vp = r.size
	_root.position = Vector2.ZERO
	_root.size = vp
	_backdrop.position = Vector2.ZERO
	_backdrop.size = vp
	var pw: float = minf(vp.x - 20.0, 456.0)
	_picker.position = Vector2((vp.x - pw) * 0.5, 220.0)
	_picker.size = Vector2(pw, 436.0)

func set_enabled(on: bool) -> void:
	_enabled = on
	if not on:
		close_picker()

func toggle_picker() -> void:
	if not _enabled:
		return
	var show_now: bool = not _picker.visible
	_picker.visible = show_now
	_backdrop.visible = show_now

func close_picker() -> void:
	if _picker != null:
		_picker.visible = false
	if _backdrop != null:
		_backdrop.visible = false

func _on_backdrop_input(event: InputEvent) -> void:
	if (event is InputEventScreenTouch and event.pressed) or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		close_picker()

func _on_emote_btn(emote_id: String) -> void:
	close_picker()
	var now: int = Time.get_ticks_msec()
	if now - _last_send_msec < 650:
		return
	_last_send_msec = now
	emote_selected.emit(emote_id)

func _find_emote(emote_id: String) -> Dictionary:
	for e in EMOTES:
		if str(e["id"]) == emote_id:
			return e
	return {}

func show_emote(emote_id: String, from_rival: bool) -> void:
	var info: Dictionary = _find_emote(emote_id)
	if info.is_empty():
		return

	# Dedicated AudioStreamPlayer: never interrupts music, ambient, narrator, or truco voices!
	var sfx_path: String = "res://assets/audio/emotes/%s.mp3" % emote_id
	if ResourceLoader.exists(sfx_path):
		var st = load(sfx_path)
		if st != null:
			_sfx_player.stream = st
			_sfx_player.play()

	var vp: Vector2 = Vector2(720, 1280)
	if get_viewport() != null:
		var r: Rect2 = get_viewport().get_visible_rect()
		if r.size.x > 10.0 and r.size.y > 10.0:
			vp = r.size

	# Compact sticker tucked right next to the character sprite (never blocks cards!)
	var box_size: float = 122.0
	var holder: Control = Control.new()
	holder.size = Vector2(box_size, box_size)
	holder.pivot_offset = Vector2(box_size * 0.5, box_size * 0.5)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var bg: Panel = Panel.new()
	bg.size = Vector2(box_size, box_size)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bs: StyleBoxFlat = StyleBoxFlat.new()
	bs.bg_color = Color(0.08, 0.05, 0.04, 0.72)
	bs.border_color = info["color"]
	bs.set_border_width_all(2)
	bs.set_corner_radius_all(28)
	bg.add_theme_stylebox_override("panel", bs)
	holder.add_child(bg)

	var sf: SpriteFrames = _get_sprite_frames(emote_id)
	if sf != null:
		var spr: AnimatedSprite2D = AnimatedSprite2D.new()
		spr.sprite_frames = sf
		spr.animation = "play"
		spr.position = Vector2(box_size * 0.5, box_size * 0.5)
		var sc: float = (box_size - 10.0) / float(SHEET_CELL)
		spr.scale = Vector2(sc, sc)
		spr.play("play")
		holder.add_child(spr)
	else:
		var tr: TextureRect = TextureRect.new()
		tr.texture = _get_icon_tex(emote_id)
		tr.position = Vector2(8, 8)
		tr.size = Vector2(box_size - 16, box_size - 16)
		tr.pivot_offset = tr.size * 0.5
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(tr)

	# Rival: right next to top rival sprite; Player: bottom-left side clear of hand cards
	var base_x: float = (vp.x - box_size - 20.0) if from_rival else 18.0
	var base_y: float = 256.0 if from_rival else (vp.y - 494.0)
	holder.position = Vector2(base_x, base_y)
	holder.scale = Vector2(0.15, 0.15)
	holder.modulate.a = 0.0
	_root.add_child(holder)

	var tw: Tween = create_tween()
	tw.tween_property(holder, "modulate:a", 1.0, 0.12)
	tw.parallel().tween_property(holder, "scale", Vector2(1.08, 1.08), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(holder, "scale", Vector2(1.0, 1.0), 0.10)
	tw.tween_interval(1.85)
	tw.tween_property(holder, "scale", Vector2(0.2, 0.2), 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(holder, "modulate:a", 0.0, 0.20)
	tw.tween_callback(holder.queue_free)
