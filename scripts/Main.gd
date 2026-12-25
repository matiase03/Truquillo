extends Control

const RIVALS := [
	{
		"id": "pulpero", "chapter": "Capítulo I", "name": "El Pulpero", "title": "Pulpería del Bajo",
		"target": 12, "reward": 5, "scene": "res://assets/scenes/scene_pulpero.jpg",
		"bust": "res://assets/layers/rival_pulpero.png", "bg": "res://assets/layers/bg_pulperia.jpg",
		"story": "Antes de salir del pueblo pagás el derecho de piso con cartas.",
		"stake": "En juego: Tu salvo-conducto y 5 oros.", "bluff": 0.22, "agg": 0.35
	},
	{
		"id": "payador", "chapter": "Capítulo II", "name": "Payador Maldito", "title": "Cruce de las Ánimas",
		"target": 15, "reward": 7, "scene": "res://assets/scenes/scene_payador.jpg",
		"bust": "", "bg": "",
		"story": "Canta versos en la sombra para quebrarte la cabeza.",
		"stake": "En juego: La senda hacia el monte.", "bluff": 0.34, "agg": 0.50
	},
	{
		"id": "matrero", "chapter": "Capítulo III", "name": "Gaucho Matrero", "title": "Monte de Espinas",
		"target": 15, "reward": 9, "scene": "res://assets/scenes/scene_matrero.jpg",
		"bust": "", "bg": "",
		"story": "Ni cura ni comisario le manda. Respeta el cuero duro.",
		"stake": "En juego: El paso a la cueva de Mandinga.", "bluff": 0.45, "agg": 0.68
	},
	{
		"id": "mandinga", "chapter": "Capítulo IV", "name": "Mandinga", "title": "La Salamanca",
		"target": 18, "reward": 12, "scene": "res://assets/scenes/scene_mandinga.jpg",
		"bust": "", "bg": "",
		"story": "El Diablo se le plantó al Tata y perdió. Ganale para subir.",
		"stake": "En juego: La llave negra del Cielo.", "bluff": 0.42, "agg": 0.78
	},
	{
		"id": "tata", "chapter": "Capítulo V — Final", "name": "El Tata", "title": "Estancia del Cielo Negro",
		"target": 24, "reward": 0, "scene": "res://assets/scenes/scene_tata.jpg",
		"bust": "", "bg": "",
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

# Layout coordinates computed dynamically for ANY phone aspect ratio (incl. Moto G72 20:9!)
var vw := 720.0
var vh := 1280.0
var table_top := 560.0
var deck_pos := Vector2(36, 620)

# Layered Scene Nodes
var stage_root: Control
var bg_tex: TextureRect
var candle_glow: ColorRect
var embers_layer: Control
var rival_root: Control
var rival_sprite: TextureRect
var rival_cards_layer: Control
var table_group: Control
var table_sprite: TextureRect
var deck_node: Control
var cards_layer: Control
var rival_hand_slam: TextureRect
var player_hand_fg: TextureRect
var player_cards_layer: Control

# HUD Nodes
var hud_layer: Control
var flash_rect: ColorRect
var shout_label: Label
var sena_label: Label
var p_score_lbl: Label
var r_score_lbl: Label
var r_name_lbl: Label
var stage_lbl: Label
var dialogue_panel: PanelContainer
var dialogue_lbl: Label
var dock: VBoxContainer
var overlay: Control

var p_card_views: Array = []
var r_card_views: Array = []
var played_views: Array = []
var idle_timer: Timer
var sena_timer: Timer
var taunt_idx := 0
var breath_tw: Tween
var anim_t := 0.0
var rival_base_pos := Vector2.ZERO
var rival_base_scale := Vector2.ONE
var hand_base_pos := Vector2.ZERO
var rival_hand_rest := Vector2.ZERO

func _ready() -> void:
	_compute_layout()
	_build_ui()
	_spawn_embers()
	idle_timer = Timer.new()
	idle_timer.wait_time = 9.0
	idle_timer.one_shot = false
	idle_timer.timeout.connect(_on_idle_taunt)
	add_child(idle_timer)

	sena_timer = Timer.new()
	sena_timer.wait_time = 6.2
	sena_timer.one_shot = false
	sena_timer.timeout.connect(_on_rival_sena_tick)
	add_child(sena_timer)

	get_viewport().size_changed.connect(_on_viewport_resized)
	_show_intro()

func _compute_layout() -> void:
	var vs := get_viewport_rect().size
	vw = max(720.0, vs.x)
	vh = max(1280.0, vs.y)
	table_top = vh * 0.455
	deck_pos = Vector2(26.0, table_top + 62.0)

func _on_viewport_resized() -> void:
	_compute_layout()
	_apply_layout()

func _rival() -> Dictionary:
	var base: Dictionary = RIVALS[stage_idx].duplicate()
	if mode == "classic15":
		base["target"] = 15
	elif mode == "classic30":
		base["target"] = 30
	return base

func _process(delta: float) -> void:
	anim_t += delta
	# Living idle breathing & slight menacing sway for the rival behind the table
	if rival_sprite != null and not busy and not overlay.visible:
		var bob_y := sin(anim_t * 1.9) * 5.0
		var sway_x := sin(anim_t * 0.95) * 4.0
		rival_sprite.position = rival_base_pos + Vector2(sway_x, bob_y)
		rival_sprite.rotation_degrees = sin(anim_t * 0.85) * 0.9
		if rival_cards_layer != null:
			rival_cards_layer.position = Vector2(sway_x * 1.4, bob_y * 1.3 + sin(anim_t * 2.5) * 2.0)

	# Candlelight warm flicker
	if candle_glow != null:
		var f := 0.10 + 0.04 * sin(anim_t * 7.3) + 0.025 * sin(anim_t * 17.1)
		candle_glow.color.a = clamp(f, 0.06, 0.18)

	# Subtle floating drift for player hand
	if player_hand_fg != null and not overlay.visible:
		player_hand_fg.position = hand_base_pos + Vector2(sin(anim_t * 1.3) * 2.5, sin(anim_t * 2.1) * 4.0)

func _build_ui() -> void:
	stage_root = Control.new()
	stage_root.set_anchors_preset(PRESET_FULL_RECT)
	add_child(stage_root)

	# Layer 0: Dark tavern wall background (NO table baked in for Pulpero!)
	bg_tex = TextureRect.new()
	bg_tex.set_anchors_preset(PRESET_FULL_RECT)
	bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	stage_root.add_child(bg_tex)

	# Layer 0b: Warm candlelight glow pulse behind rival
	candle_glow = ColorRect.new()
	candle_glow.set_anchors_preset(PRESET_FULL_RECT)
	candle_glow.color = Color(0.95, 0.48, 0.12, 0.10)
	candle_glow.mouse_filter = MOUSE_FILTER_IGNORE
	stage_root.add_child(candle_glow)

	# Layer 1: Floating embers / ash particles
	embers_layer = Control.new()
	embers_layer.set_anchors_preset(PRESET_FULL_RECT)
	embers_layer.mouse_filter = MOUSE_FILTER_IGNORE
	stage_root.add_child(embers_layer)

	# Layer 2: Living Rival standing/sitting BEHIND the wooden table!
	rival_root = Control.new()
	rival_root.set_anchors_preset(PRESET_FULL_RECT)
	rival_root.mouse_filter = MOUSE_FILTER_IGNORE
	stage_root.add_child(rival_root)

	rival_sprite = TextureRect.new()
	rival_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rival_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rival_sprite.mouse_filter = MOUSE_FILTER_IGNORE
	rival_root.add_child(rival_sprite)

	# Layer 3: Rival's 3 fanned cards held AT CHEST HEIGHT (never over his face!)
	rival_cards_layer = Control.new()
	rival_cards_layer.set_anchors_preset(PRESET_FULL_RECT)
	rival_cards_layer.mouse_filter = MOUSE_FILTER_IGNORE
	stage_root.add_child(rival_cards_layer)

	# Layer 4: Foreground wooden table (separate physical surface!)
	table_group = Control.new()
	table_group.set_anchors_preset(PRESET_FULL_RECT)
	table_group.mouse_filter = MOUSE_FILTER_IGNORE
	stage_root.add_child(table_group)

	table_sprite = TextureRect.new()
	var full_table := load("res://assets/layers/table_fg.png") as Texture2D
	if full_table != null:
		var atlas := AtlasTexture.new()
		atlas.atlas = full_table
		# Top half of table_fg.png is transparent; crop strictly to the wooden table surface!
		var th := full_table.get_height()
		var tw := full_table.get_width()
		atlas.region = Rect2(0, th * 0.50, tw, th * 0.50)
		table_sprite.texture = atlas
	table_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	table_sprite.stretch_mode = TextureRect.STRETCH_SCALE
	table_sprite.mouse_filter = MOUSE_FILTER_IGNORE
	table_group.add_child(table_sprite)

	# Deck physically resting on the far-left edge of the wooden table
	deck_node = Control.new()
	deck_node.size = Vector2(96, 138)
	deck_node.pivot_offset = Vector2(48, 69)
	deck_node.rotation_degrees = -12.0
	deck_node.mouse_filter = MOUSE_FILTER_IGNORE
	table_group.add_child(deck_node)

	var deck_sh := Panel.new()
	deck_sh.position = Vector2(8, 12)
	deck_sh.size = Vector2(92, 132)
	var dss := StyleBoxFlat.new()
	dss.bg_color = Color(0.02, 0.01, 0.0, 0.72)
	dss.set_corner_radius_all(7)
	deck_sh.add_theme_stylebox_override("panel", dss)
	deck_node.add_child(deck_sh)

	# Thick stack illusion (3 stacked card backs)
	for off in [6.0, 3.0, 0.0]:
		var dk := TextureRect.new()
		dk.texture = load("res://assets/cards/card_back.jpg")
		dk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		dk.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		dk.position = Vector2(off, -off * 1.1)
		dk.size = Vector2(90, 130)
		dk.mouse_filter = MOUSE_FILTER_IGNORE
		deck_node.add_child(dk)

	# Layer 5: Played cards resting on the wooden table
	cards_layer = Control.new()
	cards_layer.set_anchors_preset(PRESET_FULL_RECT)
	cards_layer.mouse_filter = MOUSE_FILTER_PASS
	stage_root.add_child(cards_layer)

	# Layer 6: Rival animated slamming hand
	rival_hand_slam = TextureRect.new()
	rival_hand_slam.texture = load("res://assets/layers/rival_hand_slam.png")
	rival_hand_slam.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rival_hand_slam.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rival_hand_slam.size = Vector2(190, 260)
	rival_hand_slam.pivot_offset = Vector2(95, 40)
	rival_hand_slam.visible = false
	rival_hand_slam.mouse_filter = MOUSE_FILTER_IGNORE
	stage_root.add_child(rival_hand_slam)

	# Layer 7: Player's fanned cards held in bottom-right corner
	player_cards_layer = Control.new()
	player_cards_layer.set_anchors_preset(PRESET_FULL_RECT)
	player_cards_layer.mouse_filter = MOUSE_FILTER_PASS
	stage_root.add_child(player_cards_layer)

	# Anchored gaucho forearm & hand extending off the BOTTOM-RIGHT edge (never floating!)
	player_hand_fg = TextureRect.new()
	player_hand_fg.texture = load("res://assets/layers/player_hand_fg.png")
	player_hand_fg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	player_hand_fg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	player_hand_fg.size = Vector2(360, 385)
	player_hand_fg.modulate = Color(0.95, 0.90, 0.84, 0.96)
	player_hand_fg.mouse_filter = MOUSE_FILTER_IGNORE
	# Behind the fanned cards so palm cradles them naturally!
	stage_root.move_child(player_hand_fg if player_hand_fg.get_parent() == stage_root else player_cards_layer, -1)
	stage_root.add_child(player_hand_fg)
	stage_root.move_child(player_hand_fg, player_cards_layer.get_index())

	# Layer 8: HUD
	hud_layer = Control.new()
	hud_layer.set_anchors_preset(PRESET_FULL_RECT)
	hud_layer.mouse_filter = MOUSE_FILTER_PASS
	add_child(hud_layer)

	# Top Scoreboard with safe status-bar margin
	var top := HBoxContainer.new()
	top.position = Vector2(20, 48)
	top.size = Vector2(vw - 40, 74)
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_theme_constant_override("separation", 18)
	hud_layer.add_child(top)

	var p_box := _make_banner("VOS")
	p_score_lbl = p_box.get_meta("val")
	top.add_child(p_box)

	var r_box := _make_banner("EL PULPERO")
	r_name_lbl = r_box.get_meta("title")
	r_score_lbl = r_box.get_meta("val")
	top.add_child(r_box)

	stage_lbl = Label.new()
	stage_lbl.position = Vector2(0, 128)
	stage_lbl.size = Vector2(vw, 30)
	stage_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stage_lbl.add_theme_color_override("font_color", Color(0.95, 0.84, 0.62))
	stage_lbl.add_theme_font_size_override("font_size", 18)
	hud_layer.add_child(stage_lbl)

	# Subtle floating rival seña badge (e.g., *Levanta las cejas*, *Guiña el ojo*)
	sena_label = Label.new()
	sena_label.size = Vector2(360, 34)
	sena_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sena_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.45))
	sena_label.add_theme_font_size_override("font_size", 19)
	sena_label.modulate.a = 0.0
	sena_label.mouse_filter = MOUSE_FILTER_IGNORE
	hud_layer.add_child(sena_label)

	# Compact dark parchment dialogue ribbon
	dialogue_panel = PanelContainer.new()
	dialogue_panel.visible = false
	var dst := StyleBoxFlat.new()
	dst.bg_color = Color(0.08, 0.04, 0.02, 0.86)
	dst.border_color = Color(0.65, 0.47, 0.22, 0.85)
	dst.set_border_width_all(2)
	dst.set_corner_radius_all(6)
	dst.content_margin_left = 14
	dst.content_margin_right = 14
	dst.content_margin_top = 6
	dst.content_margin_bottom = 6
	dialogue_panel.add_theme_stylebox_override("panel", dst)
	hud_layer.add_child(dialogue_panel)

	dialogue_lbl = Label.new()
	dialogue_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dialogue_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_lbl.add_theme_color_override("font_color", Color(0.97, 0.89, 0.72))
	dialogue_lbl.add_theme_font_size_override("font_size", 18)
	dialogue_panel.add_child(dialogue_lbl)

	# Carved wooden action plaques stacked on BOTTOM-LEFT (Inscryption / ref style!)
	dock = VBoxContainer.new()
	dock.alignment = BoxContainer.ALIGNMENT_END
	dock.add_theme_constant_override("separation", 8)
	hud_layer.add_child(dock)

	# Dramatic flash & shout
	flash_rect = ColorRect.new()
	flash_rect.set_anchors_preset(PRESET_FULL_RECT)
	flash_rect.color = Color(0.75, 0.12, 0.14, 0.0)
	flash_rect.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(flash_rect)

	shout_label = Label.new()
	shout_label.size = Vector2(vw, 104)
	shout_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	shout_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	shout_label.pivot_offset = Vector2(vw * 0.5, 52)
	shout_label.add_theme_color_override("font_color", Color(0.99, 0.82, 0.42))
	shout_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	shout_label.add_theme_constant_override("shadow_offset_y", 5)
	shout_label.add_theme_font_size_override("font_size", 58)
	shout_label.modulate.a = 0.0
	shout_label.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(shout_label)

	# Overlay container (Intro / Chapter / End)
	overlay = Control.new()
	overlay.set_anchors_preset(PRESET_FULL_RECT)
	add_child(overlay)

	_apply_layout()
	_load_rival_art()

