extends Control
class_name Online2v2Screen

signal closed

const OnlineRoster = preload("res://scripts/OnlineRoster.gd")

const ONLINE_SUIT_COLORS := {
	"espada": Color(0.76, 0.86, 0.96),
	"basto": Color(0.56, 0.82, 0.48),
	"oro": Color(0.98, 0.82, 0.34),
	"copa": Color(0.92, 0.44, 0.38),
}

var vw: float = 720.0
var vh: float = 1280.0
var is_host: bool = false
var target_pts: int = 15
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

	OnlineClient.room_joined.connect(_on_room_joined)
	OnlineClient.game_message.connect(_on_game_message)
	OnlineClient.connection_failed.connect(_on_conn_failed)

	_show_entry()

func _exit_tree() -> void:
	if OnlineClient.room_joined.is_connected(_on_room_joined):
		OnlineClient.room_joined.disconnect(_on_room_joined)
	if OnlineClient.game_message.is_connected(_on_game_message):
		OnlineClient.game_message.disconnect(_on_game_message)
	if OnlineClient.connection_failed.is_connected(_on_conn_failed):
		OnlineClient.connection_failed.disconnect(_on_conn_failed)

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

func _make_btn(txt: String, col: Color, cb: Callable, min_h: float = 52.0, fs: int = 18) -> Button:
	var b: Button = Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(0, min_h)
	b.add_theme_font_size_override("font_size", fs)
	b.add_theme_color_override("font_color", Color(0.98, 0.94, 0.84))
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = col
	sb.border_color = col.lightened(0.28)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	b.add_theme_stylebox_override("normal", sb)
	var sb_h: StyleBoxFlat = sb.duplicate()
	sb_h.bg_color = col.lightened(0.12)
	b.add_theme_stylebox_override("hover", sb_h)
	b.add_theme_stylebox_override("pressed", sb_h)
	var sb_d: StyleBoxFlat = sb.duplicate()
	sb_d.bg_color = Color(0.16, 0.12, 0.10, 0.65)
	sb_d.border_color = Color(0.28, 0.22, 0.18, 0.6)
	b.add_theme_stylebox_override("disabled", sb_d)
	b.pressed.connect(cb)
	return b

func _make_panel(col: Color = Color(0.12, 0.08, 0.05, 0.95), border: Color = Color(0.68, 0.50, 0.22, 0.9)) -> PanelContainer:
	var p: PanelContainer = PanelContainer.new()
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = col
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	p.add_theme_stylebox_override("panel", sb)
	return p

func _send2v2(payload: Dictionary) -> void:
	var d: Dictionary = payload.duplicate(true)
	d["mode"] = "2v2"
	d["sender"] = my_pid
	d["room"] = room_code
	if is_host and str(d.get("type", "")) != "state2v2":
		_on_game_message.call_deferred(d) # el relay no devuelve los mensajes propios
		return
	OnlineClient.send_game(d)

func _my_seat() -> int:
	var seats: Array = state.get("seats", [])
	for i in range(seats.size()):
		if str(seats[i].get("pid", "")) == my_pid:
			return i
	return -1

func _partner_seat(seat: int) -> int:
	return (seat + 2) % 4

func _team_of(seat: int) -> int:
	return seat % 2 # 0 & 2 = Team A (0), 1 & 3 = Team B (1)

func _mano_order() -> Array:
	var m: int = int(state.get("mano_seat", 0))
	return [m, (m + 1) % 4, (m + 2) % 4, (m + 3) % 4]

func _is_pie(seat: int) -> bool:
	var orden: Array = _mano_order()
	return seat == int(orden[2]) or seat == int(orden[3])

func _init_host_state() -> void:
	var seats: Array = [
		{"pid": my_pid, "name": my_name, "char_id": my_char_id},
		{"pid": "", "name": "Libre", "char_id": "toro"},
		{"pid": "", "name": "Libre", "char_id": "chueco"},
		{"pid": "", "name": "Libre", "char_id": "viejo"},
	]
	state = {
		"phase": "lobby", # lobby | play | baza_pause | hand_end | match_end
		"rev": 1,
		"target": target_pts,
		"flor_enabled": flor_enabled,
		"seats": seats,
		"scores": [0, 0], # [Team A, Team B]
		"mano_seat": 0,
		"turn_seat": 0,
		"hands": [[], [], [], []],
		"baza_idx": 0,
		"baza_cards": [], # [{"seat", "card"}]
		"baza_results": [], # [0, 1, -1] (team idx or -1 tie)
		"truco_level": 0, # 0=none, 1=truco(2), 2=retruco(3), 3=vale4(4)
		"truco_owner_team": -1,
		"pending": {}, # {"type":"truco"|"envido"|"contraflor", "by_seat", "by_team", "call", "accept_pts", "reject_pts"}
		"deferred_truco": {},
		"envido_done": false,
		"envido_stack": [],
		"envido_accept": 0,
		"envido_reject": 1,
		"flor_done": false,
		"flor_by_seat": -1,
		"banner": "Esperando 4 jugadores...",
		"voice_tag": "",
		"voice_cid": "",
		"voice_key": "",
		"winner_team": -1,
		"last_baza_msg": "",
		"hand_seq": 0,
	}

