extends Control
class_name Online3v3Screen

signal closed

const OnlineRoster = preload("res://scripts/OnlineRoster.gd")
const CardView = preload("res://scripts/CardView.gd")
const VoiceChatScript = preload("res://scripts/VoiceChat.gd")
const TrucoAI = preload("res://scripts/TrucoAI.gd")

class _Match3v3Board:
	extends Control
	var us_score: int = 0
	var them_score: int = 0
	var target_score: int = 15
	var room_txt: String = ""

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w < 10.0 or h < 10.0:
			return
		var ink: Color = Color(0.08, 0.035, 0.02, 1.0)
		var parch: Color = Color(0.91, 0.82, 0.65, 0.96)
		var parch_d: Color = Color(0.74, 0.62, 0.45, 1.0)
		var font: Font = ThemeDB.fallback_font

		var br: Rect2 = Rect2(4, 4, w - 8, h - 8)
		draw_rect(Rect2(br.position + Vector2(2, 4), br.size), Color(0, 0, 0, 0.62), true)
		draw_rect(br, parch, true)
		draw_rect(Rect2(br.position.x, br.position.y + br.size.y - 8, br.size.x, 8), parch_d, true)
		draw_rect(br, ink, false, 3.0)

		var cx: float = w * 0.5
		draw_line(Vector2(cx, 10), Vector2(cx, h - 10), Color(0.28, 0.16, 0.08, 0.55), 2.0)

		# Ribbons: NOSOTROS (left, steel blue) / ELLOS (right, crimson)
		var rib_w: float = minf(122.0, w * 0.24)
		var l_rib: Rect2 = Rect2(6, 2, rib_w, 22)
		draw_rect(l_rib, Color(0.14, 0.34, 0.54, 1.0), true)
		draw_rect(l_rib, ink, false, 2.0)
		draw_string(font, Vector2(l_rib.position.x, 18), "NOSOTROS", HORIZONTAL_ALIGNMENT_CENTER, l_rib.size.x, 13, Color(0.99, 0.94, 0.82))

		var r_rib: Rect2 = Rect2(w - rib_w - 6, 2, rib_w, 22)
		draw_rect(r_rib, Color(0.56, 0.14, 0.14, 1.0), true)
		draw_rect(r_rib, ink, false, 2.0)
		draw_string(font, Vector2(r_rib.position.x, 18), "ELLOS", HORIZONTAL_ALIGNMENT_CENTER, r_rib.size.x, 13, Color(0.99, 0.94, 0.82))

		# Matchstick groups (classic squares of 5)
		_draw_matches(Vector2(14, 30), cx - 78.0, (us_score - 15) if us_score > 15 else us_score, ink)
		_draw_matches(Vector2(cx + 12, 30), cx - 78.0, (them_score - 15) if them_score > 15 else them_score, ink)

		# Numeric counters with Malas (M) / Buenas (B)
		var us_tag: String = "%dB" % (us_score - 15) if us_score > 15 else "%dM" % us_score
		var them_tag: String = "%dB" % (them_score - 15) if them_score > 15 else "%dM" % them_score
		draw_string(font, Vector2(cx - 60, h - 18), us_tag, HORIZONTAL_ALIGNMENT_RIGHT, 52, 16, Color(0.12, 0.28, 0.46))
		draw_string(font, Vector2(w - 62, h - 18), them_tag, HORIZONTAL_ALIGNMENT_RIGHT, 52, 16, Color(0.52, 0.10, 0.10))

		if not room_txt.is_empty():
			draw_string(font, Vector2(cx - 46, 17), room_txt, HORIZONTAL_ALIGNMENT_CENTER, 92, 11, Color(0.32, 0.20, 0.10))

	func _draw_matches(origin: Vector2, avail_w: float, score: int, ink: Color) -> void:
		if score <= 0:
			return
		var groups: int = int(ceil(float(score) / 5.0))
		var sq: float = 18.0
		var gap: float = 9.0
		var per_row: int = maxi(1, int((avail_w + gap) / (sq + gap)))
		var rem: int = score
		for g in range(groups):
			var col: int = g % per_row
			var row: int = g / per_row
			if row >= 2:
				break
			var gx: float = origin.x + col * (sq + gap)
			var gy: float = origin.y + row * (sq + 8.0)
			var cnt: int = mini(5, rem)
			rem -= cnt
			if cnt >= 1:
				_stick(Vector2(gx, gy + sq), Vector2(gx, gy), ink)
			if cnt >= 2:
				_stick(Vector2(gx, gy), Vector2(gx + sq, gy), ink)
			if cnt >= 3:
				_stick(Vector2(gx + sq, gy), Vector2(gx + sq, gy + sq), ink)
			if cnt >= 4:
				_stick(Vector2(gx + sq, gy + sq), Vector2(gx, gy + sq), ink)
			if cnt >= 5:
				_stick(Vector2(gx - 2, gy + sq + 1), Vector2(gx + sq + 2, gy - 1), ink)

	func _stick(a: Vector2, b: Vector2, ink: Color) -> void:
		draw_line(a, b, ink, 4.6)
		draw_line(a, b, Color(0.86, 0.70, 0.42), 2.4)
		draw_circle(b, 3.6, ink)
		draw_circle(b, 2.3, Color(0.80, 0.14, 0.14))


const ONLINE_SUIT_COLORS := {
	"espada": Color(0.76, 0.86, 0.96),
	"basto": Color(0.56, 0.82, 0.48),
	"oro": Color(0.98, 0.82, 0.34),
	"copa": Color(0.92, 0.44, 0.38),
}

var vw: float = 720.0
var vh: float = 1280.0
var is_host: bool = false
var target_pts: int = 30
var flor_enabled: bool = true
var my_pid: String = ""
var my_name: String = "Jugador"
var my_char_id: String = "emi"
var room_code: String = ""

# Canonical lobby + match state (host authoritative)
# seats: Array of 4 dicts {"pid", "name", "char_id", "team" (0=A, 1=B), "connected"}
var state: Dictionary = {}
var local_rev: int = -1
var _ui_root: Control = null
var _status_lbl: Label = null
var _join_input: LineEdit = null
var _name_input: LineEdit = null
var _last_voice_tag: String = ""
var _baza_clear_timer: Timer = null
var _req_timer: Timer = null
var _sel_seat: int = -1
var _picking_char_lobby: bool = false
var _tex_cache: Dictionary = {}
var _anim_baza_keys: Dictionary = {}
var _last_shout_tag: String = ""
var _last_shout_seat: int = -1
var _last_shout_pose: String = "idle"
var _voice_chat: Node = null
var _bot_think_timer: float = 0.0
var _bot_rng := RandomNumberGenerator.new()


var _ui_icon_cache: Dictionary = {}
func _ui_icon(icon_name: String) -> Texture2D:
	if _ui_icon_cache.has(icon_name):
		return _ui_icon_cache[icon_name]
	var path: String = "res://assets/ui/icons/" + icon_name + ".png"
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = load(path)
	_ui_icon_cache[icon_name] = tex
	return tex

func _apply_btn_icon(btn: Button, icon_name: String, fallback_txt: String = "") -> void:
	if btn == null:
		return
	var tex: Texture2D = _ui_icon(icon_name)
	if tex != null:
		btn.icon = tex
		btn.text = ""
		btn.expand_icon = true
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		btn.add_theme_constant_override("icon_max_width", 22)
	else:
		btn.icon = null
		btn.text = fallback_txt

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	my_pid = OnlineClient.player_id
	my_char_id = OnlineClient.selected_char_id
	if my_char_id.is_empty():
		my_char_id = "emi"
	my_name = str(OnlineRoster.get_by_id(my_char_id).get("name", "Jugador"))

	_baza_clear_timer = Timer.new()
	_baza_clear_timer.one_shot = true
	_baza_clear_timer.wait_time = 1.65
	_baza_clear_timer.timeout.connect(_on_host_baza_clear)
	add_child(_baza_clear_timer)

	_req_timer = Timer.new()
	_req_timer.wait_time = 3.0
	_req_timer.timeout.connect(_on_sync_tick)
	add_child(_req_timer)
	_req_timer.start()

	_bot_rng.randomize()
	_voice_chat = VoiceChatScript.new()
	add_child(_voice_chat)
	OnlineClient.room_joined.connect(_on_room_joined)
	OnlineClient.game_message.connect(_on_game_message)
	OnlineClient.connection_failed.connect(_on_conn_failed)

	_show_entry()

func _exit_tree() -> void:
	if _voice_chat != null and is_instance_valid(_voice_chat):
		_voice_chat.stop_session()
	if OnlineClient.room_joined.is_connected(_on_room_joined):
		OnlineClient.room_joined.disconnect(_on_room_joined)
	if OnlineClient.game_message.is_connected(_on_game_message):
		OnlineClient.game_message.disconnect(_on_game_message)
	if OnlineClient.connection_failed.is_connected(_on_conn_failed):
		OnlineClient.connection_failed.disconnect(_on_conn_failed)

func _get_tex(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if _tex_cache.has(path):
		return _tex_cache[path]
	if ResourceLoader.exists(path):
		var t: Texture2D = load(path)
		_tex_cache[path] = t
		return t
	return null

func _clear_ui() -> void:
	if _ui_root != null and is_instance_valid(_ui_root):
		_ui_root.queue_free()
	_ui_root = Control.new()
	_ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_ui_root)

func _bg_fill(col: Color) -> void:
	var bg: ColorRect = ColorRect.new()
	bg.color = col
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ui_root.add_child(bg)

func _add_scene_bg(path: String, shade_col: Color) -> void:
	var tex: Texture2D = _get_tex(path)
	if tex == null:
		tex = _get_tex("res://assets/layers/bg_pulperia.jpg")
	if tex != null:
		var bg: TextureRect = TextureRect.new()
		bg.texture = tex
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ui_root.add_child(bg)
	else:
		_bg_fill(Color(0.07, 0.04, 0.025, 1.0))

	var shade: ColorRect = ColorRect.new()
	shade.color = shade_col
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_root.add_child(shade)

func _apply_ornate_btn_style(b: Button, bg: Color, radius: int = 13, border_col: Color = Color(0.84, 0.66, 0.34, 0.94)) -> void:
	var btn_tex_path: String = "res://assets/ui/ui_btn_gold.webp"
	if ResourceLoader.exists(btn_tex_path):
		var bst: StyleBoxTexture = StyleBoxTexture.new()
		bst.texture = _get_tex(btn_tex_path)
		bst.texture_margin_left = 18
		bst.texture_margin_right = 18
		bst.texture_margin_top = 12
		bst.texture_margin_bottom = 12
		bst.modulate_color = Color(0.95, 0.90, 0.85, 0.98)
		bst.content_margin_left = 10
		bst.content_margin_right = 10
		bst.content_margin_top = 6
		bst.content_margin_bottom = 8
		b.add_theme_stylebox_override("normal", bst)
		var bhov: StyleBoxTexture = bst.duplicate()
		bhov.modulate_color = Color(1.12, 1.04, 0.94, 1.0)
		b.add_theme_stylebox_override("hover", bhov)
		var bprs: StyleBoxTexture = bst.duplicate()
		bprs.modulate_color = Color(0.76, 0.70, 0.64, 1.0)
		b.add_theme_stylebox_override("pressed", bprs)
		return
	var st: StyleBoxFlat = StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = border_col
	st.border_width_left = 2
	st.border_width_top = 2
	st.border_width_right = 3
	st.border_width_bottom = 5
	st.border_blend = true
	st.set_corner_radius_all(radius)
	st.shadow_color = Color(0.0, 0.0, 0.0, 0.78)
	st.shadow_size = 7
	st.shadow_offset = Vector2(0, 4)
	st.content_margin_left = 10
	st.content_margin_right = 10
	st.content_margin_top = 6
	st.content_margin_bottom = 8
	b.add_theme_stylebox_override("normal", st)

	var hov: StyleBoxFlat = st.duplicate()
	hov.bg_color = bg.lightened(0.14)
	hov.border_color = Color(0.99, 0.86, 0.50, 1.0)
	hov.shadow_size = 9
	b.add_theme_stylebox_override("hover", hov)

	var prs: StyleBoxFlat = st.duplicate()
	prs.bg_color = bg.darkened(0.12)
	prs.border_color = Color(0.92, 0.74, 0.38, 0.95)
	prs.border_width_top = 4
	prs.border_width_bottom = 2
	prs.shadow_size = 3
	prs.shadow_offset = Vector2(0, 2)
	prs.content_margin_top = 8
	prs.content_margin_bottom = 6
	b.add_theme_stylebox_override("pressed", prs)

	var dis: StyleBoxFlat = st.duplicate()
	dis.bg_color = Color(0.14, 0.11, 0.09, 0.80)
	dis.border_color = Color(0.42, 0.34, 0.24, 0.52)
	dis.shadow_size = 2
	b.add_theme_stylebox_override("disabled", dis)

	b.add_theme_color_override("font_color", Color(0.99, 0.92, 0.75))
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.84))
	b.add_theme_color_override("font_pressed_color", Color(1.0, 0.95, 0.78))
	b.add_theme_color_override("font_disabled_color", Color(0.58, 0.50, 0.40, 0.85))
	b.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.72))
	b.add_theme_constant_override("shadow_offset_y", 2)

