extends Control

const RIVALS := [
	{
		"id": "pulpero", "chapter": "Capítulo I", "name": "El Pulpero", "title": "Pulpería del Bajo",
		"target": 12, "reward": 5, "scene": "res://assets/scenes/scene_pulpero.jpg",
		"story": "Antes de salir del pueblo pagás el derecho de piso con cartas.",
		"stake": "En juego: Tu salvo-conducto y 5 oros.", "bluff": 0.22, "agg": 0.35
	},
	{
		"id": "payador", "chapter": "Capítulo II", "name": "Payador Maldito", "title": "Cruce de las Ánimas",
		"target": 15, "reward": 7, "scene": "res://assets/scenes/scene_payador.jpg",
		"story": "Canta versos en la sombra para quebrarte la cabeza.",
		"stake": "En juego: La senda hacia el monte.", "bluff": 0.34, "agg": 0.50
	},
	{
		"id": "matrero", "chapter": "Capítulo III", "name": "Gaucho Matrero", "title": "Monte de Espinas",
		"target": 15, "reward": 9, "scene": "res://assets/scenes/scene_matrero.jpg",
		"story": "Ni cura ni comisario le manda. Respeta el cuero duro.",
		"stake": "En juego: El paso a la cueva de Mandinga.", "bluff": 0.45, "agg": 0.68
	},
	{
		"id": "mandinga", "chapter": "Capítulo IV", "name": "Mandinga", "title": "La Salamanca",
		"target": 18, "reward": 12, "scene": "res://assets/scenes/scene_mandinga.jpg",
		"story": "El Diablo se le plantó al Tata y perdió. Ganale para subir.",
		"stake": "En juego: La llave negra del Cielo.", "bluff": 0.42, "agg": 0.78
	},
	{
		"id": "tata", "chapter": "Capítulo V — Final", "name": "El Tata", "title": "Estancia del Cielo Negro",
		"target": 24, "reward": 0, "scene": "res://assets/scenes/scene_tata.jpg",
		"story": "El patrón eterno te espera con su aureola de hierro.",
		"stake": "En juego: Tu libertad definitiva.", "bluff": 0.30, "agg": 0.85
	}
]

var mode := "campaign"
var stage_idx := 0
var gold := 5
var p_score := 0
var r_score := 0
var mano_is_player := true
var turn := "player"
var p_hand := []
var r_hand := []
var p_played := []
var r_played := []
var baza_results := []
var truco_level := 0
var truco_owner := ""
var envido_done := false
var flor_done := false
var envido_stack := []
var envido_accept := 0
var envido_reject := 0
var pending := {}
var hand_over := false
var busy := false

# Nodes
var scene_bg: TextureRect
var flash_rect: ColorRect
var shout_label: Label
var p_score_lbl: Label
var r_score_lbl: Label
var r_name_lbl: Label
var stage_lbl: Label
var dialogue_lbl: Label
var deck_pos := Vector2(88, 620)
var cards_layer: Control
var dock: HBoxContainer
var overlay: Control
var p_card_views: Array = []
var r_card_views: Array = []
var played_views: Array = []
var idle_timer: Timer
var taunt_idx := 0

func _ready() -> void:
	_build_ui()
	idle_timer = Timer.new()
	idle_timer.wait_time = 9.5
	idle_timer.one_shot = false
	idle_timer.timeout.connect(_on_idle_taunt)
	add_child(idle_timer)
	_show_intro()

func _rival() -> Dictionary:
	var base: Dictionary = RIVALS[stage_idx].duplicate()
	if mode == "classic15":
		base["target"] = 15
	elif mode == "classic30":
		base["target"] = 30
	return base

