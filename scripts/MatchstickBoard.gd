extends Control

var player_score: int = 0
var rival_score: int = 0
var target_score: int = 15
var rival_name: String = "EL PULPERO"
var gold_amount: int = 5
var accent_color: Color = Color(0.55, 0.11, 0.12)

func update_state(p_s: int, r_s: int, tgt: int, r_nm: String, g: int, acc: Color = Color(0.55, 0.11, 0.12)) -> void:
	player_score = p_s
	rival_score = r_s
	target_score = tgt
	rival_name = r_nm.to_upper()
	gold_amount = g
	accent_color = acc
	queue_redraw()

func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 10.0 or h < 10.0:
		return

	var ink: Color = Color(0.07, 0.03, 0.02, 1.0)
	var parchment: Color = Color(0.91, 0.82, 0.65, 0.97)
	var parchment_dark: Color = Color(0.75, 0.64, 0.47, 1.0)
	var ribbon_col: Color = accent_color
	var ribbon_dark: Color = accent_color.darkened(0.32)
	var font: Font = ThemeDB.fallback_font

	# Main parchment plank (taller & fuller, less dead space)
	var board_rect: Rect2 = Rect2(14, 10, w - 28, h - 18)
	draw_rect(Rect2(board_rect.position + Vector2(3, 6), board_rect.size), Color(0, 0, 0, 0.68), true)
	draw_rect(board_rect, parchment, true)
	draw_rect(Rect2(board_rect.position.x, board_rect.position.y + board_rect.size.y - 12, board_rect.size.x, 12), parchment_dark, true)
	draw_rect(board_rect, ink, false, 4.0)

	# Center divider line
	var cx: float = w * 0.5
	draw_line(Vector2(cx, 16), Vector2(cx, h - 22), Color(0.25, 0.14, 0.08, 0.50), 2.5)

	# Left ribbon: VOS
	var l_rib: Rect2 = Rect2(4, 0, 150, 34)
	draw_rect(Rect2(0, 10, 16, 24), ribbon_dark, true)
	draw_rect(l_rib, ribbon_col, true)
	draw_rect(l_rib, ink, false, 2.5)
	draw_string(font, Vector2(l_rib.position.x, 24), "VOS", HORIZONTAL_ALIGNMENT_CENTER, l_rib.size.x, 18, Color(0.99, 0.92, 0.78))

	# Right ribbon: RIVAL (wider + dynamic font size so names NEVER truncate!)
	var r_rib_w: float = minf(240.0, w * 0.40)
	var r_rib: Rect2 = Rect2(w - r_rib_w - 4.0, 0, r_rib_w, 34)
	draw_rect(Rect2(w - 16, 10, 16, 24), ribbon_dark, true)
	draw_rect(r_rib, ribbon_col, true)
	draw_rect(r_rib, ink, false, 2.5)
	var r_fsize: int = 16 if rival_name.length() <= 13 else (14 if rival_name.length() <= 17 else 12)
	draw_string(font, Vector2(r_rib.position.x, 23), rival_name, HORIZONTAL_ALIGNMENT_CENTER, r_rib.size.x, r_fsize, Color(0.99, 0.92, 0.78))

	# Larger matchsticks (groups of 5 in classic Argentine Truco squares)
	_draw_matchsticks(Vector2(28, 44), cx - 44, player_score, ink)
	_draw_matchsticks(Vector2(cx + 18, 44), cx - 44, rival_score, ink)

	# Bold readable score counters + gold badge
	var p_txt: String = "%d / %d" % [player_score, target_score]
	var r_txt: String = "%d / %d" % [rival_score, target_score]
	draw_string(font, Vector2(28, h - 18), p_txt, HORIZONTAL_ALIGNMENT_LEFT, 130, 18, Color(0.16, 0.06, 0.04))
	draw_string(font, Vector2(w - 158, h - 18), r_txt, HORIZONTAL_ALIGNMENT_RIGHT, 130, 18, Color(0.45, 0.08, 0.08))

	var g_txt: String = "● %d OROS" % gold_amount
	draw_string(font, Vector2(cx - 65, h - 18), g_txt, HORIZONTAL_ALIGNMENT_CENTER, 130, 15, Color(0.55, 0.34, 0.04))

func _draw_matchsticks(origin: Vector2, avail_w: float, score: int, ink: Color) -> void:
	if score <= 0:
		return
	var groups: int = int(ceil(float(score) / 5.0))
	var sq: float = 26.0
	var gap: float = 12.0
	var per_row: int = maxi(1, int((avail_w + gap) / (sq + gap)))
	var rem: int = score
	for g in range(groups):
		var col: int = g % per_row
		var row: int = g / per_row
		var gx: float = origin.x + col * (sq + gap)
		var gy: float = origin.y + row * (sq + 10.0)
		var cnt: int = mini(5, rem)
		rem -= cnt
		if cnt >= 1:
			_draw_match(Vector2(gx, gy + sq), Vector2(gx, gy), ink)
		if cnt >= 2:
			_draw_match(Vector2(gx, gy), Vector2(gx + sq, gy), ink)
		if cnt >= 3:
			_draw_match(Vector2(gx + sq, gy), Vector2(gx + sq, gy + sq), ink)
		if cnt >= 4:
			_draw_match(Vector2(gx + sq, gy + sq), Vector2(gx, gy + sq), ink)
		if cnt >= 5:
			_draw_match(Vector2(gx - 2, gy + sq + 2), Vector2(gx + sq + 2, gy - 2), ink)

func _draw_match(a: Vector2, b: Vector2, ink: Color) -> void:
	draw_line(a, b, ink, 6.2)
	draw_line(a, b, Color(0.86, 0.70, 0.42), 3.4)
	draw_circle(b, 4.8, ink)
	draw_circle(b, 3.2, Color(0.78, 0.14, 0.14))