func _make_btn(txt: String, col: Color, cb: Callable, min_h: float = 54.0, fs: int = 18) -> Button:
	var b: Button = Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(0, min_h)
	b.add_theme_font_size_override("font_size", fs)
	_apply_ornate_btn_style(b, col, 13)
	b.pressed.connect(cb)
	return b

func _make_panel(col: Color = Color(0.11, 0.07, 0.045, 0.94), border: Color = Color(0.84, 0.66, 0.34, 0.90), pad_h: int = 14, pad_v: int = 12, radius: int = 14) -> PanelContainer:
	var p: PanelContainer = PanelContainer.new()
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = col
	sb.border_color = border
	sb.border_width_left = 2
	sb.border_width_top = 2
	sb.border_width_right = 2
	sb.border_width_bottom = 4
	sb.border_blend = true
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.68)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0, 4)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	p.add_theme_stylebox_override("panel", sb)
	return p

func _style_line_edit(le: LineEdit) -> void:
	var st: StyleBoxFlat = StyleBoxFlat.new()
	st.bg_color = Color(0.08, 0.05, 0.035, 0.95)
	st.border_color = Color(0.76, 0.58, 0.28, 0.90)
	st.set_border_width_all(2)
	st.set_corner_radius_all(11)
	st.content_margin_left = 14
	st.content_margin_right = 14
	st.content_margin_top = 8
	st.content_margin_bottom = 8
	le.add_theme_stylebox_override("normal", st)
	var fo: StyleBoxFlat = st.duplicate()
	fo.border_color = Color(0.99, 0.84, 0.46, 1.0)
	le.add_theme_stylebox_override("focus", fo)
	le.add_theme_color_override("font_color", Color(0.99, 0.93, 0.78))
	le.add_theme_color_override("font_placeholder_color", Color(0.62, 0.52, 0.38))

func _make_portrait_frame(char_id: String, size_px: Vector2, border_col: Color, radius: int = 10) -> PanelContainer:
	var frame: PanelContainer = PanelContainer.new()
	frame.custom_minimum_size = size_px
	frame.size = size_px
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.04, 0.025, 0.96)
	sb.border_color = border_col
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 2
	sb.content_margin_right = 2
	sb.content_margin_top = 2
	sb.content_margin_bottom = 0
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	sb.shadow_size = 5
	sb.shadow_offset = Vector2(0, 2)
	frame.add_theme_stylebox_override("panel", sb)
	frame.clip_contents = true
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var ch: Dictionary = OnlineRoster.get_by_id(char_id)
	var poses: Dictionary = ch.get("poses", {})
	var path: String = str(poses.get("idle", "res://assets/layers/protagonista.webp"))
	var tr: TextureRect = TextureRect.new()
	tr.texture = _get_tex(path)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(tr)
	return frame

func _make_real_card(card: Dictionary, face_up: bool, scale_f: float, on_table: bool = false, playable: bool = false, winner: bool = false) -> CardView:
	var cv: CardView = CardView.new()
	cv.setup(card, face_up)
	cv.scale = Vector2(scale_f, scale_f)
	cv.set_table_shadow(on_table)
	cv.is_playable = playable
	cv.set_winner_glow(winner)
	if not playable:
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return cv

func _make_card_slot_holder(card: Dictionary, face_up: bool, scale_f: float) -> Control:
	var holder: Control = Control.new()
	holder.custom_minimum_size = Vector2(132.0 * scale_f, 196.0 * scale_f)
	holder.size = holder.custom_minimum_size
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cv: CardView = _make_real_card(card, face_up, scale_f, false, false, false)
	# Center scaled 132x196 CardView (pivot_offset = 66,98) inside holder
	cv.position = Vector2(holder.custom_minimum_size.x * 0.5 - 66.0, holder.custom_minimum_size.y * 0.5 - 98.0)
	holder.add_child(cv)
	return holder

func _make_char_grid(on_pick: Callable, cols: int = 4, tile_h: float = 112.0) -> GridContainer:
	var grid: GridContainer = GridContainer.new()
	grid.columns = cols
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	for ch in OnlineRoster.CHARS:
		var cid: String = str(ch["id"])
		var selected: bool = (cid == my_char_id)
		var btn: Button = Button.new()
		btn.custom_minimum_size = Vector2(0, tile_h)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var bg_c: Color = Color(0.48, 0.28, 0.10, 0.96) if selected else Color(0.14, 0.09, 0.06, 0.92)
		var bd_c: Color = Color(1.0, 0.86, 0.40, 1.0) if selected else Color(0.54, 0.40, 0.22, 0.72)
		_apply_ornate_btn_style(btn, bg_c, 11, bd_c)
		btn.pressed.connect(func(): on_pick.call(cid))

		var vb: VBoxContainer = VBoxContainer.new()
		vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		vb.offset_left = 4
		vb.offset_right = -4
		vb.offset_top = 4
		vb.offset_bottom = -6
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 2)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(vb)

		var tex_rect: TextureRect = TextureRect.new()
		var poses: Dictionary = ch.get("poses", {})
		tex_rect.texture = _get_tex(str(poses.get("idle", "")))
		tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
		tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(tex_rect)

		var nm: Label = Label.new()
		var short_nm: String = str(ch["name"])
		nm.text = ("* " if selected else "") + short_nm
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.clip_text = true
		nm.add_theme_font_size_override("font_size", 12)
		nm.add_theme_color_override("font_color", Color(1.0, 0.90, 0.50) if selected else Color(0.95, 0.88, 0.74))
		nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(nm)

		grid.add_child(btn)
	return grid

func _send3v3(payload: Dictionary) -> void:
	var d: Dictionary = payload.duplicate(true)
	d["mode"] = "3v3"
	d["sender"] = my_pid
	d["room"] = room_code
	if is_host and str(d.get("type", "")) != "state3v3":
		_on_game_message.call_deferred(d) # el relay no devuelve los mensajes propios
		return
	OnlineClient.send_game(d)

func _my_seat() -> int:
	var seats: Array = state.get("seats", [])
	for i in range(seats.size()):
		if str(seats[i].get("pid", "")) == my_pid:
			return i
	return -1

func _team_of(seat: int) -> int:
	return 0 if (seat == 0 or seat == 2) else 1

func _partner_seat(seat: int) -> int:
	return (seat + 2) % 6

func _mano_order() -> Array:
	var m: int = int(state.get("mano_seat", 0))
	return [m, (m + 1) % 6, (m + 2) % 6, (m + 3) % 6, (m + 4) % 6, (m + 5) % 6]

func _is_pie(seat: int) -> bool:
	var orden: Array = _mano_order()
	return seat == int(orden[4]) or seat == int(orden[5])

func _init_host_state() -> void:
	var seats: Array = [
		{"pid": my_pid, "name": my_name, "char_id": my_char_id, "team": 0, "connected": true},
		{"pid": "", "name": "Libre", "char_id": "hernan", "team": 1, "connected": false},
		{"pid": "", "name": "Libre", "char_id": "pedro", "team": 0, "connected": false},
		{"pid": "", "name": "Libre", "char_id": "maxi", "team": 1, "connected": false},
		{"pid": "", "name": "Libre", "char_id": "leo", "team": 0, "connected": false},
		{"pid": "", "name": "Libre", "char_id": "sabri", "team": 1, "connected": false},
	]
	state = {
		"phase": "lobby",
		"rev": 1,
		"target": 30,
		"flor_enabled": true,
		"scores": [0, 0],
		"seats": seats,
		"mano_seat": 0,
		"turn_seat": 0,
		"baza_idx": 0,
		"baza_cards": [],
		"baza_history": [],
		"folded_seats": [],
		"baza_results": [],
		"hands": [[], [], [], [], [], []],
		"envido_done": false,
		"flor_done": false,
		"truco_level": 0,
		"truco_owner_team": -1,
		"pending": {},
		"deferred_truco": {},
		"banner": "Esperando jugadores (1/6)...",
		"last_baza_msg": "",
		"voice_evt": {},
		"winner_team": -1,
	}

func _host_broadcast() -> void:
	state["rev"] = int(state.get("rev", 0)) + 1
	local_rev = int(state["rev"])
	_send3v3({"type": "state3v3", "state": state})
	_render_current()

func _trigger_voice(cid: String, key: String) -> void:
	if cid.is_empty() or key.is_empty():
		return
	var played: bool = AudioManager.play_char_voice(cid, key, false)
	if not played:
		AudioManager.play_voice(key, 1.0, false)

# ==============================================================================
# ENTRY SCREEN (DARK-FOLKLORE MENU)
# ==============================================================================
func _show_entry() -> void:
	_clear_ui()
	_add_scene_bg("res://assets/layers/bg_title_duo.jpg", Color(0.035, 0.018, 0.010, 0.78))

	var sc: ScrollContainer = ScrollContainer.new()
	sc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_ui_root.add_child(sc)

	var margin: MarginContainer = MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 34)
	sc.add_child(margin)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 12)
	margin.add_child(vb)

	var ttl: Label = Label.new()
	ttl.text = "TRUCO 3v3 ONLINE"
	ttl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ttl.add_theme_font_size_override("font_size", 36)
	ttl.add_theme_color_override("font_color", Color(0.99, 0.85, 0.45))
	ttl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.90))
	ttl.add_theme_constant_override("shadow_offset_y", 4)
	vb.add_child(ttl)

	var sub: Label = Label.new()
	sub.text = "APK + Web/PWA · Sin punta y pala · Envido solo pies · Cartas del compañero visibles"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_font_size_override("font_size", 14)
	sub.add_theme_color_override("font_color", Color(0.90, 0.82, 0.68))
	vb.add_child(sub)

	# Action bar right at top so you don't have to scroll to join/create!
	var top_card: PanelContainer = _make_panel(Color(0.11, 0.065, 0.04, 0.92), Color(0.84, 0.66, 0.34, 0.92), 16, 14, 15)
	vb.add_child(top_card)
	var tvb: VBoxContainer = VBoxContainer.new()
	tvb.add_theme_constant_override("separation", 10)
	top_card.add_child(tvb)

	var name_row: HBoxContainer = HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 10)
	var sel_port: PanelContainer = _make_portrait_frame(my_char_id, Vector2(62, 68), Color(0.98, 0.82, 0.40), 10)
	name_row.add_child(sel_port)
	var name_vb: VBoxContainer = VBoxContainer.new()
	name_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_vb.add_theme_constant_override("separation", 4)
	var nl: Label = Label.new()
	var cur_ch_name: String = str(OnlineRoster.get_by_id(my_char_id).get("name", ""))
	nl.text = "Tu nombre  ·  Personaje: %s" % cur_ch_name
	nl.add_theme_font_size_override("font_size", 14)
	nl.add_theme_color_override("font_color", Color(0.96, 0.84, 0.56))
	name_vb.add_child(nl)
	_name_input = LineEdit.new()
	_name_input.text = my_name
	_name_input.placeholder_text = "Ej: Matías"
	_name_input.custom_minimum_size = Vector2(0, 44)
	_name_input.add_theme_font_size_override("font_size", 18)
	_style_line_edit(_name_input)
	name_vb.add_child(_name_input)
	name_row.add_child(name_vb)
	tvb.add_child(name_row)

	var rule_pill: PanelContainer = _make_panel(Color(0.16, 0.10, 0.055, 0.90), Color(0.86, 0.68, 0.34, 0.85), 10, 6, 10)
	var rule_l: Label = Label.new()
	rule_l.text = "A 30 PTS (15 MALAS / 15 BUENAS)  ·  CON FLOR / CANTORA"
	rule_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rule_l.add_theme_font_size_override("font_size", 14)
	rule_l.add_theme_color_override("font_color", Color(0.99, 0.86, 0.48))
	rule_pill.add_child(rule_l)
	tvb.add_child(rule_pill)

	var create_btn: Button = _make_btn("CREAR SALA 3v3", Color(0.18, 0.48, 0.26), func():
		if _name_input != null and not _name_input.text.strip_edges().is_empty():
			my_name = _name_input.text.strip_edges()
		is_host = true
		room_code = OnlineClient.generate_room_code()
		_init_host_state()
		_set_status("Creando sala %s..." % room_code)
		if not OnlineClient.connect_room(room_code, true, false):
			_set_status("No se pudo conectar al servidor.")
		else:
			_show_lobby()
	, 60.0, 20)
	tvb.add_child(create_btn)

	var join_row: HBoxContainer = HBoxContainer.new()
	join_row.add_theme_constant_override("separation", 8)
	_join_input = LineEdit.new()
	_join_input.placeholder_text = "CÓDIGO DE SALA"
	_join_input.max_length = 8
	_join_input.custom_minimum_size = Vector2(0, 52)
	_join_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_join_input.add_theme_font_size_override("font_size", 19)
	_style_line_edit(_join_input)
	var join_btn: Button = _make_btn("UNIRSE", Color(0.18, 0.36, 0.56), func():
		var code: String = _join_input.text.strip_edges().to_upper()
		if code.length() < 3:
			_set_status("Ingresá un código de sala válido.")
			return
		if _name_input != null and not _name_input.text.strip_edges().is_empty():
			my_name = _name_input.text.strip_edges()
		is_host = false
		room_code = code
		state = {}
		local_rev = -1
		_set_status("Entrando a sala %s..." % room_code)
		OnlineClient.connect_room(room_code, false, false)
	, 52.0, 18)
	join_btn.custom_minimum_size = Vector2(150, 52)
	join_row.add_child(_join_input)
	join_row.add_child(join_btn)
	tvb.add_child(join_row)

	_status_lbl = Label.new()
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_lbl.add_theme_font_size_override("font_size", 15)
	_status_lbl.add_theme_color_override("font_color", Color(0.99, 0.80, 0.42))
	tvb.add_child(_status_lbl)

	# Visual character portrait gallery
	var char_panel: PanelContainer = _make_panel(Color(0.09, 0.055, 0.035, 0.90), Color(0.74, 0.56, 0.28, 0.85), 12, 12, 15)
	vb.add_child(char_panel)
	var cvb: VBoxContainer = VBoxContainer.new()
	cvb.add_theme_constant_override("separation", 8)
	char_panel.add_child(cvb)

	var cl: Label = Label.new()
	cl.text = "ELEGÍ TU PERSONAJE (%d)" % OnlineRoster.CHARS.size()
	cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cl.add_theme_font_size_override("font_size", 16)
	cl.add_theme_color_override("font_color", Color(0.98, 0.84, 0.48))
	cvb.add_child(cl)

	cvb.add_child(_make_char_grid(func(cid: String):
		if _name_input != null and not _name_input.text.strip_edges().is_empty():
			my_name = _name_input.text.strip_edges()
		my_char_id = cid
		OnlineClient.save_char_id(cid)
		_show_entry()
	, 4, 110.0))

	vb.add_child(_make_btn("VOLVER AL MENÚ", Color(0.32, 0.14, 0.10), func():
		OnlineClient.disconnect_room(false)
		emit_signal("closed")
	, 52.0, 17))