func _build_ui() -> void:
	scene_bg = TextureRect.new()
	scene_bg.set_anchors_preset(PRESET_FULL_RECT)
	scene_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scene_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	scene_bg.texture = load(RIVALS[0]["scene"])
	scene_bg.pivot_offset = Vector2(360, 640)
	add_child(scene_bg)

	# Breathing background loop
	var btw := create_tween().set_loops()
	btw.tween_property(scene_bg, "scale", Vector2(1.03, 1.03), 3.4).set_trans(Tween.TRANS_SINE)
	btw.tween_property(scene_bg, "scale", Vector2(1.0, 1.0), 3.4).set_trans(Tween.TRANS_SINE)

	# Deck visual on left edge of table
	var deck_tex := TextureRect.new()
	deck_tex.texture = load("res://assets/cards/card_back.jpg")
	deck_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	deck_tex.position = Vector2(38, 560)
	deck_tex.size = Vector2(86, 128)
	deck_tex.rotation_degrees = -9.0
	add_child(deck_tex)

	# Cards animation layer
	cards_layer = Control.new()
	cards_layer.set_anchors_preset(PRESET_FULL_RECT)
	cards_layer.mouse_filter = MOUSE_FILTER_PASS
	add_child(cards_layer)

	# Gaucho hand behind bottom-right edge (never blocks 3rd card!)
	var ghand := TextureRect.new()
	ghand.texture = load("res://assets/cards/player_hand.png")
	ghand.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ghand.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ghand.position = Vector2(490, 910)
	ghand.size = Vector2(260, 260)
	ghand.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(ghand)

	# Top Scoreboard
	var top := HBoxContainer.new()
	top.position = Vector2(18, 22)
	top.size = Vector2(684, 72)
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_theme_constant_override("separation", 18)
	add_child(top)

	var p_box := _make_banner("VOS")
	p_score_lbl = p_box.get_meta("val")
	top.add_child(p_box)

	var r_box := _make_banner("EL PULPERO")
	r_name_lbl = r_box.get_meta("title")
	r_score_lbl = r_box.get_meta("val")
	top.add_child(r_box)

	stage_lbl = Label.new()
	stage_lbl.position = Vector2(0, 100)
	stage_lbl.size = Vector2(720, 30)
	stage_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stage_lbl.add_theme_color_override("font_color", Color(0.95, 0.84, 0.62))
	stage_lbl.add_theme_font_size_override("font_size", 18)
	add_child(stage_lbl)

	dialogue_lbl = Label.new()
	dialogue_lbl.position = Vector2(40, 505)
	dialogue_lbl.size = Vector2(640, 48)
	dialogue_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dialogue_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_lbl.add_theme_color_override("font_color", Color(0.97, 0.89, 0.72))
	dialogue_lbl.add_theme_font_size_override("font_size", 20)
	add_child(dialogue_lbl)

	# Dramatic flash & shout
	flash_rect = ColorRect.new()
	flash_rect.set_anchors_preset(PRESET_FULL_RECT)
	flash_rect.color = Color(0.75, 0.12, 0.14, 0.0)
	flash_rect.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(flash_rect)

	shout_label = Label.new()
	shout_label.position = Vector2(0, 420)
	shout_label.size = Vector2(720, 96)
	shout_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	shout_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	shout_label.pivot_offset = Vector2(360, 48)
	shout_label.add_theme_color_override("font_color", Color(0.97, 0.81, 0.45))
	shout_label.add_theme_font_size_override("font_size", 56)
	shout_label.modulate.a = 0.0
	shout_label.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(shout_label)

	# Bottom carved wooden action bar
	dock = HBoxContainer.new()
	dock.position = Vector2(18, 1148)
	dock.size = Vector2(684, 96)
	dock.alignment = BoxContainer.ALIGNMENT_CENTER
	dock.add_theme_constant_override("separation", 10)
	add_child(dock)

	# Overlay container (Intro / Chapter / End)
	overlay = Control.new()
	overlay.set_anchors_preset(PRESET_FULL_RECT)
	add_child(overlay)

func _make_banner(title_txt: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(210, 68)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.91, 0.82, 0.65)
	st.border_color = Color(0.08, 0.04, 0.02)
	st.set_border_width_all(4)
	st.set_corner_radius_all(8)
	p.add_theme_stylebox_override("panel", st)

	var vb := VBoxContainer.new()
	var t := Label.new()
	t.text = title_txt
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_color_override("font_color", Color(0.55, 0.11, 0.12))
	t.add_theme_font_size_override("font_size", 16)
	vb.add_child(t)

	var v := Label.new()
	v.text = "0 / 12"
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_theme_color_override("font_color", Color(0.08, 0.04, 0.02))
	v.add_theme_font_size_override("font_size", 24)
	vb.add_child(v)

	p.add_child(vb)
	p.set_meta("title", t)
	p.set_meta("val", v)
	return p

