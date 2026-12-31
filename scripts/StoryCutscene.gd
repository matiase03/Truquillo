extends CanvasLayer

signal finished

var _slides: Array = []
var _slide_idx: int = 0
var _root: Control
var _bg: ColorRect
var _tex_a: TextureRect
var _tex_b: TextureRect
var _vig: TextureRect
var _use_a: bool = true
var _title_label: Label
var _sub_box: PanelContainer
var _sub_label: Label
var _skip_btn: Button
var _hint_label: Label
var _audio: AudioStreamPlayer
var _kb_tween: Tween
var _txt_tween: Tween
var _slide_timer: float = 0.0
var _slide_dur: float = 8.0
var _running: bool = false
var _on_done: Callable

func setup(title: String, slides: Array, audio_path: String, on_done: Callable) -> void:
	layer = 100
	_slides = slides
	_on_done = on_done

	_root = Control.new()
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.gui_input.connect(_on_root_input)
	add_child(_root)

	_bg = ColorRect.new()
	_bg.color = Color(0.02, 0.02, 0.03, 1.0)
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_bg)

	_tex_a = _make_layer()
	_tex_b = _make_layer()
	_root.add_child(_tex_a)
	_root.add_child(_tex_b)

	var grad: Gradient = Gradient.new()
	grad.colors = PackedColorArray([Color(0, 0, 0, 0.84), Color(0, 0, 0, 0.06), Color(0, 0, 0, 0.92)])
	grad.offsets = PackedFloat32Array([0.0, 0.42, 1.0])
	var gtex: GradientTexture2D = GradientTexture2D.new()
	gtex.gradient = grad
	gtex.fill_from = Vector2(0.5, 0.0)
	gtex.fill_to = Vector2(0.5, 1.0)
	_vig = TextureRect.new()
	_vig.texture = gtex
	_vig.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_vig.stretch_mode = TextureRect.STRETCH_SCALE
	_vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_vig)

	_title_label = Label.new()
	_title_label.text = title.to_upper()
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title_label.add_theme_color_override("font_color", Color(0.92, 0.75, 0.50, 0.95))
	_title_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	_title_label.add_theme_constant_override("shadow_offset_y", 2)
	_title_label.add_theme_font_size_override("font_size", 26)
	_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_title_label)

	_sub_box = PanelContainer.new()
	var sbox: StyleBoxFlat = StyleBoxFlat.new()
	sbox.bg_color = Color(0.04, 0.03, 0.03, 0.72)
	sbox.border_color = Color(0.75, 0.56, 0.36, 0.35)
	sbox.set_border_width_all(1)
	sbox.set_corner_radius_all(12)
	sbox.content_margin_left = 22
	sbox.content_margin_right = 22
	sbox.content_margin_top = 16
	sbox.content_margin_bottom = 16
	_sub_box.add_theme_stylebox_override("panel", sbox)
	_sub_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_sub_box)

	_sub_label = Label.new()
	_sub_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_sub_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sub_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_sub_label.add_theme_color_override("font_color", Color(0.97, 0.93, 0.87, 1.0))
	_sub_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
	_sub_label.add_theme_constant_override("shadow_offset_y", 2)
	_sub_label.add_theme_font_size_override("font_size", 23)
	_sub_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sub_box.add_child(_sub_label)

	_hint_label = Label.new()
	_hint_label.text = "Tocá para avanzar"
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_hint_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hint_label.add_theme_color_override("font_color", Color(0.84, 0.76, 0.65, 0.72))
	_hint_label.add_theme_font_size_override("font_size", 15)
	_hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_hint_label)

	_skip_btn = Button.new()
	_skip_btn.text = "SALTAR »"
	_skip_btn.add_theme_font_size_override("font_size", 18)
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.14, 0.09, 0.07, 0.88)
	sb.border_color = Color(0.82, 0.62, 0.38, 0.85)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(10)
	_skip_btn.add_theme_stylebox_override("normal", sb)
	_skip_btn.add_theme_stylebox_override("hover", sb)
	_skip_btn.add_theme_stylebox_override("pressed", sb)
	_skip_btn.add_theme_color_override("font_color", Color(0.95, 0.88, 0.76))
	_skip_btn.pressed.connect(_close)
	_root.add_child(_skip_btn)

	_layout()
	if get_viewport() != null and not get_viewport().size_changed.is_connected(_layout):
		get_viewport().size_changed.connect(_layout)

	_audio = AudioStreamPlayer.new()
	add_child(_audio)
	if not audio_path.is_empty() and ResourceLoader.exists(audio_path):
		var st = load(audio_path)
		if st:
			_audio.stream = st
			_audio.play()

	_slide_idx = 0
	_running = true
	_show_slide(0)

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
	_bg.position = Vector2.ZERO
	_bg.size = vp
	_vig.position = Vector2.ZERO
	_vig.size = vp
	for tr in [_tex_a, _tex_b]:
		if tr != null:
			tr.position = Vector2.ZERO
			tr.size = vp
			tr.pivot_offset = vp * 0.5
	_title_label.position = Vector2(24, 48)
	_title_label.size = Vector2(vp.x - 48, 44)
	var sub_w: float = maxf(260.0, vp.x - 56.0)
	var sub_h: float = 220.0
	_sub_box.position = Vector2(28, vp.y - sub_h - 104)
	_sub_box.size = Vector2(sub_w, sub_h)
	_hint_label.position = Vector2(32, vp.y - 74)
	_hint_label.size = Vector2(240, 44)
	_skip_btn.position = Vector2(vp.x - 168, vp.y - 78)
	_skip_btn.size = Vector2(142, 48)

