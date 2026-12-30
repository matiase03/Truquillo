extends Control
class_name CardView

signal card_pressed(card_view: CardView)

var card_data: Dictionary = {}
var face_up := false
var is_playable := false:
	set(v):
		is_playable = v
		_update_glow()
var hand_index := -1

var body_pivot: Control
var shadow_rect: Panel
var glow_border: Panel
var front: Control
var back_frame: Panel
var back_img: TextureRect
var suit_textures := {}
var back_texture: Texture2D

const PINTA_SEGS := {"oro": 1, "copa": 2, "espada": 3, "basto": 4}
const PIP_LAYOUTS := {
	1: [[0.50, 0.50, 0.56]],
	2: [[0.50, 0.31, 0.33], [0.50, 0.69, 0.33]],
	3: [[0.50, 0.26, 0.28], [0.50, 0.50, 0.28], [0.50, 0.74, 0.28]],
	4: [[0.32, 0.31, 0.27], [0.68, 0.31, 0.27], [0.32, 0.69, 0.27], [0.68, 0.69, 0.27]],
	5: [[0.31, 0.29, 0.25], [0.69, 0.29, 0.25], [0.50, 0.50, 0.25], [0.31, 0.71, 0.25], [0.69, 0.71, 0.25]],
	6: [[0.31, 0.27, 0.23], [0.69, 0.27, 0.23], [0.31, 0.50, 0.23], [0.69, 0.50, 0.23], [0.31, 0.73, 0.23], [0.69, 0.73, 0.23]],
	7: [[0.31, 0.26, 0.22], [0.69, 0.26, 0.22], [0.31, 0.50, 0.22], [0.69, 0.50, 0.22], [0.31, 0.74, 0.22], [0.69, 0.74, 0.22], [0.50, 0.38, 0.21]],
}

func setup(data: Dictionary, start_face_up: bool = true) -> void:
	card_data = data
	face_up = start_face_up
	custom_minimum_size = Vector2(132, 196)
	size = Vector2(132, 196)
	pivot_offset = size * 0.5
	mouse_filter = MOUSE_FILTER_STOP

	for s in ["espada", "basto", "oro", "copa"]:
		var p := "res://assets/cards/suit_%s.png" % s
		if ResourceLoader.exists(p):
			suit_textures[s] = load(p)
	if ResourceLoader.exists("res://assets/cards/card_back.jpg"):
		back_texture = load("res://assets/cards/card_back.jpg")

	_build_visuals()
	_sync_face()
	_update_glow()

