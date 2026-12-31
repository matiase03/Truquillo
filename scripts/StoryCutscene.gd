extends Control
class_name StoryCutscene

signal finished

var _slides: Array = []
var _slide_idx: int = 0
var _tex_a: TextureRect
var _tex_b: TextureRect
var _use_a: bool = true
var _sub_label: Label
var _title_label: Label
var _audio: AudioStreamPlayer
var _kb_tween: Tween
var _txt_tween: Tween
var _slide_timer: float = 0.0
var _slide_dur: float = 8.0
var _running: bool = false
var _on_done: Callable

func setup(title: String, slides: Array, audio_path: String, on_done: Callable) -> void:
	_slides = slides
	_on_done = on_done
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 200

	var bg: ColorRect = ColorRect.new()
	bg.color = Color(0.02, 0.02, 0.03, 1.0)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	_tex_a = _make_layer()
	_tex_b = _make_layer()
	add_child(_tex_a)
	add_child(_tex_b)

	# Subtle dark vignette at top and bottom so text is always crisp
	var grad: Gradient = Gradient.new()
	grad.colors = PackedColorArray([Color(0, 0, 0, 0.85), Color(0, 0, 0, 0.08), Color(0, 0, 0, 0.90)])
	grad.offsets = PackedFloat32Array([0.0, 0.42, 1.0])
	var gtex: GradientTexture2D = GradientTexture2D.new()
	gtex.gradient = grad
	gtex.fill_from = Vector2(0.5, 0.0)
	gtex.fill_to = Vector2(0.5, 1.0)
	var vig: TextureRect = TextureRect.new()
	vig.texture = gtex
	vig.set_anchors_preset(Control.PRESET_FULL_RECT)
	vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vig)

	_title_label = Label.new()
	_title_label.text = title.to_upper()
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_title_label.offset_top = 48
	_title_label.offset_bottom = 92
	_title_label.add_theme_color_override("font_color", Color(0.90, 0.72, 0.48, 0.92))
	_title_label.add_theme_font_size_override("font_size", 24)
	_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_title_label)

	var sub_box: MarginContainer = MarginContainer.new()
	sub_box.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	sub_box.offset_top = -310
	sub_box.offset_bottom = -96
	sub_box.add_theme_constant_override("margin_left", 34)
	sub_box.add_theme_constant_override("margin_right", 34)
	sub_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sub_box)

	_sub_label = Label.new()
	_sub_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_sub_label.add_theme_color_override("font_color", Color(0.96, 0.92, 0.86, 1.0))
	_sub_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
	_sub_label.add_theme_constant_override("shadow_offset_y", 2)
	_sub_label.add_theme_font_size_override("font_size", 24)
	_sub_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sub_box.add_child(_sub_label)

	var skip_btn: Button = Button.new()
	skip_btn.text = "SALTAR »"
	skip_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	skip_btn.offset_left = -168
	skip_btn.offset_right = -24
	skip_btn.offset_top = -76
	skip_btn.offset_bottom = -26
	skip_btn.add_theme_font_size_override("font_size", 18)
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.12, 0.08, 0.07, 0.78)
	sb.border_color = Color(0.75, 0.56, 0.36, 0.75)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(10)
	skip_btn.add_theme_stylebox_override("normal", sb)
	skip_btn.add_theme_stylebox_override("hover", sb)
	skip_btn.add_theme_stylebox_override("pressed", sb)
	skip_btn.add_theme_color_override("font_color", Color(0.94, 0.86, 0.74))
	skip_btn.pressed.connect(_close)
	add_child(skip_btn)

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

func _make_layer() -> TextureRect:
	var tr: TextureRect = TextureRect.new()
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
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
	_kb_tween.tween_property(cur_tr, "modulate:a", 1.0, 1.2)
	_kb_tween.tween_property(old_tr, "modulate:a", 0.0, 1.2)
	# Gentle Ken Burns zoom in
	_kb_tween.tween_property(cur_tr, "scale", Vector2(1.09, 1.09), _slide_dur)

	_sub_label.text = txt
	_sub_label.visible_characters = 0
	if _txt_tween:
		_txt_tween.kill()
	_txt_tween = create_tween()
	var read_t: float = clampf(float(txt.length()) * 0.048, 1.8, maxf(2.0, _slide_dur - 1.5))
	_txt_tween.tween_property(_sub_label, "visible_characters", txt.length(), read_t)

func _process(delta: float) -> void:
	if not _running:
		return
	_slide_timer += delta
	if _slide_timer >= _slide_dur:
		_slide_idx += 1
		_show_slide(_slide_idx)

func _gui_input(event: InputEvent) -> void:
	if not _running:
		return
	if event is InputEventScreenTouch and event.pressed:
		_slide_idx += 1
		_show_slide(_slide_idx)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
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