func _set_status(msg: String) -> void:
	if _status_lbl != null and is_instance_valid(_status_lbl):
		_status_lbl.text = msg

# ==============================================================================
# NETWORK EVENTS
# ==============================================================================
func _on_room_joined(_code: String) -> void:
	if _voice_chat != null:
		_voice_chat.start_session(room_code, my_pid)
	if is_host:
		_host_broadcast()
	else:
		_send3v3({"type": "join3v3", "name": my_name, "char_id": my_char_id})

func _on_conn_failed(reason: String) -> void:
	_set_status("Error de conexión: %s. Reintentando..." % reason)
	get_tree().create_timer(2.0).timeout.connect(func():
		if is_inside_tree() and not room_code.is_empty() and not OnlineClient.connected:
			OnlineClient.reconnect_room()
	)

func _on_sync_tick() -> void:
	if is_host or room_code.is_empty() or not OnlineClient.joined_channel:
		return
	if _my_seat() == -1:
		_send3v3({"type": "join3v3", "name": my_name, "char_id": my_char_id})
	else:
		_send3v3({"type": "req_state3v3"})

func _on_game_message(msg: Dictionary) -> void:
	if str(msg.get("type", "")).begins_with("rtc_"):
		if _voice_chat != null:
			_voice_chat.handle_signal(msg)
		return
	if str(msg.get("mode", "")) != "3v3":
		return
	var r: String = str(msg.get("room", ""))
	if not room_code.is_empty() and not r.is_empty() and r != room_code:
		return
	var t: String = str(msg.get("type", ""))
	var sender: String = str(msg.get("sender", ""))

	if t == "state3v3" and not is_host:
		var rev: int = int(msg.get("rev", 0))
		if rev > local_rev:
			local_rev = rev
			state = (msg.get("state", {}) as Dictionary).duplicate(true)
			var vt: String = str(state.get("voice_tag", ""))
			if not vt.is_empty() and vt != _last_voice_tag:
				_last_voice_tag = vt
				_trigger_voice(str(state.get("voice_cid", "")), str(state.get("voice_key", "")))
			_render_current()
		return

	if not is_host:
		return

	# Host processes player intents
	if t == "req_state3v3":
		_send3v3({"type": "state3v3", "rev": int(state.get("rev", 1)), "state": state})
	elif t == "join3v3":
		_host_handle_join(sender, str(msg.get("name", "Jugador")), str(msg.get("char_id", "emi")))
	elif t == "team3v3":
		_host_handle_team_switch(sender, int(msg.get("team", 0)))
	elif t == "play3v3":
		_host_handle_play(sender, int(msg.get("card_idx", 0)))
	elif t == "canto3v3":
		_host_handle_canto(sender, str(msg.get("canto", "")))
	elif t == "resp3v3":
		_host_handle_resp(sender, str(msg.get("resp", "")))
	elif t == "mazo3v3":
		_host_handle_mazo(sender)
	elif t == "rematch3v3":
		if str(state.get("phase", "")) == "match_end":
			state["scores"] = [0, 0]
			state["mano_seat"] = 0
			state["winner_team"] = -1
			_host_start_hand()
	elif t == "leave3v3":
		var seats: Array = state.get("seats", [])
		var cur_phase: String = str(state.get("phase", "lobby"))
		for i in range(seats.size()):
			if str(seats[i].get("pid", "")) == sender:
				if cur_phase == "lobby":
					seats[i] = {"pid": "", "name": "Libre", "char_id": "toro"}
				else:
					var old_nm: String = str(seats[i].get("name", "Jugador")).replace(" (BOT)", "")
					var old_cid: String = str(seats[i].get("char_id", "toro"))
					seats[i] = {"pid": "bot_%d" % i, "name": old_nm + " (BOT)", "char_id": old_cid, "is_bot": true}
					state["banner"] = "%s se fue — sigue un BOT en su lugar." % old_nm
		if cur_phase == "lobby":
			state["banner"] = "Un jugador salió de la sala."
		_host_broadcast()

func _seat_by_pid(pid: String) -> int:
	var seats: Array = state.get("seats", [])
	for i in range(seats.size()):
		if str(seats[i].get("pid", "")) == pid:
			return i
	return -1

func _host_set_voice(seat: int, key: String) -> void:
	var seats: Array = state.get("seats", [])
	var cid: String = str(seats[seat].get("char_id", "")) if seat >= 0 and seat < seats.size() else ""
	var tag: String = "%d_%d_%s" % [int(state.get("rev", 0)) + 1, seat, key]
	state["voice_tag"] = tag
	state["voice_cid"] = cid
	state["voice_key"] = key
	_last_voice_tag = tag
	_trigger_voice(cid, key)

func _host_handle_join(pid: String, nm: String, cid: String) -> void:
	var existing: int = _seat_by_pid(pid)
	var seats: Array = state.get("seats", [])
	if existing != -1:
		seats[existing]["name"] = nm
		seats[existing]["char_id"] = cid
		_host_broadcast()
		return
	if str(state.get("phase", "")) != "lobby":
		return
	for i in range(6):
		if str(seats[i].get("pid", "")).is_empty():
			seats[i] = {"pid": pid, "name": nm, "char_id": cid}
			state["banner"] = "%s entró a la sala." % nm
			_host_broadcast()
			return

func _host_handle_team_switch(pid: String, want_team: int) -> void:
	if str(state.get("phase", "")) != "lobby":
		return
	var cur: int = _seat_by_pid(pid)
	if cur == -1 or _team_of(cur) == want_team:
		return
	var seats: Array = state.get("seats", [])
	var targets: Array = [0, 2] if want_team == 0 else [1, 3]
	# Prefer empty slot; otherwise swap with first occupied slot in target team
	for ti in targets:
		if str(seats[ti].get("pid", "")).is_empty():
			seats[ti] = seats[cur].duplicate(true)
			seats[cur] = {"pid": "", "name": "Libre", "char_id": "toro"}
			_host_broadcast()
			return
	var swap_idx: int = int(targets[1])
	var tmp: Dictionary = seats[swap_idx].duplicate(true)
	seats[swap_idx] = seats[cur].duplicate(true)
	seats[cur] = tmp
	_host_broadcast()

func _lobby_ready_count() -> int:
	var c: int = 0
	for s in state.get("seats", []):
		if not str(s.get("pid", "")).is_empty():
			c += 1
	return c

func _host_start_hand() -> void:
	var deck: Array = TrucoRules.make_deck()
	var hands: Array = [[], [], [], [], [], []]
	for p in range(6):
		for _c in range(3):
			hands[p].append(deck.pop_back())
	var mano: int = int(state.get("mano_seat", 0))
	state["phase"] = "play"
	state["hands"] = hands
	state["baza_idx"] = 0
	state["baza_cards"] = []
	state["baza_history"] = []
	state["folded_seats"] = []
	state["baza_results"] = []
	state["turn_seat"] = mano
	state["truco_level"] = 0
	state["truco_owner_team"] = -1
	state["pending"] = {}
	state["deferred_truco"] = {}
	state["envido_done"] = false
	state["envido_stack"] = []
	state["envido_accept"] = 0
	state["envido_reject"] = 1
	state["flor_done"] = false
	state["flor_by_seat"] = -1
	state["last_baza_msg"] = ""
	state["hand_seq"] = int(state.get("hand_seq", 0)) + 1
	var seats: Array = state.get("seats", [])
	if seats.size() >= 6:
		state["target"] = 30
		state["flor_enabled"] = true
		var sc_chk: Array = state.get("scores", [0, 0])
		var max_sc: int = maxi(int(sc_chk[0]), int(sc_chk[1]))
		state["pica_pica"] = (max_sc >= 5 and max_sc < 25 and int(state["hand_seq"]) % 2 == 0)
	var pp_tag: String = " · PUNTA Y HACHA" if bool(state.get("pica_pica", false)) else " · REDONDO"
	state["banner"] = "Mano %d%s · Empieza %s" % [int(state["hand_seq"]), pp_tag, str(seats[mano]["name"])]
	_host_set_voice(mano, "char_intro")
	_host_broadcast()

func _falta_cost() -> int:
	var tgt: int = int(state.get("target", 15))
	var sc: Array = state.get("scores", [0, 0])
	return maxi(1, tgt - maxi(int(sc[0]), int(sc[1])))

func _can_raise_envido(call: String) -> bool:
	var stk: Array = state.get("envido_stack", [])
	if call == "ENVIDO":
		return stk.count("ENVIDO") < 2 and not stk.has("REAL") and not stk.has("FALTA")
	if call == "REAL":
		return not stk.has("REAL") and not stk.has("FALTA")
	if call == "FALTA":
		return not stk.has("FALTA")
	return false