func _apply_layout() -> void:
	# Rival bust sits firmly BEHIND the wooden table edge!
	var rv_h := clampf(table_top * 0.82, 420.0, 560.0)
	var rv_w := rv_h * 0.92
	rival_sprite.size = Vector2(rv_w, rv_h)
	rival_sprite.pivot_offset = Vector2(rv_w * 0.5, rv_h * 0.85)
	rival_base_pos = Vector2((vw - rv_w) * 0.5, table_top - rv_h + 72.0)
	rival_sprite.position = rival_base_pos

	# Wooden table fills cleanly from table_top straight down past bottom edge
	table_sprite.position = Vector2(-10, table_top)
	table_sprite.size = Vector2(vw + 20, vh - table_top + 16)

	# Deck sits on far-left of table surface
	deck_node.position = deck_pos

	# Player hand anchored OFF the bottom-right corner edge (no floating stump!)
	hand_base_pos = Vector2(vw - 320.0, vh - 335.0)
	player_hand_fg.position = hand_base_pos

	# Rival slamming hand rest position (hidden just above table top)
	rival_hand_rest = Vector2(vw * 0.5 - 95.0, table_top - 290.0)
	rival_hand_slam.position = rival_hand_rest

	# Carved action stack on bottom-left edge (clear of player cards & table center!)
	dock.position = Vector2(18, vh - 460.0)
	dock.size = Vector2(215, 420.0)

	# Dialogue & seña placement
	sena_label.position = Vector2((vw - 360.0) * 0.5, table_top - 180.0)
	dialogue_panel.position = Vector2(110, table_top - 48.0)
	dialogue_panel.size = Vector2(vw - 220, 44)
	shout_label.position = Vector2(0, table_top - 110.0)
	shout_label.size = Vector2(vw, 104)