func _host_broadcast() -> void:
	state["rev"] = int(state.get("rev", 0)) + 1
	_send2v2({"type": "state2v2", "rev": int(state["rev"]), "state": state})
	_render_current()

func _trigger_voice(cid: String, key: String) -> void:
	if cid.is_empty() or key.is_empty():
		return
	var played: bool = AudioManager.play_char_voice(cid, key, false)
	if not played:
		AudioManager.play_voice(key, 1.0, false)

# ==============================================================================
# ENTRY SCREEN (CREATE / JOIN / CHARACTER)
# ==============================================================================
func _show_entry() -> void:
	_clear_ui()
	_bg_fill(Color(0.08, 0.045, 0.028, 1.0))

	var sc: ScrollContainer = ScrollContainer.new()
	sc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ui_root.add_child(sc)

	var margin: MarginContainer = MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 32)
	sc.add_child(margin)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 14)
	margin.add_child(vb)

	var ttl: Label = Label.new()
	ttl.text = "TRUCO 2v2 ONLINE"
	ttl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ttl.add_theme_font_size_override("font_size", 32)
	ttl.add_theme_color_override("font_color", Color(0.98, 0.84, 0.44))
	vb.add_child(ttl)

	var sub: Label = Label.new()
	sub.text = "APK + Web/PWA mezclados · Elegí pareja · Sin punta y pala\nEnvido solo cantan los pies · Cartas del compañero visibles"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_font_size_override("font_size", 15)
	sub.add_theme_color_override("font_color", Color(0.84, 0.76, 0.64))
	vb.add_child(sub)

	var cfg_panel: PanelContainer = _make_panel()
	vb.add_child(cfg_panel)
	var cvb: VBoxContainer = VBoxContainer.new()
	cvb.add_theme_constant_override("separation", 10)
	cfg_panel.add_child(cvb)

	var nl: Label = Label.new()
	nl.text = "Tu nombre:"
	nl.add_theme_font_size_override("font_size", 16)
	cvb.add_child(nl)
	_name_input = LineEdit.new()
	_name_input.text = my_name
	_name_input.placeholder_text = "Ej: Matías"
	_name_input.custom_minimum_size = Vector2(0, 44)
	_name_input.add_theme_font_size_override("font_size", 18)
	cvb.add_child(_name_input)

	var cl: Label = Label.new()
	cl.text = "Personaje:"
	cl.add_theme_font_size_override("font_size", 16)
	cvb.add_child(cl)

	var grid: GridContainer = GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	cvb.add_child(grid)
	for ch in OnlineRoster.CHARS:
		var cid: String = str(ch["id"])
		var selected: bool = (cid == my_char_id)
		var b: Button = _make_btn(
			str(ch["name"]) + (" ✓" if selected else ""),
			Color(0.56, 0.34, 0.12) if selected else Color(0.22, 0.15, 0.10),
			func():
				if _name_input != null and not _name_input.text.strip_edges().is_empty():
					my_name = _name_input.text.strip_edges()
				my_char_id = cid
				OnlineClient.save_char_id(cid)
				_show_entry(),
			44.0,
			14
		)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(b)

	var opts_row: HBoxContainer = HBoxContainer.new()
	opts_row.add_theme_constant_override("separation", 8)
	var b15: Button = _make_btn("A 15" + (" ✓" if target_pts == 15 else ""), Color(0.52, 0.32, 0.12) if target_pts == 15 else Color(0.22, 0.15, 0.10), func():
		target_pts = 15
		_show_entry()
	, 44.0, 16)
	var b30: Button = _make_btn("A 30" + (" ✓" if target_pts == 30 else ""), Color(0.52, 0.32, 0.12) if target_pts == 30 else Color(0.22, 0.15, 0.10), func():
		target_pts = 30
		_show_entry()
	, 44.0, 16)
	var bf: Button = _make_btn("FLOR: " + ("SÍ" if flor_enabled else "NO"), Color(0.22, 0.44, 0.22) if flor_enabled else Color(0.38, 0.18, 0.16), func():
		flor_enabled = not flor_enabled
		_show_entry()
	, 44.0, 16)
	b15.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b30.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	opts_row.add_child(b15)
	opts_row.add_child(b30)
	opts_row.add_child(bf)
	cvb.add_child(opts_row)

	var create_btn: Button = _make_btn("CREAR SALA 2v2", Color(0.20, 0.50, 0.28), func():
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
	, 58.0, 20)
	vb.add_child(create_btn)

	var join_row: HBoxContainer = HBoxContainer.new()
	join_row.add_theme_constant_override("separation", 8)
	_join_input = LineEdit.new()
	_join_input.placeholder_text = "CÓDIGO"
	_join_input.max_length = 8
	_join_input.custom_minimum_size = Vector2(0, 54)
	_join_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_join_input.add_theme_font_size_override("font_size", 20)
	var join_btn: Button = _make_btn("UNIRSE", Color(0.18, 0.38, 0.54), func():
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
		if not OnlineClient.connect_room(room_code, false, false):
			_set_status("No se pudo conectar al servidor.")
	, 54.0, 18)
	join_row.add_child(_join_input)
	join_row.add_child(join_btn)
	vb.add_child(join_row)

	_status_lbl = Label.new()
	_status_lbl.text = ""
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_lbl.add_theme_font_size_override("font_size", 16)
	_status_lbl.add_theme_color_override("font_color", Color(0.95, 0.78, 0.42))
	vb.add_child(_status_lbl)

	vb.add_child(_make_btn("VOLVER", Color(0.32, 0.18, 0.12), func():
		OnlineClient.disconnect_room(false)
		emit_signal("closed")
	, 48.0, 17))