func _host_handle_canto(pid: String, canto: String) -> void:
	if str(state.get("phase", "")) != "play":
		return
	var seat: int = _seat_by_pid(pid)
	if seat == -1:
		return
	var team: int = _team_of(seat)
	var seats: Array = state.get("seats", [])
	var pend: Dictionary = state.get("pending", {})
	var nm: String = str(seats[seat]["name"])

	if canto == "FLOR":
		if not bool(state.get("flor_enabled", true)) or bool(state.get("flor_done", false)) or int(state.get("baza_idx", 0)) != 0:
			return
		var h: Array = state["hands"][seat]
		if not TrucoRules.has_flor(h):
			return
		if not pend.is_empty() and str(pend.get("type", "")) == "truco" and (state["deferred_truco"] as Dictionary).is_empty():
			state["deferred_truco"] = pend.duplicate(true)
		state["flor_done"] = true
		state["envido_done"] = true
		state["flor_by_seat"] = seat
		state["banner"] = "%s: ¡FLOR!" % nm
		_host_set_voice(seat, "voz_flor")
		# Check if any opponent has Flor for Contraflor
		var opp_flor_seat: int = -1
		for oi in range(6):
			if _team_of(oi) != team and TrucoRules.has_flor(state["hands"][oi]):
				opp_flor_seat = oi
				break
		if opp_flor_seat != -1:
			state["pending"] = {"type": "contraflor", "by_seat": seat, "by_team": team, "target_seat": opp_flor_seat}
		else:
			state["pending"] = {}
			_host_add_points(team, 3)
			if str(state.get("phase", "")) == "play":
				_host_resume_deferred_truco()
		_host_broadcast()
		return

	if canto in ["ENVIDO", "REAL", "FALTA"]:
		# ENVIDO RULE IN 3v3: ONLY PIES CAN SING ENVIDO!
		if not _is_pie(seat):
			return
		if bool(state.get("envido_done", false)) or int(state.get("baza_idx", 0)) != 0 or int(state.get("truco_level", 0)) > 0:
			return
		if not pend.is_empty() and str(pend.get("type", "")) == "truco":
			if (state["deferred_truco"] as Dictionary).is_empty():
				state["deferred_truco"] = pend.duplicate(true)
			state["pending"] = {}
			pend = {}
		if not pend.is_empty() and str(pend.get("type", "")) != "envido":
			return
		if not pend.is_empty() and int(pend.get("by_team", -1)) == team:
			return
		if not _can_raise_envido(canto):
			return
		var stk: Array = state.get("envido_stack", [])
		stk.append(canto)
		state["envido_stack"] = stk
		state["envido_reject"] = maxi(1, int(state.get("envido_accept", 0)))
		if canto == "ENVIDO":
			state["envido_accept"] = int(state.get("envido_accept", 0)) + 2
			state["banner"] = "%s (PIE): ¡ENVIDO!" % nm
			_host_set_voice(seat, "p_envido")
		elif canto == "REAL":
			state["envido_accept"] = int(state.get("envido_accept", 0)) + 3
			state["banner"] = "%s (PIE): ¡REAL ENVIDO!" % nm
			_host_set_voice(seat, "voz_real")
		else:
			state["envido_accept"] = _falta_cost()
			state["banner"] = "%s (PIE): ¡FALTA ENVIDO!" % nm
			_host_set_voice(seat, "voz_falta")
		state["pending"] = {"type": "envido", "by_seat": seat, "by_team": team, "call": canto, "accept_pts": int(state["envido_accept"]), "reject_pts": int(state["envido_reject"])}
		_host_broadcast()
		return

	if canto in ["TRUCO", "RETRUCO", "VALE4"]:
		var tl: int = int(state.get("truco_level", 0))
		var pend_is_truco: bool = (not pend.is_empty() and str(pend.get("type", "")) == "truco")
		var cur_lvl: int = int(pend.get("want_lvl", tl)) if pend_is_truco else tl
		var want_lvl: int = 1 if canto == "TRUCO" else (2 if canto == "RETRUCO" else 3)
		if want_lvl != cur_lvl + 1:
			return
		if not pend.is_empty() and not pend_is_truco:
			return
		if pend_is_truco and int(pend.get("by_team", -1)) == team:
			return
		if not pend_is_truco and tl > 0 and int(state.get("truco_owner_team", -1)) == team:
			return
		if not pend_is_truco and tl == 0 and int(state.get("turn_seat", 0)) != seat:
			return
		var vkey: String = "p_truco" if want_lvl == 1 else ("voz_retruco" if want_lvl == 2 else "voz_vale4")
		var lbl: String = "¡TRUCO!" if want_lvl == 1 else ("¡RETRUCO!" if want_lvl == 2 else "¡VALE CUATRO!")
		state["pending"] = {"type": "truco", "by_seat": seat, "by_team": team, "want_lvl": want_lvl}
		state["banner"] = "%s: %s" % [nm, lbl]
		_host_set_voice(seat, vkey)
		_host_broadcast()

func _host_resume_deferred_truco() -> void:
	var dt: Dictionary = state.get("deferred_truco", {})
	if not dt.is_empty() and str(state.get("phase", "")) == "play":
		state["pending"] = dt.duplicate(true)
		state["deferred_truco"] = {}
		state["banner"] = "¡El Truco sigue en pie!"

func _host_handle_resp(pid: String, resp: String) -> void:
	if str(state.get("phase", "")) != "play":
		return
	var pend: Dictionary = state.get("pending", {})
	if pend.is_empty():
		return
	var seat: int = _seat_by_pid(pid)
	if seat == -1:
		return
	var team: int = _team_of(seat)
	var by_team: int = int(pend.get("by_team", -1))
	if team == by_team:
		return
	var pt: String = str(pend.get("type", ""))
	var seats: Array = state.get("seats", [])
	var nm: String = str(seats[seat]["name"])

	if pt == "envido":
		if not _is_pie(seat):
			return # ONLY PIES ANSWER ENVIDO IN 3v3!
		var acc_pts: int = int(pend.get("accept_pts", 2))
		var rej_pts: int = int(pend.get("reject_pts", 1))
		state["pending"] = {}
		state["envido_done"] = true
		if resp == "NOQUIERO":
			state["banner"] = "%s (PIE): NO QUIERO (+%d)" % [nm, rej_pts]
			_host_set_voice(seat, "p_noquiero")
			_host_add_points(by_team, rej_pts)
		else:
			# Compare all 4 players in exact mano order; best team wins (tie -> mano team)
			var orden: Array = _mano_order()
			var best_team: int = _team_of(int(orden[0]))
			var best_val: int = -1
			var best_seat: int = int(orden[0])
			var summary: Array = []
			for s in orden:
				var ev: int = TrucoRules.calc_envido((state["hands"][int(s)] as Array) + _collect_seat_played_cards(int(s)))
				summary.append("%s:%d" % [str(seats[int(s)]["name"]).left(6), ev])
				if ev > best_val:
					best_val = ev
					best_team = _team_of(int(s))
					best_seat = int(s)
			_host_set_voice(seat, "p_quiero")
			state["banner"] = "ENVIDO (%s) - Gana %s (+%d)" % [" · ".join(summary), str(seats[best_seat]["name"]), acc_pts]
			_host_add_points(best_team, acc_pts)
		if str(state.get("phase", "")) == "play":
			_host_resume_deferred_truco()
		_host_broadcast()
		return

	if pt == "contraflor":
		state["pending"] = {}
		if resp == "NOQUIERO":
			state["banner"] = "%s: ACHICO (+3)" % nm
			_host_set_voice(seat, "p_noquiero")
			_host_add_points(by_team, 3)
		else:
			var f_seat: int = int(pend.get("by_seat", 0))
			var f_a: int = TrucoRules.calc_flor(state["hands"][f_seat])
			var f_b: int = TrucoRules.calc_flor(state["hands"][seat])
			var w_team: int = by_team if f_a > f_b else (team if f_b > f_a else _team_of(int(state.get("mano_seat", 0))))
			_host_set_voice(seat, "p_quiero")
			state["banner"] = "CONTRAFLOR %d vs %d - +%d Equipo %s" % [f_a, f_b, 6, "A" if w_team == 0 else "B"]
			_host_add_points(w_team, 6)
		if str(state.get("phase", "")) == "play":
			_host_resume_deferred_truco()
		_host_broadcast()
		return

	if pt == "truco":
		var want_lvl: int = int(pend.get("want_lvl", 1))
		state["pending"] = {}
		if resp == "NOQUIERO":
			var pts_rej: int = maxi(1, want_lvl)
			state["banner"] = "%s: NO QUIERO (+%d Equipo %s)" % [nm, pts_rej, "A" if by_team == 0 else "B"]
			_host_set_voice(seat, "p_noquiero")
			_host_finish_hand(by_team, pts_rej)
		else:
			state["truco_level"] = want_lvl
			state["truco_owner_team"] = by_team
			state["banner"] = "%s: ¡QUIERO! (Vale %d)" % [nm, want_lvl + 1]
			_host_set_voice(seat, "p_quiero")
		_host_broadcast()


func _is_folded(seat: int) -> bool:
	var fs: Array = state.get("folded_seats", [])
	return fs.has(seat)

func _active_team_count(team: int) -> int:
	var cnt: int = 0
	for s in range(6):
		if _team_of(s) == team and not _is_folded(s):
			cnt += 1
	return cnt

func _next_active_seat(from_seat: int) -> int:
	for step in range(1, 6 + 1):
		var cand: int = (from_seat + step) % 6
		if not _is_folded(cand):
			return cand
	return from_seat % 6

func _all_active_played(bc: Array) -> bool:
	var played_map: Dictionary = {}
	for item in bc:
		played_map[int(item["seat"])] = true
	for s in range(6):
		if not _is_folded(s) and not played_map.has(s):
			return false
	return true

func _host_handle_mazo(pid: String) -> void:
	if str(state.get("phase", "")) != "play":
		return
	var seat: int = _seat_by_pid(pid)
	if seat == -1 or _is_folded(seat):
		return
	var my_team: int = _team_of(seat)
	var opp_team: int = 1 - my_team
	var seats: Array = state.get("seats", [])
	var fs: Array = state.get("folded_seats", [])
	fs.append(seat)
	state["folded_seats"] = fs
	_host_set_voice(seat, "voz_mazo")
	# En 2v2/3v3 la mano SOLO termina si se van al mazo TODOS los del mismo equipo
	if _active_team_count(my_team) == 0:
		var pts: int = maxi(1, int(state.get("truco_level", 0)) + 1)
		state["banner"] = "Todo el equipo se fue al mazo (+%d)" % pts
		_host_finish_hand(opp_team, pts)
		_host_broadcast()
		return
	state["banner"] = "%s se fue al mazo · sigue la mano" % str(seats[seat]["name"])
	var bc: Array = state.get("baza_cards", [])
	if _all_active_played(bc) and not bc.is_empty():
		_host_resolve_baza()
		return
	if int(state.get("turn_seat", -1)) == seat:
		state["turn_seat"] = _next_active_seat(seat)
	_host_broadcast()

func _host_handle_play(pid: String, card_idx: int) -> void:
	if str(state.get("phase", "")) != "play":
		return
	if not (state.get("pending", {}) as Dictionary).is_empty():
		return
	var seat: int = _seat_by_pid(pid)
	if seat == -1 or _is_folded(seat) or seat != int(state.get("turn_seat", -1)):
		return
	var h: Array = state["hands"][seat]
	if card_idx < 0 or card_idx >= h.size():
		return
	var card: Dictionary = h[card_idx]
	h.remove_at(card_idx)
	state["hands"][seat] = h

	var bc: Array = state.get("baza_cards", [])
	bc.append({"seat": seat, "card": card})
	state["baza_cards"] = bc

	if TrucoRules.truco_power(card) >= 12:
		_host_set_voice(seat, "carta_alta")

	if not _all_active_played(bc):
		state["turn_seat"] = _next_active_seat(seat)
		_host_broadcast()
		return
	_host_resolve_baza()

func _host_resolve_baza() -> void:
	var bc: Array = state.get("baza_cards", [])

	# Resolve completed 4-card baza
	var best_pwr: int = -1
	var best_seat: int = -1
	var best_team: int = -1
	var tied_opp: bool = false
	for item in bc:
		var s: int = int(item["seat"])
		var pwr: int = TrucoRules.truco_power(item["card"])
		var tm: int = _team_of(s)
		if pwr > best_pwr:
			best_pwr = pwr
			best_seat = s
			best_team = tm
			tied_opp = false
		elif pwr == best_pwr and tm != best_team:
			tied_opp = true

	var br: Array = state.get("baza_results", [])
	var seats: Array = state.get("seats", [])
	if tied_opp:
		br.append(-1)
		state["last_baza_msg"] = "PARDA"
		var _ms: int = int(state.get("mano_seat", 0))
		state["turn_seat"] = _ms if not _is_folded(_ms) else _next_active_seat(_ms)
	else:
		br.append(best_team)
		state["last_baza_msg"] = "Baza para %s" % str(seats[best_seat]["name"])
		state["turn_seat"] = best_seat if not _is_folded(best_seat) else _next_active_seat(best_seat)
	state["baza_results"] = br

	var w_hand: int = _check_3v3_hand_winner(br)
	if w_hand != -1:
		var pts: int = maxi(1, int(state.get("truco_level", 0)) + 1)
		_host_set_voice(best_seat if not tied_opp else int(state.get("mano_seat", 0)), "gana_baza")
		_host_finish_hand(w_hand, pts)
		_host_broadcast()
		return

	state["phase"] = "baza_pause"
	_host_broadcast()
	_baza_clear_timer.start()

func _on_host_baza_clear() -> void:
	if not is_host or str(state.get("phase", "")) != "baza_pause":
		return
	var cur_bc: Array = state.get("baza_cards", [])
	if not cur_bc.is_empty():
		var hist: Array = state.get("baza_history", [])
		hist.append(cur_bc.duplicate(true))
		state["baza_history"] = hist
	state["baza_cards"] = []
	state["baza_idx"] = int(state.get("baza_idx", 0)) + 1
	state["phase"] = "play"
	_host_broadcast()