func _load_rival_art() -> void:
	var rv := _rival()
	if rv["bust"] != "" and ResourceLoader.exists(rv["bust"]):
		bg_tex.texture = load(rv["bg"])
		rival_sprite.texture = load(rv["bust"])
		rival_sprite.visible = true
	else:
		bg_tex.texture = load(rv["scene"])
		rival_sprite.visible = false

func _spawn_embers() -> void:
	for i in range(18):
		var dot := ColorRect.new()
		var sz := randf_range(2.5, 5.5)
		dot.size = Vector2(sz, sz)
		dot.color = Color(1.0, randf_range(0.55, 0.85), 0.2, randf_range(0.35, 0.85))
		dot.mouse_filter = MOUSE_FILTER_IGNORE
		embers_layer.add_child(dot)
		_loop_ember(dot, true)

func _loop_ember(dot: ColorRect, first: bool) -> void:
	var start_x := randf_range(40.0, vw - 40.0)
	var start_y := randf_range(table_top - 120.0, vh - 60.0) if first else randf_range(table_top - 30.0, table_top + 160.0)
	dot.position = Vector2(start_x, start_y)
	var dur := randf_range(4.2, 8.0)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(dot, "position:y", start_y - randf_range(260.0, 540.0), dur)
	tw.tween_property(dot, "position:x", start_x + randf_range(-65.0, 65.0), dur)
	tw.tween_property(dot, "modulate:a", 0.0, dur)
	tw.chain().tween_callback(func():
		dot.modulate.a = randf_range(0.45, 0.9)
		_loop_ember(dot, false)
	)

