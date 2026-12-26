extends Node

signal room_joined(room_code: String)
signal peer_ready(msg: Dictionary)
signal game_message(msg: Dictionary)
signal status_changed(text: String)
signal connection_failed(reason: String)

const SAVE_PATH := "user://online_config.cfg"
const SNAPSHOT_PATH := "user://online_match_snapshot.json"
const HEARTBEAT_INTERVAL := 22.0
const DEFAULT_RELAY_URL := "https://xilgcutwvznkjenswupx.supabase.co"
const DEFAULT_API_KEY := "sb_publishable_CH_rKJELFPaUzni2KwI0iw_3KVc_LH6"

var socket: WebSocketPeer = null
var connected: bool = false
var joined_channel: bool = false
var is_supabase: bool = false
var relay_url: String = DEFAULT_RELAY_URL
var api_key: String = DEFAULT_API_KEY
var room_code: String = ""
var is_host: bool = false
var selected_char_id: String = "toro"
var player_id: String = ""
var _ref_counter: int = 1
var _hb_timer: float = 0.0
var _connect_timer: float = 0.0
var _was_open: bool = false
var _outbox: Array = []

func _clean(s: String) -> String:
	return s.replace("\n", "").replace("\r", "").replace(" ", "").strip_edges()

func _ready() -> void:
	load_config()

func load_config() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	if not FileAccess.file_exists(SAVE_PATH) and FileAccess.file_exists("user://truco_sin_patron.cfg"):
		var old_cfg: ConfigFile = ConfigFile.new()
		if old_cfg.load("user://truco_sin_patron.cfg") == OK:
			for k in ["relay_url", "api_key", "char_id", "player_id"]:
				if old_cfg.has_section_key("online", k):
					cfg.set_value("online", k, old_cfg.get_value("online", k))
			cfg.save(SAVE_PATH)
	if cfg.load(SAVE_PATH) == OK:
		var saved_url: String = _clean(str(cfg.get_value("online", "relay_url", "")))
		var saved_key: String = _clean(str(cfg.get_value("online", "api_key", "")))
		relay_url = saved_url if saved_url != "" else DEFAULT_RELAY_URL
		api_key = saved_key if saved_key != "" else DEFAULT_API_KEY
		selected_char_id = str(cfg.get_value("online", "char_id", "toro"))
		player_id = str(cfg.get_value("online", "player_id", ""))
	else:
		relay_url = DEFAULT_RELAY_URL
		api_key = DEFAULT_API_KEY
	if player_id == "":
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		player_id = "p_%d_%d" % [int(Time.get_unix_time_from_system()), rng.randi_range(100000, 999999)]
		cfg.set_value("online", "player_id", player_id)
		cfg.save(SAVE_PATH)

func save_config(url: String, key: String) -> void:
	relay_url = _clean(url)
	api_key = _clean(key)
	var cfg: ConfigFile = ConfigFile.new()
	cfg.load(SAVE_PATH)
	cfg.set_value("online", "relay_url", relay_url)
	cfg.set_value("online", "api_key", api_key)
	cfg.save(SAVE_PATH)

func save_char_id(cid: String) -> void:
	selected_char_id = cid
	var cfg: ConfigFile = ConfigFile.new()
	cfg.load(SAVE_PATH)
	cfg.set_value("online", "char_id", cid)
	cfg.save(SAVE_PATH)

func save_match_snapshot(snap: Dictionary) -> void:
	var f: FileAccess = FileAccess.open(SNAPSHOT_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(snap))
		f.close()

func load_match_snapshot() -> Dictionary:
	if not FileAccess.file_exists(SNAPSHOT_PATH):
		return {}
	var f: FileAccess = FileAccess.open(SNAPSHOT_PATH, FileAccess.READ)
	if f == null:
		return {}
	var txt: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(txt)
	return parsed if parsed is Dictionary else {}

func clear_match_snapshot() -> void:
	if FileAccess.file_exists(SNAPSHOT_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SNAPSHOT_PATH))