func _check_3v3_hand_winner(br: Array) -> int:
	var mano_t: int = _team_of(int(state.get("mano_seat", 0)))
	if br.size() == 2:
		var r0: int = int(br[0])
		var r1: int = int(br[1])
		if r0 == r1 and r0 != -1: return r0
		if r0 == -1 and r1 != -1: return r1
		if r1 == -1 and r0 != -1: return r0
	elif br.size() >= 3:
		var r0: int = int(br[0])
		var r1: int = int(br[1])
		var r2: int = int(br[2])
		if r2 != -1: return r2
		if r0 != -1: return r0
		return mano_t
	return -1

func _host_add_points(team: int, pts: int) -> void:
	var sc: Array = state.get("scores", [0, 0])
	sc[team] = int(sc[team]) + pts
	state["scores"] = sc
	if int(sc[team]) >= int(state.get("target", 15)):
		state["phase"] = "match_end"
		state["winner_team"] = team
		state["banner"] = "¡GANÓ EQUIPO %s (%d - %d)!" % ["A" if team == 0 else "B", int(sc[0]), int(sc[1])]

func _host_finish_hand(winner_team: int, pts: int) -> void:
	_host_add_points(winner_team, pts)
	if str(state.get("phase", "")) == "match_end":
		return
	state["mano_seat"] = (int(state.get("mano_seat", 0)) + 1) % 6
	state["phase"] = "baza_pause"
	var t: Timer = Timer.new()
	t.one_shot = true
	t.wait_time = 2.1
	t.timeout.connect(func():
		t.queue_free()
		if is_host and str(state.get("phase", "")) != "match_end":
			_host_start_hand()
	)
	add_child(t)
	t.start()


# ==============================================================================
# RENDERING (LOBBY & 4-SEAT DARK-FOLKLORE TABLE)
# ==============================================================================
func _render_current() -> void:
	if state.is_empty():
		return
	if str(state.get("phase", "lobby")) == "lobby":
		_show_lobby()
	else:
		_show_table()

func _show_lobby() -> void:
	_clear_ui()
	_add_scene_bg("res://assets/layers/bg_pulperia.jpg", Color(0.035, 0.018, 0.010, 0.80))

	var m: MarginContainer = MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 22)
	m.add_theme_constant_override("margin_right", 22)
	m.add_theme_constant_override("margin_top", 28)
	m.add_theme_constant_override("margin_bottom", 26)
	_ui_root.add_child(m)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	m.add_child(vb)

	# Room Code Plaque
	var code_panel: PanelContainer = _make_panel(Color(0.14, 0.08, 0.04, 0.94), Color(0.96, 0.78, 0.36, 0.96), 16, 12, 16)
	vb.add_child(code_panel)
	var code_vb: VBoxContainer = VBoxContainer.new()
	code_vb.add_theme_constant_override("separation", 4)
	code_panel.add_child(code_vb)

	var ttl: Label = Label.new()
	ttl.text = "SALA 3v3:  %s" % room_code
	ttl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ttl.add_theme_font_size_override("font_size", 34)
	ttl.add_theme_color_override("font_color", Color(0.99, 0.85, 0.44))
	ttl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.88))
	ttl.add_theme_constant_override("shadow_offset_y", 3)
	code_vb.add_child(ttl)

	var cnt: int = _lobby_ready_count()
	var sub: Label = Label.new()
	sub.text = "Jugadores: %d / 4  ·  A %d pts (M/B)  ·  Cantora: %s" % [
		cnt, int(state.get("target", 15)), "SÍ" if bool(state.get("flor_enabled", true)) else "NO"
	]
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 16)
	sub.add_theme_color_override("font_color", Color(0.94, 0.86, 0.70))
	code_vb.add_child(sub)

	if is_host:
		var tip: Label = Label.new()
		tip.text = "Armar parejas: tocá un asiento y después otro para intercambiarlos."
		tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tip.add_theme_font_size_override("font_size", 13)
		tip.add_theme_color_override("font_color", Color(0.96, 0.80, 0.46))
		code_vb.add_child(tip)

	# My Character bar (opens ornate gallery modal)
	var me_ch: Dictionary = OnlineRoster.get_by_id(my_char_id)
	var me_bar: PanelContainer = _make_panel(Color(0.11, 0.07, 0.045, 0.92), Color(0.76, 0.58, 0.28, 0.88), 12, 8, 14)
	vb.add_child(me_bar)
	var mhb: HBoxContainer = HBoxContainer.new()
	mhb.add_theme_constant_override("separation", 12)
	me_bar.add_child(mhb)
	mhb.add_child(_make_portrait_frame(my_char_id, Vector2(54, 58), Color(0.98, 0.82, 0.40), 9))
	var me_lbl: Label = Label.new()
	me_lbl.text = "%s
Personaje: %s" % [my_name, str(me_ch.get("name", ""))]
	me_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	me_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	me_lbl.add_theme_font_size_override("font_size", 16)
	me_lbl.add_theme_color_override("font_color", Color(0.98, 0.92, 0.78))
	mhb.add_child(me_lbl)
	var ch_btn: Button = _make_btn("CAMBIAR", Color(0.46, 0.28, 0.12), func():
		_picking_char_lobby = not _picking_char_lobby
		_show_lobby()
	, 46.0, 15)
	ch_btn.custom_minimum_size = Vector2(124, 46)
	mhb.add_child(ch_btn)

	# Teams side by side (Equipo A vs Equipo B)
	var teams_row: VBoxContainer = VBoxContainer.new()
	teams_row.add_theme_constant_override("separation", 12)
	teams_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(teams_row)

	var seats: Array = state.get("seats", [])
	for team_idx in [0, 1]:
		var bg_t: Color = Color(0.08, 0.14, 0.21, 0.94) if team_idx == 0 else Color(0.21, 0.08, 0.08, 0.94)
		var bd_t: Color = Color(0.44, 0.72, 0.96, 0.92) if team_idx == 0 else Color(0.94, 0.42, 0.38, 0.92)
		var p: PanelContainer = _make_panel(bg_t, bd_t, 14, 12, 16)
		teams_row.add_child(p)
		var tvb: VBoxContainer = VBoxContainer.new()
		tvb.add_theme_constant_override("separation", 10)
		p.add_child(tvb)

		var tl: Label = Label.new()
		var my_t_lobby: int = _team_of(_my_seat()) if _my_seat() != -1 else 0
		tl.text = "NOSOTROS" if team_idx == my_t_lobby else "ELLOS"
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tl.add_theme_font_size_override("font_size", 22)
		tl.add_theme_color_override("font_color", Color(0.76, 0.90, 1.0) if team_idx == 0 else Color(1.0, 0.78, 0.72))
		tvb.add_child(tl)

		var idxs: Array = [0, 2] if team_idx == 0 else [1, 3]
		var seats_hb: HBoxContainer = HBoxContainer.new()
		seats_hb.add_theme_constant_override("separation", 10)
		tvb.add_child(seats_hb)
		for si in idxs:
			var idx: int = int(si)
			var sd: Dictionary = seats[idx]
			var occupied: bool = not str(sd.get("pid", "")).is_empty()
			var cid: String = str(sd.get("char_id", "toro"))
			var ch_name: String = str(OnlineRoster.get_by_id(cid).get("name", ""))
			var is_sel: bool = (idx == _sel_seat)

			var s_btn: Button = Button.new()
			s_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			s_btn.custom_minimum_size = Vector2(0, 96)
			s_btn.disabled = not is_host
			var s_bg: Color = Color(0.46, 0.30, 0.10, 0.96) if is_sel else (Color(0.14, 0.10, 0.07, 0.94) if occupied else Color(0.09, 0.07, 0.055, 0.75))
			var s_bd: Color = Color(1.0, 0.88, 0.42, 1.0) if is_sel else (bd_t if occupied else Color(0.45, 0.38, 0.30, 0.5))
			_apply_ornate_btn_style(s_btn, s_bg, 12, s_bd)
			s_btn.pressed.connect(func(): _on_seat_tap(idx))

			var shb: HBoxContainer = HBoxContainer.new()
			shb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			shb.offset_left = 8
			shb.offset_right = -8
			shb.offset_top = 8
			shb.offset_bottom = -8
			shb.add_theme_constant_override("separation", 10)
			shb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			s_btn.add_child(shb)

			if occupied:
				shb.add_child(_make_portrait_frame(cid, Vector2(64, 72), s_bd, 9))
			var lvb: VBoxContainer = VBoxContainer.new()
			lvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			lvb.alignment = BoxContainer.ALIGNMENT_CENTER
			lvb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			shb.add_child(lvb)
			var n_lbl: Label = Label.new()
			n_lbl.text = (("> " if is_sel else "") + str(sd["name"])) if occupied else "Asiento libre"
			n_lbl.clip_text = true
			n_lbl.add_theme_font_size_override("font_size", 17)
			n_lbl.add_theme_color_override("font_color", Color(0.99, 0.94, 0.82) if occupied else Color(0.62, 0.54, 0.44))
			n_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			lvb.add_child(n_lbl)
			if occupied:
				var c_lbl: Label = Label.new()
				c_lbl.text = ch_name
				c_lbl.add_theme_font_size_override("font_size", 13)
				c_lbl.add_theme_color_override("font_color", Color(0.92, 0.80, 0.54))
				c_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
				lvb.add_child(c_lbl)
			seats_hb.add_child(s_btn)

		var sw_btn: Button = _make_btn("YA ESTÁS ACÁ" if team_idx == my_t_lobby else "PASARME A ELLOS",
			Color(0.18, 0.38, 0.60) if team_idx == 0 else Color(0.56, 0.20, 0.18),
			func():
				if is_host:
					_host_handle_team_switch(my_pid, team_idx)
				else:
					_send3v3({"type": "team3v3", "team": team_idx}),
			46.0, 16)
		tvb.add_child(sw_btn)

	if is_host:
		var missing: int = maxi(0, 4 - cnt)
		var lbl_start: String = "ARRANCAR PARTIDA (4/6)" if missing == 0 else "ARRANCAR CON %d BOT%s (%d/6)" % [missing, "S" if missing > 1 else "", cnt]
		var start_btn: Button = _make_btn(
			lbl_start,
			Color(0.18, 0.52, 0.28),
			func():
				_host_fill_bots()
				_host_start_hand(),
			60.0, 19
		)
		start_btn.disabled = (cnt < 1)
		vb.add_child(start_btn)
	else:
		var wait_p: PanelContainer = _make_panel(Color(0.12, 0.08, 0.05, 0.86), Color(0.68, 0.52, 0.26, 0.72), 12, 10, 12)
		var wait_l: Label = Label.new()
		wait_l.text = "Esperando a que el creador arranque cuando sean 4..."
		wait_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		wait_l.add_theme_font_size_override("font_size", 16)
		wait_l.add_theme_color_override("font_color", Color(0.94, 0.86, 0.68))
		wait_p.add_child(wait_l)
		vb.add_child(wait_p)

	vb.add_child(_make_btn("SALIR DE LA SALA", Color(0.34, 0.14, 0.10), func():
		if not is_host:
			_send3v3({"type": "leave3v3"})
		OnlineClient.disconnect_room(false)
		emit_signal("closed")
	, 50.0, 17))

	# Optional overlay modal for changing character inside lobby
	if _picking_char_lobby:
		var dim: ColorRect = ColorRect.new()
		dim.color = Color(0.02, 0.01, 0.005, 0.88)
		dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_ui_root.add_child(dim)

		var modal_m: MarginContainer = MarginContainer.new()
		modal_m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		modal_m.add_theme_constant_override("margin_left", 20)
		modal_m.add_theme_constant_override("margin_right", 20)
		modal_m.add_theme_constant_override("margin_top", 44)
		modal_m.add_theme_constant_override("margin_bottom", 44)
		_ui_root.add_child(modal_m)

		var mp: PanelContainer = _make_panel(Color(0.11, 0.065, 0.04, 0.98), Color(0.96, 0.78, 0.36, 0.96), 14, 14, 16)
		modal_m.add_child(mp)
		var mvb: VBoxContainer = VBoxContainer.new()
		mvb.add_theme_constant_override("separation", 10)
		mp.add_child(mvb)
		var mt: Label = Label.new()
		mt.text = "ELEGÍ TU PERSONAJE"
		mt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		mt.add_theme_font_size_override("font_size", 24)
		mt.add_theme_color_override("font_color", Color(0.99, 0.85, 0.46))
		mvb.add_child(mt)
		var msc: ScrollContainer = ScrollContainer.new()
		msc.size_flags_vertical = Control.SIZE_EXPAND_FILL
		msc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		mvb.add_child(msc)
		msc.add_child(_make_char_grid(func(cid: String):
			my_char_id = cid
			OnlineClient.save_char_id(cid)
			_picking_char_lobby = false
			_send3v3({"type": "join3v3", "name": my_name, "char_id": my_char_id})
			_show_lobby()
		, 4, 110.0))
		mvb.add_child(_make_btn("CERRAR", Color(0.34, 0.14, 0.10), func():
			_picking_char_lobby = false
			_show_lobby()
		, 48.0, 17))