func _make_btn(label: String, bg: Color, cb: Callable) -> Button:
	var b := Button.new()
	b.text = label
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, 74)
	b.add_theme_font_size_override("font_size", 19)
	b.add_theme_color_override("font_color", Color(0.98, 0.91, 0.76))
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = Color(0.06, 0.03, 0.02)
	st.set_border_width_all(3)
	st.set_corner_radius_all(8)
	b.add_theme_stylebox_override("normal", st)
	b.pressed.connect(cb)
	return b

func _clear_overlay() -> void:
	for c in overlay.get_children():
		c.queue_free()

func _show_intro() -> void:
	overlay.visible = true
	_clear_overlay()
	scene_bg.texture = load(RIVALS[4]["scene"])
	var shade := ColorRect.new()
	shade.set_anchors_preset(PRESET_FULL_RECT)
	shade.color = Color(0.02, 0.01, 0.01, 0.58)
	overlay.add_child(shade)

	var vb := VBoxContainer.new()
	vb.position = Vector2(56, 700)
	vb.size = Vector2(608, 460)
	vb.add_theme_constant_override("separation", 18)
	overlay.add_child(vb)

	var title := Label.new()
	title.text = "TRUCO:\nSIN PATRÓN"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(0.97, 0.81, 0.45))
	title.add_theme_font_size_override("font_size", 52)
	vb.add_child(title)

	var desc := Label.new()
	desc.text = "El cielo es una estancia con cadenas de oro.\nLuchá por tu libertad hasta quebrarlo al Tata."
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_color_override("font_color", Color(0.93, 0.85, 0.70))
	desc.add_theme_font_size_override("font_size", 21)
	vb.add_child(desc)

	var modes := HBoxContainer.new()
	modes.add_theme_constant_override("separation", 10)
	modes.add_child(_make_btn("Campaña", Color(0.55, 0.12, 0.14), func(): mode = "campaign"; _begin_run()))
	modes.add_child(_make_btn("Clásico 15", Color(0.32, 0.19, 0.10), func(): mode = "classic15"; _begin_run()))
	modes.add_child(_make_btn("Clásico 30", Color(0.32, 0.19, 0.10), func(): mode = "classic30"; _begin_run()))
	vb.add_child(modes)

func _begin_run() -> void:
	AudioManager.start_music()
	stage_idx = 0
	gold = 5
	_show_chapter()

func _show_chapter() -> void:
	overlay.visible = true
	_clear_overlay()
	var rv := _rival()
	scene_bg.texture = load(rv["scene"])
	AudioManager.play_voice("%s_intro" % rv["id"])

	var shade := ColorRect.new()
	shade.set_anchors_preset(PRESET_FULL_RECT)
	shade.color = Color(0.02, 0.01, 0.01, 0.56)
	overlay.add_child(shade)

	var vb := VBoxContainer.new()
	vb.position = Vector2(56, 760)
	vb.size = Vector2(608, 380)
	vb.add_theme_constant_override("separation", 14)
	overlay.add_child(vb)

	var ch := Label.new()
	ch.text = "%s — %s" % [rv["chapter"], rv["name"]]
	ch.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ch.add_theme_color_override("font_color", Color(0.97, 0.81, 0.45))
	ch.add_theme_font_size_override("font_size", 32)
	vb.add_child(ch)

	var st := Label.new()
	st.text = "%s\n%s" % [rv["story"], rv["stake"]]
	st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	st.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	st.add_theme_color_override("font_color", Color(0.95, 0.88, 0.74))
	st.add_theme_font_size_override("font_size", 21)
	vb.add_child(st)

	vb.add_child(_make_btn("CORTAR EL MAZO Y JUGAR", Color(0.62, 0.12, 0.14), func():
		AudioManager.stop_voice()
		overlay.visible = false
		_start_battle()
	))

func _start_battle() -> void:
	p_score = 0
	r_score = 0
	mano_is_player = true
	_sync_hud()
	_start_hand()