func _show_dialogue(txt: String, duration: float = 3.2) -> void:
	dialogue_lbl.text = txt
	dialogue_panel.visible = true
	dialogue_panel.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_property(dialogue_panel, "modulate:a", 0.0, 0.4).set_delay(duration)
	tw.tween_callback(func(): dialogue_panel.visible = false)

func _show_sena(txt: String) -> void:
	sena_label.text = txt
	sena_label.modulate.a = 1.0
	var y0 := table_top - 180.0
	sena_label.position.y = y0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(sena_label, "position:y", y0 - 26.0, 1.3)
	tw.tween_property(sena_label, "modulate:a", 0.0, 0.6).set_delay(0.9)

func _rival_lean_in() -> void:
	if not rival_sprite.visible:
		return
	var tw := create_tween().set_parallel(true)
	tw.tween_property(rival_sprite, "scale", Vector2(1.09, 1.09), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(rival_sprite, "position:y", rival_base_pos.y + 18.0, 0.14)
	tw.chain().tween_interval(0.32)
	tw.chain().tween_property(rival_sprite, "scale", Vector2.ONE, 0.25)

func _rival_recoil() -> void:
	if not rival_sprite.visible:
		return
	var tw := create_tween()
	tw.tween_property(rival_sprite, "position:x", rival_base_pos.x - 16.0, 0.06)
	tw.tween_property(rival_sprite, "position:x", rival_base_pos.x + 14.0, 0.06)
	tw.tween_property(rival_sprite, "position:x", rival_base_pos.x - 8.0, 0.06)
	tw.tween_property(rival_sprite, "position:x", rival_base_pos.x, 0.08)

func _shake_table(strength: float = 6.0) -> void:
	var orig := stage_root.position
	var tw := create_tween()
	tw.tween_property(stage_root, "position", orig + Vector2(strength, strength * 0.7), 0.04)
	tw.tween_property(stage_root, "position", orig + Vector2(-strength * 0.8, -strength * 0.4), 0.04)
	tw.tween_property(stage_root, "position", orig, 0.06)

func _hand_kick() -> void:
	var tw := create_tween()
	tw.tween_property(player_hand_fg, "position", hand_base_pos + Vector2(-24, -36), 0.10).set_ease(Tween.EASE_OUT)
	tw.tween_property(player_hand_fg, "position", hand_base_pos, 0.18).set_ease(Tween.EASE_IN_OUT)

func _make_banner(title_txt: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(228, 70)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.89, 0.78, 0.59)
	st.border_color = Color(0.08, 0.04, 0.02)
	st.set_border_width_all(4)
	st.set_corner_radius_all(7)
	st.shadow_color = Color(0, 0, 0, 0.7)
	st.shadow_size = 6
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
	v.add_theme_font_size_override("font_size", 25)
	vb.add_child(v)

	p.add_child(vb)
	p.set_meta("title", t)
	p.set_meta("val", v)
	return p

func _make_wood_btn(label: String, tint: Color, cb: Callable) -> Button:
	var b := Button.new()
	b.text = label
	b.custom_minimum_size = Vector2(210, 62)
	b.add_theme_font_size_override("font_size", 18)
	b.add_theme_color_override("font_color", Color(0.98, 0.89, 0.69))
	var st := StyleBoxFlat.new()
	st.bg_color = tint
	st.border_color = Color(0.76, 0.58, 0.28, 0.88)
	st.set_border_width_all(3)
	st.set_corner_radius_all(6)
	st.shadow_color = Color(0, 0, 0, 0.78)
	st.shadow_size = 6
	b.add_theme_stylebox_override("normal", st)

	var hov := st.duplicate()
	hov.bg_color = tint.lightened(0.14)
	b.add_theme_stylebox_override("hover", hov)
	b.add_theme_stylebox_override("pressed", hov)
	b.pressed.connect(cb)
	return b

func _make_btn(label: String, bg: Color, cb: Callable) -> Button:
	var b := Button.new()
	b.text = label
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, 68)
	b.add_theme_font_size_override("font_size", 19)
	b.add_theme_color_override("font_color", Color(0.98, 0.90, 0.74))
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = Color(0.76, 0.58, 0.28, 0.9)
	st.set_border_width_all(3)
	st.set_corner_radius_all(7)
	b.add_theme_stylebox_override("normal", st)
	b.pressed.connect(cb)
	return b