func _set_status(msg: String) -> void:
	if _status_lbl != null and is_instance_valid(_status_lbl):
		_status_lbl.text = msg

# ==============================================================================
# NETWORK EVENTS
# ==============================================================================
func _on_room_joined(_code: String) -> void:
	if is_host:
		_host_broadcast()
	else:
		_send2v2({"type": "join2v2", "name": my_name, "char_id": my_char_id})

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
		_send2v2({"type": "join2v2", "name": my_name, "char_id": my_char_id})
	else:
		_send2v2({"type": "req_state2v2"})

func _on_game_message(msg: Dictionary) -> void:
	if str(msg.get("mode", "")) != "2v2":
		return
	var r: String = str(msg.get("room", ""))
	if not room_code.is_empty() and not r.is_empty() and r != room_code:
		return
	var t: String = str(msg.get("type", ""))
	var sender: String = str(msg.get("sender", ""))

	if t == "state2v2" and not is_host:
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
	if t == "req_state2v2":
		_send2v2({"type": "state2v2", "rev": int(state.get("rev", 1)), "state": state})
	elif t == "join2v2":
		_host_handle_join(sender, str(msg.get("name", "Jugador")), str(msg.get("char_id", "emi")))
	elif t == "team2v2":
		_host_handle_team_switch(sender, int(msg.get("team", 0)))
	elif t == "play2v2":
		_host_handle_play(sender, int(msg.get("card_idx", 0)))
	elif t == "canto2v2":
		_host_handle_canto(sender, str(msg.get("canto", "")))
	elif t == "resp2v2":
		_host_handle_resp(sender, str(msg.get("resp", "")))
	elif t == "mazo2v2":
		_host_handle_mazo(sender)
	elif t == "rematch2v2":
		if str(state.get("phase", "")) == "match_end":
			state["scores"] = [0, 0]
			state["mano_seat"] = 0
			state["winner_team"] = -1
			_host_start_hand()
	elif t == "leave2v2":
		var seats: Array = state.get("seats", [])
		for i in range(seats.size()):
			if str(seats[i]["pid"]) == sender:
				seats[i] = {"pid": "", "name": "Libre", "char_id": "toro"}
		state["phase"] = "lobby"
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
	for i in range(4):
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
	var hands: Array = [[], [], [], []]
	for p in range(4):
		for _c in range(3):
			hands[p].append(deck.pop_back())
	var mano: int = int(state.get("mano_seat", 0))
	state["phase"] = "play"
	state["hands"] = hands
	state["baza_idx"] = 0
	state["baza_cards"] = []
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
	state["banner"] = "Mano %d · Empieza %s" % [int(state["hand_seq"]), str(seats[mano]["name"])]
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
		for oi in range(4):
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
		# ENVIDO RULE IN 2v2: ONLY PIES CAN SING ENVIDO!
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
			return # ONLY PIES ANSWER ENVIDO IN 2v2!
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
				var ev: int = TrucoRules.calc_envido(state["hands"][int(s)])
				summary.append("%s:%d" % [str(seats[int(s)]["name"]).left(6), ev])
				if ev > best_val:
					best_val = ev
					best_team = _team_of(int(s))
					best_seat = int(s)
			_host_set_voice(seat, "p_quiero")
			state["banner"] = "ENVIDO (%s) → Gana %s (+%d)" % [" · ".join(summary), str(seats[best_seat]["name"]), acc_pts]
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
			state["banner"] = "CONTRAFLOR %d vs %d → +%d Equipo %s" % [f_a, f_b, 6, "A" if w_team == 0 else "B"]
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