func is_configured() -> bool:
	return relay_url != ""

func generate_room_code() -> String:
	var chars := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
	var out := ""
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for i in range(4):
		out += chars[rng.randi_range(0, chars.length() - 1)]
	return out

func _build_ws_url(code: String) -> String:
	var u: String = _clean(relay_url)
	var k: String = _clean(api_key)
	if u.ends_with("/"):
		u = u.substr(0, u.length() - 1)
	if k != "":
		is_supabase = true
		var ws_base: String = u
		if ws_base.begins_with("https://"):
			ws_base = "wss://" + ws_base.substr(8)
		elif ws_base.begins_with("http://"):
			ws_base = "ws://" + ws_base.substr(7)
		elif not ws_base.begins_with("ws://") and not ws_base.begins_with("wss://"):
			ws_base = "wss://" + ws_base
		return "%s/realtime/v1/websocket?apikey=%s&vsn=1.0.0" % [ws_base, k.uri_encode()]
	else:
		is_supabase = false
		if u.begins_with("https://"):
			u = "wss://" + u.substr(8)
		elif u.begins_with("http://"):
			u = "ws://" + u.substr(7)
		var sep := "&" if u.contains("?") else "?"
		return "%s%sroom=%s" % [u, sep, code.uri_encode()]

func connect_room(code: String, host: bool, send_leave: bool = true) -> bool:
	var new_rc: String = code.strip_edges().to_upper()
	if new_rc != room_code:
		_outbox.clear()
	disconnect_room(send_leave)
	room_code = new_rc
	is_host = host
	if relay_url == "":
		connection_failed.emit("Falta configurar la URL del servidor gratis.")
		return false
	if room_code.length() < 3:
		connection_failed.emit("El código de sala debe tener al menos 3 letras.")
		return false
	var ws_url: String = _build_ws_url(room_code)
	socket = WebSocketPeer.new()
	var err: int = socket.connect_to_url(ws_url)
	if err != OK:
		socket = null
		connection_failed.emit("No se pudo conectar (error %d)." % err)
		return false
	_was_open = false
	connected = false
	joined_channel = false
	_hb_timer = 0.0
	_connect_timer = 0.0
	status_changed.emit("Conectando a sala %s..." % room_code)
	return true

func reconnect_room() -> bool:
	if room_code.length() < 3:
		return false
	return connect_room(room_code, is_host, false)

func disconnect_room(send_leave: bool = true) -> void:
	if socket != null:
		if connected and send_leave:
			send_game({"type": "leave"})
		socket.close(1000, "bye")
		socket = null
	connected = false
	joined_channel = false
	_was_open = false
	_hb_timer = 0.0
	_connect_timer = 0.0

func _next_ref() -> String:
	var r: String = str(_ref_counter)
	_ref_counter += 1
	return r

func clear_outbox() -> void:
	_outbox.clear()

func flush_outbox() -> void:
	if socket == null or socket.get_ready_state() != WebSocketPeer.STATE_OPEN or not joined_channel:
		return
	var pending_list: Array = _outbox.duplicate(true)
	_outbox.clear()
	for item in pending_list:
		if str(item.get("_room", room_code)) == room_code:
			item.erase("_room")
			send_game(item)

func send_game(data: Dictionary) -> void:
	var pkt: Dictionary = data.duplicate(true)
	if not pkt.has("sender") and player_id != "":
		pkt["sender"] = player_id
	var t_name: String = str(pkt.get("type", ""))
	if socket == null or socket.get_ready_state() != WebSocketPeer.STATE_OPEN or not joined_channel:
		if t_name != "leave" and t_name != "req_sync" and t_name != "rejoin" and _outbox.size() < 20:
			pkt["_room"] = room_code
			_outbox.append(pkt)
		return
	var payload_str: String = ""
	if is_supabase:
		var env: Dictionary = {
			"topic": "realtime:truco-%s" % room_code,
			"event": "broadcast",
			"payload": {
				"type": "broadcast",
				"event": "msg",
				"payload": pkt
			},
			"ref": _next_ref()
		}
		payload_str = JSON.stringify(env)
	else:
		payload_str = JSON.stringify(pkt)
	socket.send_text(payload_str)