func _make_layer() -> TextureRect:
	var tr: TextureRect = TextureRect.new()
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tr.modulate.a = 0.0
	tr.pivot_offset = Vector2(360, 640)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr

func _show_slide(idx: int) -> void:
	if idx >= _slides.size():
		_close()
		return
	var s: Dictionary = _slides[idx]
	var img_p: String = str(s.get("img", ""))
	var txt: String = str(s.get("text", ""))
	_slide_dur = float(s.get("duration", 10.0))
	_slide_timer = 0.0

	var cur_tr: TextureRect = _tex_a if _use_a else _tex_b
	var old_tr: TextureRect = _tex_b if _use_a else _tex_a
	_use_a = not _use_a

	if not img_p.is_empty() and ResourceLoader.exists(img_p):
		cur_tr.texture = load(img_p)
	cur_tr.scale = Vector2(1.0, 1.0)
	cur_tr.position = Vector2.ZERO
	cur_tr.modulate.a = 0.0

	if _kb_tween:
		_kb_tween.kill()
	_kb_tween = create_tween().set_parallel(true)
	_kb_tween.tween_property(cur_tr, "modulate:a", 1.0, 1.0)
	_kb_tween.tween_property(old_tr, "modulate:a", 0.0, 1.0)
	_kb_tween.tween_property(cur_tr, "scale", Vector2(1.08, 1.08), _slide_dur)

	_sub_label.text = txt
	_sub_label.visible_characters = 0
	if _txt_tween:
		_txt_tween.kill()
	_txt_tween = create_tween()
	var read_t: float = clampf(float(txt.length()) * 0.046, 1.8, maxf(2.0, _slide_dur - 1.5))
	_txt_tween.tween_property(_sub_label, "visible_characters", txt.length(), read_t)

func _process(delta: float) -> void:
	if not _running:
		return
	_slide_timer += delta
	if _slide_timer >= _slide_dur:
		_slide_idx += 1
		_show_slide(_slide_idx)

func _on_root_input(event: InputEvent) -> void:
	if not _running:
		return
	var tapped: bool = false
	if event is InputEventScreenTouch and event.pressed:
		tapped = true
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		tapped = true
	if tapped:
		_slide_idx += 1
		_show_slide(_slide_idx)

func _close() -> void:
	if not _running:
		return
	_running = false
	if _kb_tween:
		_kb_tween.kill()
	if _txt_tween:
		_txt_tween.kill()
	if _audio:
		_audio.stop()
	var cb: Callable = _on_done
	finished.emit()
	queue_free()
	if cb.is_valid():
		cb.call()