func _build_visuals() -> void:
	for c in get_children():
		c.queue_free()

	body_pivot = Control.new()
	body_pivot.size = size
	body_pivot.pivot_offset = size * 0.5
	body_pivot.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(body_pivot)

	# Drop shadow on wooden table
	shadow_rect = Panel.new()
	shadow_rect.position = Vector2(6, 10)
	shadow_rect.size = size
	shadow_rect.mouse_filter = MOUSE_FILTER_IGNORE
	var sh_style := StyleBoxFlat.new()
	sh_style.bg_color = Color(0.02, 0.01, 0.0, 0.65)
	sh_style.set_corner_radius_all(9)
	shadow_rect.add_theme_stylebox_override("panel", sh_style)
	body_pivot.add_child(shadow_rect)

	# Subtle warm glow border when playable
	glow_border = Panel.new()
	glow_border.position = Vector2(-3, -3)
	glow_border.size = size + Vector2(6, 6)
	glow_border.mouse_filter = MOUSE_FILTER_IGNORE
	var gst := StyleBoxFlat.new()
	gst.bg_color = Color(0, 0, 0, 0)
	gst.border_color = Color(0.84, 0.66, 0.34, 0.82)
	gst.set_border_width_all(3)
	gst.set_corner_radius_all(10)
	glow_border.add_theme_stylebox_override("panel", gst)
	body_pivot.add_child(glow_border)

	# Ornate card back
	back_frame = Panel.new()
	back_frame.set_anchors_preset(PRESET_FULL_RECT)
	back_frame.mouse_filter = MOUSE_FILTER_IGNORE
	var bf_style := StyleBoxFlat.new()
	bf_style.bg_color = Color(0.05, 0.06, 0.08, 1.0)
	bf_style.border_color = Color(0.05, 0.02, 0.01, 1.0)
	bf_style.set_border_width_all(3)
	bf_style.set_corner_radius_all(8)
	back_frame.add_theme_stylebox_override("panel", bf_style)
	body_pivot.add_child(back_frame)

	back_img = TextureRect.new()
	back_img.set_anchors_preset(PRESET_FULL_RECT)
	back_img.offset_left = 3
	back_img.offset_top = 3
	back_img.offset_right = -3
	back_img.offset_bottom = -3
	back_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	back_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	back_img.texture = back_texture
	back_img.mouse_filter = MOUSE_FILTER_IGNORE
	back_frame.add_child(back_img)

	# Illustrated vintage parchment front
	front = Control.new()
	front.size = size
	front.mouse_filter = MOUSE_FILTER_IGNORE
	body_pivot.add_child(front)

	var n: int = card_data.get("n", 1)
	var s: String = card_data.get("s", "espada")

	# Pick dedicated dark-folklore illustration for every Ace and Spanish figure!
	var bg_path := "res://assets/cards/card_parchment.jpg"
	var is_full_art := false
	if n == 1:
		var ace_path := "res://assets/cards/card_ace_%s.jpg" % s
		if ResourceLoader.exists(ace_path):
			bg_path = ace_path
			is_full_art = true
	elif n == 10 and ResourceLoader.exists("res://assets/cards/card_sota.jpg"):
		bg_path = "res://assets/cards/card_sota.jpg"
		is_full_art = true
	elif n == 11 and ResourceLoader.exists("res://assets/cards/card_caballo.jpg"):
		bg_path = "res://assets/cards/card_caballo.jpg"
		is_full_art = true
	elif n == 12 and ResourceLoader.exists("res://assets/cards/card_rey.jpg"):
		bg_path = "res://assets/cards/card_rey.jpg"
		is_full_art = true

	var bg_tex := TextureRect.new()
	bg_tex.position = Vector2(3, 3)
	bg_tex.size = size - Vector2(6, 6)
	bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg_tex.texture = load(bg_path)
	bg_tex.mouse_filter = MOUSE_FILTER_IGNORE
	front.add_child(bg_tex)

	# Outer heavy dark-ink border
	var frame := Panel.new()
	frame.size = size
	frame.mouse_filter = MOUSE_FILTER_IGNORE
	var fst := StyleBoxFlat.new()
	fst.bg_color = Color(0, 0, 0, 0)
	fst.border_color = Color(0.05, 0.06, 0.08, 1.0)
	fst.set_border_width_all(4)
	fst.set_corner_radius_all(8)
	frame.add_theme_stylebox_override("panel", fst)
	front.add_child(frame)

	# Top & bottom Pintas
	var segs: int = PINTA_SEGS.get(s, 1)
	for edge_y in [8.0, size.y - 11.0]:
		var total_w := size.x - 24.0
		var gap := 6.0
		var seg_w := (total_w - gap * (segs - 1)) / segs
		for i in range(segs):
			var bar := ColorRect.new()
			bar.color = Color(0.07, 0.06, 0.08, 0.95)
			bar.position = Vector2(12.0 + i * (seg_w + gap), edge_y)
			bar.size = Vector2(seg_w, 3.0)
			bar.mouse_filter = MOUSE_FILTER_IGNORE
			front.add_child(bar)

	# Corner numbers with crisp cream backing for instant legibility
	var tl_bg := ColorRect.new()
	tl_bg.position = Vector2(8, 12)
	tl_bg.size = Vector2(30, 28)
	tl_bg.color = Color(0.0, 0.0, 0.0, 0.0)
	tl_bg.mouse_filter = MOUSE_FILTER_IGNORE
	front.add_child(tl_bg)

	var tl := Label.new()
	tl.text = str(n)
	tl.position = Vector2(11, 10)
	tl.add_theme_color_override("font_color", Color(0.06, 0.05, 0.06))
	tl.add_theme_color_override("font_outline_color", Color(0.92, 0.89, 0.82, 0.92))
	tl.add_theme_constant_override("outline_size", 5)
	tl.add_theme_font_size_override("font_size", 24)
	tl.mouse_filter = MOUSE_FILTER_IGNORE
	front.add_child(tl)

	var br_bg := ColorRect.new()
	br_bg.position = Vector2(size.x - 38, size.y - 40)
	br_bg.size = Vector2(30, 28)
	br_bg.color = Color(0.0, 0.0, 0.0, 0.0)
	br_bg.mouse_filter = MOUSE_FILTER_IGNORE
	front.add_child(br_bg)

	var br := Label.new()
	br.text = str(n)
	br.position = Vector2(size.x - 36, size.y - 42)
	br.add_theme_color_override("font_color", Color(0.06, 0.05, 0.06))
	br.add_theme_color_override("font_outline_color", Color(0.92, 0.89, 0.82, 0.92))
	br.add_theme_constant_override("outline_size", 5)
	br.add_theme_font_size_override("font_size", 24)
	br.mouse_filter = MOUSE_FILTER_IGNORE
	front.add_child(br)

	# Suit emblem badge on full-art figures so player always reads the suit at a glance
	var tex: Texture2D = suit_textures.get(s)
	if is_full_art and tex != null and n >= 10:
		# Palo más ancho y visible en Sota/Caballo/Rey (sin fondo opaco)
		var badge := TextureRect.new()
		badge.texture = tex
		badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		badge.position = Vector2(4, 38)
		badge.size = Vector2(46, 68)
		badge.mouse_filter = MOUSE_FILTER_IGNORE
		front.add_child(badge)
		var badge_br := TextureRect.new()
		badge_br.texture = tex
		badge_br.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		badge_br.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		badge_br.position = Vector2(size.x - 46, size.y - 102)
		badge_br.size = Vector2(40, 58)
		badge_br.mouse_filter = MOUSE_FILTER_IGNORE
		front.add_child(badge_br)
	elif not is_full_art and tex != null and n <= 7:
		for pos in PIP_LAYOUTS[n]:
			var pip := TextureRect.new()
			pip.texture = tex
			pip.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			pip.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			var w: float = size.x * pos[2]
			var h: float = size.y * pos[2] * 0.85
			pip.size = Vector2(w, h)
			pip.position = Vector2(size.x * pos[0] - w * 0.5, size.y * pos[1] - h * 0.5)
			pip.mouse_filter = MOUSE_FILTER_IGNORE
			front.add_child(pip)

func _update_glow() -> void:
	if glow_border != null:
		glow_border.visible = is_playable and face_up

func set_table_shadow(on_table: bool) -> void:
	if shadow_rect != null:
		shadow_rect.position = Vector2(5, 8) if on_table else Vector2(8, 16)
		shadow_rect.modulate.a = 0.85 if on_table else 0.45

func _sync_face() -> void:
	if front != null:
		front.visible = face_up
	if back_frame != null:
		back_frame.visible = not face_up
	_update_glow()

func flip_to(target_face_up: bool, duration: float = 0.22) -> void:
	if face_up == target_face_up or body_pivot == null:
		return
	var tw := create_tween()
	tw.tween_property(body_pivot, "scale:x", 0.02, duration * 0.5).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		face_up = target_face_up
		_sync_face()
	)
	tw.tween_property(body_pivot, "scale:x", 1.0, duration * 0.5).set_ease(Tween.EASE_OUT)

func _gui_input(event: InputEvent) -> void:
	if not is_playable:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		card_pressed.emit(self)
	elif event is InputEventScreenTouch and event.pressed:
		accept_event()
		card_pressed.emit(self)

func set_winner_glow(on: bool) -> void:
	if glow_border != null:
		glow_border.visible = on or (is_playable and face_up)