func _host_handle_mazo(pid: String) -> void:
	if str(state.get("phase", "")) != "play":
		return
	var seat: int = _seat_by_pid(pid)
	if seat == -1:
		return
	var opp_team: int = 1 - _team_of(seat)
	var pts: int = maxi(1, int(state.get("truco_level", 0)) + 1)
	var seats: Array = state.get("seats", [])
	state["banner"] = "%s se fue al mazo (+%d)" % [str(seats[seat]["name"]), pts]
	_host_set_voice(seat, "voz_mazo")
	_host_finish_hand(opp_team, pts)
	_host_broadcast()

func _host_handle_play(pid: String, card_idx: int) -> void:
	if str(state.get("phase", "")) != "play":
		return
	if not (state.get("pending", {}) as Dictionary).is_empty():
		return
	var seat: int = _seat_by_pid(pid)
	if seat == -1 or seat != int(state.get("turn_seat", -1)):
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

	if bc.size() < 4:
		state["turn_seat"] = (seat + 1) % 4
		_host_broadcast()
		return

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
		state["turn_seat"] = int(state.get("mano_seat", 0))
	else:
		br.append(best_team)
		state["last_baza_msg"] = "Baza para %s (Eq %s)" % [str(seats[best_seat]["name"]), "A" if best_team == 0 else "B"]
		state["turn_seat"] = best_seat
	state["baza_results"] = br

	var w_hand: int = _check_2v2_hand_winner(br)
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
	state["baza_cards"] = []
	state["baza_idx"] = int(state.get("baza_idx", 0)) + 1
	state["phase"] = "play"
	_host_broadcast()