func _on_seat_tap(idx: int) -> void:
	if _sel_seat == -1:
		_sel_seat = idx
	else:
		var seats: Array = state.get("seats", [])
		var tmp: Dictionary = seats[_sel_seat]
		seats[_sel_seat] = seats[idx]
		seats[idx] = tmp
		_sel_seat = -1
	_host_broadcast()

func _seat_badge_text(seat: int) -> String:
	var seats: Array = state.get("seats", [])
	var sd: Dictionary = seats[seat]
	var tag: String = ""
	if seat == int(state.get("mano_seat", 0)):
		tag += " · MANO"
	elif _is_pie(seat):
		tag += " · PIE"
	if seat == int(state.get("turn_seat", -1)) and str(state.get("phase", "")) == "play":
		tag += " >"
	return "%s%s" % [str(sd.get("name", "?")), tag]

func _seat_short_role(seat: int) -> String:
	var parts: Array = []
	if seat == int(state.get("mano_seat", 0)):
		parts.append("MANO")
	elif _is_pie(seat):
		parts.append("PIE")
	if seat == int(state.get("turn_seat", -1)) and str(state.get("phase", "")) == "play":
		parts.append("TURNO")
	return " · ".join(parts)

func _pick_pose_path(char_id: String, want_pose: String) -> String:
	var ch: Dictionary = OnlineRoster.get_by_id(char_id)
	var poses: Dictionary = ch.get("poses", {})
	if poses.has(want_pose) and ResourceLoader.exists(str(poses[want_pose])):
		return str(poses[want_pose])
	if poses.has("idle") and ResourceLoader.exists(str(poses["idle"])):
		return str(poses["idle"])
	return "res://assets/layers/protagonista.webp"

func _make_seated_char(seat: int, rect_pos: Vector2, rect_size: Vector2, is_turn: bool, is_partner: bool, want_pose: String) -> Control:
	var seats: Array = state.get("seats", [])
	var cid: String = str(seats[seat].get("char_id", "toro"))
	var holder: Control = Control.new()
	holder.position = rect_pos
	holder.size = rect_size
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Subtle warm halo behind the active player so you immediately spot whose turn it is
	if is_turn:
		var halo: Panel = Panel.new()
		halo.position = Vector2(rect_size.x * 0.10, rect_size.y * 0.08)
		halo.size = Vector2(rect_size.x * 0.80, rect_size.y * 0.80)
		var hsb: StyleBoxFlat = StyleBoxFlat.new()
		hsb.bg_color = Color(0.99, 0.80, 0.30, 0.14) if not is_partner else Color(0.46, 0.78, 1.0, 0.16)
		hsb.set_corner_radius_all(int(rect_size.x * 0.42))
		hsb.shadow_color = Color(1.0, 0.78, 0.24, 0.45) if not is_partner else Color(0.46, 0.80, 1.0, 0.45)
		hsb.shadow_size = 24
		halo.add_theme_stylebox_override("panel", hsb)
		halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(halo)

	var tr: TextureRect = TextureRect.new()
	tr.texture = _get_tex(_pick_pose_path(cid, want_pose))
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Depth shading: brighten active turn / shouting player, gently dim idle players
	if is_turn or want_pose != "idle":
		tr.modulate = Color(1.05, 1.02, 0.96, 1.0)
	else:
		tr.modulate = Color(0.82, 0.76, 0.70, 0.96) if not is_partner else Color(0.90, 0.88, 0.84, 0.98)
	holder.add_child(tr)

	# Gentle alive breathing animation (very subtle so it feels organic)
	var tw: Tween = holder.create_tween()
	tw.set_loops()
	tw.tween_property(tr, "position:y", -3.0 if is_turn else -1.8, 1.25 + float(seat) * 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(tr, "position:y", 0.0, 1.25 + float(seat) * 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return holder

func _make_round_avatar(seat: int, pos: Vector2, diam: float, is_turn: bool, is_ally: bool, is_me: bool, align_left: bool) -> Control:
	var seats: Array = state.get("seats", [])
	var sd: Dictionary = seats[seat] if seat >= 0 and seat < seats.size() else {}
	var cid: String = str(sd.get("char_id", "toro"))
	var nm: String = "Vos" if is_me else str(sd.get("name", "?")).left(12)
	var hand_cnt: int = (state["hands"][seat] as Array).size() if seat < (state.get("hands", []) as Array).size() else 0
	var role: String = _seat_short_role(seat)

	var wrap: Control = Control.new()
	wrap.position = pos
	wrap.size = Vector2(diam + 120.0, diam + 28.0)
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var ring_col: Color = Color(0.32, 0.94, 0.38, 1.0) if is_turn else (Color(0.42, 0.72, 0.96, 0.96) if is_ally else Color(0.88, 0.36, 0.32, 0.96))
	var ring: Panel = Panel.new()
	ring.position = Vector2(0, 0)
	ring.size = Vector2(diam, diam)
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rsb: StyleBoxFlat = StyleBoxFlat.new()
	rsb.bg_color = Color(0.08, 0.06, 0.05, 1.0)
	rsb.border_color = ring_col
	rsb.set_border_width_all(4 if is_turn else 3)
	rsb.set_corner_radius_all(int(diam * 0.5))
	rsb.shadow_color = Color(0.24, 0.92, 0.32, 0.55) if is_turn else Color(0, 0, 0, 0.65)
	rsb.shadow_size = 10 if is_turn else 5
	ring.add_theme_stylebox_override("panel", rsb)
	wrap.add_child(ring)

	# Portrait clipped neatly inside circle-like padded frame
	var av_path: String = str(OnlineRoster.get_by_id(cid).get("avatar", ""))
	if av_path.is_empty() or not ResourceLoader.exists(av_path):
		var _rinfo: Dictionary = OnlineRoster.get_by_id(cid)
		av_path = str(_rinfo.get("img", _rinfo.get("portrait", "")))
	if not av_path.is_empty() and ResourceLoader.exists(av_path):
		var clip_p: Panel = Panel.new()
		clip_p.position = Vector2(4, 4)
		clip_p.size = Vector2(diam - 8, diam - 8)
		clip_p.clip_contents = true
		clip_p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var csb: StyleBoxFlat = StyleBoxFlat.new()
		csb.bg_color = Color(0.08, 0.06, 0.05, 1.0)
		csb.set_corner_radius_all(int((diam - 8) * 0.5))
		clip_p.add_theme_stylebox_override("panel", csb)
		ring.add_child(clip_p)
		var tr: TextureRect = TextureRect.new()
		tr.texture = _get_tex(av_path)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.size = Vector2(diam - 8, diam - 8)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip_p.add_child(tr)

	if is_me:
		return wrap

	# Sleek dark name ribbon beside avatar (Truco Blyts style)
	var tag_x: float = diam - 6.0 if align_left else -98.0
	var tag: PanelContainer = _make_panel(Color(0.08, 0.06, 0.04, 0.90), Color(0.72, 0.58, 0.34, 0.72), 6, 2, 8)
	tag.position = Vector2(tag_x, 4.0)
	tag.size = Vector2(104.0, 24.0)
	wrap.add_child(tag)
	var tl: Label = Label.new()
	tl.text = ("%s (%s)" % [nm, role.left(1)]) if not role.is_empty() else nm
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.clip_text = true
	tl.add_theme_font_size_override("font_size", 11)
	tl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.52) if is_turn else (Color(0.80, 0.92, 1.0) if is_ally else Color(1.0, 0.84, 0.78)))
	tag.add_child(tl)

	# Mini face-down card backs showing remaining cards in hand (right below ribbon)
	var mini_x0: float = (diam + 4.0) if align_left else -18.0
	var mini_step: float = 13.0 if align_left else -13.0
	for i in range(hand_cnt):
		var mb: Panel = Panel.new()
		mb.position = Vector2(mini_x0 + float(i) * mini_step, 33.0)
		mb.size = Vector2(18.0, 26.0)
		mb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var msb: StyleBoxFlat = StyleBoxFlat.new()
		msb.bg_color = Color(0.46, 0.16, 0.18, 0.96)
		msb.border_color = Color(0.88, 0.76, 0.54, 0.92)
		msb.set_border_width_all(1)
		msb.set_corner_radius_all(3)
		mb.add_theme_stylebox_override("panel", msb)
		wrap.add_child(mb)

	return wrap

func _collect_seat_played_cards(seat: int) -> Array:
	var out: Array = []
	var hist_list: Array = state.get("baza_history", [])
	for bz in hist_list:
		for item in bz:
			if int(item.get("seat", -1)) == seat:
				out.append(item.get("card", {}))
	var bc_list: Array = state.get("baza_cards", [])
	for item in bc_list:
		if int(item.get("seat", -1)) == seat:
			out.append(item.get("card", {}))
	return out

