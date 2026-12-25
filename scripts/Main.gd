extends Control

const RIVALS := [
	{
		"id": "pulpero", "chapter": "Capítulo I", "name": "El Pulpero", "title": "Pulpería del Bajo",
		"target": 12, "reward": 5, "bg": "res://assets/layers/bg_pulperia.jpg",
		"aspect": 0.8875, "accent": Color(0.58, 0.14, 0.11), "glow": Color(0.95, 0.48, 0.12, 0.10),
		"poses": {
			"idle":  "res://assets/layers/rival_pulpero.png",
			"wink":  "res://assets/layers/pulpero_wink.png",
			"brows": "res://assets/layers/pulpero_brows.png",
			"shout": "res://assets/layers/pulpero_shout.png",
			"play":  "res://assets/layers/pulpero_play.png",
			"angry": "res://assets/layers/pulpero_angry.png"
		},
		"story": "Antes de salir del pueblo pagás el derecho de piso con cartas.",
		"stake": "En juego: Tu salvo-conducto y 5 oros.",
		"taunts": ["¿Y? ¿Te dormiste o te dio miedo?", "Dale, forastero, que se enfría la noche."],
		"win_line": "Andá nomás... el camino al cruce te va a comer vivo.",
		"lose_line": "Acá las cuentas se pagan con el cuero.",
		"bluff": 0.22, "agg": 0.35
	},
	{
		"id": "payador", "chapter": "Capítulo II", "name": "Payador Maldito", "title": "Cruce de las Ánimas",
		"target": 15, "reward": 7, "bg": "res://assets/layers/bg_payador.jpg",
		"aspect": 0.9339, "accent": Color(0.14, 0.34, 0.38), "glow": Color(0.18, 0.62, 0.65, 0.10),
		"poses": {
			"idle":  "res://assets/layers/rival_payador.png",
			"shout": "res://assets/layers/payador_shout.png",
			"play":  "res://assets/layers/payador_play.png"
		},
		"story": "Canta versos en la sombra para quebrarte la cabeza.",
		"stake": "En juego: La senda hacia el monte y 7 oros.",
		"taunts": ["La guitarra ya sabe que perdés.", "Tirale un naipe a la copla, paisano."],
		"win_line": "Tu verso cortó más fino que el mío. Pasá.",
		"lose_line": "Otra alma que queda cantando en el cruce.",
		"bluff": 0.34, "agg": 0.50
	},
	{
		"id": "matrero", "chapter": "Capítulo III", "name": "Gaucho Matrero", "title": "Monte de Espinas",
		"target": 15, "reward": 9, "bg": "res://assets/layers/bg_matrero.jpg",
		"aspect": 1.0250, "accent": Color(0.36, 0.30, 0.12), "glow": Color(0.68, 0.55, 0.18, 0.09),
		"poses": {
			"idle":  "res://assets/layers/rival_matrero.png",
			"shout": "res://assets/layers/matrero_shout.png",
			"play":  "res://assets/layers/matrero_play.png"
		},
		"story": "Ni cura ni comisario le manda. Respeta el cuero duro.",
		"stake": "En juego: El paso a la cueva y 9 oros.",
		"taunts": ["En el monte el que duda muere.", "Mostrá si tenés acero o pura lengua."],
		"win_line": "Buena mano, che. Ahí tenés la boca de la Salamanca.",
		"lose_line": "Volvete al pueblo con la cola entre las piernas.",
		"bluff": 0.45, "agg": 0.68
	},
	{
		"id": "mandinga", "chapter": "Capítulo IV", "name": "Mandinga", "title": "La Salamanca",
		"target": 18, "reward": 12, "bg": "res://assets/layers/bg_mandinga.jpg",
		"aspect": 0.8839, "accent": Color(0.62, 0.08, 0.12), "glow": Color(0.88, 0.12, 0.14, 0.14),
		"poses": {
			"idle":  "res://assets/layers/rival_mandinga.png",
			"shout": "res://assets/layers/mandinga_shout.png",
			"play":  "res://assets/layers/mandinga_play.png"
		},
		"story": "El Diablo se le plantó al Tata y perdió. Ganale para subir.",
		"stake": "En juego: La llave negra del Cielo y 12 oros.",
		"taunts": ["¿Sentís el calor? Ya es tu hora.", "El Tata te va a masticar igual."],
		"win_line": "Tomá la llave... quebrale las riendas de mi parte.",
		"lose_line": "Un pacto más para el fuego del monte.",
		"bluff": 0.42, "agg": 0.78
	},
	{
		"id": "tata", "chapter": "Capítulo V — Final", "name": "El Tata", "title": "Estancia del Cielo Negro",
		"target": 24, "reward": 0, "bg": "res://assets/layers/bg_tata.jpg",
		"aspect": 0.9161, "accent": Color(0.56, 0.40, 0.12), "glow": Color(0.95, 0.75, 0.25, 0.11),
		"poses": {
			"idle":  "res://assets/layers/rival_tata.png",
			"shout": "res://assets/layers/tata_shout.png",
			"play":  "res://assets/layers/tata_play.png"
		},
		"story": "El patrón eterno te espera con su aureola de hierro.",
		"stake": "En juego: Tu libertad definitiva.",
		"taunts": ["Todo lo que pisás es mío.", "Inclinate ante la estancia eterna."],
		"win_line": "Imposible... rompiste el yugo del cielo.",
		"lose_line": "Otro peón más para el corral de los siglos.",
		"bluff": 0.30, "agg": 0.85
	}
]

