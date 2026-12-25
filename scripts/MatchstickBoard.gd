extends Control

var player_score: int = 0
var rival_score: int = 0
var target_score: int = 12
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

	# Main parchment plank
	var board_rect: Rect2 = Rect2(26, 8, w - 52, h - 18)
	draw_rect(Rect2(board_rect.position + Vector2(3, 6), board_rect.size), Color(0, 0, 0, 0.65), true)
	draw_rect(board_rect, parchment, true)
	draw_rect(Rect2(board_rect.position.x, board_rect.position.y + board_rect.size.y - 10, board_rect.size.x, 10), parchment_dark, true)
	draw_rect(board_rect, ink, false, 3.5)

	# Center divider line
	var cx: float = w * 0.5
	draw_line(Vector2(cx, 16), Vector2(cx, h - 18), Color(0.25, 0.14, 0.08, 0.45), 2.5)

	# Left ribbon: VOS
	var l_rib: Rect2 = Rect2(6, 0, 148, 30)
	draw_rect(Rect2(0, 8, 18, 22), ribbon_dark, true)
	draw_rect(l_rib, ribbon_col, true)
	draw_rect(l_rib, ink, false, 2.5)
	draw_string(font, Vector2(l_rib.position.x, 22), "VOS", HORIZONTAL_ALIGNMENT_CENTER, l_rib.size.x, 16, Color(0.99, 0.92, 0.78))

	# Right ribbon: RIVAL
	var r_rib: Rect2 = Rect2(w - 154, 0, 148, 30)
	draw_rect(Rect2(w - 18, 8, 18, 22), ribbon_dark, true)
	draw_rect(r_rib, ribbon_col, true)
	draw_rect(r_rib, ink, false, 2.5)
	var disp_name: String = rival_name if rival_name.length() <= 13 else rival_name.substr(0, 12) + "."
	draw_string(font, Vector2(r_rib.position.x, 22), disp_name, HORIZONTAL_ALIGNMENT_CENTER, r_rib.size.x, 14, Color(0.99, 0.92, 0.78))

	# Matchsticks (groups of 5 in classic Argentine Truco squares)
	_draw_matchsticks(Vector2(38, 38), cx - 48, player_score, ink)
	_draw_matchsticks(Vector2(cx + 12, 38), cx - 50, rival_score, ink)

	# Compact readable score counters at bottom of banner
	var p_txt: String = "%d / %d" % [player_score, target_score]
	var r_txt: String = "%d / %d" % [rival_score, target_score]
	draw_string(font, Vector2(36, h - 18), p_txt, HORIZONTAL_ALIGNMENT_LEFT, 120, 14, Color(0.20, 0.08, 0.05))
	draw_string(font, Vector2(w - 156, h - 18), r_txt, HORIZONTAL_ALIGNMENT_RIGHT, 120, 14, Color(0.20, 0.08, 0.05))

	# Gold badge centered at bottom
	var g_txt: String = "● %d OROS" % gold_amount
	draw_string(font, Vector2(cx - 55, h - 18), g_txt, HORIZONTAL_ALIGNMENT_CENTER, 110, 12, Color(0.55, 0.34, 0.04))

func _draw_matchsticks(origin: Vector2, avail_w: float, score: int, ink: Color) -> void:
	if score <= 0:
		return
	var groups: int = int(ceil(float(score) / 5.0))
	var sq: float = 20.0
	var gap: float = 10.0
	var per_row: int = maxi(1, int((avail_w + gap) / (sq + gap)))
	var rem: int = score
	for g in range(groups):
		var col: int = g % per_row
		var row: int = g / per_row
		var gx: float = origin.x + col * (sq + gap)
		var gy: float = origin.y + row * (sq + 8.0)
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
	draw_line(a, b, ink, 5.2)
	draw_line(a, b, Color(0.84, 0.68, 0.42), 2.8)
	draw_circle(b, 4.1, ink)
	draw_circle(b, 2.7, Color(0.76, 0.14, 0.14))