func _check_2v2_hand_winner(br: Array) -> int:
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
	state["mano_seat"] = (int(state.get("mano_seat", 0)) + 1) % 4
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
# RENDERING (LOBBY & 4-SEAT TABLE)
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
	_bg_fill(Color(0.08, 0.045, 0.028, 1.0))

	var m: MarginContainer = MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 24)
	m.add_theme_constant_override("margin_right", 24)
	m.add_theme_constant_override("margin_top", 28)
	m.add_theme_constant_override("margin_bottom", 28)
	_ui_root.add_child(m)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	m.add_child(vb)

	var ttl: Label = Label.new()
	ttl.text = "SALA 2v2:  %s" % room_code
	ttl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ttl.add_theme_font_size_override("font_size", 32)
	ttl.add_theme_color_override("font_color", Color(0.98, 0.84, 0.44))
	vb.add_child(ttl)

	var cnt: int = _lobby_ready_count()
	var sub: Label = Label.new()
	sub.text = "Jugadores: %d / 4  ·  A %d pts  ·  Flor: %s\nElegí tu equipo (los compañeros se sientan enfrente)." % [
		cnt, int(state.get("target", 15)), "SÍ" if bool(state.get("flor_enabled", true)) else "NO"
	]
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_font_size_override("font_size", 16)
	vb.add_child(sub)

	if is_host:
		sub.text += "\nPara armar parejas: tocá un jugador y después otro lugar."
	var pick: OptionButton = OptionButton.new()
	pick.custom_minimum_size = Vector2(0, 52)
	pick.add_theme_font_size_override("font_size", 18)
	for i in range(OnlineRoster.CHARS.size()):
		pick.add_item("Mi personaje: %s" % str(OnlineRoster.CHARS[i]["name"]))
		if str(OnlineRoster.CHARS[i]["id"]) == my_char_id:
			pick.select(i)
	pick.item_selected.connect(func(i: int):
		my_char_id = str(OnlineRoster.CHARS[i]["id"])
		OnlineClient.save_char_id(my_char_id)
		_send2v2({"type": "join2v2", "name": my_name, "char_id": my_char_id})
	)
	vb.add_child(pick)

	var seats: Array = state.get("seats", [])
	for team_idx in [0, 1]:
		var p: PanelContainer = _make_panel(
			Color(0.11, 0.16, 0.22, 0.96) if team_idx == 0 else Color(0.22, 0.11, 0.11, 0.96),
			Color(0.38, 0.66, 0.92, 0.9) if team_idx == 0 else Color(0.88, 0.36, 0.36, 0.9)
		)
		vb.add_child(p)
		var tvb: VBoxContainer = VBoxContainer.new()
		tvb.add_theme_constant_override("separation", 8)
		p.add_child(tvb)
		var tl: Label = Label.new()
		tl.text = "EQUIPO A" if team_idx == 0 else "EQUIPO B"
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tl.add_theme_font_size_override("font_size", 22)
		tvb.add_child(tl)
		var idxs: Array = [0, 2] if team_idx == 0 else [1, 3]
		for si in idxs:
			var sd: Dictionary = seats[int(si)]
			var occupied: bool = not str(sd.get("pid", "")).is_empty()
			var ch_name: String = str(OnlineRoster.get_by_id(str(sd.get("char_id", "toro"))).get("name", ""))
			var txt: String = ("%s (%s)" % [str(sd["name"]), ch_name]) if occupied else "[Asiento libre]"
			var idx: int = int(si)
			var row: Button = _make_btn(("▶ " if idx == _sel_seat else "") + txt, Color(0.24, 0.18, 0.12), func(): _on_seat_tap(idx), 44.0, 17)
			row.disabled = not is_host
			tvb.add_child(row)
		var sw_btn: Button = _make_btn("PASARME A EQUIPO %s" % ("A" if team_idx == 0 else "B"),
			Color(0.20, 0.42, 0.62) if team_idx == 0 else Color(0.56, 0.22, 0.22),
			func():
				if is_host:
					_host_handle_team_switch(my_pid, team_idx)
				else:
					_send2v2({"type": "team2v2", "team": team_idx}),
			44.0, 16)
		tvb.add_child(sw_btn)

	if is_host:
		var start_btn: Button = _make_btn(
			"ARRANCAR PARTIDA (%d/4)" % cnt,
			Color(0.22, 0.56, 0.30),
			func(): _host_start_hand(),
			58.0, 20
		)
		start_btn.disabled = (cnt < 4)
		vb.add_child(start_btn)
	else:
		var wait_l: Label = Label.new()
		wait_l.text = "Esperando a que el creador arranque cuando sean 4..."
		wait_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		wait_l.add_theme_font_size_override("font_size", 16)
		vb.add_child(wait_l)

	vb.add_child(_make_btn("SALIR DE LA SALA", Color(0.32, 0.16, 0.12), func():
		if not is_host:
			_send2v2({"type": "leave2v2"})
		OnlineClient.disconnect_room(false)
		emit_signal("closed")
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

func _add_portrait(seat: int, pos: Vector2, size_px: Vector2) -> void:
	var ch: Dictionary = OnlineRoster.get_by_id(str(state["seats"][seat].get("char_id", "")))
	var tr: TextureRect = TextureRect.new()
	tr.texture = load(str(ch["poses"]["idle"]))
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.position = pos
	tr.size = size_px
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_root.add_child(tr)

func _seat_badge_text(seat: int) -> String:
	var seats: Array = state.get("seats", [])
	var sd: Dictionary = seats[seat]
	var tag: String = ""
	if seat == int(state.get("mano_seat", 0)):
		tag += " [MANO]"
	elif _is_pie(seat):
		tag += " [PIE]"
	if seat == int(state.get("turn_seat", -1)) and str(state.get("phase", "")) == "play":
		tag += " ▶"
	return "%s%s" % [str(sd.get("name", "?")), tag]

func _make_mini_card(card: Dictionary, w: float = 54.0, h: float = 78.0) -> PanelContainer:
	var pc: PanelContainer = PanelContainer.new()
	pc.custom_minimum_size = Vector2(w, h)
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.96, 0.92, 0.84)
	sb.border_color = Color(0.28, 0.18, 0.10)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	pc.add_theme_stylebox_override("panel", sb)
	var l: Label = Label.new()
	var suit: String = str(card.get("s", ""))
	var sym: String = "⚔" if suit == "espada" else ("♣" if suit == "basto" else ("●" if suit == "oro" else "♥"))
	l.text = "%d\n%s" % [int(card.get("n", 0)), sym]
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 17)
	l.add_theme_color_override("font_color", Color(0.14, 0.22, 0.42) if suit == "espada" else (Color(0.16, 0.42, 0.16) if suit == "basto" else (Color(0.76, 0.50, 0.04) if suit == "oro" else Color(0.68, 0.12, 0.12))))
	pc.add_child(l)
	return pc