const SHOP_ITEMS := [
	{
		"id": "vela", "name": "Vela de San La Muerte", "cost": 4,
		"desc": "+1 tanto extra cada vez que ganás Truco, Retruco o Vale 4."
	},
	{
		"id": "cinta", "name": "Cinta Roja", "cost": 3,
		"desc": "+2 puntos al tanto de Envido (máximo 33)."
	},
	{
		"id": "mate", "name": "Mate Amargo", "cost": 3,
		"desc": "Empezás la próxima batalla con +2 fósforos."
	}
]

var mode := "campaign"
var stage_idx := 0
var gold := 5
var relics := {"vela": false, "cinta": false, "mate_charges": 0}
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

# Dynamic viewport dimensions (works on 9:16 and Moto G72 20:9)
var vw := 720.0
var vh := 1280.0
var table_top := 580.0
var deck_pos := Vector2(26, 642)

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
var player_hand_fg: TextureRect
var player_cards_layer: Control

# Loaded pose textures cache for the active rival
var pose_textures := {}
var pose_reset_id := 0

# HUD Nodes
var hud_layer: Control
var flash_rect: ColorRect
var shout_label: Label
var scoreboard: MatchstickBoard
var stage_lbl: Label
var relic_lbl: Label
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
var anim_t := 0.0
var rival_base_pos := Vector2.ZERO
var hand_base_pos := Vector2.ZERO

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
	sena_timer.wait_time = 5.2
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
	if rival_sprite != null and rival_sprite.visible and not overlay.visible:
		var bob_y := sin(anim_t * 1.9) * 5.0
		var sway_x := sin(anim_t * 0.95) * 3.5
		if not busy:
			rival_sprite.position = rival_base_pos + Vector2(sway_x, bob_y)
			rival_sprite.rotation_degrees = sin(anim_t * 0.85) * 0.85
		if rival_cards_layer != null:
			rival_cards_layer.position = Vector2(sway_x * 1.3, bob_y * 1.2 + sin(anim_t * 2.5) * 1.8)

	if candle_glow != null:
		var base_a: float = _rival()["glow"].a
		var f := base_a + 0.04 * sin(anim_t * 7.3) + 0.025 * sin(anim_t * 17.1)
		candle_glow.color.a = clamp(f, 0.05, 0.22)

	if player_hand_fg != null and not overlay.visible:
		player_hand_fg.position = hand_base_pos + Vector2(sin(anim_t * 1.3) * 2.5, sin(anim_t * 2.1) * 3.5)