func _clear_overlay() -> void:
	for c in overlay.get_children():
		c.queue_free()

func _show_intro() -> void:
	overlay.visible = true
	sena_timer.stop()
	idle_timer.stop()
	_clear_overlay()
	_load_rival_art()
	var shade := ColorRect.new()
	shade.set_anchors_preset(PRESET_FULL_RECT)
	shade.color = Color(0.02, 0.01, 0.01, 0.62)
	overlay.add_child(shade)

	var vb := VBoxContainer.new()
	vb.position = Vector2(56, vh * 0.52)
	vb.size = Vector2(vw - 112, 460)
	vb.add_theme_constant_override("separation", 18)
	overlay.add_child(vb)

	var title := Label.new()
	title.text = "TRUCO:\nSIN PATRÓN"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(0.97, 0.81, 0.45))
	title.add_theme_font_size_override("font_size", 54)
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
	modes.add_child(_make_btn("Clásico 15", Color(0.30, 0.18, 0.09), func(): mode = "classic15"; _begin_run()))
	modes.add_child(_make_btn("Clásico 30", Color(0.30, 0.18, 0.09), func(): mode = "classic30"; _begin_run()))
	vb.add_child(modes)

func _begin_run() -> void:
	AudioManager.start_music()
	stage_idx = 0
	gold = 5
	_show_chapter()