func _send_phx_join() -> void:
	if socket == null:
		return
	var join_msg: Dictionary = {
		"topic": "realtime:truco-%s" % room_code,
		"event": "phx_join",
		"payload": {
			"config": {
				"broadcast": {
					"self": false,
					"ack": false
				}
			}
		},
		"ref": _next_ref()
	}
	socket.send_text(JSON.stringify(join_msg))

func _send_heartbeat() -> void:
	if socket == null or not is_supabase:
		return
	var hb: Dictionary = {
		"topic": "phoenix",
		"event": "heartbeat",
		"payload": {},
		"ref": _next_ref()
	}
	socket.send_text(JSON.stringify(hb))

func _process(delta: float) -> void:
	if socket == null:
		return
	socket.poll()
	var st: int = socket.get_ready_state()
	if st == WebSocketPeer.STATE_CONNECTING:
		_connect_timer += delta
		if _connect_timer > 12.0:
			disconnect_room()
			connection_failed.emit("Se agotó el tiempo de conexión.")
		return
	if st == WebSocketPeer.STATE_OPEN:
		if not _was_open:
			_was_open = true
			connected = true
			if is_supabase:
				_send_phx_join()
			else:
				joined_channel = true
				flush_outbox()
				room_joined.emit(room_code)
				status_changed.emit("En sala %s" % room_code)
		if is_supabase:
			_hb_timer += delta
			if _hb_timer >= HEARTBEAT_INTERVAL:
				_hb_timer = 0.0
				_send_heartbeat()
		while socket.get_available_packet_count() > 0:
			var raw: String = socket.get_packet().get_string_from_utf8()
			_handle_packet(raw)
	elif st == WebSocketPeer.STATE_CLOSED:
		var was_connected: bool = _was_open
		var ccode: int = socket.get_close_code()
		var creason: String = socket.get_close_reason()
		socket = null
		connected = false
		joined_channel = false
		_was_open = false
		if was_connected:
			connection_failed.emit("Se cortó la conexión (%d %s)." % [ccode, creason])
		else:
			var extra: String = " (%d %s)" % [ccode, creason] if ccode != -1 or creason != "" else ""
			connection_failed.emit("No se pudo abrir la conexión%s. Revisá URL y clave." % extra)

func _handle_packet(raw: String) -> void:
	var parsed: Variant = JSON.parse_string(raw)
	if not (parsed is Dictionary):
		return
	var d: Dictionary = parsed
	if is_supabase:
		var ev: String = str(d.get("event", ""))
		if ev == "phx_reply":
			var pl: Dictionary = d.get("payload", {}) if d.get("payload", {}) is Dictionary else {}
			var st: String = str(pl.get("status", ""))
			var topic: String = str(d.get("topic", ""))
			if topic == "realtime:truco-%s" % room_code and st == "ok" and not joined_channel:
				joined_channel = true
				flush_outbox()
				room_joined.emit(room_code)
				status_changed.emit("En sala %s" % room_code)
			elif topic == "realtime:truco-%s" % room_code and st == "error":
				connection_failed.emit("Supabase rechazó la sala. Revisá la publishable/anon key.")
			return
		elif ev == "broadcast":
			var outer: Variant = d.get("payload", {})
			if outer is Dictionary:
				var inner: Variant = outer.get("payload", {})
				if inner is Dictionary:
					_dispatch_msg(inner)
			return
		return
	else:
		_dispatch_msg(d)

func _dispatch_msg(msg: Dictionary) -> void:
	var t: String = str(msg.get("type", ""))
	if t == "join" or t == "start" or t == "rejoin":
		peer_ready.emit(msg)
	else:
		game_message.emit(msg)
