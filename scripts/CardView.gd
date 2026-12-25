extends Control
class_name CardView

signal card_pressed(card_view: CardView)

var card_data: Dictionary = {}
var face_up := false
var is_playable := false
var hand_index := -1

var front: Control
var back_img: TextureRect
var suit_textures := {}
var back_texture: Texture2D

const PINTA_SEGS := {"oro": 1, "copa": 2, "espada": 3, "basto": 4}
const PIP_LAYOUTS := {
	1: [[0.50, 0.50, 0.58]],
	2: [[0.50, 0.31, 0.34], [0.50, 0.69, 0.34]],
	3: [[0.50, 0.25, 0.28], [0.50, 0.50, 0.28], [0.50, 0.75, 0.28]],
	4: [[0.32, 0.30, 0.28], [0.68, 0.30, 0.28], [0.32, 0.70, 0.28], [0.68, 0.70, 0.28]],
	5: [[0.31, 0.28, 0.25], [0.69, 0.28, 0.25], [0.50, 0.50, 0.25], [0.31, 0.72, 0.25], [0.69, 0.72, 0.25]],
	6: [[0.31, 0.26, 0.23], [0.69, 0.26, 0.23], [0.31, 0.50, 0.23], [0.69, 0.50, 0.23], [0.31, 0.74, 0.23], [0.69, 0.74, 0.23]],
	7: [[0.31, 0.25, 0.22], [0.69, 0.25, 0.22], [0.31, 0.50, 0.22], [0.69, 0.50, 0.22], [0.31, 0.75, 0.22], [0.69, 0.75, 0.22], [0.50, 0.38, 0.21]],
}

func setup(data: Dictionary, start_face_up: bool = true) -> void:
	card_data = data
	face_up = start_face_up
	custom_minimum_size = Vector2(126, 188)
	size = Vector2(126, 188)
	pivot_offset = size * 0.5

	for s in ["espada", "basto", "oro", "copa"]:
		var p := "res://assets/cards/suit_%s.png" % s
		if ResourceLoader.exists(p):
			suit_textures[s] = load(p)
	if ResourceLoader.exists("res://assets/cards/card_back.jpg"):
		back_texture = load("res://assets/cards/card_back.jpg")

	_build_visuals()
	_sync_face()

func _build_visuals() -> void:
	for c in get_children():
		c.queue_free()

	# Card back
	back_img = TextureRect.new()
	back_img.set_anchors_preset(PRESET_FULL_RECT)
	back_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	back_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	back_img.texture = back_texture
	back_img.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(back_img)

	# Aged parchment front
	front = Panel.new()
	front.set_anchors_preset(PRESET_FULL_RECT)
	front.mouse_filter = MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.89, 0.79, 0.60, 1.0)
	style.border_color = Color(0.08, 0.04, 0.02, 1.0)
	style.set_border_width_all(4)
	style.set_corner_radius_all(8)
	style.shadow_color = Color(0, 0, 0, 0.75)
	style.shadow_size = 8
	front.add_theme_stylebox_override("panel", style)
	add_child(front)

	var n: int = card_data.get("n", 1)
	var s: String = card_data.get("s", "espada")

	# Top & bottom Pintas
	var segs: int = PINTA_SEGS.get(s, 1)
	for edge_y in [10.0, size.y - 13.0]:
		var total_w := size.x - 24.0
		var gap := 6.0
		var seg_w := (total_w - gap * (segs - 1)) / segs
		for i in range(segs):
			var bar := ColorRect.new()
			bar.color = Color(0.11, 0.06, 0.03, 1.0)
			bar.position = Vector2(12.0 + i * (seg_w + gap), edge_y)
			bar.size = Vector2(seg_w, 3.0)
			bar.mouse_filter = MOUSE_FILTER_IGNORE
			front.add_child(bar)

	# Corner numbers
	var tl := Label.new()
	tl.text = str(n)
	tl.position = Vector2(10, 14)
	tl.add_theme_color_override("font_color", Color(0.09, 0.04, 0.02))
	tl.add_theme_font_size_override("font_size", 24)
	tl.mouse_filter = MOUSE_FILTER_IGNORE
	front.add_child(tl)

	var br := Label.new()
	br.text = str(n)
	br.position = Vector2(size.x - 36, size.y - 44)
	br.add_theme_color_override("font_color", Color(0.09, 0.04, 0.02))
	br.add_theme_font_size_override("font_size", 24)
	br.mouse_filter = MOUSE_FILTER_IGNORE
	front.add_child(br)

	# Illustrated dark-ink suit pips or Sota/Caballo/Rey frame
	var tex: Texture2D = suit_textures.get(s)
	if n <= 7 and tex != null:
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
	elif tex != null:
		var lbl_name := "SOTA" if n == 10 else ("CABALLO" if n == 11 else "REY")
		var ftitle := Label.new()
		ftitle.text = lbl_name
		ftitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ftitle.position = Vector2(0, 38)
		ftitle.size = Vector2(size.x, 26)
		ftitle.add_theme_color_override("font_color", Color(0.22, 0.09, 0.05))
		ftitle.add_theme_font_size_override("font_size", 15)
		ftitle.mouse_filter = MOUSE_FILTER_IGNORE
		front.add_child(ftitle)

		var fig := TextureRect.new()
		fig.texture = tex
		fig.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		fig.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		fig.position = Vector2(size.x * 0.2, 62)
		fig.size = Vector2(size.x * 0.6, size.y * 0.45)
		fig.mouse_filter = MOUSE_FILTER_IGNORE
		front.add_child(fig)

func _sync_face() -> void:
	if front != null:
		front.visible = face_up
	if back_img != null:
		back_img.visible = not face_up

func flip_to(target_face_up: bool, duration: float = 0.24) -> void:
	if face_up == target_face_up:
		return
	var tw := create_tween()
	tw.tween_property(self, "scale:x", 0.0, duration * 0.5).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		face_up = target_face_up
		_sync_face()
	)
	tw.tween_property(self, "scale:x", 1.0, duration * 0.5).set_ease(Tween.EASE_OUT)

func _gui_input(event: InputEvent) -> void:
	if not is_playable:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		card_pressed.emit(self)
	elif event is InputEventScreenTouch and event.pressed:
		card_pressed.emit(self)