func _show_chapter() -> void:
	overlay.visible = true
	_clear_overlay()
	_load_rival_art()
	var rv := _rival()
	AudioManager.play_voice("%s_intro" % rv["id"])

	var shade := ColorRect.new()
	shade.set_anchors_preset(PRESET_FULL_RECT)
	shade.color = Color(0.02, 0.01, 0.01, 0.58)
	overlay.add_child(shade)

	var vb := VBoxContainer.new()
	vb.position = Vector2(56, vh * 0.56)
	vb.size = Vector2(vw - 112, 380)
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
	sena_timer.start()
	_start_hand()

func _clear_cards() -> void:
	for c in cards_layer.get_children():
		c.queue_free()
	for c in player_cards_layer.get_children():
		c.queue_free()
	for c in rival_cards_layer.get_children():
		c.queue_free()
	p_card_views.clear()
	r_card_views.clear()
	played_views.clear()

func _player_fan_layout(count: int) -> Array:
	# Tightly fanned inside the player's anchored bottom-right hand!
	if count == 3:
		return [
			[Vector2(vw - 412.0, vh - 332.0), -14.0],
			[Vector2(vw - 322.0, vh - 348.0), -3.0],
			[Vector2(vw - 232.0, vh - 328.0), 10.0],
		]
	elif count == 2:
		return [
			[Vector2(vw - 365.0, vh - 340.0), -9.0],
			[Vector2(vw - 268.0, vh - 336.0), 6.0],
		]
	else:
		return [
			[Vector2(vw - 315.0, vh - 342.0), -2.0],
		]