func _build_ui() -> void:
	stage_root = Control.new()
	stage_root.set_anchors_preset(PRESET_FULL_RECT)
	stage_root.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(stage_root)

	bg_tex = TextureRect.new()
	bg_tex.set_anchors_preset(PRESET_FULL_RECT)
	bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg_tex.mouse_filter = MOUSE_FILTER_IGNORE
	stage_root.add_child(bg_tex)

	candle_glow = ColorRect.new()
	candle_glow.set_anchors_preset(PRESET_FULL_RECT)
	candle_glow.color = Color(0.95, 0.48, 0.12, 0.10)
	candle_glow.mouse_filter = MOUSE_FILTER_IGNORE
	stage_root.add_child(candle_glow)

	embers_layer = Control.new()
	embers_layer.set_anchors_preset(PRESET_FULL_RECT)
	embers_layer.mouse_filter = MOUSE_FILTER_IGNORE
	stage_root.add_child(embers_layer)

	rival_root = Control.new()
	rival_root.set_anchors_preset(PRESET_FULL_RECT)
	rival_root.mouse_filter = MOUSE_FILTER_IGNORE
	stage_root.add_child(rival_root)

	rival_sprite = TextureRect.new()
	rival_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rival_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rival_sprite.mouse_filter = MOUSE_FILTER_IGNORE
	rival_root.add_child(rival_sprite)

	rival_cards_layer = Control.new()
	rival_cards_layer.set_anchors_preset(PRESET_FULL_RECT)
	rival_cards_layer.mouse_filter = MOUSE_FILTER_IGNORE
	stage_root.add_child(rival_cards_layer)

	table_group = Control.new()
	table_group.set_anchors_preset(PRESET_FULL_RECT)
	table_group.mouse_filter = MOUSE_FILTER_IGNORE
	stage_root.add_child(table_group)

	table_sprite = TextureRect.new()
	var full_table := load("res://assets/layers/table_fg.png") as Texture2D
	if full_table != null:
		var atlas := AtlasTexture.new()
		atlas.atlas = full_table
		var th := full_table.get_height()
		var tw := full_table.get_width()
		atlas.region = Rect2(0, th * 0.50, tw, th * 0.50)
		table_sprite.texture = atlas
	table_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	table_sprite.stretch_mode = TextureRect.STRETCH_SCALE
	table_sprite.mouse_filter = MOUSE_FILTER_IGNORE
	table_group.add_child(table_sprite)

	deck_node = Control.new()
	deck_node.size = Vector2(96, 138)
	deck_node.pivot_offset = Vector2(48, 69)
	deck_node.rotation_degrees = -12.0
	deck_node.mouse_filter = MOUSE_FILTER_IGNORE
	table_group.add_child(deck_node)

	var deck_sh := Panel.new()
	deck_sh.position = Vector2(8, 12)
	deck_sh.size = Vector2(92, 132)
	deck_sh.mouse_filter = MOUSE_FILTER_IGNORE
	var dss := StyleBoxFlat.new()
	dss.bg_color = Color(0.02, 0.01, 0.0, 0.72)
	dss.set_corner_radius_all(7)
	deck_sh.add_theme_stylebox_override("panel", dss)
	deck_node.add_child(deck_sh)

	for off in [6.0, 3.0, 0.0]:
		var dk := TextureRect.new()
		dk.texture = load("res://assets/cards/card_back.jpg")
		dk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		dk.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		dk.position = Vector2(off, -off * 1.1)
		dk.size = Vector2(90, 130)
		dk.mouse_filter = MOUSE_FILTER_IGNORE
		deck_node.add_child(dk)

	cards_layer = Control.new()
	cards_layer.set_anchors_preset(PRESET_FULL_RECT)
	cards_layer.mouse_filter = MOUSE_FILTER_IGNORE
	stage_root.add_child(cards_layer)

	player_hand_fg = TextureRect.new()
	player_hand_fg.texture = load("res://assets/layers/player_hand_fg.png")
	player_hand_fg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	player_hand_fg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	player_hand_fg.size = Vector2(360, 385)
	player_hand_fg.modulate = Color(0.95, 0.90, 0.84, 0.96)
	player_hand_fg.mouse_filter = MOUSE_FILTER_IGNORE
	stage_root.add_child(player_hand_fg)

	player_cards_layer = Control.new()
	player_cards_layer.set_anchors_preset(PRESET_FULL_RECT)
	player_cards_layer.mouse_filter = MOUSE_FILTER_IGNORE
	stage_root.add_child(player_cards_layer)

	# HUD
	hud_layer = Control.new()
	hud_layer.set_anchors_preset(PRESET_FULL_RECT)
	hud_layer.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(hud_layer)

	scoreboard = MatchstickBoard.new()
	scoreboard.position = Vector2(18, 40)
	scoreboard.size = Vector2(vw - 36, 132)
	scoreboard.mouse_filter = MOUSE_FILTER_IGNORE
	hud_layer.add_child(scoreboard)

	stage_lbl = Label.new()
	stage_lbl.position = Vector2(0, 174)
	stage_lbl.size = Vector2(vw, 26)
	stage_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stage_lbl.add_theme_color_override("font_color", Color(0.95, 0.84, 0.62))
	stage_lbl.add_theme_font_size_override("font_size", 17)
	stage_lbl.mouse_filter = MOUSE_FILTER_IGNORE
	hud_layer.add_child(stage_lbl)

	relic_lbl = Label.new()
	relic_lbl.position = Vector2(0, 200)
	relic_lbl.size = Vector2(vw, 22)
	relic_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	relic_lbl.add_theme_color_override("font_color", Color(0.88, 0.68, 0.34))
	relic_lbl.add_theme_font_size_override("font_size", 14)
	relic_lbl.mouse_filter = MOUSE_FILTER_IGNORE
	hud_layer.add_child(relic_lbl)

	dialogue_panel = PanelContainer.new()
	dialogue_panel.visible = false
	dialogue_panel.mouse_filter = MOUSE_FILTER_IGNORE
	var dst := StyleBoxFlat.new()
	dst.bg_color = Color(0.08, 0.04, 0.02, 0.88)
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
	dialogue_lbl.mouse_filter = MOUSE_FILTER_IGNORE
	dialogue_panel.add_child(dialogue_lbl)

	dock = VBoxContainer.new()
	dock.alignment = BoxContainer.ALIGNMENT_END
	dock.add_theme_constant_override("separation", 8)
	dock.mouse_filter = MOUSE_FILTER_IGNORE
	hud_layer.add_child(dock)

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

	overlay = Control.new()
	overlay.set_anchors_preset(PRESET_FULL_RECT)
	overlay.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(overlay)

	_apply_layout()
	_load_rival_art()