func _clear_cards() -> void:
	for c in cards_layer.get_children():
		c.queue_free()
	p_card_views.clear()
	r_card_views.clear()
	played_views.clear()

func _start_hand() -> void:
	_clear_cards()
	var deck := TrucoRules.make_deck()
	p_hand = deck.slice(0, 3)
	r_hand = deck.slice(3, 6)
	p_played.clear()
	r_played.clear()
	baza_results.clear()
	truco_level = 0
	truco_owner = ""
	envido_done = false
	flor_done = false
	envido_stack.clear()
	envido_accept = 0
	envido_reject = 0
	pending.clear()
	hand_over = false
	busy = true
	turn = "player" if mano_is_player else "rival"
	_render_dock()

	# ANIMATED DEALING FROM THE DECK ONE BY ONE!
	for i in range(3):
		var delay_p := i * 0.22
		get_tree().create_timer(delay_p).timeout.connect(func(): _deal_player_card(i))
		var delay_r := i * 0.22 + 0.11
		get_tree().create_timer(delay_r).timeout.connect(func(): _deal_rival_card(i))

	get_tree().create_timer(0.92).timeout.connect(func():
		busy = false
		_render_dock()
		if turn == "rival":
			_rival_act()
		else:
			idle_timer.start()
	)

func _deal_player_card(idx: int) -> void:
	var cv := CardView.new()
	cv.setup(p_hand[idx], false)
	cv.hand_index = idx
	cv.position = deck_pos
	cv.rotation_degrees = -18.0
	cv.is_playable = true
	cv.card_pressed.connect(_on_player_card_tapped)
	cards_layer.add_child(cv)
	p_card_views.append(cv)

	AudioManager.play_card_snap()
	var targets := [Vector2(92, 915), Vector2(296, 895), Vector2(500, 915)]
	var rots := [-6.0, 0.0, 6.0]
	var tw := create_tween().set_parallel(true)
	tw.tween_property(cv, "position", targets[idx], 0.34).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(cv, "rotation_degrees", rots[idx], 0.34).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.chain().tween_callback(func(): cv.flip_to(true, 0.22))