func _show_table() -> void:
	_clear_ui()
	# Real dark gothic walnut wooden table texture (matches 1v1 horror art!)
	_add_scene_bg("res://assets/layers/table_wood_2v2.jpg", Color(0.02, 0.012, 0.008, 0.14))

	var my_s: int = _my_seat()
	if my_s == -1:
		my_s = 0
	var seats: Array = state.get("seats", [])
	var n_seats: int = seats.size()
	var my_team: int = _team_of(my_s)
	var sc: Array = state.get("scores", [0, 0])
	var us_pts: int = int(sc[my_team])
	var them_pts: int = int(sc[1 - my_team])
	var turn_s: int = int(state.get("turn_seat", -1))
	var phase: String = str(state.get("phase", ""))
	var is_3v3: bool = (n_seats >= 6)

	# TOP BAR (compact scoreboard + MIC + SALIR)
	var mboard: _Match3v3Board = _Match3v3Board.new()
	mboard.position = Vector2(10, 6)
	mboard.size = Vector2(vw - 230, 56)
	mboard.us_score = us_pts
	mboard.them_score = them_pts
	mboard.target_score = int(state.get("target", 30))
	mboard.room_txt = ("3v3 · " if is_3v3 else "3v3 · ") + room_code
	mboard.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_root.add_child(mboard)

	var mic_on_now: bool = _voice_chat != null and bool(_voice_chat.mic_enabled)
	var mic_b: Button = _make_btn(
		"MIC ON" if mic_on_now else "MIC OFF",
		Color(0.16, 0.50, 0.28) if mic_on_now else Color(0.24, 0.22, 0.20),
		func():
			if _voice_chat != null:
				_voice_chat.toggle_mic()
				_render_current(),
		44.0, 12
	)
	mic_b.position = Vector2(vw - 164, 12)
	mic_b.size = Vector2(78, 44)
	mic_b.z_index = 40
	_ui_root.add_child(mic_b)

	var lst_on: bool = _voice_chat == null or bool(_voice_chat.listen_enabled)
	var lst_b: Button = _make_btn(
		"",
		Color(0.14, 0.34, 0.42) if lst_on else Color(0.34, 0.16, 0.16),
		func():
			if _voice_chat != null:
				_voice_chat.toggle_listen()
				_render_current(),
		44.0, 14
	)
	_apply_btn_icon(lst_b, "speaker_on" if lst_on else "speaker_off", "ON" if lst_on else "MUTE")
	lst_b.position = Vector2(vw - 214, 12)
	lst_b.size = Vector2(44, 44)
	lst_b.z_index = 40
	_ui_root.add_child(lst_b)

	var exit_b: Button = _make_btn("SALIR", Color(0.48, 0.14, 0.10), func():
		if not is_host:
			_send3v3({"type": "leave3v3"})
		OnlineClient.disconnect_room(false)
		emit_signal("closed")
	, 44.0, 12)
	exit_b.position = Vector2(vw - 82, 12)
	exit_b.size = Vector2(72, 44)
	exit_b.z_index = 40
	_ui_root.add_child(exit_b)

	# Compact canto / status pill (plus Punta y Hacha indicator in 3v3)
	var ban_text: String = str(state.get("banner", ""))
	if is_3v3 and bool(state.get("pica_pica", false)):
		ban_text = "PUNTA Y HACHA  ·  " + ban_text
	if not ban_text.is_empty():
		var ban_p: PanelContainer = _make_panel(Color(0.08, 0.05, 0.03, 0.88), Color(0.92, 0.74, 0.34, 0.88), 10, 3, 10)
		ban_p.position = Vector2(22, 72)
		ban_p.size = Vector2(vw - 44, 30)
		_ui_root.add_child(ban_p)
		var ban: Label = Label.new()
		ban.text = ban_text
		ban.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ban.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		ban.clip_text = true
		ban.add_theme_font_size_override("font_size", 14)
		ban.add_theme_color_override("font_color", Color(1.0, 0.90, 0.50))
		ban_p.add_child(ban)

	# =========================================================================
	# PERIMETER SEATS + PLAYED CARDS FANNED (1ª, 2ª, 3ª) RIGHT IN FRONT OF EACH
	# (Truco Blyts style — zero floating chaos, crystal clear!)
	# =========================================================================
	var partner_s: int = _partner_seat(my_s)
	var right_s: int = (my_s + 1) % n_seats
	var left_s: int = (my_s + n_seats - 1) % n_seats

	# Coordinates: [seat, avatar_pos, align_left, cards_origin]
	var layout_list: Array = []
	if not is_3v3:
		layout_list = [
			[partner_s, Vector2(vw * 0.5 - 38.0, 118.0), true,  Vector2(vw * 0.5 - 78.0, 206.0)],
			[left_s,    Vector2(18.0, 286.0),            true,  Vector2(24.0, 384.0)],
			[right_s,   Vector2(vw - 94.0, 286.0),       false, Vector2(vw - 230.0, 384.0)],
		]
	else:
		# 3v3 perimeter (5 opponents/allies around top & sides + you bottom)
		var s1: int = (my_s + 1) % 6
		var s2: int = (my_s + 2) % 6
		var s3: int = (my_s + 3) % 6
		var s4: int = (my_s + 4) % 6
		var s5: int = (my_s + 5) % 6
		layout_list = [
			[s3, Vector2(vw * 0.5 - 36.0, 114.0), true,  Vector2(vw * 0.5 - 72.0, 198.0)],
			[s4, Vector2(18.0, 192.0),            true,  Vector2(22.0, 282.0)],
			[s2, Vector2(vw - 90.0, 192.0),       false, Vector2(vw - 220.0, 282.0)],
			[s5, Vector2(18.0, 392.0),            true,  Vector2(22.0, 482.0)],
			[s1, Vector2(vw - 90.0, 392.0),       false, Vector2(vw - 220.0, 482.0)],
		]

	for entry in layout_list:
		var s_idx: int = int(entry[0])
		var av_pos: Vector2 = entry[1]
		var al_left: bool = bool(entry[2])
		var c_origin: Vector2 = entry[3]
		var is_al: bool = (_team_of(s_idx) == my_team)
		_ui_root.add_child(_make_round_avatar(s_idx, av_pos, 74.0, turn_s == s_idx and phase == "play", is_al, false, al_left))
		var played: Array = _collect_seat_played_cards(s_idx)
		for ci in range(played.size()):
			var cv: CardView = _make_real_card(played[ci], true, 0.48, true, false, false)
			cv.position = Vector2(c_origin.x + float(ci) * 38.0 - 66.0 + 32.0, c_origin.y - 98.0 + 48.0)
			cv.rotation = (float(ci) - 1.0) * 0.04
			_ui_root.add_child(cv)

	# My own played cards fanned right in the lower center of the table!
	var my_played: Array = _collect_seat_played_cards(my_s)
	var mp_start_x: float = vw * 0.5 - (float(maxi(0, my_played.size() - 1)) * 42.0) * 0.5
	for ci in range(my_played.size()):
		var mcv: CardView = _make_real_card(my_played[ci], true, 0.52, true, false, false)
		mcv.position = Vector2(mp_start_x + float(ci) * 42.0 - 66.0, 622.0 - 98.0)
		mcv.rotation = (float(ci) - 1.0) * 0.03
		_ui_root.add_child(mcv)

	# My own round avatar medallion tucked cleanly on bottom-left edge above dock
	_ui_root.add_child(_make_round_avatar(my_s, Vector2(18.0, 724.0), 68.0, turn_s == my_s and phase == "play", true, true, true))

	# Small table info pill bottom-right (RONDA / TRUCO / Bazas)
	var br: Array = state.get("baza_results", [])
	var b_dots: String = ""
	for r in br:
		if int(r) == -1:
			b_dots += "= "
		elif int(r) == my_team:
			b_dots += "G "
		else:
			b_dots += "P "
	var tl_val: int = int(state.get("truco_level", 0))
	var tl_txt: String = "VALE 4" if tl_val == 3 else ("RETRUCO" if tl_val == 2 else ("TRUCO" if tl_val == 1 else "RONDA %d" % (br.size() + 1)))
	var info_p: PanelContainer = _make_panel(Color(0.08, 0.05, 0.03, 0.88), Color(0.84, 0.66, 0.34, 0.82), 10, 4, 8)
	info_p.position = Vector2(vw - 148.0, 724.0)
	info_p.size = Vector2(132.0, 46.0)
	_ui_root.add_child(info_p)
	var ip_vb: VBoxContainer = VBoxContainer.new()
	ip_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	info_p.add_child(ip_vb)
	var ip1: Label = Label.new()
	ip1.text = tl_txt
	ip1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ip1.add_theme_font_size_override("font_size", 12)
	ip1.add_theme_color_override("font_color", Color(1.0, 0.88, 0.44))
	ip_vb.add_child(ip1)
	var ip2: Label = Label.new()
	ip2.text = ("Bazas: " + b_dots.strip_edges()) if not b_dots.is_empty() else "Sin bazas"
	ip2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ip2.add_theme_font_size_override("font_size", 10)
	ip2.add_theme_color_override("font_color", Color(0.88, 0.82, 0.70))
	ip_vb.add_child(ip2)

	var lb: String = str(state.get("last_baza_msg", ""))
	if not lb.is_empty():
		var lb_p: PanelContainer = _make_panel(Color(0.08, 0.14, 0.08, 0.92), Color(0.56, 0.84, 0.52, 0.84), 14, 3, 10)
		lb_p.position = Vector2(vw * 0.5 - 190, 738)
		lb_p.size = Vector2(380, 32)
		_ui_root.add_child(lb_p)
		var lbl_b: Label = Label.new()
		lbl_b.text = lb
		lbl_b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl_b.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl_b.add_theme_font_size_override("font_size", 15)
		lbl_b.add_theme_color_override("font_color", Color(0.82, 0.98, 0.78))
		lb_p.add_child(lbl_b)

	# Layer 9: MY SEAT PILL + MY 3 REAL PLAYABLE CardView CARDS
	var pend: Dictionary = state.get("pending", {})
	var can_play: bool = (phase == "play" and pend.is_empty() and turn_s == my_s)
	var my_pill: PanelContainer = _make_panel(
		Color(0.09, 0.15, 0.22, 0.92) if my_team == 0 else Color(0.22, 0.09, 0.09, 0.92),
		Color(1.0, 0.86, 0.38, 1.0) if can_play else Color(0.82, 0.66, 0.34, 0.82),
		14, 4, 10
	)
	my_pill.position = Vector2(vw * 0.5 - 210, 776)
	my_pill.size = Vector2(420, 32)
	_ui_root.add_child(my_pill)
	var my_lbl: Label = Label.new()
	my_lbl.text = "VOS · %s · NOSOTROS%s" % [_seat_badge_text(my_s), "  —  TU TURNO" if can_play else ""]
	my_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	my_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	my_lbl.add_theme_font_size_override("font_size", 14)
	my_lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.54) if can_play else Color(0.95, 0.88, 0.76))
	my_pill.add_child(my_lbl)

	var my_hand: Array = state["hands"][my_s]
	var fan_gap: float = 152.0
	var cx_base: float = vw * 0.5 - (float(maxi(0, my_hand.size() - 1)) * fan_gap) * 0.5
	for i in range(my_hand.size()):
		var c: Dictionary = my_hand[i]
		var idx: int = i
		var cv: CardView = _make_real_card(c, true, 0.94, false, can_play, false)
		var norm: float = float(i) - float(my_hand.size() - 1) * 0.5
		var cx: float = cx_base + float(i) * fan_gap
		var cy: float = (908.0 if can_play else 918.0) + abs(norm) * 8.0
		cv.position = Vector2(cx - 66.0, cy - 98.0)
		cv.rotation = norm * 0.065
		cv.hand_index = idx
		if can_play:
			cv.card_pressed.connect(func(_cv):
				_send3v3({"type": "play3v3", "card_idx": idx})
			)
		_ui_root.add_child(cv)

	# Layer 10: ORNATE ACTION DOCK TRAY (y = 1024..1264)
	var dock_tray: PanelContainer = _make_panel(Color(0.09, 0.052, 0.030, 0.95), Color(0.84, 0.66, 0.34, 0.90), 12, 12, 16)
	dock_tray.position = Vector2(14, 1024)
	dock_tray.size = Vector2(vw - 28, 240)
	_ui_root.add_child(dock_tray)

	var dock_vb: VBoxContainer = VBoxContainer.new()
	dock_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	dock_vb.add_theme_constant_override("separation", 10)
	dock_tray.add_child(dock_vb)

	if phase == "match_end":
		var wt: int = int(state.get("winner_team", 0))
		var wl: Label = Label.new()
		wl.text = ("¡GANAMOS NOSOTROS!  (%d - %d)" if wt == my_team else "¡GANARON ELLOS!  (%d - %d)") % [us_pts, them_pts]
		wl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		wl.add_theme_font_size_override("font_size", 24)
		wl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.44))
		dock_vb.add_child(wl)
		var win_b: Button = _make_btn(
			"JUGAR REVANCHA",
			Color(0.18, 0.52, 0.28),
			func():
				if is_host:
					state["scores"] = [0, 0]
					state["mano_seat"] = 0
					_host_start_hand()
				else:
					_send3v3({"type": "rematch3v3"}),
			64.0, 21
		)
		dock_vb.add_child(win_b)
		return

	var dock: GridContainer = GridContainer.new()
	dock.columns = 3
	dock.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dock.add_theme_constant_override("h_separation", 10)
	dock.add_theme_constant_override("v_separation", 10)
	dock_vb.add_child(dock)

	if not pend.is_empty():
		var pt: String = str(pend.get("type", ""))
		var by_team: int = int(pend.get("by_team", -1))
		var i_must_resp: bool = (by_team != my_team) and (
			(pt == "truco") or (pt == "envido" and _is_pie(my_s)) or (pt == "contraflor" and int(pend.get("target_seat", -1)) == my_s)
		)
		if i_must_resp:
			var q_b: Button = _make_btn("CONTRAFLOR" if pt == "contraflor" else "QUIERO", Color(0.18, 0.52, 0.26), func():
				_send3v3({"type": "resp3v3", "resp": "QUIERO"})
			, 62.0, 18)
			var nq_b: Button = _make_btn("ACHICO" if pt == "contraflor" else "NO QUIERO", Color(0.56, 0.14, 0.12), func():
				_send3v3({"type": "resp3v3", "resp": "NOQUIERO"})
			, 62.0, 18)
			q_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			nq_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			dock.add_child(q_b)
			dock.add_child(nq_b)
			if pt == "envido" and _is_pie(my_s):
				for ev in ["ENVIDO", "REAL", "FALTA"]:
					if _can_raise_envido(ev):
						var eb: Button = _make_btn(ev, Color(0.56, 0.34, 0.10), func():
							_send3v3({"type": "canto3v3", "canto": ev})
						, 62.0, 17)
						eb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
						dock.add_child(eb)
			elif pt == "truco":
				var next_lvl: int = int(pend.get("want_lvl", 1)) + 1
				if next_lvl <= 3:
					var tc: String = "RETRUCO" if next_lvl == 2 else "VALE4"
					var tl_b: Button = _make_btn("RETRUCO" if next_lvl == 2 else "VALE 4", Color(0.62, 0.12, 0.12), func():
						_send3v3({"type": "canto3v3", "canto": tc})
					, 62.0, 17)
					tl_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					dock.add_child(tl_b)
				if int(state.get("baza_idx", 0)) == 0 and not bool(state.get("envido_done", false)) and _is_pie(my_s):
					var eo: Button = _make_btn("ENVIDO", Color(0.56, 0.34, 0.10), func():
						_send3v3({"type": "canto3v3", "canto": "ENVIDO"})
					, 62.0, 17)
					eo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					dock.add_child(eo)
		else:
			var wait_l: Label = Label.new()
			wait_l.text = "Esperando respuesta de %s..." % ("los PIES" if pt == "envido" else "el otro equipo")
			wait_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			wait_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			wait_l.add_theme_font_size_override("font_size", 19)
			wait_l.add_theme_color_override("font_color", Color(0.96, 0.86, 0.62))
			dock_vb.add_child(wait_l)
		return

	# Normal turn action buttons
	var is_my_turn: bool = (phase == "play" and turn_s == my_s)
	var b0: bool = int(state.get("baza_idx", 0)) == 0

	if bool(state.get("flor_enabled", true)) and b0 and not bool(state.get("flor_done", false)) and TrucoRules.has_flor(my_hand):
		var fb: Button = _make_btn("FLOR", Color(0.60, 0.20, 0.44), func():
			_send3v3({"type": "canto3v3", "canto": "FLOR"})
		, 60.0, 18)
		fb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		dock.add_child(fb)

	if b0 and int(state.get("truco_level", 0)) == 0 and not bool(state.get("envido_done", false)) and _is_pie(my_s) and is_my_turn:
		for ev in ["ENVIDO", "REAL", "FALTA"]:
			var eb: Button = _make_btn(ev, Color(0.56, 0.34, 0.10), func():
				_send3v3({"type": "canto3v3", "canto": ev})
			, 60.0, 17)
			eb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			dock.add_child(eb)

	var tl: int = int(state.get("truco_level", 0))
	var can_t: bool = (tl == 0 and is_my_turn) or (tl > 0 and tl < 3 and int(state.get("truco_owner_team", -1)) != my_team)
	if can_t:
		var tc_name: String = "TRUCO" if tl == 0 else ("RETRUCO" if tl == 1 else "VALE4")
		var tc_lbl: String = "TRUCO" if tl == 0 else ("RETRUCO" if tl == 1 else "VALE 4")
		var tb: Button = _make_btn(tc_lbl, Color(0.60, 0.14, 0.12), func():
			_send3v3({"type": "canto3v3", "canto": tc_name})
		, 60.0, 18)
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		dock.add_child(tb)

	var mb: Button = _make_btn("AL MAZO", Color(0.26, 0.16, 0.11), func():
		_send3v3({"type": "mazo3v3"})
	, 60.0, 17)
	mb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dock.add_child(mb)