func _apply_layout() -> void:
	var rv := _rival()
	var rv_h := clampf(table_top * 0.85, 430.0, 580.0)
	var aspect := float(rv.get("aspect", 0.90))
	var rv_w := rv_h * aspect
	rival_sprite.size = Vector2(rv_w, rv_h)
	rival_sprite.pivot_offset = Vector2(rv_w * 0.5, rv_h * 0.88)
	rival_base_pos = Vector2((vw - rv_w) * 0.5, table_top - rv_h + 70.0)
	rival_sprite.position = rival_base_pos

	table_sprite.position = Vector2(-10, table_top)
	table_sprite.size = Vector2(vw + 20, vh - table_top + 16)

	scoreboard.position = Vector2(18, 40)
	scoreboard.size = Vector2(vw - 36, 132)
	stage_lbl.size = Vector2(vw, 26)
	relic_lbl.size = Vector2(vw, 22)

	deck_node.position = deck_pos
	hand_base_pos = Vector2(vw - 320.0, vh - 335.0)
	player_hand_fg.position = hand_base_pos

	dock.position = Vector2(18, vh - 460.0)
	dock.size = Vector2(215, 420.0)

	dialogue_panel.position = Vector2(96, table_top - 48.0)
	dialogue_panel.size = Vector2(vw - 192, 46)
	shout_label.position = Vector2(0, table_top - 110.0)
	shout_label.size = Vector2(vw, 104)

func _load_rival_art() -> void:
	var rv := _rival()
	pose_textures.clear()
	var poses: Dictionary = rv.get("poses", {})
	for k in poses.keys():
		var path: String = poses[k]
		if ResourceLoader.exists(path):
			pose_textures[k] = load(path)
	if ResourceLoader.exists(rv["bg"]):
		bg_tex.texture = load(rv["bg"])
	candle_glow.color = rv["glow"]
	if pose_textures.has("idle"):
		rival_sprite.texture = pose_textures["idle"]
		rival_sprite.visible = true
	else:
		rival_sprite.visible = false
	_apply_layout()
	_sync_hud()

func _set_rival_pose(pose: String, revert_after: float = 0.0) -> void:
	if not rival_sprite.visible:
		return
	var target_pose := pose if pose_textures.has(pose) else "idle"
	if not pose_textures.has(target_pose):
		return
	pose_reset_id += 1
	var my_id := pose_reset_id
	rival_sprite.texture = pose_textures[target_pose]
	if revert_after > 0.0 and target_pose != "idle":
		get_tree().create_timer(revert_after).timeout.connect(func():
			if my_id == pose_reset_id and pose_textures.has("idle"):
				rival_sprite.texture = pose_textures["idle"]
		)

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
	tw.tween_callback(func():
		dialogue_panel.visible = false
	)

func _rival_lean_in() -> void:
	if not rival_sprite.visible:
		return
	var tw := create_tween().set_parallel(true)
	tw.tween_property(rival_sprite, "scale", Vector2(1.08, 1.08), 0.13).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(rival_sprite, "position:y", rival_base_pos.y + 18.0, 0.13)
	tw.chain().tween_interval(0.32)
	tw.chain().tween_property(rival_sprite, "scale", Vector2.ONE, 0.24)
	tw.parallel().tween_property(rival_sprite, "position:y", rival_base_pos.y, 0.24)

func _rival_recoil() -> void:
	if not rival_sprite.visible:
		return
	_set_rival_pose("angry", 1.35)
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
	b.custom_minimum_size = Vector2(0, 64)
	b.add_theme_font_size_override("font_size", 18)
	b.add_theme_color_override("font_color", Color(0.98, 0.90, 0.74))
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = Color(0.76, 0.58, 0.28, 0.9)
	st.set_border_width_all(3)
	st.set_corner_radius_all(7)
	b.add_theme_stylebox_override("normal", st)
	var hov := st.duplicate()
	hov.bg_color = bg.lightened(0.14)
	b.add_theme_stylebox_override("hover", hov)
	b.add_theme_stylebox_override("pressed", hov)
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
	vb.position = Vector2(52, vh * 0.50)
	vb.size = Vector2(vw - 104, 460)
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
	modes.add_child(_make_btn("Campaña", Color(0.55, 0.12, 0.14), func():
		mode = "campaign"
		_begin_run()
	))
	modes.add_child(_make_btn("Clásico 15", Color(0.30, 0.18, 0.09), func():
		mode = "classic15"
		_begin_run()
	))
	modes.add_child(_make_btn("Clásico 30", Color(0.30, 0.18, 0.09), func():
		mode = "classic30"
		_begin_run()
	))
	vb.add_child(modes)