func _deal_rival_card(idx: int) -> void:
	var cv := CardView.new()
	cv.setup(r_hand[idx], false)
	cv.position = deck_pos
	cv.scale = Vector2(0.55, 0.55)
	cards_layer.add_child(cv)
	r_card_views.append(cv)

	var targets := [Vector2(252, 412), Vector2(304, 405), Vector2(356, 412)]
	var rots := [-10.0, 0.0, 10.0]
	var tw := create_tween().set_parallel(true)
	tw.tween_property(cv, "position", targets[idx], 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(cv, "rotation_degrees", rots[idx], 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _drama(text: String, voice_key: String) -> void:
	AudioManager.play_voice(voice_key)
	shout_label.text = text
	shout_label.modulate.a = 1.0
	shout_label.scale = Vector2(0.45, 0.45)
	flash_rect.color = Color(0.78, 0.14, 0.16, 0.42)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(shout_label, "scale", Vector2(1.05, 1.05), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(flash_rect, "color:a", 0.0, 0.45)
	tw.tween_property(scene_bg, "scale", Vector2(1.10, 1.10), 0.14)
	tw.chain().tween_property(shout_label, "modulate:a", 0.0, 0.32).set_delay(0.55)

func _sync_hud() -> void:
	var rv := _rival()
	r_name_lbl.text = rv["name"]
	p_score_lbl.text = "%d / %d" % [p_score, rv["target"]]
	r_score_lbl.text = "%d / %d" % [r_score, rv["target"]]
	stage_lbl.text = "%s · %s" % [rv["chapter"], rv["title"]]

func _render_dock() -> void:
	for c in dock.get_children():
		c.queue_free()
	if hand_over:
		dock.add_child(_make_btn("SIGUIENTE MANO", Color(0.46, 0.28, 0.12), _start_hand))
		return
	if not pending.is_empty() and pending["by"] == "rival":
		if pending["type"] == "envido":
			var p_flor_ok := not flor_done and p_played.is_empty() and r_played.is_empty() and TrucoRules.has_flor(p_hand)
			if p_flor_ok:
				dock.add_child(_make_btn("¡FLOR!", Color(0.72, 0.50, 0.12), _player_flor))
			dock.add_child(_make_btn("QUIERO", Color(0.24, 0.45, 0.20), func(): _resolve_envido(true)))
			dock.add_child(_make_btn("NO QUIERO", Color(0.26, 0.19, 0.16), func(): _resolve_envido(false)))
			return
		var nxt := int(pending["level"]) + 1
		dock.add_child(_make_btn("QUIERO", Color(0.24, 0.45, 0.20), func(): _resolve_truco(true)))
		if nxt <= 3:
			var nm := "RETRUCO" if nxt == 2 else "VALE 4"
			dock.add_child(_make_btn(nm, Color(0.62, 0.12, 0.14), func(): _player_truco(nxt)))
		dock.add_child(_make_btn("NO QUIERO", Color(0.26, 0.19, 0.16), func(): _resolve_truco(false)))
		return

	var my_turn := not busy and pending.is_empty() and turn == "player"
	if not my_turn:
		return
	var p_flor := not flor_done and not envido_done and p_played.is_empty() and r_played.is_empty() and TrucoRules.has_flor(p_hand)
	var can_env := not envido_done and not flor_done and not TrucoRules.has_flor(p_hand) and truco_level == 0 and p_played.is_empty()
	var can_tru := truco_level < 3 and (truco_owner == "" or truco_owner == "player")
	if p_flor:
		dock.add_child(_make_btn("¡FLOR!", Color(0.72, 0.50, 0.12), _player_flor))
	if can_env:
		dock.add_child(_make_btn("ENVIDO", Color(0.38, 0.22, 0.11), func(): _player_envido("ENVIDO")))
		dock.add_child(_make_btn("REAL", Color(0.38, 0.22, 0.11), func(): _player_envido("REAL")))
		dock.add_child(_make_btn("FALTA", Color(0.38, 0.22, 0.11), func(): _player_envido("FALTA")))
	if can_tru:
		var lbl := "TRUCO" if truco_level == 0 else ("RETRUCO" if truco_level == 1 else "VALE 4")
		dock.add_child(_make_btn(lbl, Color(0.62, 0.12, 0.14), func(): _player_truco(truco_level + 1)))
	dock.add_child(_make_btn("AL MAZO", Color(0.24, 0.18, 0.15), func():
		AudioManager.play_voice("voz_mazo")
		_finish_hand("rival", max(1, truco_level + 1))
	))

func _on_player_card_tapped(cv: CardView) -> void:
	if hand_over or busy or not pending.is_empty() or turn != "player":
		return
	idle_timer.stop()
	cv.is_playable = false
	var idx := p_card_views.find(cv)
	if idx == -1:
		return
	p_card_views.remove_at(idx)
	var data := cv.card_data
	p_hand.erase(data)
	p_played.append(data)
	played_views.append(cv)
	AudioManager.play_card_snap()

	var slot_x := 180.0 + (p_played.size() - 1) * 118.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(cv, "position", Vector2(slot_x, 700), 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(cv, "scale", Vector2(0.76, 0.76), 0.28)
	tw.tween_property(cv, "rotation_degrees", randf_range(-5.0, 5.0), 0.28)
	tw.chain().tween_callback(func(): _after_play("player"))

func _rival_play_card() -> void:
	if r_hand.is_empty() or r_card_views.is_empty():
		return
	var cv: CardView = r_card_views.pop_back()
	var data: Dictionary = r_hand.pop_back()
	cv.card_data = data
	r_played.append(data)
	played_views.append(cv)
	AudioManager.play_card_snap()

	var slot_x := 180.0 + (r_played.size() - 1) * 118.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(cv, "position", Vector2(slot_x, 575), 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(cv, "scale", Vector2(0.74, 0.74), 0.30)
	tw.tween_property(cv, "rotation_degrees", randf_range(-6.0, 6.0), 0.30)
	cv.flip_to(true, 0.22)
	tw.chain().tween_callback(func(): _after_play("rival"))

func _after_play(who: String) -> void:
	if p_played.size() == r_played.size():
		var pp := TrucoRules.truco_power(p_played.back())
		var rp := TrucoRules.truco_power(r_played.back())
		var res := "player" if pp > rp else ("rival" if rp > pp else "tie")
		baza_results.append(res)
		var winner := _check_hand_winner()
		if winner != "":
			busy = true
			_render_dock()
			get_tree().create_timer(0.65).timeout.connect(func(): _finish_hand(winner, max(1, truco_level + 1)))
			return
		turn = ("player" if mano_is_player else "rival") if res == "tie" else res
	else:
		turn = "rival" if who == "player" else "player"
	_render_dock()
	if not hand_over and turn == "rival":
		busy = true
		get_tree().create_timer(0.68).timeout.connect(func():
			busy = false
			_rival_act()
		)
	elif not hand_over:
		idle_timer.start()

func _check_hand_winner() -> String:
	if baza_results.size() < 2:
		return ""
	var pw := baza_results.count("player")
	var rw := baza_results.count("rival")
	if pw == 2: return "player"
	if rw == 2: return "rival"
	if baza_results.size() == 2:
		if baza_results[0] == "tie" and baza_results[1] != "tie": return baza_results[1]
		if baza_results[1] == "tie" and baza_results[0] != "tie": return baza_results[0]
		return ""
	if baza_results[2] != "tie": return baza_results[2]
	if baza_results[0] != "tie": return baza_results[0]
	return "player" if mano_is_player else "rival"

func _player_flor() -> void:
	idle_timer.stop()
	pending.clear()
	flor_done = true
	envido_done = true
	_drama("¡FLOR!", "voz_flor")
	dialogue_lbl.text = "¡Y una Flor en el ojal! (+3)"
	_add_points("player", 3)
	_render_dock()

func _player_envido(call: String) -> void:
	idle_timer.stop()
	envido_stack.append(call)
	envido_reject = max(1, envido_accept)
	if call == "FALTA":
		envido_accept = max(1, int(_rival()["target"]) - max(p_score, r_score))
		_drama("¡FALTA ENVIDO!", "voz_falta")
	elif call == "REAL":
		envido_accept += 3
		_drama("¡REAL ENVIDO!", "voz_real")
	else:
		envido_accept += 2
		_drama("¡ENVIDO!", "p_envido")
	pending = {"type": "envido", "by": "player"}
	busy = true
	_render_dock()
	get_tree().create_timer(1.25).timeout.connect(func():
		if not flor_done and p_played.is_empty() and r_played.is_empty() and TrucoRules.has_flor(r_hand):
			pending.clear()
			busy = false
			envido_done = true
			flor_done = true
			_drama("¡FLOR!", "voz_flor")
			_add_points("rival", 3)
			_render_dock()
			return
		var re := TrucoRules.calc_envido(r_hand)
		var ok := re >= 26 or randf() < 0.35
		if ok:
			_drama("¡QUIERO!", "voz_quiero")
			_resolve_envido(true)
		else:
			_drama("NO QUIERO", "voz_noquiero")
			_resolve_envido(false)
	)

func _resolve_envido(accepted: bool) -> void:
	var caller: String = pending.get("by", "player")
	pending.clear()
	envido_done = true
	busy = false
	if not accepted:
		_add_points(caller, max(1, envido_reject))
	else:
		var pe := TrucoRules.calc_envido(p_hand)
		var re := TrucoRules.calc_envido(r_hand)
		var w := "player" if pe > re else ("rival" if re > pe else ("player" if mano_is_player else "rival"))
		dialogue_lbl.text = "Tanto: Vos %d — %s %d" % [pe, _rival()["name"], re]
		_add_points(w, envido_accept)
	_render_dock()

func _player_truco(lvl: int) -> void:
	idle_timer.stop()
	var nm := "¡TRUCO!" if lvl == 1 else ("¡RETRUCO!" if lvl == 2 else "¡VALE CUATRO!")
	var vk := "p_truco" if lvl == 1 else ("voz_retruco" if lvl == 2 else "voz_vale4")
	_drama(nm, vk)
	pending = {"type": "truco", "by": "player", "level": lvl}
	busy = true
	_render_dock()
	get_tree().create_timer(1.15).timeout.connect(func():
		var accept := randf() < 0.72
		if accept:
			truco_level = lvl
			truco_owner = "rival"
			pending.clear()
			busy = false
			_drama("¡QUIERO!", "voz_quiero")
			_render_dock()
			if turn == "rival":
				_rival_act()
		else:
			pending.clear()
			busy = false
			_drama("NO QUIERO", "voz_noquiero")
			_finish_hand("player", max(1, lvl))
	)

func _resolve_truco(accept: bool) -> void:
	var lvl := int(pending.get("level", 1))
	pending.clear()
	if not accept:
		_drama("NO QUIERO", "p_noquiero")
		_finish_hand("rival", max(1, lvl))
		return
	truco_level = lvl
	truco_owner = "player"
	_drama("¡QUIERO!", "p_quiero")
	_render_dock()
	if turn == "rival":
		_rival_act()

func _rival_act() -> void:
	if hand_over or busy or not pending.is_empty() or turn != "rival":
		return
	if not flor_done and not envido_done and p_played.is_empty() and r_played.is_empty() and TrucoRules.has_flor(r_hand):
		flor_done = true
		envido_done = true
		_drama("¡FLOR!", "voz_flor")
		_add_points("rival", 3)
		if hand_over:
			return
	if not envido_done and truco_level == 0 and p_played.is_empty() and r_played.is_empty():
		var re := TrucoRules.calc_envido(r_hand)
		if re >= 28 and randf() < 0.6:
			envido_accept = 2
			envido_reject = 1
			pending = {"type": "envido", "by": "rival"}
			_drama("¡ENVIDO!", "voz_envido")
			_render_dock()
			return
	if truco_level < 3 and (truco_owner == "" or truco_owner == "rival") and randf() < 0.25:
		var nxt := truco_level + 1
		pending = {"type": "truco", "by": "rival", "level": nxt}
		_drama("¡TRUCO!" if nxt == 1 else "¡RETRUCO!", "voz_truco" if nxt == 1 else "voz_retruco")
		_render_dock()
		return
	_rival_play_card()

func _add_points(who: String, pts: int) -> void:
	if who == "player": p_score += pts
	else: r_score += pts
	_sync_hud()
	var tgt: int = _rival()["target"]
	if p_score >= tgt or r_score >= tgt:
		hand_over = true
		idle_timer.stop()
		var won := p_score >= tgt
		get_tree().create_timer(1.0).timeout.connect(func(): _end_battle(won))

func _finish_hand(winner: String, pts: int) -> void:
	if hand_over:
		return
	hand_over = true
	idle_timer.stop()
	mano_is_player = not mano_is_player
	_add_points(winner, pts)
	_render_dock()

func _end_battle(won: bool) -> void:
	overlay.visible = true
	_clear_overlay()
	var shade := ColorRect.new()
	shade.set_anchors_preset(PRESET_FULL_RECT)
	shade.color = Color(0.02, 0.01, 0.01, 0.72)
	overlay.add_child(shade)

	var vb := VBoxContainer.new()
	vb.position = Vector2(64, 780)
	vb.size = Vector2(592, 340)
	vb.add_theme_constant_override("separation", 18)
	overlay.add_child(vb)

	var t := Label.new()
	t.text = "VICTORIA" if won else "DERROTADO"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_color_override("font_color", Color(0.97, 0.81, 0.45))
	t.add_theme_font_size_override("font_size", 46)
	vb.add_child(t)

	if won and mode == "campaign" and stage_idx < RIVALS.size() - 1:
		vb.add_child(_make_btn("SIGUIENTE BATALLA →", Color(0.55, 0.12, 0.14), func():
			stage_idx += 1
			_show_chapter()
		))
	else:
		vb.add_child(_make_btn("VOLVER A LA NOCHE", Color(0.55, 0.12, 0.14), _show_intro))

func _on_idle_taunt() -> void:
	if hand_over or busy or turn != "player":
		return
	var k := "voz_apura1" if taunt_idx % 2 == 0 else "voz_apura2"
	taunt_idx += 1
	dialogue_lbl.text = "¿Y? ¿Te dormiste o te dio miedo?" if k == "voz_apura1" else "Dale, forastero, que se enfría la noche."
	AudioManager.play_voice(k)