# ==========================================================
# BOTS AUTOMÁTICOS PARA COMPLETAR 3v3 (SI SON 1, 2 O 3)
# ==========================================================
func _is_bot_seat(seat: int) -> bool:
	var seats: Array = state.get("seats", [])
	if seat < 0 or seat >= seats.size():
		return false
	return bool(seats[seat].get("is_bot", false)) or str(seats[seat].get("pid", "")).begins_with("bot_")

func _host_fill_bots() -> void:
	var seats: Array = state.get("seats", [])
	var used_chars: Array = []
	for s in seats:
		var cid: String = str(s.get("char_id", ""))
		if not str(s.get("pid", "")).is_empty() and cid != "":
			used_chars.append(cid)
	var pool: Array = ["toro", "chueco", "quietito", "fachero", "manija", "mudo", "viejo"]
	for i in range(seats.size()):
		if str(seats[i].get("pid", "")).is_empty():
			var pick_cid: String = "toro"
			for c in pool:
				if not used_chars.has(c):
					pick_cid = c
					break
			used_chars.append(pick_cid)
			var info: Dictionary = OnlineRoster.get_by_id(pick_cid)
			var bname: String = "%s (BOT)" % str(info.get("name", "Paisano"))
			seats[i] = {"pid": "bot_%d" % i, "name": bname, "char_id": pick_cid, "is_bot": true}

func _process(delta: float) -> void:
	if not is_host or str(state.get("phase", "")) != "play":
		_bot_think_timer = 0.0
		return
	var pend: Dictionary = state.get("pending", {})
	var need_bot_seat: int = -1
	var mode_act: String = ""
	if not pend.is_empty():
		var by_team: int = int(pend.get("by_team", -1))
		var resp_team: int = 1 - by_team
		for s in range(6):
			if _team_of(s) == resp_team and not _is_folded(s) and _is_bot_seat(s):
				var has_human_on_team: bool = false
				for t_s in range(6):
					if _team_of(t_s) == resp_team and not _is_bot_seat(t_s) and not str(state["seats"][t_s].get("pid", "")).is_empty():
						has_human_on_team = true
				if not has_human_on_team:
					need_bot_seat = s
					mode_act = "resp"
					break
	else:
		var ts: int = int(state.get("turn_seat", 0))
		var bz: Array = state.get("baza_cards", [])
		if not _all_active_played(bz) and not _is_folded(ts) and _is_bot_seat(ts):
			need_bot_seat = ts
			mode_act = "play"

	if need_bot_seat == -1:
		_bot_think_timer = 0.0
		return
	_bot_think_timer += delta
	if _bot_think_timer < 0.85:
		return
	_bot_think_timer = 0.0

	var bpid: String = str(state["seats"][need_bot_seat]["pid"])
	var hands: Array = state.get("hands", [])
	var bhand: Array = hands[need_bot_seat] if need_bot_seat < hands.size() else []
	var b_all: Array = bhand + _collect_seat_played_cards(need_bot_seat)
	var b_env: int = TrucoRules.calc_envido(b_all)
	var b_best: int = 0
	var b_strong: int = 0
	for c in bhand:
		var pw_c: int = TrucoRules.truco_power(c)
		b_best = maxi(b_best, pw_c)
		if pw_c >= 9:
			b_strong += 1

	var b_team: int = _team_of(need_bot_seat)
	var cfr_mode: String = "3v3_PICAPICA" if bool(state.get("pica_pica", false)) else "3v3_REDONDO"
	var baza_idx_now: int = int(state.get("baza_idx", 0))
	var bz_now: Array = state.get("baza_cards", [])
	var best_ally_pw: int = -1
	var best_opp_pw: int = -1
	for it_b in bz_now:
		var s_b: int = int(it_b["seat"])
		var pw_b: int = TrucoRules.truco_power(it_b["card"])
		if _team_of(s_b) == b_team:
			best_ally_pw = maxi(best_ally_pw, pw_b)
		else:
			best_opp_pw = maxi(best_opp_pw, pw_b)
	# También considerar cartas ya mostradas por compañeros en bazas anteriores
	var hist_ally_pw: int = best_ally_pw
	for h_baza in state.get("baza_history", []):
		if typeof(h_baza) == TYPE_ARRAY:
			for h_it in h_baza:
				if typeof(h_it) == TYPE_DICTIONARY and _team_of(int(h_it.get("seat", -1))) == b_team and int(h_it.get("seat", -1)) != need_bot_seat:
					hist_ally_pw = maxi(hist_ally_pw, TrucoRules.truco_power(h_it["card"]))
	var ally_active_cnt: int = maxi(0, _active_team_count(b_team) - 1)
	var ally_winning: bool = (best_ally_pw >= 0 and best_ally_pw > best_opp_pw)
	var ally_state: String = "SOLO_DUEL"
	if cfr_mode != "3v3_PICAPICA":
		if ally_active_cnt == 0:
			ally_state = "ALLY_OUT"
		elif hist_ally_pw >= 12:
			ally_state = "ALLY_HIGH"
		elif ally_winning or hist_ally_pw >= 9:
			ally_state = "ALLY_WIN"
		elif hist_ally_pw >= 0 and hist_ally_pw <= 6:
			ally_state = "ALLY_LOW"
		else:
			ally_state = "ALLY_MID"
	var my_b_wins: int = 0
	var opp_b_wins: int = 0
	for br in state.get("baza_results", []):
		var bw_t: int = int(br)
		if bw_t == b_team:
			my_b_wins += 1
		elif bw_t == (1 - b_team):
			opp_b_wins += 1
	var team_bazas: String = "%d-%d" % [mini(my_b_wins, 1), mini(opp_b_wins, 1)]
	var b_role: String = "PIE" if _is_pie(need_bot_seat) else ("MANO" if need_bot_seat == int(state.get("mano_seat", 0)) else "MED")
	var ally_hint: String = "NONE"
	if cfr_mode != "3v3_PICAPICA" and ally_active_cnt > 0:
		if hist_ally_pw >= 11:
			ally_hint = "MEDIO"
		elif hist_ally_pw >= 0 and hist_ally_pw <= 5:
			ally_hint = "BAJO"

	if mode_act == "resp":
		var ptype: String = str(pend.get("type", ""))
		if ptype == "envido":
			var e_lvl: int = int(pend.get("bet_lvl", 1))
			var e_act: String = TrucoAI.cfr_team_envido_resp(cfr_mode, _is_pie(need_bot_seat), b_env, ally_hint, e_lvl)
			if e_act == "RAISE" and _can_raise_envido("REAL"):
				_host_handle_canto(bpid, "REAL")
			elif e_act == "RAISE" and _can_raise_envido("ENVIDO"):
				_host_handle_canto(bpid, "ENVIDO")
			elif e_act == "CALL" or e_act == "RAISE":
				_host_handle_resp(bpid, "QUIERO")
			else:
				_host_handle_resp(bpid, "NOQUIERO")
		elif ptype == "flor":
			if TrucoRules.has_flor(b_all) and TrucoRules.calc_flor(b_all) >= 26:
				_host_handle_resp(bpid, "CONTRAFLOR")
			else:
				_host_handle_resp(bpid, "ACHICO")
		elif ptype == "truco":
			var cur_want: int = int(pend.get("want_lvl", 1))
			var t_act: String = TrucoAI.cfr_team_truco_resp(cfr_mode, bhand, ally_state, baza_idx_now, cur_want, TrucoRules)
			if t_act == "RAISE" and cur_want == 1:
				_host_handle_canto(bpid, "RETRUCO")
			elif t_act == "RAISE" and cur_want == 2:
				_host_handle_canto(bpid, "VALE4")
			elif t_act == "CALL" or t_act == "RAISE":
				_host_handle_resp(bpid, "QUIERO")
			elif t_act == "FOLD":
				_host_handle_resp(bpid, "NOQUIERO")
			elif b_best >= 9 or (b_best >= 7 and _bot_rng.randf() < 0.55):
				_host_handle_resp(bpid, "QUIERO")
			else:
				_host_handle_resp(bpid, "NOQUIERO")
		else:
			_host_handle_resp(bpid, "NOQUIERO")
	elif mode_act == "play" and bhand.size() > 0:
		var b_played_cnt: int = _collect_seat_played_cards(need_bot_seat).size()
		var tr_lvl: int = int(state.get("truco_level", 0))
		var tr_owner: int = int(state.get("truco_owner_team", -1))
		if b_played_cnt == 0 and bool(state.get("flor_enabled", true)) and not bool(state.get("flor_done", false)) and TrucoRules.has_flor(b_all):
			_host_handle_canto(bpid, "FLOR")
			return
		if b_played_cnt == 0 and not bool(state.get("envido_done", false)) and tr_lvl == 0:
			var eo_act: String = TrucoAI.cfr_team_envido_open(cfr_mode, _is_pie(need_bot_seat), b_env, ally_hint)
			if eo_act == "REAL" and _can_raise_envido("REAL"):
				_host_handle_canto(bpid, "REAL")
				return
			elif eo_act == "ENVIDO" or eo_act == "REAL":
				_host_handle_canto(bpid, "ENVIDO")
				return
		# Mazo individual táctico (nunca en Punta y Hacha ni si es el último activo)
		var rival_high: bool = (best_opp_pw >= 12)
		var hide_val: bool = (b_best <= 5 and baza_idx_now == 0)
		if b_played_cnt >= 1 and TrucoAI.cfr_team_mazo_solo(cfr_mode, b_best, rival_high, ally_active_cnt, ally_winning, hide_val):
			_host_handle_mazo(bpid)
			return
		if (tr_lvl == 0 or tr_owner != b_team) and tr_lvl < 3:
			var to_act: String = TrucoAI.cfr_team_truco_open(cfr_mode, b_role, baza_idx_now, bhand, ally_state, team_bazas, TrucoRules)
			if to_act == "TRUCO":
				_host_handle_canto(bpid, "TRUCO" if tr_lvl == 0 else ("RETRUCO" if tr_lvl == 1 else "VALE4"))
				return
			elif to_act == "MAZO_SOLO" and b_played_cnt >= 1 and cfr_mode != "3v3_PICAPICA" and ally_active_cnt > 0:
				_host_handle_mazo(bpid)
				return
		var pick: int = 0
		var low_pw: int = 999
		var low_idx: int = 0
		var win_pw: int = 999
		var win_idx: int = -1
		var tie_idx: int = -1
		for idx in range(bhand.size()):
			var pw: int = TrucoRules.truco_power(bhand[idx])
			if pw < low_pw:
				low_pw = pw
				low_idx = idx
			if best_opp_pw >= 0:
				if pw > best_opp_pw and pw < win_pw:
					win_pw = pw
					win_idx = idx
				elif pw == best_opp_pw and tie_idx == -1:
					tie_idx = idx
		var pl_act: String = TrucoAI.cfr_team_play(cfr_mode, baza_idx_now, b_best, ally_winning, rival_high)
		if pl_act == "DUMP_LOW" or (ally_winning):
			pick = low_idx
		elif pl_act == "WIN_LOW" and win_idx != -1:
			pick = win_idx
		elif pl_act == "TIE_SAFE" and tie_idx != -1:
			pick = tie_idx
		elif best_opp_pw >= 0:
			if win_idx != -1:
				pick = win_idx
			elif tie_idx != -1:
				pick = tie_idx
			else:
				pick = low_idx
		else:
			pick = low_idx
		_host_handle_play(bpid, pick)