func _begin_run() -> void:
	AudioManager.start_music()
	stage_idx = 0
	gold = 5
	relics = {"vela": false, "cinta": false, "mate_charges": 0}
	_show_chapter()

func _show_chapter() -> void:
	overlay.visible = true
	_clear_overlay()
	_load_rival_art()
	var rv := _rival()
	AudioManager.play_voice("%s_intro" % rv["id"])
	_set_rival_pose("brows", 2.0)

	var shade := ColorRect.new()
	shade.set_anchors_preset(PRESET_FULL_RECT)
	shade.color = Color(0.02, 0.01, 0.01, 0.56)
	overlay.add_child(shade)

	var vb := VBoxContainer.new()
	vb.position = Vector2(52, vh * 0.55)
	vb.size = Vector2(vw - 104, 380)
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

	vb.add_child(_make_btn("CORTAR EL MAZO Y JUGAR", rv["accent"], func():
		AudioManager.stop_voice()
		overlay.visible = false
		_start_battle()
	))

func _start_battle() -> void:
	p_score = 0
	if int(relics["mate_charges"]) > 0:
		p_score = 2
		relics["mate_charges"] = int(relics["mate_charges"]) - 1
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
	_set_rival_pose("idle")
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
		get_tree().create_timer(dp).timeout.connect(func():
			_deal_player_card(i)
		)
		var dr := i * 0.20 + 0.10
		get_tree().create_timer(dr).timeout.connect(func():
			_deal_rival_card(i)
		)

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
	tw.chain().tween_callback(func():
		cv.flip_to(true, 0.20)
	)

func _deal_rival_card(idx: int) -> void:
	var cv := CardView.new()
	cv.setup(r_hand[idx], false)
	cv.set_table_shadow(false)
	cv.position = deck_pos
	cv.scale = Vector2(0.46, 0.46)
	rival_cards_layer.add_child(cv)
	r_card_views.append(cv)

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
		_set_rival_pose("shout", 1.15)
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
	if scoreboard != null:
		scoreboard.update_state(p_score, r_score, int(rv["target"]), rv["name"], gold, rv["accent"])
	if stage_lbl != null:
		stage_lbl.text = "%s · %s" % [rv["chapter"], rv["title"]]
	if relic_lbl != null:
		var tags := []
		if bool(relics["vela"]):
			tags.append("Vela +1 Truco")
		if bool(relics["cinta"]):
			tags.append("Cinta +2 Envido")
		if int(relics["mate_charges"]) > 0:
			tags.append("Mate (+2 fósforos)")
		relic_lbl.text = " · ".join(tags)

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
			dock.add_child(_make_wood_btn("QUIERO", Color(0.20, 0.42, 0.17, 0.96), func():
				_resolve_envido(true)
			))
			dock.add_child(_make_wood_btn("NO QUIERO", Color(0.26, 0.16, 0.13, 0.96), func():
				_resolve_envido(false)
			))
			return
		var nxt := int(pending["level"]) + 1
		dock.add_child(_make_wood_btn("QUIERO", Color(0.20, 0.42, 0.17, 0.96), func():
			_resolve_truco(true)
		))
		if nxt <= 3:
			var nm := "RETRUCO" if nxt == 2 else "VALE 4"
			dock.add_child(_make_wood_btn(nm, Color(0.58, 0.12, 0.13, 0.96), func():
				_player_truco(nxt)
			))
		dock.add_child(_make_wood_btn("NO QUIERO", Color(0.26, 0.16, 0.13, 0.96), func():
			_resolve_truco(false)
		))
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
		dock.add_child(_make_wood_btn("FALTA ENVIDO", Color(0.32, 0.18, 0.09, 0.96), func():
			_player_envido("FALTA")
		))
		dock.add_child(_make_wood_btn("REAL ENVIDO", Color(0.32, 0.18, 0.09, 0.96), func():
			_player_envido("REAL")
		))
		dock.add_child(_make_wood_btn("ENVIDO", Color(0.32, 0.18, 0.09, 0.96), func():
			_player_envido("ENVIDO")
		))
	if can_tru:
		var lbl := "TRUCO" if truco_level == 0 else ("RETRUCO" if truco_level == 1 else "VALE 4")
		dock.add_child(_make_wood_btn(lbl, Color(0.58, 0.12, 0.13, 0.96), func():
			_player_truco(truco_level + 1)
		))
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

	var gp := cv.global_position
	player_cards_layer.remove_child(cv)
	cards_layer.add_child(cv)
	cv.global_position = gp
	cv.set_table_shadow(true)

	_hand_kick()
	AudioManager.play_card_snap()
	_relayout_player_hand()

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