func _show_table() -> void:
	_clear_ui()
	_bg_fill(Color(0.09, 0.14, 0.09, 1.0)) # Dark felt green

	var my_s: int = _my_seat()
	if my_s == -1:
		my_s = 0
	var partner_s: int = _partner_seat(my_s)
	var right_s: int = (my_s + 1) % 4
	var left_s: int = (my_s + 3) % 4
	var my_team: int = _team_of(my_s)
	var sc: Array = state.get("scores", [0, 0])
	var seats: Array = state.get("seats", [])

	# Top scoreboard bar
	var top_bar: PanelContainer = _make_panel(Color(0.12, 0.07, 0.04, 0.96), Color(0.72, 0.54, 0.24))
	top_bar.position = Vector2(12, 12)
	top_bar.custom_minimum_size = Vector2(vw - 24, 58)
	_ui_root.add_child(top_bar)
	var thb: HBoxContainer = HBoxContainer.new()
	thb.add_theme_constant_override("separation", 10)
	top_bar.add_child(thb)
	var sl: Label = Label.new()
	sl.text = "EQ A: %d  |  EQ B: %d  (a %d)  ·  Sala %s" % [int(sc[0]), int(sc[1]), int(state.get("target", 15)), room_code]
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sl.add_theme_font_size_override("font_size", 18)
	sl.add_theme_color_override("font_color", Color(0.98, 0.88, 0.58))
	thb.add_child(sl)
	var exit_b: Button = _make_btn("SALIR", Color(0.46, 0.16, 0.12), func():
		if not is_host:
			_send2v2({"type": "leave2v2"})
		OnlineClient.disconnect_room(false)
		emit_signal("closed")
	, 36.0, 14)
	thb.add_child(exit_b)

	# Partner panel (top center) with VISIBLE partner cards
	var p_panel: PanelContainer = _make_panel(Color(0.10, 0.18, 0.24, 0.94), Color(0.42, 0.72, 0.96))
	p_panel.position = Vector2(vw * 0.5 - 165, 86)
	p_panel.custom_minimum_size = Vector2(330, 128)
	_ui_root.add_child(p_panel)
	var pvb: VBoxContainer = VBoxContainer.new()
	pvb.add_theme_constant_override("separation", 6)
	p_panel.add_child(pvb)
	var plbl: Label = Label.new()
	plbl.text = "COMPAÑERO · %s" % _seat_badge_text(partner_s)
	plbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	plbl.add_theme_font_size_override("font_size", 15)
	pvb.add_child(plbl)
	var phb: HBoxContainer = HBoxContainer.new()
	phb.alignment = BoxContainer.ALIGNMENT_CENTER
	phb.add_theme_constant_override("separation", 8)
	pvb.add_child(phb)
	for c in state["hands"][partner_s]:
		phb.add_child(_make_mini_card(c, 54, 78))

	# Left & Right opponent badges
	for pair in [[left_s, Vector2(18, 250)], [right_s, Vector2(vw - 188, 250)]]:
		var rs: int = int(pair[0])
		var rp: PanelContainer = _make_panel(Color(0.24, 0.10, 0.10, 0.94), Color(0.88, 0.36, 0.36))
		rp.position = pair[1]
		rp.custom_minimum_size = Vector2(170, 96)
		_ui_root.add_child(rp)
		var rvb: VBoxContainer = VBoxContainer.new()
		rp.add_child(rvb)
		var rl: Label = Label.new()
		rl.text = _seat_badge_text(rs)
		rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rl.add_theme_font_size_override("font_size", 15)
		rvb.add_child(rl)
		var rc: Label = Label.new()
		rc.text = "Cartas: %d" % (state["hands"][rs] as Array).size()
		rc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rc.add_theme_font_size_override("font_size", 14)
		rc.add_theme_color_override("font_color", Color(0.90, 0.78, 0.62))
		rvb.add_child(rc)

	_add_portrait(left_s, Vector2(18, 92), Vector2(150, 154))
	_add_portrait(right_s, Vector2(vw - 168, 92), Vector2(150, 154))
	_add_portrait(partner_s, Vector2(vw * 0.5 - 90, 216), Vector2(180, 148))

	# Banner / status in upper table
	var ban: Label = Label.new()
	ban.text = str(state.get("banner", ""))
	ban.position = Vector2(20, 366)
	ban.custom_minimum_size = Vector2(vw - 40, 56)
	ban.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ban.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ban.add_theme_font_size_override("font_size", 21)
	ban.add_theme_color_override("font_color", Color(1.0, 0.90, 0.56))
	_ui_root.add_child(ban)

	# Played cards on center table (cross layout)
	var pos_map: Dictionary = {
		partner_s: Vector2(vw * 0.5 - 32, 434),
		left_s: Vector2(vw * 0.5 - 128, 496),
		right_s: Vector2(vw * 0.5 + 64, 496),
		my_s: Vector2(vw * 0.5 - 32, 558),
	}
	for item in state.get("baza_cards", []):
		var s: int = int(item["seat"])
		var mc: PanelContainer = _make_mini_card(item["card"], 64, 92)
		mc.position = pos_map.get(s, Vector2(vw * 0.5 - 32, 496))
		_ui_root.add_child(mc)

	var lb: String = str(state.get("last_baza_msg", ""))
	if not lb.is_empty():
		var lbl_b: Label = Label.new()
		lbl_b.text = lb
		lbl_b.position = Vector2(20, 666)
		lbl_b.custom_minimum_size = Vector2(vw - 40, 34)
		lbl_b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl_b.add_theme_font_size_override("font_size", 18)
		lbl_b.add_theme_color_override("font_color", Color(0.76, 0.96, 0.72))
		_ui_root.add_child(lbl_b)

	# My label
	var my_lbl: Label = Label.new()
	my_lbl.text = "VOS · %s (Eq %s)" % [_seat_badge_text(my_s), "A" if my_team == 0 else "B"]
	my_lbl.position = Vector2(20, 718)
	my_lbl.custom_minimum_size = Vector2(vw - 40, 30)
	my_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	my_lbl.add_theme_font_size_override("font_size", 18)
	_ui_root.add_child(my_lbl)

	# My 3 clickable cards (large)
	var my_hand: Array = state["hands"][my_s]
	var pend: Dictionary = state.get("pending", {})
	var can_play: bool = (str(state.get("phase", "")) == "play" and pend.is_empty() and int(state.get("turn_seat", -1)) == my_s)
	var card_w: float = 136.0
	var gap: float = 18.0
	var start_x: float = (vw - (my_hand.size() * card_w + maxi(0, my_hand.size() - 1) * gap)) * 0.5
	for i in range(my_hand.size()):
		var c: Dictionary = my_hand[i]
		var suit: String = str(c.get("s", ""))
		var sym: String = "⚔" if suit == "espada" else ("♣" if suit == "basto" else ("●" if suit == "oro" else "♥"))
		var cb: Button = _make_btn(
			"%d\n%s\n%s" % [int(c.get("n", 0)), sym, suit.to_upper()],
			Color(0.95, 0.91, 0.82) if can_play else Color(0.62, 0.58, 0.52),
			func(): _send2v2({"type": "play2v2", "card_idx": i}),
			184.0, 24
		)
		cb.custom_minimum_size = Vector2(card_w, 184.0)
		cb.position = Vector2(start_x + i * (card_w + gap), 758)
		cb.add_theme_color_override("font_color", Color(0.12, 0.20, 0.38) if suit == "espada" else (Color(0.14, 0.38, 0.14) if suit == "basto" else (Color(0.72, 0.46, 0.04) if suit == "oro" else Color(0.66, 0.10, 0.10))))
		cb.disabled = not can_play
		_ui_root.add_child(cb)

	# Action Dock (exact 2v2 rules!)
	var dock: GridContainer = GridContainer.new()
	dock.columns = 3
	dock.position = Vector2(20, 968)
	dock.custom_minimum_size = Vector2(vw - 40, 220)
	dock.add_theme_constant_override("h_separation", 8)
	dock.add_theme_constant_override("v_separation", 8)
	_ui_root.add_child(dock)

	if str(state.get("phase", "")) == "match_end":
		var wt: int = int(state.get("winner_team", 0))
		var win_b: Button = _make_btn(
			"¡GANÓ EQ %s! REVANCHA" % ("A" if wt == 0 else "B"),
			Color(0.22, 0.58, 0.30),
			func():
				if is_host:
					state["scores"] = [0, 0]
					state["mano_seat"] = 0
					_host_start_hand()
				else:
					_send2v2({"type": "rematch2v2"}),
			64.0, 20
		)
		win_b.position = Vector2(60, 990)
		win_b.custom_minimum_size = Vector2(vw - 120, 64)
		_ui_root.add_child(win_b)
		return

	if not pend.is_empty():
		var pt: String = str(pend.get("type", ""))
		var by_team: int = int(pend.get("by_team", -1))
		var i_must_resp: bool = (by_team != my_team) and (
			(pt == "truco") or (pt == "envido" and _is_pie(my_s)) or (pt == "contraflor" and int(pend.get("target_seat", -1)) == my_s)
		)
		if i_must_resp:
			var q_b: Button = _make_btn("CONTRAFLOR" if pt == "contraflor" else "QUIERO", Color(0.20, 0.56, 0.28), func():
				_send2v2({"type": "resp2v2", "resp": "QUIERO"})
			, 56.0, 17)
			var nq_b: Button = _make_btn("ACHICO" if pt == "contraflor" else "NO QUIERO", Color(0.58, 0.16, 0.14), func():
				_send2v2({"type": "resp2v2", "resp": "NOQUIERO"})
			, 56.0, 17)
			q_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			nq_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			dock.add_child(q_b)
			dock.add_child(nq_b)
			if pt == "envido" and _is_pie(my_s):
				for ev in ["ENVIDO", "REAL", "FALTA"]:
					if _can_raise_envido(ev):
						var eb: Button = _make_btn(ev, Color(0.56, 0.36, 0.12), func():
							_send2v2({"type": "canto2v2", "canto": ev})
						, 56.0, 16)
						eb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
						dock.add_child(eb)
			elif pt == "truco":
				var next_lvl: int = int(pend.get("want_lvl", 1)) + 1
				if next_lvl <= 3:
					var tc: String = "RETRUCO" if next_lvl == 2 else "VALE4"
					var tl_b: Button = _make_btn("RETRUCO" if next_lvl == 2 else "VALE 4", Color(0.62, 0.14, 0.14), func():
						_send2v2({"type": "canto2v2", "canto": tc})
					, 56.0, 16)
					tl_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					dock.add_child(tl_b)
				if int(state.get("baza_idx", 0)) == 0 and not bool(state.get("envido_done", false)) and _is_pie(my_s):
					var eo: Button = _make_btn("ENVIDO", Color(0.56, 0.36, 0.12), func():
						_send2v2({"type": "canto2v2", "canto": "ENVIDO"})
					, 56.0, 16)
					eo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					dock.add_child(eo)
		else:
			var wait_l: Label = Label.new()
			wait_l.text = "Esperando respuesta de %s..." % ("los PIES" if pt == "envido" else "el otro equipo")
			wait_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			wait_l.add_theme_font_size_override("font_size", 18)
			dock.add_child(wait_l)
		return

	# Normal turn action buttons
	var is_my_turn: bool = (str(state.get("phase", "")) == "play" and int(state.get("turn_seat", -1)) == my_s)
	var b0: bool = int(state.get("baza_idx", 0)) == 0

	if bool(state.get("flor_enabled", true)) and b0 and not bool(state.get("flor_done", false)) and TrucoRules.has_flor(my_hand):
		var fb: Button = _make_btn("FLOR", Color(0.64, 0.24, 0.48), func():
			_send2v2({"type": "canto2v2", "canto": "FLOR"})
		, 54.0, 17)
		fb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		dock.add_child(fb)

	if b0 and int(state.get("truco_level", 0)) == 0 and not bool(state.get("envido_done", false)) and _is_pie(my_s) and is_my_turn:
		for ev in ["ENVIDO", "REAL", "FALTA"]:
			var eb: Button = _make_btn(ev, Color(0.56, 0.36, 0.12), func():
				_send2v2({"type": "canto2v2", "canto": ev})
			, 54.0, 16)
			eb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			dock.add_child(eb)

	var tl: int = int(state.get("truco_level", 0))
	var can_t: bool = (tl == 0 and is_my_turn) or (tl > 0 and tl < 3 and int(state.get("truco_owner_team", -1)) != my_team)
	if can_t:
		var tc_name: String = "TRUCO" if tl == 0 else ("RETRUCO" if tl == 1 else "VALE4")
		var tc_lbl: String = "TRUCO" if tl == 0 else ("RETRUCO" if tl == 1 else "VALE 4")
		var tb: Button = _make_btn(tc_lbl, Color(0.60, 0.14, 0.14), func():
			_send2v2({"type": "canto2v2", "canto": tc_name})
		, 54.0, 17)
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		dock.add_child(tb)

	var mb: Button = _make_btn("AL MAZO", Color(0.24, 0.16, 0.12), func():
		_send2v2({"type": "mazo2v2"})
	, 54.0, 16)
	mb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dock.add_child(mb)