func _relayout_player_hand() -> void:
	var lay := _player_fan_layout(p_card_views.size())
	for i in range(p_card_views.size()):
		var cv: CardView = p_card_views[i]
		var tw := create_tween().set_parallel(true)
		tw.tween_property(cv, "position", lay[i][0], 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(cv, "rotation_degrees", lay[i][1], 0.22)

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

	for i in range(3):
		var dp := i * 0.20
		get_tree().create_timer(dp).timeout.connect(func(): _deal_player_card(i))
		var dr := i * 0.20 + 0.10
		get_tree().create_timer(dr).timeout.connect(func(): _deal_rival_card(i))

	get_tree().create_timer(0.88).timeout.connect(func():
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
	cv.set_table_shadow(false)
	cv.hand_index = idx
	cv.position = deck_pos
	cv.scale = Vector2(0.75, 0.75)
	cv.rotation_degrees = -18.0
	cv.is_playable = true
	cv.card_pressed.connect(_on_player_card_tapped)
	player_cards_layer.add_child(cv)
	p_card_views.append(cv)

	AudioManager.play_card_snap()
	var lay := _player_fan_layout(3)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(cv, "position", lay[idx][0], 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(cv, "scale", Vector2(0.96, 0.96), 0.32)
	tw.tween_property(cv, "rotation_degrees", lay[idx][1], 0.32)
	tw.chain().tween_callback(func(): cv.flip_to(true, 0.20))

func _deal_rival_card(idx: int) -> void:
	var cv := CardView.new()
	cv.setup(r_hand[idx], false)
	cv.set_table_shadow(false)
	cv.position = deck_pos
	cv.scale = Vector2(0.46, 0.46)
	rival_cards_layer.add_child(cv)
	r_card_views.append(cv)

	# Small fanned cards held RIGHT AT THE RIVAL'S CHEST / HANDS above the wooden table!
	var targets := [
		Vector2(vw * 0.5 - 102.0, table_top - 156.0),
		Vector2(vw * 0.5 - 66.0,  table_top - 166.0),
		Vector2(vw * 0.5 - 30.0,  table_top - 156.0),
	]
	var rots := [-14.0, 0.0, 14.0]
	var tw := create_tween().set_parallel(true)
	tw.tween_property(cv, "position", targets[idx], 0.30).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(cv, "rotation_degrees", rots[idx], 0.30)

func _drama(text: String, voice_key: String) -> void:
	AudioManager.play_voice(voice_key)
	if not voice_key.begins_with("p_"):
		_rival_lean_in()
	shout_label.text = text
	shout_label.modulate.a = 1.0
	shout_label.scale = Vector2(0.45, 0.45)
	flash_rect.color = Color(0.78, 0.14, 0.16, 0.38)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(shout_label, "scale", Vector2(1.06, 1.06), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(flash_rect, "color:a", 0.0, 0.42)
	tw.chain().tween_property(shout_label, "modulate:a", 0.0, 0.30).set_delay(0.55)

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
		dock.add_child(_make_wood_btn("SIGUIENTE MANO", Color(0.46, 0.27, 0.11, 0.96), _start_hand))
		return
	if not pending.is_empty() and pending["by"] == "rival":
		if pending["type"] == "envido":
			var p_flor_ok := not flor_done and p_played.is_empty() and r_played.is_empty() and TrucoRules.has_flor(p_hand)
			if p_flor_ok:
				dock.add_child(_make_wood_btn("¡FLOR!", Color(0.66, 0.45, 0.10, 0.96), _player_flor))
			dock.add_child(_make_wood_btn("QUIERO", Color(0.20, 0.42, 0.17, 0.96), func(): _resolve_envido(true)))
			dock.add_child(_make_wood_btn("NO QUIERO", Color(0.26, 0.16, 0.13, 0.96), func(): _resolve_envido(false)))
			return
		var nxt := int(pending["level"]) + 1
		dock.add_child(_make_wood_btn("QUIERO", Color(0.20, 0.42, 0.17, 0.96), func(): _resolve_truco(true)))
		if nxt <= 3:
			var nm := "RETRUCO" if nxt == 2 else "VALE 4"
			dock.add_child(_make_wood_btn(nm, Color(0.58, 0.12, 0.13, 0.96), func(): _player_truco(nxt)))
		dock.add_child(_make_wood_btn("NO QUIERO", Color(0.26, 0.16, 0.13, 0.96), func(): _resolve_truco(false)))
		return

	var my_turn := not busy and pending.is_empty() and turn == "player"
	if not my_turn:
		return
	var p_flor := not flor_done and not envido_done and p_played.is_empty() and r_played.is_empty() and TrucoRules.has_flor(p_hand)
	var can_env := not envido_done and not flor_done and not TrucoRules.has_flor(p_hand) and truco_level == 0 and p_played.is_empty()
	var can_tru := truco_level < 3 and (truco_owner == "" or truco_owner == "player")
	if p_flor:
		dock.add_child(_make_wood_btn("¡FLOR!", Color(0.66, 0.45, 0.10, 0.96), _player_flor))
	if can_env:
		dock.add_child(_make_wood_btn("FALTA ENVIDO", Color(0.32, 0.18, 0.09, 0.96), func(): _player_envido("FALTA")))
		dock.add_child(_make_wood_btn("REAL ENVIDO", Color(0.32, 0.18, 0.09, 0.96), func(): _player_envido("REAL")))
		dock.add_child(_make_wood_btn("ENVIDO", Color(0.32, 0.18, 0.09, 0.96), func(): _player_envido("ENVIDO")))
	if can_tru:
		var lbl := "TRUCO" if truco_level == 0 else ("RETRUCO" if truco_level == 1 else "VALE 4")
		dock.add_child(_make_wood_btn(lbl, Color(0.58, 0.12, 0.13, 0.96), func(): _player_truco(truco_level + 1)))
	dock.add_child(_make_wood_btn("AL MAZO", Color(0.22, 0.15, 0.12, 0.96), func():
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

	# Move card from hand layer onto wooden table layer so it lays flat with drop shadow!
	var gp := cv.global_position
	player_cards_layer.remove_child(cv)
	cards_layer.add_child(cv)
	cv.global_position = gp
	cv.set_table_shadow(true)

	_hand_kick()
	AudioManager.play_card_snap()
	_relayout_player_hand()

	# Land squarely on the lower center row of the wooden planks!
	var slot_x := 200.0 + (p_played.size() - 1) * 112.0
	var slot_y := table_top + 172.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(cv, "position", Vector2(slot_x, slot_y), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(cv, "scale", Vector2(0.74, 0.74), 0.25)
	tw.tween_property(cv, "rotation_degrees", randf_range(-5.5, 5.5), 0.25)
	tw.chain().tween_callback(func():
		_shake_table(4.5)
		_after_play("player")
	)

func _rival_play_card() -> void:
	if r_hand.is_empty() or r_card_views.is_empty():
		return
	var cv: CardView = r_card_views.pop_back()
	var data: Dictionary = r_hand.pop_back()
	cv.card_data = data
	r_played.append(data)
	played_views.append(cv)

	# Move card from rival's chest fan onto the table layer!
	var gp := cv.global_position
	rival_cards_layer.remove_child(cv)
	cards_layer.add_child(cv)
	cv.global_position = gp
	cv.set_table_shadow(true)

	var slot_x := 200.0 + (r_played.size() - 1) * 112.0
	var slot_y := table_top + 38.0

	# Rival's arm reaches down and SLAMS the card onto the wooden table!
	rival_hand_slam.visible = true
	rival_hand_slam.position = Vector2(slot_x - 32.0, table_top - 250.0)
	var htw := create_tween()
	htw.tween_property(rival_hand_slam, "position", Vector2(slot_x - 32.0, slot_y - 90.0), 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	htw.tween_interval(0.10)
	htw.tween_property(rival_hand_slam, "position", Vector2(slot_x - 32.0, table_top - 270.0), 0.22).set_ease(Tween.EASE_OUT)
	htw.tween_callback(func(): rival_hand_slam.visible = false)

	AudioManager.play_card_snap()
	var tw := create_tween().set_parallel(true)
	tw.tween_property(cv, "position", Vector2(slot_x, slot_y), 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_property(cv, "scale", Vector2(0.70, 0.70), 0.24)
	tw.tween_property(cv, "rotation_degrees", randf_range(-6.0, 6.0), 0.24)
	cv.flip_to(true, 0.20)
	tw.chain().tween_callback(func():
		_shake_table(7.0)
		_after_play("rival")
	)

func _after_play(who: String) -> void:
	if p_played.size() == r_played.size():
		var pp := TrucoRules.truco_power(p_played.back())
		var rp := TrucoRules.truco_power(r_played.back())
		var res := "player" if pp > rp else ("rival" if rp > pp else "tie")
		baza_results.append(res)
		if res == "player":
			_rival_recoil()
		elif res == "rival":
			_rival_lean_in()
		var winner := _check_hand_winner()
		if winner != "":
			busy = true
			_render_dock()
			get_tree().create_timer(0.72).timeout.connect(func(): _finish_hand(winner, max(1, truco_level + 1)))
			return
		turn = ("player" if mano_is_player else "rival") if res == "tie" else res
	else:
		turn = "rival" if who == "player" else "player"
	_render_dock()
	if not hand_over and turn == "rival":
		busy = true
		get_tree().create_timer(0.65).timeout.connect(func():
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
	_show_dialogue("¡Y una Flor en el ojal! (+3)")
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
		_show_dialogue("Tanto: Vos %d — %s %d" % [pe, _rival()["name"], re], 3.8)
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
			_rival_recoil()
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
		sena_timer.stop()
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
	vb.position = Vector2(64, vh * 0.56)
	vb.size = Vector2(vw - 128, 340)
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

func _on_rival_sena_tick() -> void:
	if hand_over or overlay.visible or r_hand.is_empty():
		return
	var best := 0
	for c in r_hand:
		best = max(best, TrucoRules.truco_power(c))
	if best >= 13 and randf() < 0.55:
		_show_sena("✦ Levanta las cejas...")
		_rival_lean_in()
	elif best >= 11 and randf() < 0.45:
		_show_sena("✦ Guiña el ojo izquierdo...")
	elif best <= 6 and randf() < 0.35:
		_show_sena("✦ Mira de reojo y tamborilea...")

func _on_idle_taunt() -> void:
	if hand_over or busy or turn != "player":
		return
	var k := "voz_apura1" if taunt_idx % 2 == 0 else "voz_apura2"
	taunt_idx += 1
	_show_dialogue("¿Y? ¿Te dormiste o te dio miedo?" if k == "voz_apura1" else "Dale, forastero, que se enfría la noche.", 3.5)
	_rival_lean_in()
	AudioManager.play_voice(k)