func _pick_rival_card_index() -> int:
	if r_hand.size() <= 1:
		return 0
	var rv := _rival()
	var responding := p_played.size() > r_played.size()
	if responding:
		var target_pw := TrucoRules.truco_power(p_played.back())
		var best_win_idx := -1
		var best_win_pw := 999
		var best_tie_idx := -1
		var weak_idx := 0
		var weak_pw := 999
		for i in range(r_hand.size()):
			var pw := TrucoRules.truco_power(r_hand[i])
			if pw < weak_pw:
				weak_pw = pw
				weak_idx = i
			if pw > target_pw and pw < best_win_pw:
				best_win_pw = pw
				best_win_idx = i
			elif pw == target_pw and best_tie_idx == -1:
				best_tie_idx = i
		if best_win_idx != -1:
			return best_win_idx
		if best_tie_idx != -1:
			return best_tie_idx
		return weak_idx
	else:
		# Leading: protect Anchos in early rounds unless boss is super aggressive
		var sorted_idx := []
		for i in range(r_hand.size()):
			sorted_idx.append(i)
		sorted_idx.sort_custom(func(a, b):
			return TrucoRules.truco_power(r_hand[a]) < TrucoRules.truco_power(r_hand[b])
		)
		if r_played.size() == 0:
			# Round 1: play medium card usually, strong if aggressive boss
			if randf() < float(rv["agg"]) * 0.45:
				return sorted_idx[sorted_idx.size() - 1]
			return sorted_idx[sorted_idx.size() / 2]
		# Round 2+: play strongest
		return sorted_idx[sorted_idx.size() - 1]

func _rival_play_card() -> void:
	if r_hand.is_empty() or r_card_views.is_empty():
		return
	var pick := _pick_rival_card_index()
	pick = clamp(pick, 0, r_hand.size() - 1)
	var data: Dictionary = r_hand[pick]
	r_hand.remove_at(pick)
	var cv_idx := clamp(pick, 0, r_card_views.size() - 1)
	var cv: CardView = r_card_views[cv_idx]
	r_card_views.remove_at(cv_idx)
	cv.card_data = data
	cv._build_visuals()
	cv.face_up = false
	cv._sync_face()
	r_played.append(data)
	played_views.append(cv)

	var gp := cv.global_position
	rival_cards_layer.remove_child(cv)
	cards_layer.add_child(cv)
	cv.global_position = gp
	cv.set_table_shadow(true)

	var slot_x := 200.0 + (r_played.size() - 1) * 112.0
	var slot_y := table_top + 38.0

	_set_rival_pose("play", 0.65)
	_rival_lean_in()
	AudioManager.play_card_snap()

	var tw := create_tween().set_parallel(true)
	tw.tween_property(cv, "position", Vector2(slot_x, slot_y), 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_property(cv, "scale", Vector2(0.70, 0.70), 0.26)
	tw.tween_property(cv, "rotation_degrees", randf_range(-6.0, 6.0), 0.26)
	cv.flip_to(true, 0.22)
	tw.chain().tween_callback(func():
		_shake_table(6.5)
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
			_set_rival_pose("wink", 1.1)
			_rival_lean_in()
		var winner := _check_hand_winner()
		if winner != "":
			busy = true
			_render_dock()
			get_tree().create_timer(0.72).timeout.connect(func():
				_finish_hand(winner, max(1, truco_level + 1))
			)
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
	if pw == 2:
		return "player"
	if rw == 2:
		return "rival"
	if baza_results.size() == 2:
		if baza_results[0] == "tie" and baza_results[1] != "tie":
			return baza_results[1]
		if baza_results[1] == "tie" and baza_results[0] != "tie":
			return baza_results[0]
		return ""
	if baza_results[2] != "tie":
		return baza_results[2]
	if baza_results[0] != "tie":
		return baza_results[0]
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
		var bluff := float(_rival()["bluff"])
		var ok := re >= 26 or (re >= 22 and randf() < bluff)
		if ok:
			_drama("¡QUIERO!", "voz_quiero")
			_resolve_envido(true)
		else:
			_rival_recoil()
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
		if bool(relics["cinta"]):
			pe = min(33, pe + 2)
		var re := TrucoRules.calc_envido(r_hand)
		var w := "player" if pe > re else ("rival" if re > pe else ("player" if mano_is_player else "rival"))
		_show_dialogue("Tanto: Vos %d — %s %d" % [pe, _rival()["name"], re], 3.8)
		_add_points(w, envido_accept)
	_render_dock()

func _rival_hand_strength() -> float:
	if r_hand.is_empty():
		return 0.0
	var total := 0.0
	for c in r_hand:
		total += TrucoRules.truco_power(c)
	return total / (r_hand.size() * 14.0)

func _player_truco(lvl: int) -> void:
	idle_timer.stop()
	var nm := "¡TRUCO!" if lvl == 1 else ("¡RETRUCO!" if lvl == 2 else "¡VALE CUATRO!")
	var vk := "p_truco" if lvl == 1 else ("voz_retruco" if lvl == 2 else "voz_vale4")
	_drama(nm, vk)
	pending = {"type": "truco", "by": "player", "level": lvl}
	busy = true
	_render_dock()
	get_tree().create_timer(1.15).timeout.connect(func():
		var rv := _rival()
		var str_val := _rival_hand_strength()
		var threshold := 0.42 + (lvl - 1) * 0.14 - float(rv["bluff"]) * 0.25
		var accept := str_val >= threshold or randf() < float(rv["bluff"]) * 0.55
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
	var rv := _rival()
	if not flor_done and not envido_done and p_played.is_empty() and r_played.is_empty() and TrucoRules.has_flor(r_hand):
		flor_done = true
		envido_done = true
		_drama("¡FLOR!", "voz_flor")
		_add_points("rival", 3)
		if hand_over:
			return
	if not envido_done and truco_level == 0 and p_played.is_empty() and r_played.is_empty():
		var re := TrucoRules.calc_envido(r_hand)
		if (re >= 28 and randf() < 0.72) or (re >= 23 and randf() < float(rv["bluff"]) * 0.65):
			envido_accept = 2
			envido_reject = 1
			pending = {"type": "envido", "by": "rival"}
			_drama("¡ENVIDO!", "voz_envido")
			_render_dock()
			return
	var str_val := _rival_hand_strength()
	var want_truco := (str_val >= 0.68 and randf() < float(rv["agg"])) or (randf() < float(rv["bluff"]) * 0.25)
	if truco_level < 3 and (truco_owner == "" or truco_owner == "rival") and want_truco:
		var nxt := truco_level + 1
		pending = {"type": "truco", "by": "rival", "level": nxt}
		_drama("¡TRUCO!" if nxt == 1 else ("¡RETRUCO!" if nxt == 2 else "¡VALE CUATRO!"), "voz_truco" if nxt == 1 else ("voz_retruco" if nxt == 2 else "voz_vale4"))
		_render_dock()
		return
	_rival_play_card()

func _add_points(who: String, pts: int) -> void:
	if who == "player":
		p_score += pts
	else:
		r_score += pts
	_sync_hud()
	var tgt: int = _rival()["target"]
	if p_score >= tgt or r_score >= tgt:
		hand_over = true
		idle_timer.stop()
		sena_timer.stop()
		var won := p_score >= tgt
		get_tree().create_timer(1.0).timeout.connect(func():
			_end_battle(won)
		)

func _finish_hand(winner: String, pts: int) -> void:
	if hand_over:
		return
	var final_pts := pts
	if winner == "player" and truco_level > 0 and bool(relics["vela"]):
		final_pts += 1
	hand_over = true
	idle_timer.stop()
	mano_is_player = not mano_is_player
	_add_points(winner, final_pts)
	_render_dock()

func _end_battle(won: bool) -> void:
	var rv := _rival()
	if won and mode == "campaign":
		gold += int(rv["reward"])
	_sync_hud()

	overlay.visible = true
	_clear_overlay()
	var shade := ColorRect.new()
	shade.set_anchors_preset(PRESET_FULL_RECT)
	shade.color = Color(0.02, 0.01, 0.01, 0.72)
	overlay.add_child(shade)

	var vb := VBoxContainer.new()
	vb.position = Vector2(56, vh * 0.48)
	vb.size = Vector2(vw - 112, 400)
	vb.add_theme_constant_override("separation", 16)
	overlay.add_child(vb)

	var t := Label.new()
	t.text = "LIBERTAD" if (won and stage_idx == RIVALS.size() - 1 and mode == "campaign") else ("VICTORIA" if won else "DERROTADO")
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_color_override("font_color", Color(0.97, 0.81, 0.45))
	t.add_theme_font_size_override("font_size", 46)
	vb.add_child(t)

	var quote := Label.new()
	quote.text = rv["win_line"] if won else rv["lose_line"]
	quote.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	quote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quote.add_theme_color_override("font_color", Color(0.95, 0.88, 0.74))
	quote.add_theme_font_size_override("font_size", 20)
	vb.add_child(quote)

	if won and mode == "campaign" and stage_idx < RIVALS.size() - 1:
		var rew := Label.new()
		rew.text = "+%d oros (Total: %d)" % [int(rv["reward"]), gold]
		rew.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rew.add_theme_color_override("font_color", Color(0.95, 0.78, 0.30))
		rew.add_theme_font_size_override("font_size", 18)
		vb.add_child(rew)
		vb.add_child(_make_btn("PULPERÍA DE MACUMBAS →", Color(0.46, 0.27, 0.11), _show_shop))
		vb.add_child(_make_btn("SIGUIENTE BATALLA →", Color(0.55, 0.12, 0.14), func():
			stage_idx += 1
			_show_chapter()
		))
	else:
		vb.add_child(_make_btn("VOLVER A LA NOCHE", Color(0.55, 0.12, 0.14), _show_intro))

func _show_shop() -> void:
	overlay.visible = true
	_clear_overlay()
	var shade := ColorRect.new()
	shade.set_anchors_preset(PRESET_FULL_RECT)
	shade.color = Color(0.03, 0.01, 0.01, 0.82)
	overlay.add_child(shade)

	var vb := VBoxContainer.new()
	vb.position = Vector2(44, vh * 0.26)
	vb.size = Vector2(vw - 88, 680)
	vb.add_theme_constant_override("separation", 14)
	overlay.add_child(vb)

	var hdr := Label.new()
	hdr.text = "PULPERÍA FOLKLÓRICA"
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_theme_color_override("font_color", Color(0.97, 0.81, 0.45))
	hdr.add_theme_font_size_override("font_size", 32)
	vb.add_child(hdr)

	var g_lbl := Label.new()
	g_lbl.text = "Oros disponibles: %d" % gold
	g_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	g_lbl.add_theme_color_override("font_color", Color(0.95, 0.78, 0.30))
	g_lbl.add_theme_font_size_override("font_size", 20)
	vb.add_child(g_lbl)

	for item in SHOP_ITEMS:
		var iid: String = item["id"]
		var cost: int = int(item["cost"])
		var owned := (iid == "vela" and bool(relics["vela"])) or (iid == "cinta" and bool(relics["cinta"]))
		var row := PanelContainer.new()
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.12, 0.06, 0.04, 0.94)
		st.border_color = Color(0.66, 0.48, 0.22, 0.85)
		st.set_border_width_all(2)
		st.set_corner_radius_all(8)
		st.content_margin_left = 14
		st.content_margin_right = 14
		st.content_margin_top = 10
		st.content_margin_bottom = 10
		row.add_theme_stylebox_override("panel", st)

		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 10)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var nm := Label.new()
		nm.text = "%s (%d oros)" % [item["name"], cost]
		nm.add_theme_color_override("font_color", Color(0.98, 0.89, 0.66))
		nm.add_theme_font_size_override("font_size", 18)
		info.add_child(nm)
		var ds := Label.new()
		ds.text = item["desc"]
		ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ds.add_theme_color_override("font_color", Color(0.86, 0.78, 0.65))
		ds.add_theme_font_size_override("font_size", 14)
		info.add_child(ds)
		hbox.add_child(info)

		var btn_txt := "YA TENÉS" if owned else ("COMPRAR" if gold >= cost else "FALTA ORO")
		var btn_col := Color(0.24, 0.20, 0.16) if (owned or gold < cost) else Color(0.22, 0.44, 0.18)
		var b := _make_btn(btn_txt, btn_col, func():
			if owned or gold < cost:
				return
			gold -= cost
			if iid == "vela":
				relics["vela"] = true
			elif iid == "cinta":
				relics["cinta"] = true
			elif iid == "mate":
				relics["mate_charges"] = int(relics["mate_charges"]) + 1
			_sync_hud()
			_show_shop()
		)
		b.custom_minimum_size = Vector2(130, 56)
		b.disabled = owned or gold < cost
		hbox.add_child(b)
		row.add_child(hbox)
		vb.add_child(row)

	vb.add_child(_make_btn("SEGUIR AL PRÓXIMO CAPÍTULO →", Color(0.58, 0.12, 0.14), func():
		stage_idx += 1
		_show_chapter()
	))

func _on_rival_sena_tick() -> void:
	if hand_over or overlay.visible or r_hand.is_empty():
		return
	var best := 0
	for c in r_hand:
		best = max(best, TrucoRules.truco_power(c))
	if best >= 13 and randf() < 0.65:
		_set_rival_pose("brows", 1.15)
		_rival_lean_in()
	elif best >= 11 and randf() < 0.55:
		_set_rival_pose("wink", 1.10)
	elif best <= 6 and randf() < 0.40:
		_set_rival_pose("angry", 0.85)

func _on_idle_taunt() -> void:
	if hand_over or busy or turn != "player":
		return
	var rv := _rival()
	var k := "voz_apura1" if taunt_idx % 2 == 0 else "voz_apura2"
	var ts: Array = rv["taunts"]
	var txt: String = ts[taunt_idx % ts.size()]
	taunt_idx += 1
	_set_rival_pose("shout", 1.10)
	_show_dialogue(txt, 3.5)
	_rival_lean_in()
	AudioManager.play_voice(k)
