extends Control

const MatchstickBoardScript = preload("res://scripts/MatchstickBoard.gd")
const TrucoAIScript = preload("res://scripts/TrucoAI.gd")
const TrucoQuotesScript = preload("res://scripts/TrucoQuotes.gd")
const OnlineRoster = preload("res://scripts/OnlineRoster.gd")
const StoryCutsceneScript = preload("res://scripts/StoryCutscene.gd")
const EmoteOverlayScript = preload("res://scripts/EmoteOverlay.gd")
const CampaignSlamFX = preload("res://scripts/CampaignSlamFX.gd")

const BOSS_DATA := {
	"pulpero": {
		"id": "pulpero", "chapter": "Capítulo I", "name": "El Pulpero", "title": "Pulpería del Bajo",
		"target": 30, "reward": 5, "bg": "res://assets/layers/bg_pulperia.jpg",
		"aspect": 0.8875, "accent": Color(0.55, 0.11, 0.12), "glow": Color(0.95, 0.48, 0.12, 0.10),
		"poses": {
			"idle":  "res://assets/layers/rival_pulpero.webp",
			"wink":  "res://assets/layers/pulpero_wink.webp",
			"brows": "res://assets/layers/pulpero_wink.webp",
			"shout": "res://assets/layers/pulpero_shout.webp",
			"play":  "res://assets/layers/pulpero_play.webp",
			"angry": "res://assets/layers/pulpero_angry.webp"
		},
		"story": "Fía a todo el pago. Después anota hasta lo que no le deben.",
		"stake": "En juego: El nombre de quien firma y 5 oros.",
		"antes_line": "Acá se fía. Después vemos cómo se arregla cada uno.",
		"taunts": ["¿Y? ¿Te dormiste o te dio miedo?", "Dale, forastero, que se enfría la noche."],
		"win_line": "Yo copio lo que me mandan. La libreta grande la firman los señores, en el salón. No me preguntes quién la lleva.",
		"lose_line": "Queda anotado.",
		"bluff": 0.16, "agg": 0.32, "deception": 0.10, "style": "conservador"
	},
	"caballero": {
		"id": "caballero", "chapter": "Capítulo II", "name": "El Caballero de Levita", "title": "Salón de la Tertulia",
		"target": 30, "reward": 6, "bg": "res://assets/layers/bg_tertulia.jpg",
		"aspect": 0.75, "accent": Color(0.43, 0.10, 0.20), "glow": Color(0.92, 0.62, 0.22, 0.10),
		"poses": {
			"idle":  "res://assets/layers/rival_caballero.webp",
			"wink":  "res://assets/layers/caballero_wink.webp",
			"brows": "res://assets/layers/caballero_wink.webp",
			"shout": "res://assets/layers/caballero_shout.webp",
			"play":  "res://assets/layers/caballero_play.webp",
			"angry": "res://assets/layers/caballero_angry.webp"
		},
		"story": "Tiene criados que no se quejan, no comen y no se van.",
		"stake": "En juego: El paradero del fierro y 6 oros.",
		"antes_line": "Con el Rey o con la Patria, yo conservo mis peones. Algunos hace cuarenta años.",
		"taunts": ["Acá los apellidos valen más que los anchos.", "No me hagas perder el tiempo, peón."],
		"win_line": "Mi firma no vale tanto como creen. El fierro lo trajeron los realistas. Vaya al retén y pregunte por él.",
		"lose_line": "Ya le buscaremos un lugar en la cocina.",
		"bluff": 0.30, "agg": 0.44, "deception": 0.28, "style": "calculador"
	},
	"oficial_realista": {
		"id": "oficial_realista", "chapter": "Capítulo III", "name": "Oficial Realista", "title": "Retén del Virrey",
		"target": 30, "reward": 7, "bg": "res://assets/layers/bg_realista.jpg",
		"aspect": 0.75, "accent": Color(0.58, 0.10, 0.11), "glow": Color(0.95, 0.42, 0.16, 0.10),
		"poses": {
			"idle":  "res://assets/layers/rival_oficial_realista.webp",
			"wink":  "res://assets/layers/oficial_realista_wink.webp",
			"brows": "res://assets/layers/oficial_realista_wink.webp",
			"shout": "res://assets/layers/oficial_realista_shout.webp",
			"play":  "res://assets/layers/oficial_realista_play.webp",
			"angry": "res://assets/layers/oficial_realista_angry.webp"
		},
		"story": "Forma a la tropa cada madrugada, también a los fusilados.",
		"stake": "En juego: Paso por el retén y 7 oros.",
		"antes_line": "Al Rey se le puede desertar. Lo he visto. Del otro no se vuelve.",
		"taunts": ["¡A ver si tenés temple frente a la disciplina!", "El Rey todo lo ve y todo lo cobra."],
		"win_line": "Creíamos que traíamos la cruz a esta tierra. Después vimos qué era lo que venía detrás.",
		"lose_line": "Forme fila. Al amanecer pasamos lista.",
		"bluff": 0.26, "agg": 0.56, "deception": 0.20, "style": "calculador"
	},
	"patriota": {
		"id": "patriota", "chapter": "Capítulo IV", "name": "Comandante Patriota", "title": "Campamento Patriota",
		"target": 30, "reward": 8, "bg": "res://assets/layers/bg_patriota.jpg",
		"aspect": 0.75, "accent": Color(0.16, 0.36, 0.56), "glow": Color(0.42, 0.72, 0.96, 0.11),
		"poses": {
			"idle":  "res://assets/layers/rival_patriota.webp",
			"wink":  "res://assets/layers/patriota_wink.webp",
			"brows": "res://assets/layers/patriota_wink.webp",
			"shout": "res://assets/layers/patriota_shout.webp",
			"play":  "res://assets/layers/patriota_play.webp",
			"angry": "res://assets/layers/patriota_angry.webp"
		},
		"story": "Echó al virrey. A la campana no la pudo echar.",
		"stake": "En juego: Noticias del que canta y 8 oros.",
		"antes_line": "Echamos al virrey y la campana sigue sonando. Decime vos qué clase de victoria es esa.",
		"taunts": ["¡Con pecho y sin miedo, paisano!", "En la mesa y en el campo, el que duda pierde."],
		"win_line": "En el cruce hay uno que sabe. Le hicieron pagar caro lo que cantó.",
		"lose_line": "Otro para la tropa.",
		"bluff": 0.32, "agg": 0.60, "deception": 0.24, "style": "envidero"
	},
	"payador": {
		"id": "payador", "chapter": "Capítulo V", "name": "Payador Maldito", "title": "Cruce de las Ánimas",
		"target": 30, "reward": 8, "bg": "res://assets/layers/bg_payador.jpg",
		"aspect": 0.9339, "accent": Color(0.14, 0.34, 0.38), "glow": Color(0.18, 0.62, 0.65, 0.10),
		"poses": {
			"idle":  "res://assets/layers/rival_payador.webp",
			"wink":  "res://assets/layers/payador_wink.webp",
			"brows": "res://assets/layers/payador_wink.webp",
			"shout": "res://assets/layers/payador_shout.webp",
			"play":  "res://assets/layers/payador_play.webp",
			"angry": "res://assets/layers/payador_angry.webp"
		},
		"story": "Le cosieron la boca. Igual canta.",
		"stake": "En juego: La copla prohibida y 8 oros.",
		"antes_line": "Canto lo que vi y ya bastante me costó. Si querés saber, sentate.",
		"taunts": ["La guitarra ya sabe que perdés.", "Tirale un naipe a la copla, paisano."],
		"win_line": "Buscá al Matrero. Le lleva leña a uno que no se deja ver mucho. Y no le cantes nada de lo que escuchaste acá.",
		"lose_line": "Tu nombre ya me rima.",
		"bluff": 0.34, "agg": 0.52, "deception": 0.35, "style": "envidero"
	},
	"matrero": {
		"id": "matrero", "chapter": "Capítulo VI", "name": "Gaucho Matrero", "title": "Monte de Espinas",
		"target": 30, "reward": 9, "bg": "res://assets/layers/bg_matrero.jpg",
		"aspect": 1.0250, "accent": Color(0.28, 0.29, 0.23), "glow": Color(0.68, 0.55, 0.18, 0.09),
		"poses": {
			"idle":  "res://assets/layers/rival_matrero.webp",
			"wink":  "res://assets/layers/matrero_wink.webp",
			"brows": "res://assets/layers/matrero_wink.webp",
			"shout": "res://assets/layers/matrero_shout.webp",
			"play":  "res://assets/layers/matrero_play.webp",
			"angry": "res://assets/layers/matrero_angry.webp"
		},
		"story": "Se arranca la marca y le vuelve a salir.",
		"stake": "En juego: El rumbo a la tapera y 9 oros.",
		"antes_line": "No rezo, no firmo y no duermo tranquilo. Sentate, si ya llegaste hasta acá.",
		"taunts": ["En el monte el que duda muere.", "Mostrá si tenés acero o pura lengua."],
		"win_line": "No tenés marca. La Bruja te conoce desde antes de que tuvieras nombre. Andá a verla.",
		"lose_line": "Andá nomás. Ya te van a venir a buscar.",
		"bluff": 0.50, "agg": 0.72, "deception": 0.42, "style": "matrero"
	},
	"bruja": {
		"id": "bruja", "chapter": "Capítulo VII", "name": "La Bruja del Monte", "title": "Tapera del Monte",
		"target": 30, "reward": 10, "bg": "res://assets/layers/bg_bruja.jpg",
		"aspect": 0.925, "accent": Color(0.42, 0.16, 0.44), "glow": Color(0.76, 0.34, 0.85, 0.12),
		"poses": {
			"idle":  "res://assets/layers/rival_bruja.webp",
			"wink":  "res://assets/layers/bruja_wink.webp",
			"brows": "res://assets/layers/bruja_wink.webp",
			"shout": "res://assets/layers/bruja_shout.webp",
			"play":  "res://assets/layers/bruja_play.webp",
			"angry": "res://assets/layers/bruja_angry.webp"
		},
		"story": "Te vio nacer. Sabe lo que tu madre pagó.",
		"stake": "En juego: La verdad sobre tu nombre y 10 oros.",
		"antes_line": "Te recibí yo. Eras chiquito y llorabas fuerte. Tu madre me hizo jurar que no iba a decir nada.",
		"taunts": ["Las velas no mienten, paisano... y la tuya ya está chisporroteando.", "¿Te asustó el humo o se te acabaron las cartas buenas?"],
		"win_line": "No estás en la libreta. Tu madre no te entregó. La cuenta que te tocaba la cargó ella. Y ahora hay uno abajo que quiere saber qué vas a hacer con eso.",
		"lose_line": "Volvé cuando aguantes saberlo.",
		"bluff": 0.36, "agg": 0.68, "deception": 0.44, "style": "envidero"
	},
	"mandinga": {
		"id": "mandinga", "chapter": "Capítulo VIII", "name": "Mandinga", "title": "La Salamanca",
		"target": 30, "reward": 12, "bg": "res://assets/layers/bg_mandinga.jpg",
		"aspect": 0.8839, "accent": Color(0.58, 0.07, 0.13), "glow": Color(0.83, 0.10, 0.15, 0.14),
		"poses": {
			"idle":  "res://assets/layers/rival_mandinga.webp",
			"wink":  "res://assets/layers/mandinga_wink.webp",
			"brows": "res://assets/layers/mandinga_wink.webp",
			"shout": "res://assets/layers/mandinga_shout.webp",
			"play":  "res://assets/layers/mandinga_play.webp",
			"angry": "res://assets/layers/mandinga_angry.webp"
		},
		"story": "Abajo lo esperan. Arriba le pusieron todos los nombres malos.",
		"stake": "En juego: La llave negra y 12 oros.",
		"antes_line": "Todos bajan a pedirme algo. Yo no regalo nada. Pero vos no venís a pedir, ¿no? Venís a buscar a tu madre.",
		"taunts": ["¿Sentís el calor? Ya es tu hora.", "Todo el mundo cree que yo inventé la deuda... qué risa."],
		"win_line": "¿Cómo le dicen ustedes al que les cobra, cuando rezan antes de dormir? Tata... Claro. Yo le discutí una cuenta hace mucho. Después él contó la historia como le convenía. Tomá la llave. Y cuando lo veas, no confundas que te hable con cariño con que te quiera bien.",
		"lose_line": "Quedate un rato. Acá abajo no se oye la campana.",
		"bluff": 0.42, "agg": 0.76, "deception": 0.48, "style": "tramposo"
	},
	"tata": {
		"id": "tata", "chapter": "Capítulo IX — Final", "name": "El Tata", "title": "Estancia del Cielo Negro",
		"target": 30, "reward": 0, "bg": "res://assets/layers/bg_tata.jpg",
		"aspect": 0.9161, "accent": Color(0.41, 0.37, 0.23), "glow": Color(0.84, 0.63, 0.34, 0.11),
		"poses": {
			"idle":  "res://assets/layers/rival_tata.webp",
			"wink":  "res://assets/layers/tata_wink.webp",
			"brows": "res://assets/layers/tata_wink.webp",
			"shout": "res://assets/layers/tata_shout.webp",
			"play":  "res://assets/layers/tata_play.webp",
			"angry": "res://assets/layers/tata_angry.webp"
		},
		"story": "Tiene el mate listo, como si te conociera de siempre.",
		"stake": "En juego: Tu madre y todos los que caminan.",
		"antes_line": "Pasá, criatura. ¿Quién te dijo que esto era un castigo? Acá nadie pasa hambre, nadie se pierde. Tu madre está acá. Dame un nombre y te quedás con ella.",
		"ventaja_line": "Yo repartí este mazo antes de que hubiera noche.",
		"taunts": ["Ricos, reyes, patriotas y gauchos... todos trabajan para mi estancia.", "Inclinate ante la escritura eterna."],
		"win_line": "¿Y quién los va a cuidar?",
		"lose_line": "Ahora sí. ¿Cómo te anoto?",
		"bluff": 0.28, "agg": 0.84, "deception": 0.22, "style": "calculador"
	}
}

# Camino de Postas: 1 duelo previo antes de cada jefe (18 mesas en total)
const CAMPAIGN_NODES := [
	{
		"base": "pulpero", "is_boss": false, "chapter": "Posta I", "name": "El Parroquiano",
		"title": "Mesa de la Entrada", "target": 15, "reward": 3, "tint": Color(1, 1, 1),
		"sprite": "res://assets/layers/posta_parroquiano.webp", "aspect": 0.7464,
		"story": "Juega de espaldas a la puerta. No quiere ver quién pasa.",
		"stake": "Recompensa: 3 oros y paso al Pulpero.",
		"bluff": 0.18, "agg": 0.28, "deception": 0.08, "style": "conservador"
	},
	{"base": "pulpero", "is_boss": true},
	{
		"base": "caballero", "is_boss": false, "chapter": "Posta II", "name": "La Dama del Abanico",
		"title": "Antesala del Salón", "target": 15, "reward": 4, "tint": Color(1, 1, 1),
		"sprite": "res://assets/layers/posta_dama.webp", "aspect": 0.75,
		"story": "En su antesala no se habla de los que caminan.",
		"stake": "Recompensa: 4 oros y paso al Caballero de Levita.",
		"bluff": 0.26, "agg": 0.34, "deception": 0.22, "style": "envidero"
	},
	{"base": "caballero", "is_boss": true},
	{
		"base": "oficial_realista", "is_boss": false, "chapter": "Posta III", "name": "Soldado Realista",
		"title": "Guardia del Camino", "target": 15, "reward": 4, "tint": Color(1, 1, 1),
		"sprite": "res://assets/layers/posta_realista.webp", "aspect": 0.75,
		"story": "Hace guardia desde hace años. Nadie vino a relevarlo.",
		"stake": "Recompensa: 4 oros y paso al Oficial Realista.",
		"bluff": 0.22, "agg": 0.44, "deception": 0.16, "style": "conservador"
	},
	{"base": "oficial_realista", "is_boss": true},
	{
		"base": "patriota", "is_boss": false, "chapter": "Posta IV", "name": "Miliciano Oriental",
		"title": "Puesto de Avanzada", "target": 15, "reward": 5, "tint": Color(1, 1, 1),
		"sprite": "res://assets/layers/posta_miliciano.webp", "aspect": 0.75,
		"story": "Ceba para seis. Toma él solo.",
		"stake": "Recompensa: 5 oros y paso al Comandante Patriota.",
		"bluff": 0.28, "agg": 0.48, "deception": 0.20, "style": "matrero"
	},
	{"base": "patriota", "is_boss": true},
	{
		"base": "payador", "is_boss": false, "chapter": "Posta V", "name": "El Resero",
		"title": "Huella del Cruce", "target": 15, "reward": 5, "tint": Color(1, 1, 1),
		"sprite": "res://assets/layers/posta_resero.webp", "aspect": 0.7464,
		"story": "Arrea de noche una tropa que no muge.",
		"stake": "Recompensa: 5 oros y paso al Payador Maldito.",
		"bluff": 0.28, "agg": 0.42, "deception": 0.20, "style": "envidero"
	},
	{"base": "payador", "is_boss": true},
	{
		"base": "matrero", "is_boss": false, "chapter": "Posta VI", "name": "El Rastreador",
		"title": "Orilla del Monte", "target": 15, "reward": 5, "tint": Color(1, 1, 1),
		"sprite": "res://assets/layers/posta_rastreador.webp", "aspect": 0.7179,
		"story": "No ve nada y no se le escapa una huella.",
		"stake": "Recompensa: 5 oros y paso al Gaucho Matrero.",
		"bluff": 0.38, "agg": 0.56, "deception": 0.28, "style": "matrero"
	},
	{"base": "matrero", "is_boss": true},
	{
		"base": "bruja", "is_boss": false, "chapter": "Posta VII", "name": "La Lechuza",
		"title": "Posta de la Tapera", "target": 15, "reward": 6, "tint": Color(1, 1, 1),
		"sprite": "res://assets/layers/posta_lechuza.webp", "aspect": 0.6750,
		"story": "Conoce la voz de tus muertos.",
		"stake": "Recompensa: 6 oros y paso a La Bruja del Monte.",
		"bluff": 0.32, "agg": 0.58, "deception": 0.34, "style": "envidero"
	},
	{"base": "bruja", "is_boss": true},
	{
		"base": "mandinga", "is_boss": false, "chapter": "Posta VIII", "name": "Diablo Menor",
		"title": "Boca de la Cueva", "target": 15, "reward": 6, "tint": Color(1, 1, 1),
		"sprite": "res://assets/layers/posta_diablo_menor.webp", "aspect": 0.6714,
		"story": "Cuida la cueva y se sobresalta con las campanas.",
		"stake": "Recompensa: 6 oros y paso a Mandinga.",
		"bluff": 0.36, "agg": 0.64, "deception": 0.35, "style": "tramposo"
	},
	{"base": "mandinga", "is_boss": true},
	{
		"base": "tata", "is_boss": false, "chapter": "Posta IX", "name": "Capataz de Hierro",
		"title": "Tranquera del Cielo", "target": 15, "reward": 8, "tint": Color(1, 1, 1),
		"sprite": "res://assets/layers/posta_capataz.webp", "aspect": 0.7054,
		"story": "Nadie cruza la tranquera sin su marca.",
		"stake": "Recompensa: 8 oros y duelo final contra El Tata.",
		"bluff": 0.26, "agg": 0.72, "deception": 0.18, "style": "calculador"
	},
	{"base": "tata", "is_boss": true}
]

const CLASSIC_BOSS_KEYS := ["pulpero", "caballero", "oficial_realista", "patriota", "payador", "matrero", "bruja", "mandinga", "tata"]

const SHOP_ITEMS := [
	{
		"id": "vela", "name": "Vela de San La Muerte", "cost": 4,
		"desc": "+1 tanto extra cada vez que ganás Truco, Retruco o Vale 4.",
		"lore": "La llama no se mueve ni cuando suena la campana."
	},
	{
		"id": "cinta", "name": "Cinta Roja", "cost": 3,
		"desc": "+2 puntos al tanto de Envido (máximo 33).",
		"lore": "Te la ataba tu madre cuando tenías fiebre."
	},
	{
		"id": "mate", "name": "Mate Amargo", "cost": 3,
		"desc": "Empezás la próxima batalla con +2 fósforos.",
		"lore": "Caliente, para acordarte de que estás vivo."
	}
]

var mode: String = "campaign"
var node_idx: int = 0
var max_node_idx: int = 0
var gold: int = 5
var relics: Dictionary = {"vela": false, "cinta": false, "mate_charges": 0}
var p_score: int = 0
var r_score: int = 0
var mano_is_player: bool = true
var turn: String = "player"
var p_hand: Array = []
var r_hand: Array = []
var p_played: Array = []
var r_played: Array = []
var cards_seen: Array = []
var baza_results: Array = []
var truco_level: int = 0
var truco_owner: String = ""
var envido_done: bool = false
var flor_done: bool = false
var envido_stack: Array = []
var envido_accept: int = 0
var envido_reject: int = 0
var pending: Dictionary = {}
var deferred_truco: Dictionary = {}
var hand_over: bool = false
var busy: bool = false

# Memoria de lectura de mentiras del jugador
var p_envido_calls: int = 0
var p_envido_wins: int = 0
var p_truco_calls: int = 0
var p_truco_weak_reveals: int = 0
var p_folds: int = 0
var player_bluffed_this_hand: bool = false

# Dynamic viewport dimensions (9:16 y Moto G72 20:9)
var vw: float = 720.0
var vh: float = 1280.0
var table_top: float = 580.0
var deck_pos: Vector2 = Vector2(26, 642)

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

var pose_textures: Dictionary = {}
var pose_reset_id: int = 0

# HUD Nodes
var hud_layer: Control
var flash_rect: ColorRect
var shout_speaker: Label
var shout_label: Label
var mano_badge: Label
var hand_reset_id: int = 0
var dealing: bool = false
const SAVE_PATH := "user://truco_sin_patron.cfg"
var scoreboard: Control
var stage_lbl: Label
var relic_lbl: Label
var dialogue_panel: PanelContainer
var dialogue_lbl: Label
var envido_panel: PanelContainer
var envido_title_lbl: Label
var envido_left_lbl: Label
var envido_right_lbl: Label
var envido_res_lbl: Label
var rival_reply_panel: PanelContainer
var rival_reply_speaker: Label
var rival_reply_text: Label
var rival_reply_id: int = 0
var dock: VBoxContainer
var overlay: Control

var p_card_views: Array = []
var r_card_views: Array = []
var played_views: Array = []
var idle_timer: Timer
var sena_timer: Timer
var taunt_idx: int = 0
var anim_t: float = 0.0
var rival_base_pos: Vector2 = Vector2.ZERO
var _fx_slam_tex: Texture2D = null
var _reveal_overlay: Control = null
var _reveal_id: int = 0
var _pending_end_reveal_txt: String = ""
var _pending_end_reveal_cards: Array = []
var _rival_anim_busy: bool = false
var hand_base_pos: Vector2 = Vector2.ZERO

# 1v1 Online
var online_target: int = 15
var practice_char_id: String = "sabri"
var practice_target: int = 15
var online_flor: bool = true
var online_peer_name: String = ""
var online_peer_is_web: bool = false
var online_peer_char_id: String = "toro"
var online_status_lbl: Label = null
var online_room_lbl: Label = null
var online_waiting_next_hand: bool = false
var _last_online_next_hand_pkt: Dictionary = {}
var online_hand_seq: int = 0
var online_guest_player_id: String = ""
var online_peer_player_id: String = ""
var online_state_rev: int = 0
var online_flor_waiting_by: String = ""
var online_resuming: bool = false
var _web_vis_cb: Variant = null
var online_exit_btn: Button
var online_mic_btn: Button
var online_listen_btn: Button
var online_emote_btn: Button
var _emote_overlay = null
var _active_cutscene = null
var _voice_chat_1v1: Node = null
var online_last_envido_over_truco: bool = false

func _ready() -> void:
	get_tree().set_quit_on_go_back(false)
	RenderingServer.set_default_clear_color(Color(0.05, 0.05, 0.08, 1.0))
	_compute_layout()
	_build_ui()
	_spawn_embers()
	if OS.has_feature("web"):
		_setup_web_visibility_hook()
	else:
		_schedule_app_update_check()
	idle_timer = Timer.new()
	idle_timer.wait_time = 9.0
	idle_timer.one_shot = false
	idle_timer.timeout.connect(_on_idle_taunt)
	add_child(idle_timer)

	sena_timer = Timer.new()
	sena_timer.wait_time = 5.2
	sena_timer.one_shot = false
	sena_timer.timeout.connect(_on_rival_sena_tick)
	_voice_chat_1v1 = load("res://scripts/VoiceChat.gd").new()
	add_child(_voice_chat_1v1)
	OnlineClient.room_joined.connect(_on_online_room_joined)
	OnlineClient.peer_ready.connect(_on_online_peer_ready)
	OnlineClient.game_message.connect(_on_online_game_msg)
	OnlineClient.status_changed.connect(_on_online_status)
	OnlineClient.connection_failed.connect(_on_online_error)
	add_child(sena_timer)

	get_viewport().size_changed.connect(_on_viewport_resized)
	_show_intro()

func _compute_layout() -> void:
	var vs: Vector2 = get_viewport_rect().size
	vw = maxf(720.0, vs.x)
	vh = maxf(1280.0, vs.y)
	table_top = vh * 0.455
	deck_pos = _deck_target_pos()

func _deck_target_pos() -> Vector2:
	# Cuando VOS sos mano: mazo a tu derecha (abajo-derecha).
	# Cuando el RIVAL es mano: mazo a su derecha (arriba-izquierda desde tu vista).
	if mano_is_player:
		return Vector2(vw - 122.0, table_top + 48.0)
	return Vector2(24.0, table_top + 28.0)

func _on_viewport_resized() -> void:
	_compute_layout()
	_apply_layout()

func _get_node_rival(idx: int) -> Dictionary:
	if mode == "campaign":
		var nd: Dictionary = CAMPAIGN_NODES[clampi(idx, 0, CAMPAIGN_NODES.size() - 1)]
		var base_key: String = nd["base"]
		var rv: Dictionary = BOSS_DATA[base_key].duplicate(true)
		rv["is_boss"] = bool(nd.get("is_boss", true))
		rv["tint"] = nd.get("tint", Color(1, 1, 1))
		if not bool(nd["is_boss"]):
			rv["chapter"] = nd["chapter"]
			rv["name"] = nd["name"]
			rv["title"] = nd["title"]
			rv["target"] = int(nd["target"])
			rv["reward"] = int(nd["reward"])
			rv["story"] = nd["story"]
			rv["stake"] = nd["stake"]
			rv["bluff"] = float(nd["bluff"])
			rv["agg"] = float(nd["agg"])
			rv["deception"] = float(nd["deception"])
			rv["style"] = nd["style"]
			if nd.has("sprite"):
				rv["poses"] = {"idle": str(nd["sprite"])}
			if nd.has("aspect"):
				rv["aspect"] = float(nd["aspect"])
		return rv
	else:
		var ck: String = CLASSIC_BOSS_KEYS[clampi(idx, 0, CLASSIC_BOSS_KEYS.size() - 1)]
		var crv: Dictionary = BOSS_DATA[ck].duplicate(true)
		crv["is_boss"] = true
		crv["tint"] = Color(1, 1, 1)
		crv["target"] = 15 if mode == "classic15" else 30
		return crv

func _rival_voice_id() -> String:
	if mode == "practice":
		return practice_char_id
	var rv: Dictionary = _rival()
	if str(rv.get("id", "")) == "online_sabri":
		return "sabri"
	if not bool(rv.get("is_boss", true)):
		var nm: String = str(rv.get("name", "")).to_lower()
		if "parroquiano" in nm: return "parroquiano"
		if "dama" in nm: return "bruja"
		if "resero" in nm: return "resero"
		if "rastreador" in nm: return "rastreador"
		if "lechuza" in nm: return "lechuza"
		if "diablo" in nm: return "diablo_menor"
		if "capataz" in nm: return "capataz"
	return str(rv.get("id", "pulpero"))

func _is_web_player() -> bool:
	return OS.has_feature("web")

func _my_display_name() -> String:
	return "Sabri" if (mode == "online" and OnlineClient.selected_char_id == "sabri") else "Matías"

func _my_avatar_path() -> String:
	var p: String = "res://assets/layers/protagonista_web_avatar.webp" if (mode == "online" and OnlineClient.selected_char_id == "sabri") else "res://assets/layers/protagonista_avatar.webp"
	if ResourceLoader.exists(p):
		return p
	return "res://assets/layers/protagonista_avatar.webp"

func _online_rival_dict() -> Dictionary:
	if online_peer_char_id == "sabri":
		var nm_w: String = online_peer_name if online_peer_name != "" else "Sabri"
		var base_w: String = "res://assets/layers/protagonista_web"
		return {
			"id": "online_sabri",
			"name": nm_w,
			"chapter": "1v1 ONLINE",
			"title": "Online · %s" % nm_w,
			"target": online_target,
			"reward": 0,
			"is_boss": false,
			"agg": 0.5,
			"bluff": 0.3,
			"deception": 0.25,
			"style": "equilibrado",
			"anim_style": "picaro",
			"story": "Duelo en vivo contra %s." % nm_w,
			"stake": "Por el honor",
			"accent": Color(0.86, 0.32, 0.34),
			"bg": "res://assets/layers/bg_pulperia.jpg",
			"glow": Color(0.95, 0.62, 0.24, 0.14),
			"tint": Color(1, 1, 1),
			"poses": {
				"idle": base_w + ".webp",
				"shout": base_w + "_shout.png",
				"wink": base_w + "_wink.png",
				"angry": base_w + "_angry.png",
				"play": base_w + "_play.png",
				"brows": base_w + "_brows.png",
			},
			"win_line": "¡Buena partida! ¿Sale revancha?",
			"lose_line": "¡Esta te la llevaste vos! ¿La revancha?",
		}
	var ch: Dictionary = OnlineRoster.get_by_id(online_peer_char_id)
	var nm: String = str(ch["name"]) if online_peer_name == "" or online_peer_name == "Matías" else ("%s (%s)" % [online_peer_name, str(ch["name"])])
	var cantos: Dictionary = ch.get("cantos", {})
	return {
		"id": str(ch["id"]),
		"name": nm,
		"chapter": "1v1 ONLINE",
		"title": "Online · %s" % nm,
		"target": online_target,
		"reward": 0,
		"is_boss": false,
		"agg": 0.5,
		"bluff": 0.3,
		"deception": 0.25,
		"style": str(ch.get("style", "equilibrado")),
		"anim_style": str(ch.get("anim_style", "canchero")),
		"cantos": cantos,
		"story": "Duelo en vivo contra %s." % nm,
		"stake": "Por el honor",
		"accent": ch.get("accent", Color(0.84, 0.55, 0.33)),
		"bg": "res://assets/layers/bg_pulperia.jpg",
		"glow": Color(0.95, 0.62, 0.24, 0.14),
		"tint": Color(1, 1, 1),
		"poses": ch["poses"],
		"win_line": str(cantos.get("win_line", "¡Buena partida! ¿Sale revancha?")),
		"lose_line": str(cantos.get("lose_line", "¡Esta te la llevaste vos! ¿La revancha?")),
	}

func _tutorial_rival_dict() -> Dictionary:
	return {
		"id": "gato_gaucho",
		"name": "El Gato Gaucho",
		"chapter": "PRÁCTICA · A 12",
		"title": "El Gato Gaucho",
		"target": 12,
		"reward": 0,
		"is_boss": false,
		"agg": 0.25,
		"bluff": 0.12,
		"deception": 0.15,
		"intel": 0.25,
		"style": "conservador",
		"story": "Un gato paisano que te enseña a jugar al Truco sin apuro.",
		"stake": "Práctica a 12 puntos",
		"accent": Color(0.81, 0.57, 0.35),
		"bg": "res://assets/layers/bg_pulperia.jpg",
		"glow": Color(0.84, 0.55, 0.33, 0.16),
		"tint": Color(1, 1, 1),
		"poses": {
			"idle": "res://assets/layers/gato_gaucho.webp",
			"shout": "res://assets/layers/gato_gaucho_shout.webp",
			"wink": "res://assets/layers/gato_gaucho_wink.webp",
			"angry": "res://assets/layers/gato_gaucho_shout.webp",
			"play": "res://assets/layers/gato_gaucho.webp",
			"brows": "res://assets/layers/gato_gaucho_wink.webp",
		},
		"win_line": "¡Muy bien, che! Ya le agarraste la mano al Truco.",
		"lose_line": "¡Miau! Por hoy gané yo, pero ya sabés jugar.",
	}

func _rival() -> Dictionary:
	if mode == "online":
		return _online_rival_dict()
	if mode == "practice":
		var _sp: String = online_peer_char_id
		var _sn: String = online_peer_name
		var _st: int = online_target
		online_peer_char_id = practice_char_id
		online_peer_name = ""
		online_target = practice_target
		var prv: Dictionary = _online_rival_dict()
		online_peer_char_id = _sp
		online_peer_name = _sn
		online_target = _st
		prv["chapter"] = "PRÁCTICA · A %d" % practice_target
		prv["title"] = "Práctica vs %s" % str(prv["name"])
		prv["story"] = "Mano a mano contra %s a %d puntos." % [str(prv["name"]), practice_target]
		prv["stake"] = "Práctica a %d puntos" % practice_target
		return prv
	if mode == "tutorial":
		return _tutorial_rival_dict()
	return _get_node_rival(node_idx)

func _total_nodes() -> int:
	return CAMPAIGN_NODES.size() if mode == "campaign" else CLASSIC_BOSS_KEYS.size()

# Sistema reutilizable de sprite sheets 4x4 (AtlasTexture) para personajes con hojas en assets/anim/
const SHEET_TIMINGS := {
	"truco":   [0.065,0.060,0.060,0.060,0.065,0.065,0.070,0.075,0.075,0.070,0.065,0.065,0.065,0.070,0.075,0.075],
	"habla":   [0.065,0.062,0.062,0.065,0.062,0.062,0.065,0.062,0.062,0.065,0.062,0.062,0.065,0.062,0.062,0.065],
	"enojo":   [0.065,0.060,0.060,0.065,0.060,0.060,0.065,0.070,0.070,0.065,0.065,0.065,0.070,0.070,0.075,0.075],
	"idle":    [0.105,0.100,0.095,0.095,0.095,0.095,0.095,0.100,0.105,0.100,0.095,0.095,0.095,0.095,0.100,0.105],
	"mesa":    [0.060,0.055,0.055,0.052,0.055,0.060,0.065,0.065,0.065,0.060,0.060,0.060,0.065,0.065,0.070,0.070],
	"festejo": [0.065,0.062,0.062,0.062,0.065,0.065,0.065,0.065,0.065,0.065,0.065,0.065,0.070,0.070,0.075,0.075],
}
var _rival_sheets: Dictionary = {}
var _using_unified_sheet: bool = false
var _sheet_active: String = ""
var _hub_char: String = ""
var _hub_sheets: Dictionary = {}
var _hub_state: String = "idle"
var _hub_frame_f: float = 0.0
var _hub_dir: float = 1.0
var _hub_cell_w: int = 240
var _hub_cell_h: int = 240
var _hub_atlas: AtlasTexture = null
const HUB_COLS: int = 4
const HUB_FRAMES: int = 16
var _sheet_frame: int = 0
var _sheet_dir: int = 1
var _sheet_timer: float = 0.0
var _sheet_loop: bool = false
var _sheet_atlas: AtlasTexture
var _sheet_cw: float = 360.0
var _sheet_ch: float = 480.0

var rival_sprite_xfade: TextureRect
var _rival_xfade_tw: Tween
var _rival_blink_timer: float = 3.2
var _rival_blinking: bool = false
var _rival_voice_sad_until: float = 0.0
var _rival_mat: ShaderMaterial = null
var _deal_stuck_timer: float = 0.0
var _rival_talk_timer: float = 0.0
var _rival_talk_phase: int = 0
var _rival_was_talking: bool = false

func _process(delta: float) -> void:
	anim_t += delta
	if not _hub_char.is_empty() and _hub_atlas != null and _hub_sheets.has(_hub_state) and rival_sprite != null and rival_sprite.visible and not overlay.visible:
		var _hi: int = 0
		if _hub_state != "idle":
			_hub_frame_f += delta * 18.0
			if _hub_frame_f >= float(HUB_FRAMES):
				_hub_frame_f = 0.0
				_hub_dir = 1.0
				_hub_state = "idle"
				if _hub_sheets.has("idle"):
					_hub_atlas.atlas = _hub_sheets["idle"]
				_hi = 0
			else:
				_hi = clampi(int(_hub_frame_f), 0, HUB_FRAMES - 1)
		else:
			_hub_frame_f += delta * 9.5 * _hub_dir
			if _hub_frame_f >= float(HUB_FRAMES - 1):
				_hub_frame_f = float(HUB_FRAMES - 1)
				_hub_dir = -1.0
			elif _hub_frame_f <= 0.0:
				_hub_frame_f = 0.0
				_hub_dir = 1.0
			_hi = clampi(int(_hub_frame_f), 0, HUB_FRAMES - 1)
		var _hpad: float = 2.0
		_hub_atlas.region = Rect2((_hi % HUB_COLS) * _hub_cell_w + _hpad, (_hi / HUB_COLS) * _hub_cell_h + _hpad, _hub_cell_w - _hpad * 2.0, _hub_cell_h - _hpad * 2.0)
		if rival_sprite.texture != _hub_atlas:
			rival_sprite.texture = _hub_atlas
		if rival_sprite.material != null:
			rival_sprite.material = null
		if rival_sprite_xfade != null and rival_sprite_xfade.visible:
			rival_sprite_xfade.visible = false
			rival_sprite_xfade.modulate.a = 0.0
	if rival_sprite != null and rival_sprite.visible and not overlay.visible:
		var rid: String = str(_rival().get("id", "pulpero"))
		var freq: float = 1.7
		var amp_y: float = 5.0
		var amp_x: float = 3.5
		var rot_amp: float = 0.85
		match rid:
			"parroquiano":
				freq = 1.5; amp_y = 6.0; amp_x = 9.0; rot_amp = 2.8
			"diablo_menor":
				freq = 3.1; amp_y = 7.0; amp_x = 5.5; rot_amp = 1.9
			"matrero":
				freq = 2.6; amp_y = 5.0; amp_x = 5.5; rot_amp = 1.3
			"bruja", "lechuza":
				freq = 1.35; amp_y = 8.0; amp_x = 4.0; rot_amp = 1.4
			"mandinga":
				freq = 1.45; amp_y = 7.0; amp_x = 3.5; rot_amp = 1.1
			"tata", "capataz":
				freq = 1.1; amp_y = 3.5; amp_x = 2.0; rot_amp = 0.45
			"resero", "rastreador":
				freq = 1.3; amp_y = 4.5; amp_x = 3.0; rot_amp = 0.7
			_:
				freq = 1.85; amp_y = 5.5; amp_x = 3.5; rot_amp = 1.0
		var bob_y: float = sin(anim_t * freq) * amp_y
		var sway_x: float = sin(anim_t * (freq * 0.5)) * amp_x
		if not busy and not _rival_anim_busy:
			var breath: float = sin(anim_t * (freq * 1.15))
			rival_sprite.pivot_offset = rival_sprite.size * Vector2(0.5, 0.88)
			if true:
				rival_sprite.scale = Vector2.ONE
				rival_sprite.position = rival_base_pos + Vector2(0.0, bob_y * 0.14)
				rival_sprite.rotation_degrees = 0.0
			else:
				rival_sprite.scale = Vector2(1.0 + breath * 0.008, 1.0 - breath * 0.011)
				rival_sprite.position = rival_base_pos + Vector2(sway_x, bob_y)
				rival_sprite.rotation_degrees = sin(anim_t * (freq * 0.48)) * rot_amp
			if rival_sprite_xfade != null:
				rival_sprite_xfade.position = rival_sprite.position
				rival_sprite_xfade.size = rival_sprite.size
				rival_sprite_xfade.pivot_offset = rival_sprite.pivot_offset
				rival_sprite_xfade.scale = rival_sprite.scale
				rival_sprite_xfade.rotation_degrees = rival_sprite.rotation_degrees
			# Lip-sync sincronizado con AudioManager.voice_player
			var is_rival_speaking: bool = (
				AudioManager.voice_player != null
				and AudioManager.voice_player.playing
				and ((rival_reply_panel != null and rival_reply_panel.visible) or (shout_label != null and shout_label.visible))
			)
			if _sheet_active == "idle" and is_rival_speaking and _rival_sheets.has("habla"):
				_play_sheet("habla", true)
			elif _sheet_active == "habla" and not is_rival_speaking:
				if _rival_sheets.has("idle"):
					_play_sheet("idle", true)
				else:
					_stop_sheet()
			elif _sheet_active != "":
				_sheet_timer -= delta
				if _sheet_timer <= 0.0:
					var durs: Array = SHEET_TIMINGS.get(_sheet_active, SHEET_TIMINGS["habla"])
					if _sheet_loop:
						var nxt: int = _sheet_frame + _sheet_dir
						if _sheet_active == "idle":
							nxt = (_sheet_frame + 1) % 16
						else:
							if nxt >= 16:
								_sheet_dir = -1
								nxt = 14
							elif nxt < 0:
								_sheet_dir = 1
								nxt = 1
						_sheet_frame = nxt
						_sheet_timer = float(durs[_sheet_frame])
						_apply_sheet_frame(_sheet_active, _sheet_frame)
					else:
						var nxt2: int = _sheet_frame + 1
						if nxt2 >= 16:
							if is_rival_speaking and _rival_sheets.has("habla"):
								_play_sheet("habla", true)
							elif _rival_sheets.has("idle"):
								_play_sheet("idle", true)
							else:
								_stop_sheet()
						else:
							_sheet_frame = nxt2
							_sheet_timer = float(durs[_sheet_frame])
							_apply_sheet_frame(_sheet_active, _sheet_frame)
			elif is_rival_speaking and _rival_sheets.has("habla"):
				_play_sheet("habla", true)
			elif _rival_sheets.has("idle"):
				_play_sheet("idle", true)
			elif is_rival_speaking and (pose_textures.has("shout_mid") or pose_textures.has("shout")):
				_rival_was_talking = true
				_rival_talk_timer -= delta
				if _rival_talk_timer <= 0.0:
					_rival_talk_timer = 0.11 + randf() * 0.05
					_rival_talk_phase = (_rival_talk_phase + 1) % 4
					var tk: String = "idle"
					if _rival_talk_phase == 1 and pose_textures.has("talk_mid"):
						tk = "talk_mid"
					elif _rival_talk_phase == 1 and pose_textures.has("shout_mid"):
						tk = "shout_mid"
					elif _rival_talk_phase == 2 and pose_textures.has("shout"):
						tk = "shout"
					elif _rival_talk_phase == 3 and pose_textures.has("shout_mid"):
						tk = "shout_mid"
					if anim_t < _rival_voice_sad_until:
						tk = "angry_mid" if (pose_textures.has("angry_mid") and _rival_talk_phase % 2 == 0) else ("angry" if pose_textures.has("angry") else tk)
					if _hub_char.is_empty() and pose_textures.has(tk):
						_xfade_rival_to(pose_textures[tk], 0.07)
				rival_sprite.position.y -= 3.0 if (_rival_talk_phase == 2) else 1.2
			elif _rival_was_talking:
				_rival_was_talking = false
				if _hub_char.is_empty() and pose_textures.has("idle"):
					_xfade_rival_to(pose_textures["idle"], 0.09)
			# Parpadeo periódico automático en idle
			if _hub_char.is_empty() and not _rival_blinking:
				_rival_blink_timer -= delta
				if _rival_blink_timer <= 0.0:
					_rival_blink_timer = randf_range(2.4, 4.6)
					var _mood_bk: String = ""
					var _mood_rest: String = "idle"
					if _rival_was_talking and rival_sprite != null:
						if pose_textures.has("angry_mid") and rival_sprite.texture == pose_textures["angry_mid"] and pose_textures.has("angry_mid_blink"):
							_mood_bk = "angry_mid_blink"
							_mood_rest = "angry_mid"
						elif pose_textures.has("angry") and rival_sprite.texture == pose_textures["angry"] and pose_textures.has("angry_blink"):
							_mood_bk = "angry_blink"
							_mood_rest = "angry"
					elif pose_textures.has("blink") and pose_textures.has("idle"):
						_mood_bk = "blink"
						_mood_rest = "idle"
					if not _mood_bk.is_empty():
						_rival_blinking = true
						var _m_dbl: bool = randf() < 0.22
						if rival_sprite_xfade != null:
							rival_sprite_xfade.visible = false
							rival_sprite_xfade.modulate.a = 0.0
						rival_sprite.texture = pose_textures[_mood_bk]
						get_tree().create_timer(0.18).timeout.connect(func():
							if rival_sprite != null and pose_textures.has(_mood_rest):
								rival_sprite.texture = pose_textures[_mood_rest]
							if _m_dbl and _mood_rest == "idle":
								get_tree().create_timer(0.11).timeout.connect(func():
									if rival_sprite != null and not _rival_was_talking and pose_textures.has("blink"):
										rival_sprite.texture = pose_textures["blink"]
										get_tree().create_timer(0.15).timeout.connect(func():
											if rival_sprite != null and not _rival_was_talking and pose_textures.has("idle"):
												rival_sprite.texture = pose_textures["idle"]
											_rival_blinking = false
										)
									else:
										_rival_blinking = false
								)
							else:
								_rival_blinking = false
						)
					elif not _rival_was_talking and pose_textures.has("blink") and pose_textures.has("idle"):
						_rival_blinking = true
						var dbl: bool = randf() < 0.22
						if rival_sprite_xfade != null:
							rival_sprite_xfade.visible = false
							rival_sprite_xfade.modulate.a = 0.0
						rival_sprite.texture = pose_textures["blink"]
						get_tree().create_timer(0.18).timeout.connect(func():
							if rival_sprite != null and not _rival_was_talking and not _rival_anim_busy and pose_textures.has("idle"):
								rival_sprite.texture = pose_textures["idle"]
							if dbl:
								get_tree().create_timer(0.11).timeout.connect(func():
									if rival_sprite != null and not _rival_was_talking and not _rival_anim_busy and pose_textures.has("blink"):
										rival_sprite.texture = pose_textures["blink"]
										get_tree().create_timer(0.15).timeout.connect(func():
											if rival_sprite != null and not _rival_was_talking and not _rival_anim_busy and pose_textures.has("idle"):
												rival_sprite.texture = pose_textures["idle"]
											_rival_blinking = false
										)
									else:
										_rival_blinking = false
								)
							else:
								_rival_blinking = false
						)
					else:
						_rival_blinking = true
						var ntw: Tween = create_tween()
						ntw.tween_property(rival_sprite, "scale:y", 0.968, 0.07)
						ntw.tween_property(rival_sprite, "scale:y", 1.0, 0.11)
						ntw.finished.connect(func(): _rival_blinking = false)
		if rival_cards_layer != null:
			rival_cards_layer.position = Vector2(sway_x * 1.25, bob_y * 1.15 + sin(anim_t * 2.5) * 1.6)

	var _candle_wave: float = clampf(0.5 + 0.30 * sin(anim_t * 7.3) + 0.20 * sin(anim_t * 17.1), 0.0, 1.0)
	if candle_glow != null:
		var gl: Color = _rival()["glow"]
		var f: float = gl.a + 0.04 * sin(anim_t * 7.3) + 0.025 * sin(anim_t * 17.1)
		candle_glow.color.a = clampf(f, 0.05, 0.22)
	if _rival_mat != null:
		_rival_mat.set_shader_parameter("u_time", anim_t)
		_rival_mat.set_shader_parameter("u_candle", _candle_wave)
	if dealing and not overlay.visible:
		_deal_stuck_timer += delta
		if _deal_stuck_timer > 1.8:
			_deal_stuck_timer = 0.0
			dealing = false
			busy = (turn != "player")
			for _cv in p_card_views:
				if is_instance_valid(_cv) and not _cv.face_up:
					_cv.flip_to(true, 0.12)
			_render_dock()
			if turn == "player":
				idle_timer.start()
	else:
		_deal_stuck_timer = 0.0

	if player_hand_fg != null and not overlay.visible:
		player_hand_fg.position = hand_base_pos + Vector2(sin(anim_t * 1.3) * 2.5, sin(anim_t * 2.1) * 3.5)

const RIVAL_LIVE_SHADER := """
shader_type canvas_item;
uniform float u_time = 0.0;
uniform float u_candle = 0.5;
uniform vec3 u_warm_tint = vec3(1.0, 0.86, 0.68);
uniform float u_breath_amp = 0.0085;
uniform float u_sway_amp = 0.0055;

void fragment() {
	vec2 uv = UV;
	// Waist anchored at uv.y = 1.0 so the character stays planted behind the table
	float height_mask = clamp(1.0 - uv.y, 0.0, 1.0);
	// Subtle chest breathing expansion around y = 0.58
	float breath = sin(u_time * 1.95);
	float chest_zone = smoothstep(0.22, 0.58, uv.y) * smoothstep(0.96, 0.62, uv.y);
	uv.x = (uv.x - 0.5) * (1.0 - breath * u_breath_amp * chest_zone) + 0.5;
	uv.y += breath * (u_breath_amp * 0.45) * height_mask;
	// Gentle upper-torso / head / hair sway
	float head_zone = smoothstep(0.75, 0.12, uv.y);
	uv.x += sin(u_time * 1.15) * u_sway_amp * head_zone;
	// Clamp gently so we never sample outside texture edges
	vec4 col = texture(TEXTURE, clamp(uv, vec2(0.002), vec2(0.998)));
	// Scene ambient warmth + subtle candlelight flicker (fixes 'paper cutout' look)
	float candle_hit = (0.28 + 0.72 * smoothstep(0.0, 0.85, uv.y)) * (0.88 + 0.22 * u_candle);
	vec3 lit = col.rgb * mix(vec3(0.84, 0.77, 0.70), u_warm_tint, 0.42 + 0.28 * u_candle) * candle_hit;
	// Soft table-edge contact shadow behind the wooden tabletop
	float contact = 1.0 - 0.44 * smoothstep(0.72, 1.0, uv.y);
	lit *= contact;
	// Subtle warm upward bounce from the table candle onto lower torso/face
	float bounce = smoothstep(0.32, 0.92, uv.y) * (0.04 + 0.05 * u_candle);
	lit += vec3(0.95, 0.58, 0.24) * bounce * col.a;
	// True alpha-edge rim light from the warm candle (kills the 'paper sticker' cutout feel)
	vec2 px = TEXTURE_PIXEL_SIZE * 2.5;
	float a_l = texture(TEXTURE, clamp(uv + vec2(-px.x, 0.0), vec2(0.002), vec2(0.998))).a;
	float a_r = texture(TEXTURE, clamp(uv + vec2(px.x, 0.0), vec2(0.002), vec2(0.998))).a;
	float a_d = texture(TEXTURE, clamp(uv + vec2(0.0, px.y), vec2(0.002), vec2(0.998))).a;
	float edge_mask = clamp((3.0 - (a_l + a_r + a_d)), 0.0, 1.0) * col.a;
	float rim_strength = edge_mask * smoothstep(0.10, 0.90, uv.y) * (0.18 + 0.22 * u_candle);
	lit += vec3(0.96, 0.56, 0.22) * rim_strength;
	// Subtle ambient vignette around silhouette & smoother bottom fade into the dark tabletop
	float bottom_fade = 1.0 - 0.58 * smoothstep(0.76, 1.0, uv.y);
	lit *= mix(1.0, bottom_fade, 0.85);
	COLOR = vec4(clamp(lit, 0.0, 1.0), col.a * (1.0 - 0.18 * smoothstep(0.92, 1.0, uv.y)));
}
"""

func _ensure_rival_live_shader() -> void:
	if _rival_mat == null:
		var sh: Shader = Shader.new()
		sh.code = RIVAL_LIVE_SHADER
		_rival_mat = ShaderMaterial.new()
		_rival_mat.shader = sh
	if not _hub_char.is_empty():
		if rival_sprite != null:
			rival_sprite.material = null
		if rival_sprite_xfade != null:
			rival_sprite_xfade.material = null
		return
	if rival_sprite != null:
		rival_sprite.material = _rival_mat
	if rival_sprite_xfade != null:
		rival_sprite_xfade.material = _rival_mat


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

	rival_sprite_xfade = TextureRect.new()
	rival_sprite_xfade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rival_sprite_xfade.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rival_sprite_xfade.mouse_filter = MOUSE_FILTER_IGNORE
	rival_sprite_xfade.modulate.a = 0.0
	rival_sprite_xfade.visible = false
	rival_root.add_child(rival_sprite_xfade)
	_ensure_rival_live_shader()

	rival_cards_layer = Control.new()
	rival_cards_layer.set_anchors_preset(PRESET_FULL_RECT)
	rival_cards_layer.mouse_filter = MOUSE_FILTER_IGNORE
	stage_root.add_child(rival_cards_layer)

	table_group = Control.new()
	table_group.set_anchors_preset(PRESET_FULL_RECT)
	table_group.mouse_filter = MOUSE_FILTER_IGNORE
	stage_root.add_child(table_group)

	table_sprite = TextureRect.new()
	var full_table: Texture2D = load("res://assets/layers/table_fg.webp") as Texture2D
	if full_table != null:
		var atlas: AtlasTexture = AtlasTexture.new()
		atlas.atlas = full_table
		var th: float = float(full_table.get_height())
		var tw: float = float(full_table.get_width())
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

	var deck_sh: Panel = Panel.new()
	deck_sh.position = Vector2(8, 12)
	deck_sh.size = Vector2(92, 132)
	deck_sh.mouse_filter = MOUSE_FILTER_IGNORE
	var dss: StyleBoxFlat = StyleBoxFlat.new()
	dss.bg_color = Color(0.03, 0.04, 0.05, 0.72)
	dss.set_corner_radius_all(7)
	deck_sh.add_theme_stylebox_override("panel", dss)
	deck_node.add_child(deck_sh)

	for off in [6.0, 3.0, 0.0]:
		var dk: TextureRect = TextureRect.new()
		dk.texture = load("res://assets/cards/card_back.jpg")
		dk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		dk.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		dk.position = Vector2(off, -off * 1.1)
		dk.size = Vector2(90, 130)
		dk.mouse_filter = MOUSE_FILTER_IGNORE
		deck_node.add_child(dk)

	mano_badge = Label.new()
	mano_badge.text = "MANO"
	mano_badge.position = Vector2(-6, 134)
	mano_badge.size = Vector2(108, 22)
	mano_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mano_badge.add_theme_color_override("font_color", Color(0.87, 0.71, 0.52))
	mano_badge.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
	mano_badge.add_theme_constant_override("shadow_offset_y", 2)
	mano_badge.add_theme_font_size_override("font_size", 14)
	mano_badge.mouse_filter = MOUSE_FILTER_IGNORE
	deck_node.add_child(mano_badge)

	cards_layer = Control.new()
	cards_layer.set_anchors_preset(PRESET_FULL_RECT)
	cards_layer.mouse_filter = MOUSE_FILTER_IGNORE
	stage_root.add_child(cards_layer)

	player_hand_fg = TextureRect.new()
	player_hand_fg.texture = load(_resolve_player_hand_path())
	player_hand_fg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	player_hand_fg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	player_hand_fg.size = Vector2(360, 385)
	player_hand_fg.modulate = Color(0.89, 0.85, 0.88, 0.96)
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

	scoreboard = MatchstickBoardScript.new()
	scoreboard.position = Vector2(18, 40)
	scoreboard.size = Vector2(vw - 36, 132)
	scoreboard.mouse_filter = MOUSE_FILTER_IGNORE
	hud_layer.add_child(scoreboard)

	stage_lbl = Label.new()
	stage_lbl.position = Vector2(0, 174)
	stage_lbl.size = Vector2(vw, 26)
	stage_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stage_lbl.add_theme_color_override("font_color", Color(0.89, 0.80, 0.65))
	stage_lbl.add_theme_font_size_override("font_size", 17)
	stage_lbl.mouse_filter = MOUSE_FILTER_IGNORE
	hud_layer.add_child(stage_lbl)

	relic_lbl = Label.new()
	relic_lbl.position = Vector2(0, 200)
	relic_lbl.size = Vector2(vw, 22)
	relic_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	relic_lbl.add_theme_color_override("font_color", Color(0.77, 0.57, 0.42))
	relic_lbl.add_theme_font_size_override("font_size", 14)
	relic_lbl.mouse_filter = MOUSE_FILTER_IGNORE
	hud_layer.add_child(relic_lbl)

	dialogue_panel = PanelContainer.new()
	dialogue_panel.visible = false
	dialogue_panel.mouse_filter = MOUSE_FILTER_IGNORE
	var dst: StyleBoxFlat = StyleBoxFlat.new()
	dst.bg_color = Color(0.07, 0.06, 0.08, 0.88)
	dst.border_color = Color(0.47, 0.43, 0.36, 0.85)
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
	dialogue_lbl.add_theme_color_override("font_color", Color(0.91, 0.85, 0.76))
	dialogue_lbl.add_theme_font_size_override("font_size", 18)
	dialogue_lbl.mouse_filter = MOUSE_FILTER_IGNORE
	dialogue_panel.add_child(dialogue_lbl)

	# Cartel estético de TANTO (Envido) en pergamino envejecido con tinta oscura
	envido_panel = PanelContainer.new()
	envido_panel.visible = false
	envido_panel.mouse_filter = MOUSE_FILTER_IGNORE
	var est: StyleBoxFlat = StyleBoxFlat.new()
	est.bg_color = Color(0.85, 0.76, 0.65, 0.97)
	est.border_color = Color(0.07, 0.05, 0.08, 1.0)
	est.set_border_width_all(4)
	est.set_corner_radius_all(10)
	est.shadow_color = Color(0, 0, 0, 0.80)
	est.shadow_size = 10
	est.content_margin_left = 18
	est.content_margin_right = 18
	est.content_margin_top = 12
	est.content_margin_bottom = 12
	envido_panel.add_theme_stylebox_override("panel", est)
	var evb: VBoxContainer = VBoxContainer.new()
	evb.add_theme_constant_override("separation", 6)
	evb.mouse_filter = MOUSE_FILTER_IGNORE
	envido_panel.add_child(evb)

	envido_title_lbl = Label.new()
	envido_title_lbl.text = "TANTO DEL ENVIDO"
	envido_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	envido_title_lbl.add_theme_color_override("font_color", Color(0.53, 0.09, 0.13))
	envido_title_lbl.add_theme_font_size_override("font_size", 18)
	envido_title_lbl.mouse_filter = MOUSE_FILTER_IGNORE
	evb.add_child(envido_title_lbl)

	var ehb: HBoxContainer = HBoxContainer.new()
	ehb.alignment = BoxContainer.ALIGNMENT_CENTER
	ehb.add_theme_constant_override("separation", 18)
	ehb.mouse_filter = MOUSE_FILTER_IGNORE
	evb.add_child(ehb)

	envido_left_lbl = Label.new()
	envido_left_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	envido_left_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	envido_left_lbl.add_theme_color_override("font_color", Color(0.07, 0.06, 0.08))
	envido_left_lbl.add_theme_font_size_override("font_size", 28)
	envido_left_lbl.mouse_filter = MOUSE_FILTER_IGNORE
	ehb.add_child(envido_left_lbl)

	envido_right_lbl = Label.new()
	envido_right_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	envido_right_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	envido_right_lbl.add_theme_color_override("font_color", Color(0.53, 0.09, 0.13))
	envido_right_lbl.add_theme_font_size_override("font_size", 28)
	envido_right_lbl.mouse_filter = MOUSE_FILTER_IGNORE
	ehb.add_child(envido_right_lbl)

	envido_res_lbl = Label.new()
	envido_res_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	envido_res_lbl.add_theme_color_override("font_color", Color(0.16, 0.13, 0.10))
	envido_res_lbl.add_theme_font_size_override("font_size", 19)
	envido_res_lbl.mouse_filter = MOUSE_FILTER_IGNORE
	evb.add_child(envido_res_lbl)
	hud_layer.add_child(envido_panel)

	# Cartel dedicado para respuestas del rival (siempre legible aunque juegues sin sonido!)
	rival_reply_panel = PanelContainer.new()
	rival_reply_panel.visible = false
	rival_reply_panel.mouse_filter = MOUSE_FILTER_IGNORE
	var rrst: StyleBoxFlat = StyleBoxFlat.new()
	rrst.bg_color = Color(0.08, 0.05, 0.09, 0.94)
	rrst.border_color = Color(0.95, 0.62, 0.24, 0.95)
	rrst.set_border_width_all(3)
	rrst.set_corner_radius_all(8)
	rrst.shadow_color = Color(0, 0, 0, 0.85)
	rrst.shadow_size = 8
	rrst.content_margin_left = 18
	rrst.content_margin_right = 18
	rrst.content_margin_top = 8
	rrst.content_margin_bottom = 8
	rival_reply_panel.add_theme_stylebox_override("panel", rrst)
	var rvb: VBoxContainer = VBoxContainer.new()
	rvb.add_theme_constant_override("separation", 2)
	rvb.mouse_filter = MOUSE_FILTER_IGNORE
	rival_reply_panel.add_child(rvb)

	rival_reply_speaker = Label.new()
	rival_reply_speaker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rival_reply_speaker.add_theme_color_override("font_color", Color(0.86, 0.69, 0.61))
	rival_reply_speaker.add_theme_font_size_override("font_size", 15)
	rival_reply_speaker.mouse_filter = MOUSE_FILTER_IGNORE
	rvb.add_child(rival_reply_speaker)

	rival_reply_text = Label.new()
	rival_reply_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rival_reply_text.add_theme_color_override("font_color", Color(1.0, 0.42, 0.30))
	rival_reply_text.add_theme_font_size_override("font_size", 32)
	rival_reply_text.mouse_filter = MOUSE_FILTER_IGNORE
	rvb.add_child(rival_reply_text)
	hud_layer.add_child(rival_reply_panel)

	dock = VBoxContainer.new()
	dock.alignment = BoxContainer.ALIGNMENT_END
	dock.add_theme_constant_override("separation", 8)
	dock.mouse_filter = MOUSE_FILTER_IGNORE
	hud_layer.add_child(dock)

	online_exit_btn = Button.new()
	_apply_btn_icon(online_exit_btn, "close_x", "X")
	online_exit_btn.position = Vector2(vw - 56, 186)
	online_exit_btn.size = Vector2(40, 34)
	online_exit_btn.visible = false
	if online_mic_btn != null:
		online_mic_btn.visible = false
		online_mic_btn.text = "MIC OFF"
	if online_listen_btn != null:
		online_listen_btn.visible = false
		_apply_btn_icon(online_listen_btn, "speaker_on", "ON")
	if online_emote_btn != null:
		online_emote_btn.visible = false
	if _emote_overlay != null:
		_emote_overlay.set_enabled(false)
		if _voice_chat_1v1 != null:
			_voice_chat_1v1.stop_session()
	online_exit_btn.add_theme_font_size_override("font_size", 18)
	online_exit_btn.add_theme_color_override("font_color", Color(0.92, 0.82, 0.76))
	var eb_sb: StyleBoxFlat = StyleBoxFlat.new()
	eb_sb.bg_color = Color(0.24, 0.12, 0.20, 0.85)
	eb_sb.border_color = Color(0.76, 0.54, 0.44, 0.75)
	eb_sb.set_border_width_all(1)
	eb_sb.set_corner_radius_all(8)
	online_exit_btn.add_theme_stylebox_override("normal", eb_sb)
	online_exit_btn.pressed.connect(func():
		if mode == "online":
			OnlineClient.clear_match_snapshot()
			OnlineClient.disconnect_room(true)
			mode = "campaign"
			online_guest_player_id = ""
			online_resuming = false
		_show_intro()
	)
	hud_layer.add_child(online_exit_btn)

	online_mic_btn = Button.new()
	online_mic_btn.text = "MIC OFF"
	online_mic_btn.position = Vector2(vw - 144, 186)
	online_mic_btn.size = Vector2(82, 34)
	online_mic_btn.z_index = 60
	online_mic_btn.visible = false
	online_mic_btn.add_theme_font_size_override("font_size", 13)
	online_mic_btn.add_theme_color_override("font_color", Color(0.95, 0.90, 0.80))
	var mb_sb: StyleBoxFlat = StyleBoxFlat.new()
	mb_sb.bg_color = Color(0.18, 0.16, 0.15, 0.88)
	mb_sb.border_color = Color(0.76, 0.58, 0.36, 0.80)
	mb_sb.set_border_width_all(1)
	mb_sb.set_corner_radius_all(8)
	online_mic_btn.add_theme_stylebox_override("normal", mb_sb)
	if _voice_chat_1v1 != null and _voice_chat_1v1.has_signal("mic_changed"):
		_voice_chat_1v1.mic_changed.connect(func(on: bool):
			if online_mic_btn != null:
				online_mic_btn.text = "MIC ON" if on else "MIC OFF"
				mb_sb.bg_color = Color(0.14, 0.46, 0.24, 0.92) if on else Color(0.18, 0.16, 0.15, 0.88)
		)
	online_mic_btn.pressed.connect(func():
		if _voice_chat_1v1 != null:
			var on: bool = _voice_chat_1v1.toggle_mic()
			online_mic_btn.text = "MIC ON" if on else "MIC OFF"
			mb_sb.bg_color = Color(0.14, 0.46, 0.24, 0.92) if on else Color(0.18, 0.16, 0.15, 0.88)
	)
	hud_layer.add_child(online_mic_btn)
	online_listen_btn = Button.new()
	_apply_btn_icon(online_listen_btn, "speaker_on", "ON")
	online_listen_btn.position = Vector2(vw - 194, 186)
	online_listen_btn.size = Vector2(44, 34)
	online_listen_btn.z_index = 60
	online_listen_btn.visible = false
	online_listen_btn.add_theme_font_size_override("font_size", 16)
	var lb_sb: StyleBoxFlat = StyleBoxFlat.new()
	lb_sb.bg_color = Color(0.14, 0.34, 0.42, 0.90)
	lb_sb.set_corner_radius_all(8)
	online_listen_btn.add_theme_stylebox_override("normal", lb_sb)
	if _voice_chat_1v1 != null and _voice_chat_1v1.has_signal("listen_changed"):
		_voice_chat_1v1.listen_changed.connect(func(on: bool):
			if online_listen_btn != null:
				_apply_btn_icon(online_listen_btn, "speaker_on" if on else "speaker_off", "ON" if on else "MUTE")
				lb_sb.bg_color = Color(0.14, 0.34, 0.42, 0.90) if on else Color(0.32, 0.16, 0.16, 0.90)
		)
	online_listen_btn.pressed.connect(func():
		if _voice_chat_1v1 != null:
			_voice_chat_1v1.toggle_listen()
	)
	hud_layer.add_child(online_listen_btn)

	online_emote_btn = Button.new()
	_apply_btn_icon(online_emote_btn, "skull", "EMOTE")
	online_emote_btn.position = Vector2(vw - 246, 186)
	online_emote_btn.size = Vector2(46, 34)
	online_emote_btn.z_index = 60
	online_emote_btn.visible = false
	online_emote_btn.add_theme_font_size_override("font_size", 18)
	online_emote_btn.add_theme_color_override("font_color", Color(0.98, 0.92, 0.78))
	var emb_sb := StyleBoxFlat.new()
	emb_sb.bg_color = Color(0.24, 0.14, 0.11, 0.88)
	emb_sb.border_color = Color(0.84, 0.64, 0.38, 0.82)
	emb_sb.set_border_width_all(1)
	emb_sb.set_corner_radius_all(8)
	online_emote_btn.add_theme_stylebox_override("normal", emb_sb)
	online_emote_btn.add_theme_stylebox_override("hover", emb_sb)
	online_emote_btn.add_theme_stylebox_override("pressed", emb_sb)
	online_emote_btn.pressed.connect(func():
		if _emote_overlay != null:
			_emote_overlay.toggle_picker()
	)
	hud_layer.add_child(online_emote_btn)

	_emote_overlay = EmoteOverlayScript.new()
	add_child(_emote_overlay)
	_emote_overlay.emote_selected.connect(func(eid: String):
		if mode != "online" or overlay.visible:
			return
		_emote_overlay.show_emote(eid, false)
		OnlineClient.send_game({"type": "emote", "emote": eid})
	)

	flash_rect = ColorRect.new()
	flash_rect.set_anchors_preset(PRESET_FULL_RECT)
	flash_rect.color = Color(0.70, 0.10, 0.15, 0.0)
	flash_rect.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(flash_rect)

	shout_speaker = Label.new()
	shout_speaker.size = Vector2(vw, 30)
	shout_speaker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	shout_speaker.add_theme_color_override("font_color", Color(0.92, 0.84, 0.68))
	shout_speaker.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
	shout_speaker.add_theme_constant_override("shadow_offset_y", 3)
	shout_speaker.add_theme_font_size_override("font_size", 20)
	shout_speaker.modulate.a = 0.0
	shout_speaker.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(shout_speaker)

	shout_label = Label.new()
	shout_label.size = Vector2(vw, 104)
	shout_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	shout_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	shout_label.pivot_offset = Vector2(vw * 0.5, 52)
	shout_label.add_theme_color_override("font_color", Color(0.87, 0.69, 0.50))
	shout_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	shout_label.add_theme_constant_override("shadow_offset_y", 5)
	shout_label.add_theme_font_size_override("font_size", 54)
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
	var rv: Dictionary = _rival()
	if false and _using_unified_sheet:
		var top_y: float = 186.0
		var full_h: float = maxf(table_top - top_y + 14.0, 380.0)
		rival_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		rival_sprite.size = Vector2(vw, full_h)
		rival_sprite.pivot_offset = Vector2(vw * 0.5, full_h * 0.88)
		rival_base_pos = Vector2(0.0, top_y)
		rival_sprite.position = rival_base_pos
		if rival_sprite_xfade != null:
			rival_sprite_xfade.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			rival_sprite_xfade.size = rival_sprite.size
			rival_sprite_xfade.position = rival_base_pos
	elif not _hub_char.is_empty():
		var h_aspect: float = float(_hub_cell_w) / maxf(1.0, float(_hub_cell_h))
		var rv_h: float = clampf(table_top * 0.98, 490.0, 620.0) if _hub_char == "parroquiano" else clampf(table_top * 0.88, 450.0, 590.0)
		var rv_w: float = rv_h * h_aspect
		var y_sink: float = 28.0 if _hub_char == "parroquiano" else 42.0
		rival_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		rival_sprite.size = Vector2(rv_w, rv_h)
		rival_sprite.pivot_offset = Vector2(rv_w * 0.5, rv_h * 0.92)
		rival_base_pos = Vector2((vw - rv_w) * 0.5, table_top - rv_h + y_sink)
		rival_sprite.position = rival_base_pos
		if rival_sprite_xfade != null:
			rival_sprite_xfade.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			rival_sprite_xfade.visible = false
			rival_sprite_xfade.modulate.a = 0.0
	else:
		var rv_h: float = clampf(table_top * 0.85, 430.0, 580.0)
		var aspect: float = float(rv.get("aspect", 0.90))
		var rv_w: float = rv_h * aspect
		rival_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		rival_sprite.size = Vector2(rv_w, rv_h)
		rival_sprite.pivot_offset = Vector2(rv_w * 0.5, rv_h * 0.88)
		rival_base_pos = Vector2((vw - rv_w) * 0.5, table_top - rv_h + 70.0)
		rival_sprite.position = rival_base_pos
		if rival_sprite_xfade != null:
			rival_sprite_xfade.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	table_sprite.position = Vector2(-10, table_top)
	table_sprite.size = Vector2(vw + 20, vh - table_top + 16)

	scoreboard.position = Vector2(14, 34)
	scoreboard.size = Vector2(vw - 28, 152)
	stage_lbl.position = Vector2(0, 190)
	stage_lbl.size = Vector2(vw, 26)
	relic_lbl.position = Vector2(0, 216)
	relic_lbl.size = Vector2(vw, 22)

	deck_pos = _deck_target_pos()
	deck_node.position = deck_pos
	hand_base_pos = Vector2(vw - 320.0, vh - 335.0)
	player_hand_fg.position = hand_base_pos

	dock.position = Vector2(18, vh - 460.0)
	dock.size = Vector2(215, 420.0)

	dialogue_panel.position = Vector2(44, table_top - 78.0)
	dialogue_panel.size = Vector2(vw - 88, 76)
	envido_panel.position = Vector2(56, table_top + 74.0)
	envido_panel.size = Vector2(vw - 112, 138)
	rival_reply_panel.position = Vector2(vw * 0.5 - 175.0, table_top - 178.0)
	rival_reply_panel.size = Vector2(350, 82)
	shout_speaker.position = Vector2(0, table_top - 134.0)
	shout_speaker.size = Vector2(vw, 30)
	shout_label.position = Vector2(0, table_top - 108.0)
	shout_label.size = Vector2(vw, 96)

func _load_rival_art() -> void:
	var rv: Dictionary = _rival()
	pose_textures.clear()
	_using_unified_sheet = false
	_hub_char = ""
	_hub_sheets.clear()
	_hub_state = "idle"
	_hub_frame_f = 0.0
	_hub_atlas = null
	var _hrid: String = str(rv.get("id", "")).to_lower()
	var _hidle: String = str(rv.get("poses", {}).get("idle", "")).to_lower()
	var _htarget: String = ""
	var _hstates: Array = []
	if mode == "campaign" and ("parroquiano" in _hidle or "parroquiano" in _hrid):
		_htarget = "parroquiano"
		_hub_cell_w = 240; _hub_cell_h = 240
		_hstates = ["idle", "enojo", "golpe", "grito", "habla"]
	elif ("sabri" in _hrid or "protagonista_web" in _hidle):
		_htarget = "sabri"
		_hub_cell_w = 208; _hub_cell_h = 280
		_hstates = ["idle", "habla", "grito", "enojo", "golpe", "tristeza", "wink"]
	if not _htarget.is_empty():
		for _hs in _hstates:
			var _hp: String = "res://assets/hub_anim/%s_%s.webp" % [_htarget, _hs]
			if ResourceLoader.exists(_hp):
				var _ht = load(_hp)
				if _ht is Texture2D:
					_hub_sheets[_hs] = _ht
		if _hub_sheets.has("idle"):
			_hub_char = _htarget
			_hub_atlas = AtlasTexture.new()
			_hub_atlas.atlas = _hub_sheets["idle"]
			_hub_atlas.region = Rect2(2, 2, _hub_cell_w - 4, _hub_cell_h - 4)
			if rival_sprite != null:
				rival_sprite.texture = _hub_atlas
				rival_sprite.material = null
				rival_sprite.visible = true
			if rival_sprite_xfade != null:
				rival_sprite_xfade.material = null
				rival_sprite_xfade.visible = false
				rival_sprite_xfade.modulate.a = 0.0
	var poses: Dictionary = rv.get("poses", {})
	for k in poses.keys():
		var path: String = str(poses[k])
		if ResourceLoader.exists(path):
			pose_textures[k] = load(path)
	# Postas y jefes de terror: solo cargamos sus archivos nuevos (evita mezclar/pisar con poses viejas del repo)
	var _is_posta: bool = poses.has("idle") and str(poses["idle"]).contains("posta_")
	var _terror_bosses: Array = ["pulpero", "caballero", "oficial_realista", "patriota", "payador", "matrero", "bruja", "mandinga", "tata"]
	var _is_boss_terror: bool = (str(rv.get("id", "")) in _terror_bosses)
	var _is_terror_set: bool = _is_posta or _is_boss_terror
	if _is_posta:
		var _ptm: String = str(poses["idle"]).replace(".webp", "_talk_mid.webp")
		if _ptm != str(poses["idle"]) and ResourceLoader.exists(_ptm):
			var _tm_tex = load(_ptm)
			pose_textures["talk_mid"] = _tm_tex
			pose_textures["shout_mid"] = _tm_tex
			pose_textures["shout"] = _tm_tex
	elif _is_boss_terror and poses.has("idle"):
		var _btm: String = str(poses["idle"]).replace(".webp", "_talk_mid.webp")
		if _btm != str(poses["idle"]) and ResourceLoader.exists(_btm):
			var _btm_tex = load(_btm)
			pose_textures["talk_mid"] = _btm_tex
			if not pose_textures.has("shout_mid"):
				pose_textures["shout_mid"] = _btm_tex
			if not pose_textures.has("angry_mid"):
				pose_textures["angry_mid"] = _btm_tex
	if not _is_terror_set and poses.has("angry") and not pose_textures.has("angry_mid"):
		var p_am: String = str(poses["angry"]).replace("_angry.webp", "_angry_mid.webp")
		if p_am != str(poses["angry"]) and ResourceLoader.exists(p_am):
			pose_textures["angry_mid"] = load(p_am)
	if not _is_terror_set and poses.has("shout") and not pose_textures.has("shout_mid"):
		var p_sm: String = str(poses["shout"]).replace("_shout.webp", "_shout_mid.webp")
		if p_sm != str(poses["shout"]) and ResourceLoader.exists(p_sm):
			pose_textures["shout_mid"] = load(p_sm)
	if not _is_terror_set and poses.has("slam") and not pose_textures.has("slam_windup"):
		var p_sw: String = str(poses["slam"]).replace("_slam.webp", "_slam_windup.webp")
		if p_sw != str(poses["slam"]) and ResourceLoader.exists(p_sw):
			pose_textures["slam_windup"] = load(p_sw)
	if poses.has("idle") and not pose_textures.has("blink"):
		var p_bl: String = str(poses["idle"]).replace(".webp", "_blink.webp")
		if p_bl != str(poses["idle"]) and ResourceLoader.exists(p_bl):
			pose_textures["blink"] = load(p_bl)
	if not _is_terror_set and poses.has("idle"):
		for _eb in ["angry_mid_blink", "angry_blink"]:
			if not pose_textures.has(_eb):
				var _p_eb: String = str(poses["idle"]).replace(".webp", "_" + _eb + ".webp")
				if _p_eb != str(poses["idle"]) and ResourceLoader.exists(_p_eb):
					pose_textures[_eb] = load(_p_eb)
	if not _is_terror_set and poses.has("idle"):
		var p_sm2: String = str(poses["idle"]).replace(".webp", "_shout_mid.webp")
		if p_sm2 != str(poses["idle"]) and ResourceLoader.exists(p_sm2):
			pose_textures["shout_mid"] = load(p_sm2)
	# Sprite sheet 4x3 unificado (12 frames: idle, blink, talk_mid, shout, wink, angry, talk_open, brows, slam_windup, slam, laugh, mazo)
	if false and poses.has("idle"):
		var _rid: String = str(rv.get("id", "")).to_lower()
		var _base_fn: String = str(poses["idle"]).get_file().get_basename().to_lower()
		var _ss_candidates: Array = []
		if "sabri" in _rid or _base_fn == "protagonista_web" or _base_fn == "sabri_base":
			_ss_candidates.append("sabri")
		elif "matias" in _rid or _base_fn == "protagonista":
			_ss_candidates.append("matias")
		_ss_candidates.append(_base_fn)
		for _sc in _ss_candidates:
			var _ss_path: String = "res://assets/spritesheets/%s_sheet.webp" % _sc
			if ResourceLoader.exists(_ss_path):
				var _ss_tex: Texture2D = load(_ss_path)
				if _ss_tex != null:
					pose_textures.clear()
					var _fw: float = _ss_tex.get_width() / 4.0
					var _fh: float = _ss_tex.get_height() / 3.0
					var _ss_keys: Array = [
						"idle", "blink", "talk_mid", "shout",
						"wink", "angry", "shout_mid", "brows",
						"slam_windup", "slam", "laugh", "mazo"
					]
					for _fi in range(_ss_keys.size()):
						var _at := AtlasTexture.new()
						_at.atlas = _ss_tex
						_at.region = Rect2((_fi % 4) * _fw, int(_fi / 4) * _fh, _fw, _fh)
						pose_textures[_ss_keys[_fi]] = _at
					pose_textures["angry_mid"] = pose_textures["brows"]
					pose_textures["play"] = pose_textures["talk_mid"]
					_using_unified_sheet = true
					_rival_sheets.clear()
					_sheet_active = ""
					break
		if not _using_unified_sheet:
			var p_tm2: String = str(poses["idle"]).replace(".webp", "_talk_mid.webp")
			if p_tm2 != str(poses["idle"]) and ResourceLoader.exists(p_tm2):
				pose_textures["talk_mid"] = load(p_tm2)
	if not _is_terror_set and poses.has("idle"):
		var p_sh: String = str(poses["idle"]).replace(".webp", "_shout.webp")
		if p_sh != str(poses["idle"]) and ResourceLoader.exists(p_sh):
			pose_textures["shout"] = load(p_sh)
	if not _is_terror_set:
		for act in ["play", "angry", "wink"]:
			if poses.has("idle") and not pose_textures.has(act):
				var p_ac: String = str(poses["idle"]).replace(".webp", "_" + act + ".webp")
				if p_ac != str(poses["idle"]) and ResourceLoader.exists(p_ac):
					pose_textures[act] = load(p_ac)
	var bg_path: String = str(rv.get("bg", ""))
	if bg_path != "" and ResourceLoader.exists(bg_path):
		bg_tex.texture = load(bg_path)
	candle_glow.color = rv["glow"]
	AudioManager.set_rival_profile(str(rv["id"]), bool(rv.get("is_boss", true)))
	rival_sprite.modulate = rv.get("tint", Color(1, 1, 1))
	if not _hub_char.is_empty() and _hub_atlas != null:
		rival_sprite.texture = _hub_atlas
		rival_sprite.material = null
		rival_sprite.visible = true
		if rival_sprite_xfade != null:
			rival_sprite_xfade.material = null
			rival_sprite_xfade.visible = false
			rival_sprite_xfade.modulate.a = 0.0
		_apply_layout()
	elif pose_textures.has("idle"):
		rival_sprite.texture = pose_textures["idle"]
		rival_sprite.visible = true
	else:
		rival_sprite.visible = false
	# Emi usa el mismo sistema de retratos + lip-sync que Leo y los jefes (sin sprite sheets)
	if str(rv.get("id", "")) == "emi":
		var emi_map := {
			"idle": "res://assets/layers/emi.webp",
			"blink": "res://assets/layers/emi_blink.webp",
			"talk_mid": "res://assets/layers/emi_talk_mid.webp",
			"shout_mid": "res://assets/layers/emi_shout_mid.webp",
			"shout": "res://assets/layers/emi_shout.webp",
			"angry_mid": "res://assets/layers/emi_angry_mid.webp",
			"angry": "res://assets/layers/emi_angry.webp",
			"slam_windup": "res://assets/layers/emi_slam_windup.webp",
			"slam": "res://assets/layers/emi_slam.webp",
			"play": "res://assets/layers/emi_play.webp",
			"wink": "res://assets/layers/emi_wink.webp",
			"brows": "res://assets/layers/emi_brows.webp",
			"shrug": "res://assets/layers/emi_shrug.webp",
		}
		for ek in emi_map.keys():
			var ep: String = str(emi_map[ek])
			if ResourceLoader.exists(ep):
				pose_textures[ek] = load(ep)
		if pose_textures.has("idle"):
			rival_sprite.texture = pose_textures["idle"]
			rival_sprite.visible = true
	if false and _using_unified_sheet:
		_rival_sheets.clear()
		_sheet_active = ""
		if rival_sprite != null:
			rival_sprite.material = null
		if rival_sprite_xfade != null:
			rival_sprite_xfade.material = null
	else:
		_ensure_rival_live_shader()
		_load_rival_sheets(str(rv.get("id", "")))
	_refresh_player_hand()
	_apply_layout()
	_sync_hud()

func _load_rival_sheets(cid: String) -> void:
	_rival_sheets.clear()
	_sheet_active = ""
	_sheet_frame = 0
	_sheet_dir = 1
	_sheet_timer = 0.0
	_sheet_loop = false
	if cid == "emi":
		return
	for kind in ["truco", "habla", "enojo", "idle", "mesa", "festejo"]:
		var sp: String = "res://assets/anim/%s_%s_sheet.webp" % [cid, kind]
		if ResourceLoader.exists(sp):
			var tex: Texture2D = load(sp)
			if tex != null:
				_rival_sheets[kind] = tex
	if _sheet_atlas == null:
		_sheet_atlas = AtlasTexture.new()

func _apply_sheet_frame(kind: String, idx: int) -> void:
	if not _rival_sheets.has(kind) or rival_sprite == null:
		return
	var tex: Texture2D = _rival_sheets[kind]
	var cw: float = tex.get_width() / 4.0
	var ch: float = tex.get_height() / 4.0
	var c: int = idx % 4
	var r: int = idx / 4
	_sheet_atlas.atlas = tex
	_sheet_atlas.region = Rect2(c * cw, r * ch, cw, ch)
	if rival_sprite_xfade != null:
		rival_sprite_xfade.visible = false
		rival_sprite_xfade.modulate.a = 0.0
	rival_sprite.texture = _sheet_atlas

func _play_sheet(kind: String, loop_pingpong: bool = false) -> bool:
	if not _rival_sheets.has(kind):
		return false
	_sheet_active = kind
	_sheet_frame = 0
	_sheet_dir = 1
	_sheet_loop = loop_pingpong
	var durs: Array = SHEET_TIMINGS.get(kind, SHEET_TIMINGS["habla"])
	_sheet_timer = float(durs[0])
	_apply_sheet_frame(kind, 0)
	return true

func _stop_sheet() -> void:
	if _sheet_active == "":
		return
	_sheet_active = ""
	_sheet_loop = false
	if rival_sprite != null and pose_textures.has("idle"):
		rival_sprite.texture = pose_textures["idle"]

func _xfade_rival_to(next_tex: Texture2D, fade_dur: float = 0.11) -> void:
	if not _hub_char.is_empty():
		if rival_sprite_xfade != null:
			rival_sprite_xfade.visible = false
			rival_sprite_xfade.modulate.a = 0.0
		return
	if rival_sprite == null or next_tex == null:
		return
	if rival_sprite.texture == next_tex:
		return
	if rival_sprite_xfade == null or rival_sprite.texture == null or fade_dur <= 0.01:
		rival_sprite.texture = next_tex
		return
	if _rival_xfade_tw != null and _rival_xfade_tw.is_running():
		_rival_xfade_tw.kill()
	rival_sprite_xfade.texture = rival_sprite.texture
	rival_sprite_xfade.position = rival_sprite.position
	rival_sprite_xfade.size = rival_sprite.size
	rival_sprite_xfade.pivot_offset = rival_sprite.pivot_offset
	rival_sprite_xfade.scale = rival_sprite.scale
	rival_sprite_xfade.rotation_degrees = rival_sprite.rotation_degrees
	rival_sprite_xfade.modulate = Color(rival_sprite.modulate.r, rival_sprite.modulate.g, rival_sprite.modulate.b, 1.0)
	rival_sprite_xfade.visible = true
	rival_sprite.texture = next_tex
	_rival_xfade_tw = create_tween()
	_rival_xfade_tw.tween_property(rival_sprite_xfade, "modulate:a", 0.0, fade_dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_rival_xfade_tw.tween_callback(func():
		if rival_sprite_xfade != null:
			rival_sprite_xfade.visible = false
	)

func _set_rival_pose(pose: String, revert_after: float = 0.0, voice_key: String = "") -> void:
	if not rival_sprite.visible:
		return
	if not _hub_char.is_empty() and _hub_atlas != null:
		var _hmap: String = "idle"
		match pose:
			"angry", "angry_mid": _hmap = "enojo"
			"slam", "slam_windup", "play": _hmap = "golpe"
			"shout", "shout_mid": _hmap = "grito"
			"talk_mid", "talk_open": _hmap = "habla"
			"shrug": _hmap = "tristeza" if _hub_sheets.has("tristeza") else "enojo"
			"wink", "brows": _hmap = "wink" if _hub_sheets.has("wink") else "habla"
			_: _hmap = "idle"
		if _hmap != "idle" and _hub_sheets.has(_hmap):
			_hub_state = _hmap
			_hub_frame_f = 0.0
			_hub_atlas.atlas = _hub_sheets[_hmap]
		return
	var target_pose: String = pose if pose_textures.has(pose) else "idle"
	if not pose_textures.has(target_pose):
		return
	pose_reset_id += 1
	var my_id: int = pose_reset_id
	if (pose == "slam" or pose == "play") and (_play_sheet("mesa", false) or _play_sheet("truco", false)):
		return
	elif pose == "shout":
		var is_truco_call: bool = voice_key in ["p_truco", "voz_truco", "voz_retruco", "voz_vale4"]
		if is_truco_call and _play_sheet("truco", false):
			return
		elif _play_sheet("habla", true):
			return
		elif _play_sheet("truco", false):
			return
	elif pose == "angry" and _play_sheet("enojo", false):
		return
	elif (pose == "wink" or pose == "laugh") and _play_sheet("festejo", false):
		return
	elif pose == "idle":
		if _rival_sheets.has("idle"):
			if _sheet_active != "idle":
				_play_sheet("idle", true)
			return
		elif _sheet_active != "" and not _sheet_loop:
			_stop_sheet()
			return
	var mid_key: String = ""
	if target_pose == "angry" and pose_textures.has("angry_mid"):
		mid_key = "angry_mid"
	elif target_pose == "slam" and pose_textures.has("slam_windup"):
		mid_key = "slam_windup"
	elif target_pose == "shout" and pose_textures.has("shout_mid"):
		mid_key = "shout_mid"
	elif target_pose == "idle" and pose_textures.has("blink") and randf() < 0.35:
		mid_key = "blink"
	if mid_key != "":
		_xfade_rival_to(pose_textures[mid_key], 0.07)
		get_tree().create_timer(0.085).timeout.connect(func():
			if my_id == pose_reset_id and pose_textures.has(target_pose):
				_xfade_rival_to(pose_textures[target_pose], 0.09)
		)
	else:
		_xfade_rival_to(pose_textures[target_pose], 0.11)
	var react_pose: String = pose if pose != "" else target_pose
	if react_pose != "idle":
		rival_sprite.pivot_offset = rival_sprite.size * 0.5
		var ptw: Tween = create_tween().set_parallel(true)
		ptw.tween_property(rival_sprite, "modulate:a", 0.86, 0.04)
		ptw.tween_property(rival_sprite, "scale", Vector2(1.045, 0.965), 0.06)
		ptw.chain().tween_property(rival_sprite, "modulate:a", 1.0, 0.12)
		ptw.parallel().tween_property(rival_sprite, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if react_pose == "wink":
			var wtw: Tween = create_tween()
			wtw.tween_property(rival_sprite, "scale", Vector2(1.06, 1.06), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			wtw.parallel().tween_property(rival_sprite, "rotation_degrees", 2.8, 0.12)
			wtw.tween_property(rival_sprite, "scale", Vector2(1.0, 1.0), 0.22).set_delay(0.28)
			wtw.parallel().tween_property(rival_sprite, "rotation_degrees", 0.0, 0.22).set_delay(0.28)
		elif react_pose == "brows":
			var base_y: float = rival_sprite.position.y
			var btw: Tween = create_tween()
			btw.tween_property(rival_sprite, "position:y", base_y - 16.0, 0.11).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			btw.parallel().tween_property(rival_sprite, "scale", Vector2(1.05, 1.05), 0.11)
			btw.tween_property(rival_sprite, "position:y", base_y, 0.20).set_delay(0.25)
			btw.parallel().tween_property(rival_sprite, "scale", Vector2(1.0, 1.0), 0.20).set_delay(0.25)
		elif react_pose == "angry":
			var base_x: float = rival_sprite.position.x
			var atw: Tween = create_tween()
			atw.tween_property(rival_sprite, "position:x", base_x - 8.0, 0.05)
			atw.tween_property(rival_sprite, "position:x", base_x + 8.0, 0.05)
			atw.tween_property(rival_sprite, "position:x", base_x - 5.0, 0.05)
			atw.tween_property(rival_sprite, "position:x", base_x, 0.06)
	if revert_after > 0.0 and target_pose != "idle":
		get_tree().create_timer(revert_after).timeout.connect(func():
			if my_id == pose_reset_id and pose_textures.has("idle"):
				var rev_mid: String = "angry_mid" if (target_pose == "angry" and pose_textures.has("angry_mid")) else ("slam_windup" if (target_pose == "slam" and pose_textures.has("slam_windup")) else ("shout_mid" if (target_pose == "shout" and pose_textures.has("shout_mid")) else ""))
				if rev_mid != "":
					_xfade_rival_to(pose_textures[rev_mid], 0.07)
					get_tree().create_timer(0.10).timeout.connect(func():
						if my_id == pose_reset_id and pose_textures.has("idle"):
							_xfade_rival_to(pose_textures["idle"], 0.09)
					)
				else:
					_xfade_rival_to(pose_textures["idle"], 0.09)
		)

func _spawn_embers() -> void:
	for i in range(18):
		var dot: ColorRect = ColorRect.new()
		var sz: float = randf_range(2.5, 5.5)
		dot.size = Vector2(sz, sz)
		dot.color = Color(1.0, randf_range(0.55, 0.85), 0.2, randf_range(0.35, 0.85))
		dot.mouse_filter = MOUSE_FILTER_IGNORE
		embers_layer.add_child(dot)
		_loop_ember(dot, true)

func _loop_ember(dot: ColorRect, first: bool) -> void:
	var start_x: float = randf_range(40.0, vw - 40.0)
	var start_y: float = randf_range(table_top - 120.0, vh - 60.0) if first else randf_range(table_top - 30.0, table_top + 160.0)
	dot.position = Vector2(start_x, start_y)
	var dur: float = randf_range(4.2, 8.0)
	var tw: Tween = create_tween().set_parallel(true)
	tw.tween_property(dot, "position:y", start_y - randf_range(260.0, 540.0), dur)
	tw.tween_property(dot, "position:x", start_x + randf_range(-65.0, 65.0), dur)
	tw.tween_property(dot, "modulate:a", 0.0, dur)
	tw.chain().tween_callback(func():
		dot.modulate.a = randf_range(0.45, 0.9)
		_loop_ember(dot, false)
	)

func _show_dialogue_text_only(txt: String, duration: float = 3.2) -> void:
	dialogue_lbl.text = txt
	dialogue_panel.visible = true
	dialogue_panel.modulate.a = 1.0
	var tw: Tween = create_tween()
	tw.tween_property(dialogue_panel, "modulate:a", 0.0, 0.4).set_delay(duration)
	tw.tween_callback(func():
		dialogue_panel.visible = false
	)

func _show_dialogue(txt: String, duration: float = 3.2, boss_id: String = "") -> void:
	var bid: String = boss_id if boss_id != "" else str(_rival().get("id", "pulpero"))
	var qlen: float = AudioManager.play_quote(bid, txt)
	var show_dur: float = maxf(duration, qlen + 0.5) if qlen > 0.0 else duration
	_show_dialogue_text_only(txt, show_dur)

func _show_rival_reply(txt: String, duration: float = 1.9) -> void:
	rival_reply_id += 1
	var my_id: int = rival_reply_id
	rival_reply_speaker.text = str(_rival()["name"]).to_upper()
	rival_reply_text.text = txt
	rival_reply_panel.visible = true
	rival_reply_panel.modulate.a = 1.0
	rival_reply_panel.scale = Vector2(0.86, 0.86)
	rival_reply_panel.pivot_offset = rival_reply_panel.size * 0.5
	var tw: Tween = create_tween()
	tw.tween_property(rival_reply_panel, "scale", Vector2(1.0, 1.0), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	get_tree().create_timer(duration).timeout.connect(func():
		if my_id == rival_reply_id:
			var ftw: Tween = create_tween()
			ftw.tween_property(rival_reply_panel, "modulate:a", 0.0, 0.25)
			ftw.tween_callback(func():
				if my_id == rival_reply_id:
					rival_reply_panel.visible = false
			)
	)

func _show_envido_card(pe: int, re: int, winner: String, pts: int) -> void:
	var r_nm: String = str(_rival()["name"]).to_upper()
	envido_left_lbl.text = "VOS\n%d" % pe
	envido_right_lbl.text = "%s\n%d" % [r_nm, re]
	if winner == "player":
		envido_res_lbl.text = "GANASTE EL TANTO (+%d)" % pts
	else:
		envido_res_lbl.text = "GANÓ %s (+%d)" % [r_nm, pts]
	envido_panel.visible = true
	envido_panel.modulate.a = 1.0
	var tw: Tween = create_tween()
	tw.tween_property(envido_panel, "modulate:a", 0.0, 0.35).set_delay(2.7)
	tw.tween_callback(func():
		envido_panel.visible = false
	)

func _rival_lean_in(do_slam: bool = true) -> void:
	if not rival_sprite.visible:
		return
	_rival_anim_busy = true
	rival_sprite.pivot_offset = rival_sprite.size * 0.5
	var ast: String = str(_rival().get("anim_style", "canchero"))
	var peak_sc: float = 1.12
	var peak_y: float = 24.0
	var tilt: float = 2.2
	var slam_ok: bool = do_slam
	var in_dur: float = 0.12
	if ast == "bravo":
		peak_sc = 1.18; peak_y = 32.0; tilt = 3.6; in_dur = 0.09
	elif ast == "tranqui":
		peak_sc = 1.05; peak_y = 10.0; tilt = 0.8; slam_ok = false; in_dur = 0.22
	elif ast == "picaro":
		peak_sc = 1.09; peak_y = 16.0; tilt = 4.2; in_dur = 0.11
	elif ast == "acelerado":
		peak_sc = 1.14; peak_y = 20.0; tilt = 5.0; in_dur = 0.07
	elif ast == "misterioso":
		peak_sc = 1.10; peak_y = 14.0; tilt = 0.4; slam_ok = false; in_dur = 0.28
	elif ast == "pesado":
		peak_sc = 1.13; peak_y = 28.0; tilt = 1.4; in_dur = 0.16
	var tw: Tween = create_tween()
	tw.tween_property(rival_sprite, "scale", Vector2(0.95, 0.96), 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(rival_sprite, "position:y", rival_base_pos.y - 8.0, 0.06)
	tw.tween_property(rival_sprite, "scale", Vector2(peak_sc, peak_sc), in_dur).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(rival_sprite, "position:y", rival_base_pos.y + peak_y, in_dur)
	tw.parallel().tween_property(rival_sprite, "rotation_degrees", randf_range(-tilt, tilt), in_dur)
	tw.tween_callback(func():
		if slam_ok:
			_table_slam(1.25 if ast == "bravo" else 1.0)
	)
	tw.tween_interval(0.30)
	tw.tween_property(rival_sprite, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(rival_sprite, "position:y", rival_base_pos.y, 0.24)
	tw.parallel().tween_property(rival_sprite, "rotation_degrees", 0.0, 0.24)
	tw.tween_callback(func(): _rival_anim_busy = false)

func _rival_recoil() -> void:
	if not rival_sprite.visible:
		return
	_rival_anim_busy = true
	rival_sprite.pivot_offset = rival_sprite.size * 0.5
	_set_rival_pose("angry", 1.35)
	var base_tint: Color = _rival().get("tint", Color(1, 1, 1))
	var tw: Tween = create_tween()
	tw.tween_property(rival_sprite, "position:x", rival_base_pos.x - 18.0, 0.05)
	tw.parallel().tween_property(rival_sprite, "rotation_degrees", -4.5, 0.05)
	tw.parallel().tween_property(rival_sprite, "modulate", Color(base_tint.r * 0.72, base_tint.g * 0.62, base_tint.b * 0.62, 1.0), 0.06)
	tw.tween_property(rival_sprite, "position:x", rival_base_pos.x + 15.0, 0.06)
	tw.parallel().tween_property(rival_sprite, "rotation_degrees", 3.5, 0.06)
	tw.tween_property(rival_sprite, "position:x", rival_base_pos.x - 9.0, 0.06)
	tw.parallel().tween_property(rival_sprite, "rotation_degrees", -1.8, 0.06)
	tw.tween_property(rival_sprite, "position:x", rival_base_pos.x, 0.09)
	tw.parallel().tween_property(rival_sprite, "rotation_degrees", 0.0, 0.09)
	tw.parallel().tween_property(rival_sprite, "modulate", base_tint, 0.18)
	tw.tween_callback(func(): _rival_anim_busy = false)


func _rival_laugh() -> void:
	if not rival_sprite.visible:
		return
	_rival_anim_busy = true
	rival_sprite.pivot_offset = rival_sprite.size * 0.5
	_set_rival_pose("wink", 1.25)
	var base_tint: Color = _rival().get("tint", Color(1, 1, 1))
	var tw: Tween = create_tween()
	for i in range(3):
		tw.tween_property(rival_sprite, "position:y", rival_base_pos.y - 12.0, 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(rival_sprite, "rotation_degrees", 3.2 if i % 2 == 0 else -3.2, 0.08)
		tw.parallel().tween_property(rival_sprite, "scale", Vector2(1.06, 0.96), 0.08)
		tw.tween_property(rival_sprite, "position:y", rival_base_pos.y + 4.0, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(rival_sprite, "scale", Vector2(0.98, 1.03), 0.09)
	tw.tween_property(rival_sprite, "position", rival_base_pos, 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(rival_sprite, "rotation_degrees", 0.0, 0.14)
	tw.parallel().tween_property(rival_sprite, "scale", Vector2.ONE, 0.14)
	tw.parallel().tween_property(rival_sprite, "modulate", base_tint, 0.14)
	tw.tween_callback(func(): _rival_anim_busy = false)

func _shake_table(strength: float = 6.0) -> void:
	var orig: Vector2 = stage_root.position
	var tw: Tween = create_tween()
	tw.tween_property(stage_root, "position", orig + Vector2(strength, strength * 0.7), 0.04)
	tw.tween_property(stage_root, "position", orig + Vector2(-strength * 0.8, -strength * 0.4), 0.04)
	tw.tween_property(stage_root, "position", orig, 0.06)

func _table_slam(strength: float = 1.0) -> void:
	if _fx_slam_tex == null and ResourceLoader.exists("res://assets/layers/fx_slam_ring.webp"):
		_fx_slam_tex = load("res://assets/layers/fx_slam_ring.webp")
	_shake_table(9.5 * strength)
	if stage_root != null:
		stage_root.pivot_offset = Vector2(vw * 0.5, vh * 0.5)
		var ztw: Tween = create_tween()
		ztw.tween_property(stage_root, "scale", Vector2(1.0 + 0.028 * strength, 1.0 + 0.028 * strength), 0.05).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		ztw.tween_property(stage_root, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if _fx_slam_tex != null and cards_layer != null:
		var ring: TextureRect = TextureRect.new()
		ring.texture = _fx_slam_tex
		ring.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ring.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ring.size = Vector2(300.0, 300.0)
		ring.pivot_offset = ring.size * 0.5
		ring.position = Vector2(vw * 0.5 - 150.0, table_top + 10.0)
		ring.scale = Vector2(0.28, 0.18)
		ring.modulate = Color(0.94, 0.84, 0.68, 0.92)
		ring.mouse_filter = MOUSE_FILTER_IGNORE
		cards_layer.add_child(ring)
		var rtw: Tween = create_tween().set_parallel(true)
		rtw.tween_property(ring, "scale", Vector2(1.55 * strength, 0.92 * strength), 0.34).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		rtw.tween_property(ring, "modulate:a", 0.0, 0.34).set_ease(Tween.EASE_IN)
		rtw.chain().tween_callback(func(): ring.queue_free())

func _pick_envido_cards(cards: Array) -> Array:
	if cards.size() <= 2:
		return cards.duplicate(true)
	var best_pair: Array = []
	var best_sum: int = -1
	for i in range(cards.size()):
		for j in range(i + 1, cards.size()):
			if str(cards[i].get("s", "")) == str(cards[j].get("s", "")):
				var vi: int = int(cards[i].get("n", 0))
				var vj: int = int(cards[j].get("n", 0))
				var ei: int = vi if vi <= 7 else 0
				var ej: int = vj if vj <= 7 else 0
				var sm: int = 20 + ei + ej
				if sm > best_sum:
					best_sum = sm
					best_pair = [cards[i], cards[j]]
	if not best_pair.is_empty():
		return best_pair
	# Sin palo repetido: mostrar solo la carta más alta para el tanto
	var best_one: Dictionary = cards[0]
	var best_v: int = int(cards[0].get("n", 0)) if int(cards[0].get("n", 0)) <= 7 else 0
	for c in cards:
		var cv: int = int(c.get("n", 0)) if int(c.get("n", 0)) <= 7 else 0
		if cv > best_v:
			best_v = cv
			best_one = c
	return [best_one]

func _reveal_rival_cards(header_text: String, duration: float = 2.4, cards_override: Array = []) -> void:
	_reveal_id += 1
	var my_rid: int = _reveal_id
	if _reveal_overlay != null and is_instance_valid(_reveal_overlay):
		_reveal_overlay.queue_free()
	_reveal_overlay = PanelContainer.new()
	_reveal_overlay.mouse_filter = MOUSE_FILTER_IGNORE
	var st: StyleBoxFlat = StyleBoxFlat.new()
	st.bg_color = Color(0.07, 0.07, 0.10, 0.92)
	st.border_color = Color(0.76, 0.54, 0.37, 0.95)
	st.set_border_width_all(2)
	st.set_corner_radius_all(12)
	st.content_margin_left = 14
	st.content_margin_right = 14
	st.content_margin_top = 10
	st.content_margin_bottom = 12
	_reveal_overlay.add_theme_stylebox_override("panel", st)
	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	vb.mouse_filter = MOUSE_FILTER_IGNORE
	_reveal_overlay.add_child(vb)
	var lbl: Label = Label.new()
	lbl.text = header_text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_color_override("font_color", Color(0.86, 0.71, 0.56))
	lbl.add_theme_font_size_override("font_size", 19)
	lbl.mouse_filter = MOUSE_FILTER_IGNORE
	vb.add_child(lbl)
	var hb: HBoxContainer = HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 10)
	hb.mouse_filter = MOUSE_FILTER_IGNORE
	vb.add_child(hb)
	var cards_to_show: Array = []
	if not cards_override.is_empty():
		for c in cards_override:
			cards_to_show.append(c)
	else:
		for c in r_played:
			cards_to_show.append(c)
		for c in r_hand:
			cards_to_show.append(c)
	for c in cards_to_show:
		var cv: CardView = CardView.new()
		cv.setup(c, true)
		cv.custom_minimum_size = Vector2(92, 136)
		cv.mouse_filter = MOUSE_FILTER_IGNORE
		hb.add_child(cv)
	var pw: float = maxf(320.0, float(cards_to_show.size()) * 104.0 + 36.0)
	_reveal_overlay.position = Vector2((vw - pw) * 0.5, table_top + 220.0)
	_reveal_overlay.size = Vector2(pw, 196.0)
	_reveal_overlay.scale = Vector2(0.84, 0.84)
	_reveal_overlay.pivot_offset = _reveal_overlay.size * 0.5
	_reveal_overlay.modulate.a = 0.0
	hud_layer.add_child(_reveal_overlay)
	var tw: Tween = create_tween().set_parallel(true)
	tw.tween_property(_reveal_overlay, "modulate:a", 1.0, 0.14)
	tw.tween_property(_reveal_overlay, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	get_tree().create_timer(duration).timeout.connect(func():
		if my_rid == _reveal_id and _reveal_overlay != null and is_instance_valid(_reveal_overlay):
			var ftw: Tween = create_tween()
			ftw.tween_property(_reveal_overlay, "modulate:a", 0.0, 0.25)
			ftw.tween_callback(func():
				if my_rid == _reveal_id and _reveal_overlay != null and is_instance_valid(_reveal_overlay):
					_reveal_overlay.queue_free()
					_reveal_overlay = null
			)
	)

func _hand_kick(is_bomb: bool = false) -> void:
	player_hand_fg.pivot_offset = player_hand_fg.size * Vector2(0.28, 0.85)
	var lift: Vector2 = Vector2(-38, -62) if is_bomb else Vector2(-26, -42)
	var push: Vector2 = Vector2(18, 20) if is_bomb else Vector2(10, 11)
	var rot_up: float = -11.0 if is_bomb else -7.5
	var rot_dn: float = 4.2 if is_bomb else 2.6
	var sc_up: Vector2 = Vector2(1.10, 1.07) if is_bomb else Vector2(1.06, 1.04)
	var tw: Tween = create_tween()
	tw.set_parallel(true)
	tw.tween_property(player_hand_fg, "position", hand_base_pos + lift, 0.08).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(player_hand_fg, "rotation_degrees", rot_up, 0.08).set_ease(Tween.EASE_OUT)
	tw.tween_property(player_hand_fg, "scale", sc_up, 0.08).set_ease(Tween.EASE_OUT)
	tw.chain().set_parallel(true)
	tw.tween_property(player_hand_fg, "position", hand_base_pos + push, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(player_hand_fg, "rotation_degrees", rot_dn, 0.09).set_ease(Tween.EASE_IN)
	tw.tween_property(player_hand_fg, "scale", Vector2(0.95, 0.95), 0.09)
	tw.chain().set_parallel(true)
	tw.tween_property(player_hand_fg, "position", hand_base_pos, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(player_hand_fg, "rotation_degrees", 0.0, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(player_hand_fg, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

var _ui_tex_gold: Texture2D = null
var _ui_tex_dark: Texture2D = null
var _ui_tex_panel: Texture2D = null

func _ensure_ui_textures() -> void:
	if _ui_tex_gold == null and ResourceLoader.exists("res://assets/ui/ui_btn_gold.webp"):
		_ui_tex_gold = load("res://assets/ui/ui_btn_gold.webp")
	if _ui_tex_dark == null and ResourceLoader.exists("res://assets/ui/ui_btn_dark.webp"):
		_ui_tex_dark = load("res://assets/ui/ui_btn_dark.webp")
	if _ui_tex_panel == null and ResourceLoader.exists("res://assets/ui/ui_panel_wood.webp"):
		_ui_tex_panel = load("res://assets/ui/ui_panel_wood.webp")

func _apply_ornate_style(b: Button, bg: Color, radius: int = 13) -> void:
	_ensure_ui_textures()
	var is_primary: bool = (bg.r >= 0.30 or bg.g >= 0.22)
	var tex: Texture2D = _ui_tex_gold if is_primary else _ui_tex_dark
	if tex != null:
		var st: StyleBoxTexture = StyleBoxTexture.new()
		st.texture = tex
		st.texture_margin_left = 26
		st.texture_margin_right = 26
		st.texture_margin_top = 18
		st.texture_margin_bottom = 18
		st.content_margin_left = 18
		st.content_margin_right = 18
		st.content_margin_top = 8
		st.content_margin_bottom = 10
		st.modulate_color = Color(0.96, 0.94, 0.91, 1.0)
		if is_primary:
			var ink_col := Color(0.08, 0.10, 0.16, 1.0)
			b.add_theme_color_override("font_color", ink_col)
			b.add_theme_color_override("font_hover_color", Color(0.05, 0.04, 0.04, 1.0))
			b.add_theme_color_override("font_pressed_color", Color(0.15, 0.09, 0.13, 1.0))
		b.add_theme_stylebox_override("normal", st)

		var hov: StyleBoxTexture = st.duplicate()
		hov.modulate_color = Color(1.00, 1.00, 1.00, 1.0)
		b.add_theme_stylebox_override("hover", hov)
		b.add_theme_stylebox_override("focus", hov)

		var prs: StyleBoxTexture = st.duplicate()
		prs.modulate_color = Color(0.80, 0.72, 0.62, 1.0)
		prs.content_margin_top = 10
		prs.content_margin_bottom = 8
		b.add_theme_stylebox_override("pressed", prs)

		var dis: StyleBoxTexture = st.duplicate()
		dis.modulate_color = Color(0.37, 0.41, 0.59, 0.75)
		b.add_theme_stylebox_override("disabled", dis)
	else:
		var fb: StyleBoxFlat = StyleBoxFlat.new()
		fb.bg_color = bg
		fb.border_color = Color(0.74, 0.55, 0.42, 0.94)
		fb.set_border_width_all(2)
		fb.set_corner_radius_all(radius)
		b.add_theme_stylebox_override("normal", fb)

	b.add_theme_color_override("font_color", Color(0.94, 0.89, 0.82))
	b.add_theme_color_override("font_hover_color", Color(0.94, 0.93, 0.92))
	b.add_theme_color_override("font_pressed_color", Color(0.86, 0.78, 0.65))
	b.add_theme_color_override("font_disabled_color", Color(0.62, 0.56, 0.48, 0.75))
	b.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.90))
	b.add_theme_constant_override("shadow_offset_x", 0)
	b.add_theme_constant_override("shadow_offset_y", 2)

func _make_wood_btn(label: String, tint: Color, cb: Callable) -> Button:
	var b: Button = Button.new()
	b.text = label
	b.custom_minimum_size = Vector2(210, 62)
	b.add_theme_font_size_override("font_size", 18)
	_apply_ornate_style(b, tint, 12)
	b.pressed.connect(cb)
	return b

func _make_btn(label: String, bg: Color, cb: Callable) -> Button:
	var b: Button = Button.new()
	b.text = label
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, 62)
	b.add_theme_font_size_override("font_size", 18)
	_apply_ornate_style(b, bg, 14)
	b.pressed.connect(cb)
	return b

func _clear_overlay() -> void:
	for c in overlay.get_children():
		c.queue_free()

const WEB_SAVE_KEY := "truco_sin_patron_save_v1"
const SAVE_BAK_PATH := "user://truco_sin_patron_bak.cfg"
const SAVE_JSON_PATH := "user://campaign_progress.json"

func _cfg_to_dict(path: String) -> Dictionary:
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(path) != OK:
		return {}
	return {
		"node_idx": int(cfg.get_value("run", "node_idx", 0)),
		"max_node_idx": int(cfg.get_value("run", "max_node_idx", 0)),
		"gold": int(cfg.get_value("run", "gold", 5)),
		"vela": bool(cfg.get_value("run", "vela", false)),
		"cinta": bool(cfg.get_value("run", "cinta", false)),
		"mate_charges": int(cfg.get_value("run", "mate_charges", 0)),
	}

func _save_is_meaningful(d: Dictionary) -> bool:
	if d.is_empty():
		return false
	return int(d.get("node_idx", 0)) > 0 or int(d.get("max_node_idx", 0)) > 0 or int(d.get("gold", 5)) != 5 or bool(d.get("vela", false)) or bool(d.get("cinta", false)) or int(d.get("mate_charges", 0)) > 0

func _pick_best_save() -> Dictionary:
	var candidates: Array = [
		_cfg_to_dict(SAVE_PATH),
		_cfg_to_dict(SAVE_BAK_PATH),
		_read_json_save(),
		_read_web_save(),
	]
	var best: Dictionary = {}
	var best_score: int = -1
	for c in candidates:
		if typeof(c) != TYPE_DICTIONARY or c.is_empty():
			continue
		var mn: int = int(c.get("max_node_idx", int(c.get("node_idx", 0))))
		var ni: int = int(c.get("node_idx", 0))
		var gd: int = int(c.get("gold", 5))
		var score: int = mn * 10000 + ni * 100 + gd
		if score > best_score:
			best_score = score
			best = c
	return best

func _save_campaign(allow_lower: bool = false) -> void:
	if mode != "campaign":
		return
	if not allow_lower:
		var prev: Dictionary = _pick_best_save()
		if not prev.is_empty():
			max_node_idx = maxi(max_node_idx, int(prev.get("max_node_idx", 0)))
	max_node_idx = maxi(max_node_idx, node_idx)
	var cfg: ConfigFile = ConfigFile.new()
	cfg.set_value("run", "node_idx", node_idx)
	cfg.set_value("run", "max_node_idx", max_node_idx)
	cfg.set_value("run", "gold", gold)
	cfg.set_value("run", "vela", bool(relics["vela"]))
	cfg.set_value("run", "cinta", bool(relics["cinta"]))
	cfg.set_value("run", "mate_charges", int(relics["mate_charges"]))
	cfg.save(SAVE_PATH)
	cfg.save(SAVE_BAK_PATH)
	var _jf: FileAccess = FileAccess.open(SAVE_JSON_PATH, FileAccess.WRITE)
	if _jf != null:
		_jf.store_string(JSON.stringify({
			"node_idx": node_idx,
			"max_node_idx": max_node_idx,
			"gold": gold,
			"vela": bool(relics["vela"]),
			"cinta": bool(relics["cinta"]),
			"mate_charges": int(relics["mate_charges"]),
		}))
		_jf.close()
	if OS.has_feature("web"):
		var payload := JSON.stringify({
			"node_idx": node_idx,
			"max_node_idx": max_node_idx,
			"gold": gold,
			"vela": bool(relics["vela"]),
			"cinta": bool(relics["cinta"]),
			"mate_charges": int(relics["mate_charges"]),
		})
		var safe_json := payload.replace("\\", "\\\\").replace("'", "\\'")
		JavaScriptBridge.eval("try{localStorage.setItem('" + WEB_SAVE_KEY + "','" + safe_json + "');if(typeof FS!=='undefined'&&FS.syncfs){FS.syncfs(false,function(){});}}catch(e){}")

func _read_json_save() -> Dictionary:
	if not FileAccess.file_exists(SAVE_JSON_PATH):
		return {}
	var f: FileAccess = FileAccess.open(SAVE_JSON_PATH, FileAccess.READ)
	if f == null:
		return {}
	var raw: String = f.get_as_text()
	f.close()
	var parsed = JSON.parse_string(raw)
	return parsed if typeof(parsed) == TYPE_DICTIONARY else {}

func _read_web_save() -> Dictionary:
	if not OS.has_feature("web"):
		return {}
	var raw = JavaScriptBridge.eval("(function(){try{return localStorage.getItem('" + WEB_SAVE_KEY + "')||'';}catch(e){return '';}})()")
	if typeof(raw) != TYPE_STRING or str(raw) == "":
		return {}
	var parsed = JSON.parse_string(str(raw))
	return parsed if typeof(parsed) == TYPE_DICTIONARY else {}

func _has_save() -> bool:
	return _save_is_meaningful(_pick_best_save())

func _load_campaign() -> void:
	var best: Dictionary = _pick_best_save()
	if best.is_empty():
		return
	mode = "campaign"
	node_idx = clampi(int(best.get("node_idx", 0)), 0, CAMPAIGN_NODES.size() - 1)
	max_node_idx = clampi(int(best.get("max_node_idx", node_idx)), node_idx, CAMPAIGN_NODES.size() - 1)
	gold = maxi(0, int(best.get("gold", 5)))
	relics["vela"] = bool(best.get("vela", false))
	relics["cinta"] = bool(best.get("cinta", false))
	relics["mate_charges"] = maxi(0, int(best.get("mate_charges", 0)))
	_save_campaign()

func _clear_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	if FileAccess.file_exists(SAVE_BAK_PATH):
		DirAccess.remove_absolute(SAVE_BAK_PATH)
	if OS.has_feature("web"):
		JavaScriptBridge.eval("try{localStorage.removeItem('" + WEB_SAVE_KEY + "');if(typeof FS!=='undefined'&&FS.syncfs){FS.syncfs(false,function(){});}}catch(e){}")

func _show_intro() -> void:
	overlay.visible = true
	sena_timer.stop()
	idle_timer.stop()
	if mode == "online":
		OnlineClient.disconnect_room()
		mode = "campaign"
	online_status_lbl = null
	online_room_lbl = null
	node_idx = 0
	AudioManager.stop_voice()
	AudioManager.set_rival_profile("pulpero", true)
	AudioManager.start_music()
	AudioManager.start_ambient(-9.0)
	_clear_overlay()
	_load_rival_art()

	# Fondo cinematográfico con leve movimiento Ken Burns
	var intro_bg: TextureRect = TextureRect.new()
	intro_bg.set_anchors_preset(PRESET_FULL_RECT)
	intro_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	intro_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	intro_bg.pivot_offset = Vector2(vw * 0.5, vh * 0.5)
	if ResourceLoader.exists("res://assets/layers/bg_intro.jpg"):
		intro_bg.texture = load("res://assets/layers/bg_intro.jpg")
	elif ResourceLoader.exists("res://assets/layers/bg_title_duo.jpg"):
		intro_bg.texture = load("res://assets/layers/bg_title_duo.jpg")
	else:
		intro_bg.texture = load("res://assets/layers/bg_pulperia.jpg")
	overlay.add_child(intro_bg)

	var kb: Tween = intro_bg.create_tween().set_loops()
	kb.tween_property(intro_bg, "scale", Vector2(1.07, 1.07), 9.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	kb.parallel().tween_property(intro_bg, "position", Vector2(-12.0, -8.0), 9.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	kb.tween_property(intro_bg, "scale", Vector2(1.01, 1.01), 9.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	kb.parallel().tween_property(intro_bg, "position", Vector2(0.0, 0.0), 9.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# Resplandor cálido parpadeante (farol y vela)
	var flicker: ColorRect = ColorRect.new()
	flicker.set_anchors_preset(PRESET_FULL_RECT)
	flicker.color = Color(0.95, 0.58, 0.16, 0.06)
	flicker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(flicker)
	var fl: Tween = flicker.create_tween().set_loops()
	fl.tween_property(flicker, "color:a", 0.13, 0.42).set_trans(Tween.TRANS_SINE)
	fl.tween_property(flicker, "color:a", 0.04, 0.31).set_trans(Tween.TRANS_SINE)
	fl.tween_property(flicker, "color:a", 0.11, 0.55).set_trans(Tween.TRANS_SINE)
	fl.tween_property(flicker, "color:a", 0.06, 0.48).set_trans(Tween.TRANS_SINE)

	# Brasas y polvo flotando en el aire cálido
	var embers: CPUParticles2D = CPUParticles2D.new()
	embers.position = Vector2(vw * 0.5, vh * 0.78)
	embers.amount = 28
	embers.lifetime = 4.6
	embers.preprocess = 2.0
	embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	embers.emission_rect_extents = Vector2(vw * 0.48, vh * 0.18)
	embers.direction = Vector2(-0.18, -1.0)
	embers.spread = 28.0
	embers.gravity = Vector2(0.0, -14.0)
	embers.initial_velocity_min = 18.0
	embers.initial_velocity_max = 52.0
	embers.scale_amount_min = 2.0
	embers.scale_amount_max = 4.5
	var grad: Gradient = Gradient.new()
	grad.add_point(0.0, Color(0.88, 0.71, 0.50, 0.0))
	grad.add_point(0.25, Color(0.88, 0.60, 0.34, 0.88))
	grad.add_point(0.75, Color(0.95, 0.42, 0.12, 0.55))
	grad.add_point(1.0, Color(0.61, 0.15, 0.06, 0.0))
	embers.color_ramp = grad
	overlay.add_child(embers)

	# Sombra suave para legibilidad de título y botones
	var shade: ColorRect = ColorRect.new()
	shade.set_anchors_preset(PRESET_FULL_RECT)
	shade.color = Color(0.02, 0.01, 0.01, 0.34)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(shade)

	var bot_shade: ColorRect = ColorRect.new()
	bot_shade.position = Vector2(0, vh * 0.42)
	bot_shade.size = Vector2(vw, vh * 0.58)
	bot_shade.color = Color(0.04, 0.04, 0.06, 0.56)
	bot_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(bot_shade)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.position = Vector2(46, vh * 0.38)
	vb.size = Vector2(vw - 92, 680)
	vb.add_theme_constant_override("separation", 14)
	overlay.add_child(vb)

	var title: Label = Label.new()
	title.text = "TRUCO:\nSIN PATRÓN"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(0.87, 0.71, 0.55))
	title.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.92))
	title.add_theme_constant_override("shadow_offset_x", 0)
	title.add_theme_constant_override("shadow_offset_y", 5)
	title.add_theme_font_size_override("font_size", 56)
	vb.add_child(title)

	var t_tw: Tween = title.create_tween().set_loops()
	t_tw.tween_property(title, "modulate", Color(0.94, 0.92, 0.92, 1.0), 2.4).set_trans(Tween.TRANS_SINE)
	t_tw.tween_property(title, "modulate", Color(0.90, 0.84, 0.76, 1.0), 2.4).set_trans(Tween.TRANS_SINE)

	var ornament: Label = Label.new()
	ornament.text = "---  *  ---"
	ornament.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ornament.add_theme_color_override("font_color", Color(0.77, 0.57, 0.42, 0.90))
	ornament.add_theme_font_size_override("font_size", 18)
	vb.add_child(ornament)

	var desc: Label = Label.new()
	desc.text = "Los muertos que deben, caminan.\nSeguí a tu madre hasta quien cobra."
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_color_override("font_color", Color(0.89, 0.84, 0.78))
	desc.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.85))
	desc.add_theme_constant_override("shadow_offset_y", 2)
	desc.add_theme_font_size_override("font_size", 20)
	vb.add_child(desc)

	var has_saved_run: bool = _has_save()
	var play_btn_label: String = "CONTINUAR CAMPAÑA" if has_saved_run else "JUGAR CAMPAÑA"
	var play_btn: Button = _make_btn(play_btn_label, Color(0.53, 0.09, 0.14), func():
		AudioManager.fade_ambient(-20.0, 0.9)
		mode = "campaign"
		if _has_save():
			AudioManager.start_music()
			_load_campaign()
			_show_map()
		else:
			_show_story_cutscene("prologo", func(): _begin_run())
	)
	play_btn.custom_minimum_size = Vector2(0, 72)
	play_btn.add_theme_font_size_override("font_size", 22)
	vb.add_child(play_btn)
	vb.add_child(_make_voice_picker())

	var modes: HBoxContainer = HBoxContainer.new()
	modes.add_theme_constant_override("separation", 12)
	modes.add_child(_make_btn("Clásico 15", Color(0.19, 0.17, 0.17), func():
		AudioManager.fade_ambient(-20.0, 0.9)
		mode = "classic15"
		_begin_run()
	))
	modes.add_child(_make_btn("Clásico 30", Color(0.19, 0.17, 0.17), func():
		AudioManager.fade_ambient(-20.0, 0.9)
		mode = "classic30"
		_begin_run()
	))
	vb.add_child(modes)

	var prac_btn: Button = _make_btn("PRÁCTICA vs AMIGOS (15 / 30)", Color(0.15, 0.26, 0.28), func():
		AudioManager.fade_ambient(-20.0, 0.9)
		_show_practice_picker()
	)
	prac_btn.custom_minimum_size = Vector2(0, 56)
	prac_btn.add_theme_font_size_override("font_size", 18)
	vb.add_child(prac_btn)

	var online_btn: Button = _make_btn("1v1 ONLINE (SALA)", Color(0.16, 0.34, 0.42), func():
		AudioManager.fade_ambient(-20.0, 0.9)
		_show_online_lobby()
	)
	online_btn.custom_minimum_size = Vector2(0, 58)
	online_btn.add_theme_font_size_override("font_size", 19)
	vb.add_child(online_btn)

	var online2v2_btn: Button = _make_btn("2v2 ONLINE (EQUIPOS)", Color(0.24, 0.30, 0.48), func():
		AudioManager.fade_ambient(-20.0, 0.9)
		_open_online_2v2()
	)
	online2v2_btn.custom_minimum_size = Vector2(0, 56)
	online2v2_btn.add_theme_font_size_override("font_size", 19)
	vb.add_child(online2v2_btn)

	var online3v3_btn: Button = _make_btn("3v3 ONLINE (PUNTA Y HACHA)", Color(0.32, 0.22, 0.44), func():
		AudioManager.fade_ambient(-20.0, 0.9)
		_open_online_3v3()
	)
	online3v3_btn.custom_minimum_size = Vector2(0, 56)
	online3v3_btn.add_theme_font_size_override("font_size", 18)
	vb.add_child(online3v3_btn)

	var tut_btn: Button = _make_btn("TUTORIAL (A 12)", Color(0.29, 0.25, 0.20), func():
		AudioManager.fade_ambient(-20.0, 0.9)
		_show_tutorial_rules()
	)
	tut_btn.custom_minimum_size = Vector2(0, 52)
	tut_btn.add_theme_font_size_override("font_size", 18)
	vb.add_child(tut_btn)

	var lore_btn: Button = _make_btn("Ver Prólogo (Cinemática)", Color(0.14, 0.11, 0.18), func():
		_show_story_cutscene("prologo", func(): pass)
	)
	lore_btn.custom_minimum_size = Vector2(0, 50)
	lore_btn.add_theme_font_size_override("font_size", 16)
	vb.add_child(lore_btn)

	if _has_save():
		var reset_btn: Button = _make_btn("NUEVA PARTIDA (Reiniciar desde Mesa 1)", Color(0.18, 0.16, 0.24), func():
			AudioManager.fade_ambient(-20.0, 0.9)
			mode = "campaign"
			_begin_run()
		)
		reset_btn.custom_minimum_size = Vector2(0, 48)
		reset_btn.add_theme_font_size_override("font_size", 15)
		vb.add_child(reset_btn)

func _begin_run() -> void:
	AudioManager.start_music()
	node_idx = 0
	max_node_idx = 0
	gold = 5
	relics = {"vela": false, "cinta": false, "mate_charges": 0}
	p_envido_calls = 0
	p_envido_wins = 0
	p_truco_calls = 0
	p_truco_weak_reveals = 0
	if mode == "campaign":
		_clear_save()
		_save_campaign(true)
		_show_map()
	else:
		_show_chapter()

func _show_map() -> void:
	overlay.visible = true
	sena_timer.stop()
	idle_timer.stop()
	_clear_overlay()
	_load_rival_art()

	# Fondo de mapa ilustrado (desde el bajo hasta la Estancia del Cielo Negro)
	var map_tex: TextureRect = TextureRect.new()
	map_tex.set_anchors_preset(PRESET_FULL_RECT)
	map_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	map_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/layers/bg_campaign_map.jpg"):
		map_tex.texture = load("res://assets/layers/bg_campaign_map.jpg")
	elif ResourceLoader.exists("res://assets/layers/map_bg.jpg"):
		map_tex.texture = load("res://assets/layers/map_bg.jpg")
	overlay.add_child(map_tex)

	# Sutil viñeta superior/inferior para legibilidad de controles
	var top_bar: ColorRect = ColorRect.new()
	top_bar.position = Vector2(0, 0)
	top_bar.size = Vector2(vw, 96)
	top_bar.color = Color(0.05, 0.05, 0.06, 0.62)
	top_bar.mouse_filter = MOUSE_FILTER_IGNORE
	overlay.add_child(top_bar)

	var hdr: Label = Label.new()
	hdr.text = "CAMINO AL CIELO"
	hdr.position = Vector2(0, 18)
	hdr.size = Vector2(vw, 42)
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_theme_color_override("font_color", Color(0.87, 0.71, 0.57))
	hdr.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
	hdr.add_theme_constant_override("shadow_offset_y", 3)
	hdr.add_theme_font_size_override("font_size", 32)
	overlay.add_child(hdr)

	var back_menu_btn: Button = Button.new()
	back_menu_btn.text = "< MENÚ"
	back_menu_btn.position = Vector2(14, 22)
	back_menu_btn.size = Vector2(108, 44)
	back_menu_btn.add_theme_font_size_override("font_size", 15)
	_apply_ornate_style(back_menu_btn, Color(0.17, 0.14, 0.16, 0.94), 10)
	back_menu_btn.pressed.connect(func():
		AudioManager.play_sfx("ui_click")
		_show_intro()
	)
	overlay.add_child(back_menu_btn)

	var sub: Label = Label.new()
	sub.text = "Oros: %d  ·  Mesa %d / %d  ·  Tocá un lugar para elegir" % [gold, node_idx + 1, CAMPAIGN_NODES.size()]
	sub.position = Vector2(0, 60)
	sub.size = Vector2(vw, 24)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_color_override("font_color", Color(0.90, 0.84, 0.71))
	sub.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	sub.add_theme_constant_override("shadow_offset_y", 2)
	sub.add_theme_font_size_override("font_size", 14)
	overlay.add_child(sub)

	# Coordenadas de los 9 capítulos sobre el sendero ilustrado
	var map_pts: Array = [
		{"x": 0.28, "y": 0.87, "rom": "I",    "label": "Pulpería"},
		{"x": 0.72, "y": 0.76, "rom": "II",   "label": "Tertulia"},
		{"x": 0.25, "y": 0.61, "rom": "III",  "label": "Retén"},
		{"x": 0.78, "y": 0.54, "rom": "IV",   "label": "Patriotas"},
		{"x": 0.28, "y": 0.46, "rom": "V",    "label": "El Cruce"},
		{"x": 0.50, "y": 0.39, "rom": "VI",   "label": "El Monte"},
		{"x": 0.73, "y": 0.34, "rom": "VII",  "label": "La Tapera"},
		{"x": 0.28, "y": 0.21, "rom": "VIII", "label": "Salamanca"},
		{"x": 0.71, "y": 0.11, "rom": "IX",   "label": "El Cielo"},
	]

	# Panel inferior emergente al tocar un capítulo (para elegir Posta o Jefe)
	var drawer: Panel = Panel.new()
	drawer.visible = false
	drawer.position = Vector2(20, vh - 266)
	drawer.size = Vector2(vw - 40, 174)
	var dst: StyleBoxFlat = StyleBoxFlat.new()
	dst.bg_color = Color(0.08, 0.08, 0.09, 0.96)
	dst.border_color = Color(0.84, 0.62, 0.40, 0.95)
	dst.set_border_width_all(3)
	dst.set_corner_radius_all(14)
	drawer.add_theme_stylebox_override("panel", dst)
	overlay.add_child(drawer)

	var cur_chap: int = int(node_idx / 2)
	for ch in range(mini(map_pts.size(), int(CAMPAIGN_NODES.size() / 2))):
		var pt: Dictionary = map_pts[ch]
		var posta_i: int = ch * 2
		var boss_i: int = ch * 2 + 1
		var done: bool = boss_i < node_idx
		var curr: bool = ch == cur_chap
		var locked: bool = posta_i > node_idx

		var px: float = float(pt["x"]) * vw
		var py: float = float(pt["y"]) * vh
		var btn_sz: float = 62.0 if curr else 52.0

		var pin: Button = Button.new()
		pin.position = Vector2(px - btn_sz * 0.5, py - btn_sz * 0.5)
		pin.size = Vector2(btn_sz, btn_sz)
		pin.text = ("OK" if done else str(pt["rom"]))
		pin.add_theme_font_size_override("font_size", 22 if curr else 18)
		pin.add_theme_color_override("font_color", Color(0.94, 0.89, 0.80))
		var pst: StyleBoxFlat = StyleBoxFlat.new()
		pst.bg_color = Color(0.32, 0.20, 0.15, 0.96) if curr else (Color(0.11, 0.20, 0.18, 0.94) if done else Color(0.10, 0.11, 0.16, 0.90))
		pst.border_color = Color(0.88, 0.69, 0.37, 1.0) if curr else (Color(0.35, 0.56, 0.45, 0.96) if done else Color(0.45, 0.45, 0.54, 0.80))
		pst.set_border_width_all(4 if curr else 3)
		pst.set_corner_radius_all(int(btn_sz * 0.5))
		pin.add_theme_stylebox_override("normal", pst)
		pin.add_theme_stylebox_override("hover", pst)
		pin.add_theme_stylebox_override("pressed", pst)
		if curr:
			var tw: Tween = create_tween().set_loops()
			pin.pivot_offset = Vector2(btn_sz * 0.5, btn_sz * 0.5)
			tw.tween_property(pin, "scale", Vector2(1.10, 1.10), 0.75).set_trans(Tween.TRANS_SINE)
			tw.tween_property(pin, "scale", Vector2(1.0, 1.0), 0.75).set_trans(Tween.TRANS_SINE)

		var chap_lbl: Label = Label.new()
		chap_lbl.text = str(pt["label"])
		chap_lbl.position = Vector2(px - 56, py + btn_sz * 0.5 + 2)
		chap_lbl.size = Vector2(112, 22)
		chap_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		chap_lbl.add_theme_font_size_override("font_size", 13)
		chap_lbl.add_theme_color_override("font_color", Color(0.94, 0.85, 0.63) if curr else (Color(0.57, 0.65, 0.74) if done else Color(0.86, 0.80, 0.73)))
		chap_lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
		chap_lbl.add_theme_constant_override("shadow_offset_y", 2)
		chap_lbl.mouse_filter = MOUSE_FILTER_IGNORE
		overlay.add_child(chap_lbl)

		var cap_ch: int = ch
		var cap_p: int = posta_i
		var cap_b: int = boss_i
		var cap_title: String = str(pt["label"])
		var cap_rom: String = str(pt["rom"])
		pin.pressed.connect(func():
			for c in drawer.get_children():
				c.queue_free()
			drawer.visible = true
			var dvb: VBoxContainer = VBoxContainer.new()
			dvb.set_anchors_preset(PRESET_FULL_RECT)
			dvb.offset_left = 14; dvb.offset_right = -14
			dvb.offset_top = 10; dvb.offset_bottom = -10
			dvb.add_theme_constant_override("separation", 8)
			drawer.add_child(dvb)

			var thb: HBoxContainer = HBoxContainer.new()
			var tl: Label = Label.new()
			tl.text = "Capítulo %s — %s" % [cap_rom, cap_title]
			tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			tl.add_theme_font_size_override("font_size", 18)
			tl.add_theme_color_override("font_color", Color(0.87, 0.71, 0.56))
			thb.add_child(tl)
			var xbtn: Button = _make_btn("X", Color(0.21, 0.14, 0.18), func(): drawer.visible = false)
			xbtn.custom_minimum_size = Vector2(36, 30)
			thb.add_child(xbtn)
			dvb.add_child(thb)

			var opt_hb: HBoxContainer = HBoxContainer.new()
			opt_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
			opt_hb.add_theme_constant_override("separation", 10)
			for pair in [[cap_p, "POSTA"], [cap_b, "JEFE"]]:
				var ni: int = int(pair[0])
				var role: String = str(pair[1])
				var info: Dictionary = _get_node_rival(ni)
				var n_done: bool = ni < node_idx
				var n_lock: bool = ni > node_idx
				var badge: String = ("[OK] " if n_done else ("[X] " if n_lock else "> "))
				var nb: Button = _make_btn("%s[%s] %s\nA %d pts · +%d oros" % [badge, role, str(info["name"]), int(info["target"]), int(info["reward"])], Color(0.15, 0.23, 0.22) if n_done else (Color(0.12, 0.13, 0.20) if n_lock else Color(0.49, 0.13, 0.13)), func():
					_show_node_preview(ni)
				)
				nb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				opt_hb.add_child(nb)
			dvb.add_child(opt_hb)
		)
		overlay.add_child(pin)

	# Barra inferior de acciones
	var bot_bg: ColorRect = ColorRect.new()
	bot_bg.position = Vector2(0, vh - 82)
	bot_bg.size = Vector2(vw, 82)
	bot_bg.color = Color(0.05, 0.05, 0.06, 0.72)
	bot_bg.mouse_filter = MOUSE_FILTER_IGNORE
	overlay.add_child(bot_bg)

	var actions: HBoxContainer = HBoxContainer.new()
	actions.position = Vector2(20, vh - 70)
	actions.size = Vector2(vw - 40, 56)
	actions.add_theme_constant_override("separation", 12)
	actions.add_child(_make_btn("PULPERÍA", Color(0.34, 0.26, 0.21), _show_shop))
	actions.add_child(_make_btn("IR A LA MESA >", Color(0.55, 0.10, 0.15), _show_chapter))
	overlay.add_child(actions)

func _show_node_preview(idx: int) -> void:
	overlay.visible = true
	_clear_overlay()
	var info: Dictionary = _get_node_rival(idx)
	var locked: bool = idx > node_idx
	var done: bool = idx < node_idx
	var is_boss: bool = bool(info.get("is_boss", true))
	if is_boss and not locked:
		AudioManager.play_voice("%s_intro" % str(info["id"]))

	var bg_t: TextureRect = TextureRect.new()
	bg_t.set_anchors_preset(PRESET_FULL_RECT)
	bg_t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var bp: String = str(info.get("bg", ""))
	if bp != "" and ResourceLoader.exists(bp):
		bg_t.texture = load(bp)
	bg_t.modulate = Color(0.45, 0.38, 0.35, 1.0)
	overlay.add_child(bg_t)

	var shade: ColorRect = ColorRect.new()
	shade.set_anchors_preset(PRESET_FULL_RECT)
	shade.color = Color(0.02, 0.01, 0.01, 0.52)
	overlay.add_child(shade)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.position = Vector2(36, 70)
	vb.size = Vector2(vw - 72, vh - 120)
	vb.add_theme_constant_override("separation", 14)
	overlay.add_child(vb)

	var port: TextureRect = TextureRect.new()
	port.custom_minimum_size = Vector2(0, 380)
	port.size_flags_vertical = Control.SIZE_EXPAND_FILL
	port.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	port.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var poses: Dictionary = info.get("poses", {})
	var ip: String = str(poses.get("idle", ""))
	if ip != "" and ResourceLoader.exists(ip):
		port.texture = load(ip)
	if locked:
		port.modulate = Color(0.75, 0.70, 0.68, 0.92)
	vb.add_child(port)

	var ch_l: Label = Label.new()
	ch_l.text = "%s · %s" % [str(info["chapter"]), str(info["title"])]
	ch_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ch_l.add_theme_color_override("font_color", Color(0.84, 0.66, 0.46))
	ch_l.add_theme_font_size_override("font_size", 18)
	vb.add_child(ch_l)

	var nm_l: Label = Label.new()
	nm_l.text = str(info["name"])
	nm_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nm_l.add_theme_color_override("font_color", Color(0.93, 0.86, 0.76))
	nm_l.add_theme_font_size_override("font_size", 36)
	vb.add_child(nm_l)

	var st_l: Label = Label.new()
	st_l.text = str(info["story"])
	st_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	st_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	st_l.add_theme_color_override("font_color", Color(0.86, 0.81, 0.76))
	st_l.add_theme_font_size_override("font_size", 19)
	vb.add_child(st_l)

	var sk_l: Label = Label.new()
	sk_l.text = "%s  ·  A %d puntos" % [str(info["stake"]), int(info["target"])]
	sk_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sk_l.add_theme_color_override("font_color", Color(0.84, 0.62, 0.42))
	sk_l.add_theme_font_size_override("font_size", 16)
	vb.add_child(sk_l)

	var relato_ids: Array = ["parroquiano","pulpero","dama","caballero","soldado_realista","oficial_realista","miliciano","patriota","resero","payador","rastreador","matrero","lechuza","bruja","diablo_menor","mandinga","capataz","tata"]
	var rk: String = relato_ids[clampi(idx, 0, relato_ids.size() - 1)]
	var nbtn: Button = _make_btn("Escuchar relato", Color(0.14, 0.14, 0.18), func():
		_play_story_audio("res://assets/audio/narrador/relato_%s.mp3" % rk)
	)
	nbtn.custom_minimum_size = Vector2(0, 50)
	nbtn.add_theme_font_size_override("font_size", 16)
	vb.add_child(nbtn)

	var hb: HBoxContainer = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 12)
	hb.add_child(_make_btn("< VOLVER AL MAPA", Color(0.19, 0.17, 0.17), _show_map))
	if idx == node_idx:
		hb.add_child(_make_btn("SENTARSE A JUGAR >", Color(0.55, 0.10, 0.15), _show_chapter))
	elif done:
		var db: Button = _make_btn("YA VENCIDO", Color(0.15, 0.24, 0.24), func(): pass)
		db.disabled = true
		hb.add_child(db)
	else:
		var lb: Button = _make_btn("BLOQUEADO", Color(0.16, 0.19, 0.29), func(): pass)
		lb.disabled = true
		hb.add_child(lb)
	vb.add_child(hb)

func _show_chapter() -> void:
	overlay.visible = true
	sena_timer.stop()
	idle_timer.stop()
	_clear_overlay()
	_load_rival_art()
	var rv: Dictionary = _rival()
	if mode == "campaign":
		_play_story_audio("res://assets/audio/%s/antes.mp3" % _campaign_audio_slug())
	elif bool(rv.get("is_boss", true)):
		AudioManager.play_voice("%s_intro" % str(rv["id"]))
	_set_rival_pose("brows", 2.0)

	var shade: ColorRect = ColorRect.new()
	shade.set_anchors_preset(PRESET_FULL_RECT)
	shade.color = Color(0.02, 0.01, 0.01, 0.56)
	overlay.add_child(shade)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.position = Vector2(52, vh * 0.54)
	vb.size = Vector2(vw - 104, 400)
	vb.add_theme_constant_override("separation", 14)
	overlay.add_child(vb)

	var ch: Label = Label.new()
	ch.text = "%s — %s" % [str(rv["chapter"]), str(rv["name"])]
	ch.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ch.add_theme_color_override("font_color", Color(0.85, 0.68, 0.53))
	ch.add_theme_font_size_override("font_size", 31)
	vb.add_child(ch)

	var st: Label = Label.new()
	st.text = "%s\n%s\nEstilo: %s" % [str(rv["story"]), str(rv["stake"]), str(rv["style"]).capitalize()]
	st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	st.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	st.add_theme_color_override("font_color", Color(0.89, 0.84, 0.78))
	st.add_theme_font_size_override("font_size", 20)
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
	var lay: Array = _player_fan_layout(p_card_views.size())
	for i in range(p_card_views.size()):
		var cv: CardView = p_card_views[i]
		var tw: Tween = create_tween().set_parallel(true)
		tw.tween_property(cv, "position", lay[i][0], 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(cv, "rotation_degrees", lay[i][1], 0.22)

func _start_hand() -> void:
	if dealing:
		return
	if mode == "online":
		if not OnlineClient.is_host:
			online_waiting_next_hand = true
			OnlineClient.send_game({"type": "req_next_hand", "hand_seq": online_hand_seq})
			_show_dialogue("Esperando que reparta el anfitrión...", 2.5)
			return
		var o_deck: Array = TrucoRules.make_deck()
		var h_cards: Array = o_deck.slice(0, 3)
		var g_cards: Array = o_deck.slice(3, 6)
		online_hand_seq += 1
		_last_online_next_hand_pkt = {
			"type": "next_hand",
			"hand_seq": online_hand_seq,
			"host_is_mano": mano_is_player,
			"host_cards": h_cards,
			"guest_cards": g_cards,
		}
		OnlineClient.send_game(_last_online_next_hand_pkt)
		_start_online_hand_with_cards(h_cards, g_cards, mano_is_player)
		return
	dealing = true
	hand_reset_id += 1
	_clear_cards()
	_set_rival_pose("idle")
	var deck: Array = TrucoRules.make_deck()
	p_hand = deck.slice(0, 3)
	r_hand = deck.slice(3, 6)
	p_played.clear()
	r_played.clear()
	cards_seen.clear()
	baza_results.clear()
	truco_level = 0
	truco_owner = ""
	envido_done = false
	flor_done = false
	envido_stack.clear()
	envido_accept = 0
	envido_reject = 0
	player_bluffed_this_hand = false
	pending.clear()
	deferred_truco.clear()
	_pending_end_reveal_txt = ""
	_pending_end_reveal_cards = []
	hand_over = false
	busy = true
	turn = "player" if mano_is_player else "rival"
	deck_pos = _deck_target_pos()
	if mano_badge != null:
		mano_badge.text = "MANO: VOS" if mano_is_player else "MANO"
	var dtw: Tween = create_tween()
	dtw.tween_property(deck_node, "position", deck_pos, 0.30).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_sync_hud()
	_render_dock()

	var deal_tok: int = hand_reset_id
	for i in range(3):
		var dp: float = i * 0.20
		get_tree().create_timer(dp).timeout.connect(func():
			if deal_tok == hand_reset_id and i < p_hand.size():
				_deal_player_card(i)
		)
		var dr: float = i * 0.20 + 0.10
		get_tree().create_timer(dr).timeout.connect(func():
			if deal_tok == hand_reset_id and i < r_hand.size():
				_deal_rival_card(i)
		)

	get_tree().create_timer(0.88).timeout.connect(func():
		dealing = false
		busy = false
		_render_dock()
		if turn == "rival":
			_rival_act()
		else:
			idle_timer.start()
	)

func _deal_player_card(idx: int) -> void:
	var cv: CardView = CardView.new()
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
	var lay: Array = _player_fan_layout(3)
	var tw: Tween = create_tween().set_parallel(true)
	tw.tween_property(cv, "position", lay[idx][0], 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(cv, "scale", Vector2(0.96, 0.96), 0.32)
	tw.tween_property(cv, "rotation_degrees", lay[idx][1], 0.32)
	tw.chain().tween_callback(func():
		if is_instance_valid(cv):
			cv.flip_to(true, 0.20)
	)

func _deal_rival_card(idx: int) -> void:
	var cv: CardView = CardView.new()
	cv.setup(r_hand[idx], false)
	cv.set_table_shadow(false)
	cv.position = deck_pos
	cv.scale = Vector2(0.46, 0.46)
	rival_cards_layer.add_child(cv)
	r_card_views.append(cv)

	# Cartas en mano del rival más chicas y al costado para no tapar a las mascotas (gatos/perro/gallina)
	var targets: Array = [
		Vector2(vw * 0.5 + 104.0, table_top - 134.0),
		Vector2(vw * 0.5 + 132.0, table_top - 142.0),
		Vector2(vw * 0.5 + 160.0, table_top - 134.0),
	]
	var rots: Array = [-10.0, 0.0, 10.0]
	cv.scale = Vector2(0.72, 0.72)
	var tw: Tween = create_tween().set_parallel(true)
	tw.tween_property(cv, "position", targets[idx], 0.30).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(cv, "rotation_degrees", rots[idx], 0.30)
	tw.tween_property(cv, "scale", Vector2(0.58, 0.58), 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _player_voice_char_id() -> String:
	if mode == "online":
		return str(OnlineClient.selected_char_id)
	return _campaign_voice()

func _resolve_player_hand_path() -> String:
	var cid: String = _player_voice_char_id()
	if cid == "":
		return "res://assets/layers/player_hand_fg.webp"
	var sel_ch: Dictionary = OnlineRoster.get_by_id(cid)
	var custom_hand: String = str(sel_ch.get("hand", ""))
	if custom_hand != "" and ResourceLoader.exists(custom_hand):
		return custom_hand
	if cid == "sabri" and ResourceLoader.exists("res://assets/layers/player_hand_fg_web.webp"):
		return "res://assets/layers/player_hand_fg_web.webp"
	return "res://assets/layers/player_hand_fg.webp"

func _refresh_player_hand() -> void:
	if player_hand_fg == null:
		return
	var hp: String = _resolve_player_hand_path()
	if ResourceLoader.exists(hp):
		player_hand_fg.texture = load(hp)

# Voz elegida para campaña y clásico ("" = Matías original)
const VOICE_CFG := "user://campaign_voice.cfg"
const CAMPAIGN_VOICES := [["matias", "Matías"], ["emi", "Emi"], ["emanuel", "El Amuleto"], ["pedro", "Pedro"], ["hernan", "Hernán"], ["maxi", "Maxi"], ["sabri", "Sabri"], ["leo", "Leo"]]

func _campaign_voice() -> String:
	var cfg := ConfigFile.new()
	cfg.load(VOICE_CFG)
	var _vid: String = str(cfg.get_value("voice", "id", "matias"))
	return "matias" if _vid.is_empty() else _vid

func _campaign_voice_label(cid: String) -> String:
	for entry in CAMPAIGN_VOICES:
		if str(entry[0]) == cid:
			return str(entry[1])
	return "Matías"

func _campaign_voice_portrait(cid: String) -> String:
	if cid.is_empty() or cid == "matias":
		return "res://assets/layers/protagonista.webp"
	if cid == "sabri":
		return "res://assets/layers/protagonista_web.webp"
	var p: String = "res://assets/layers/" + cid + ".webp"
	if ResourceLoader.exists(p):
		return p
	return "res://assets/layers/protagonista.webp"

func _make_voice_picker() -> Button:
	var b: Button = Button.new()
	b.custom_minimum_size = Vector2(0, 60)
	b.add_theme_font_size_override("font_size", 17)
	b.text = "Voz: %s" % _campaign_voice_label(_campaign_voice())
	_apply_ornate_style(b, Color(0.16, 0.14, 0.16, 0.96), 14)
	b.pressed.connect(func(): _open_voice_picker_modal(b))
	return b

func _open_voice_picker_modal(trigger_btn: Button) -> void:
	var bg_dim: ColorRect = ColorRect.new()
	bg_dim.color = Color(0.04, 0.05, 0.06, 0.84)
	bg_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg_dim.z_index = 260
	add_child(bg_dim)

	var card: PanelContainer = PanelContainer.new()
	card.set_anchors_preset(Control.PRESET_CENTER)
	card.custom_minimum_size = Vector2(620, 760)
	card.offset_left = -310
	card.offset_right = 310
	card.offset_top = -380
	card.offset_bottom = 380
	var cst: StyleBoxFlat = StyleBoxFlat.new()
	cst.bg_color = Color(0.08, 0.09, 0.12, 0.98)
	cst.border_color = Color(0.76, 0.57, 0.42, 0.96)
	cst.set_border_width_all(3)
	cst.set_corner_radius_all(20)
	cst.shadow_color = Color(0, 0, 0, 0.88)
	cst.shadow_size = 18
	cst.content_margin_left = 20
	cst.content_margin_right = 20
	cst.content_margin_top = 18
	cst.content_margin_bottom = 18
	_ensure_ui_textures()
	if _ui_tex_panel != null:
		var pst: StyleBoxTexture = StyleBoxTexture.new()
		pst.texture = _ui_tex_panel
		pst.texture_margin_left = 48
		pst.texture_margin_right = 48
		pst.texture_margin_top = 48
		pst.texture_margin_bottom = 48
		pst.content_margin_left = 34
		pst.content_margin_right = 34
		pst.content_margin_top = 34
		pst.content_margin_bottom = 32
		card.add_theme_stylebox_override("panel", pst)
	else:
		card.add_theme_stylebox_override("panel", cst)
	bg_dim.add_child(card)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	card.add_child(vb)

	var title: Label = Label.new()
	title.text = "ELEGÍ TU VOZ"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color(0.86, 0.71, 0.54))
	vb.add_child(title)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(scroll)

	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	scroll.add_child(grid)

	var cur_id: String = _campaign_voice()
	for entry in CAMPAIGN_VOICES:
		var cid: String = str(entry[0])
		var cname: String = str(entry[1])
		var is_sel: bool = (cid == cur_id)
		var tile: PanelContainer = PanelContainer.new()
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile.custom_minimum_size = Vector2(0, 126)
		var tst: StyleBoxFlat = StyleBoxFlat.new()
		tst.bg_color = Color(0.18, 0.16, 0.17, 0.98) if is_sel else Color(0.11, 0.11, 0.14, 0.96)
		tst.border_color = Color(0.88, 0.71, 0.48, 1.0) if is_sel else Color(0.42, 0.40, 0.38, 0.78)
		tst.set_border_width_all(3 if is_sel else 2)
		tst.set_corner_radius_all(14)
		tst.content_margin_left = 10
		tst.content_margin_right = 10
		tst.content_margin_top = 8
		tst.content_margin_bottom = 8
		tile.add_theme_stylebox_override("panel", tst)
		grid.add_child(tile)

		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		tile.add_child(row)

		var pic: TextureRect = TextureRect.new()
		pic.custom_minimum_size = Vector2(74, 96)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var pp: String = _campaign_voice_portrait(cid)
		if ResourceLoader.exists(pp):
			pic.texture = load(pp)
		row.add_child(pic)

		var info: VBoxContainer = VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.alignment = BoxContainer.ALIGNMENT_CENTER
		info.add_theme_constant_override("separation", 6)
		row.add_child(info)

		var nm: Label = Label.new()
		nm.text = ("[OK] " if is_sel else "") + cname
		nm.add_theme_font_size_override("font_size", 18)
		nm.add_theme_color_override("font_color", Color(0.88, 0.76, 0.63) if is_sel else Color(0.89, 0.84, 0.78))
		info.add_child(nm)

		var choose_btn: Button = _make_btn("Usar >", Color(0.34, 0.24, 0.23, 0.98) if is_sel else Color(0.17, 0.16, 0.18, 0.96), func():
			var cfg: ConfigFile = ConfigFile.new()
			cfg.set_value("voice", "id", cid)
			cfg.save(VOICE_CFG)
			_refresh_player_hand()
			if is_instance_valid(trigger_btn):
				trigger_btn.text = "Voz: %s" % cname
			AudioManager.play_char_voice(cid if not cid.is_empty() else "matias", "p_truco", true)
			bg_dim.queue_free()
		)
		choose_btn.custom_minimum_size = Vector2(0, 42)
		choose_btn.add_theme_font_size_override("font_size", 15)
		info.add_child(choose_btn)

	var close_btn: Button = _make_btn("Cerrar", Color(0.15, 0.13, 0.17, 0.98), func(): bg_dim.queue_free())
	close_btn.custom_minimum_size = Vector2(0, 54)
	vb.add_child(close_btn)

func _rival_voice_char_id() -> String:
	if mode == "practice":
		return practice_char_id
	if mode == "online":
		var rid: String = str(_rival().get("id", ""))
		if rid == "online_sabri":
			return "sabri"
		return str(online_peer_char_id)
	return ""

func _drama(text: String, voice_key: String, speaker_is_rival: bool = false, play_voice: bool = true) -> void:
	var is_r: bool = speaker_is_rival
	if not speaker_is_rival:
		AudioManager.stop_voice()
	if play_voice:
		var v_cid: String = _rival_voice_char_id() if speaker_is_rival else _player_voice_char_id()
		if not (not v_cid.is_empty() and AudioManager.play_char_voice(v_cid, voice_key, not speaker_is_rival)):
			if v_cid != "sabri":
				AudioManager.play_voice(voice_key, -1.0 if speaker_is_rival else 1.0, not speaker_is_rival)
	if is_r:
		var _is_slam_call: bool = voice_key in ["p_truco", "voz_truco", "voz_retruco", "voz_vale4", "voz_flor"] and pose_textures.has("slam")
		_set_rival_pose("slam" if _is_slam_call else "shout", 1.25, voice_key)
		_rival_lean_in()
		if mode == "campaign" and voice_key in ["p_truco", "voz_truco", "voz_retruco", "voz_vale4"]:
			CampaignSlamFX.play_truco_boom(self, stage_root, cards_layer, str(_rival().get("base", _rival().get("id", "pulpero"))), vw, vh)
		var reply_txt: String = text
		if mode == "online" or mode == "practice":
			var cc: Dictionary = _rival().get("cantos", {})
			if voice_key in ["p_truco", "voz_truco", "voz_retruco", "voz_vale4"] and cc.has("truco"):
				reply_txt = str(cc["truco"])
			elif voice_key in ["p_envido", "voz_envido", "voz_real", "voz_falta"] and cc.has("envido"):
				reply_txt = str(cc["envido"])
			elif voice_key in ["p_quiero", "voz_quiero"] and cc.has("quiero"):
				reply_txt = str(cc["quiero"])
			elif voice_key in ["p_noquiero", "voz_noquiero"] and cc.has("noquiero"):
				reply_txt = str(cc["noquiero"])
			elif voice_key == "voz_flor" and cc.has("flor"):
				reply_txt = str(cc["flor"])
		_show_rival_reply(reply_txt, 2.3)
		shout_speaker.text = str(_rival()["name"]).to_upper()
		shout_speaker.add_theme_color_override("font_color", Color(1.0, 0.56, 0.42))
		shout_label.add_theme_color_override("font_color", Color(1.0, 0.38, 0.30))
		flash_rect.color = Color(0.73, 0.10, 0.15, 0.40)
	else:
		shout_speaker.text = "VOS"
		shout_speaker.add_theme_color_override("font_color", Color(0.92, 0.85, 0.69))
		shout_label.add_theme_color_override("font_color", Color(0.87, 0.69, 0.50))
		flash_rect.color = Color(0.75, 0.55, 0.31, 0.24)
	shout_speaker.modulate.a = 1.0
	shout_label.text = text
	shout_label.modulate.a = 1.0
	shout_label.scale = Vector2(0.45, 0.45)
	var tw: Tween = create_tween().set_parallel(true)
	tw.tween_property(shout_label, "scale", Vector2(1.06, 1.06), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(flash_rect, "color:a", 0.0, 0.42)
	tw.chain().tween_property(shout_label, "modulate:a", 0.0, 0.30).set_delay(0.75)
	tw.parallel().tween_property(shout_speaker, "modulate:a", 0.0, 0.30).set_delay(0.75)

func _sync_hud() -> void:
	var rv: Dictionary = _rival()
	if scoreboard != null:
		scoreboard.update_state(p_score, r_score, int(rv["target"]), str(rv["name"]), gold, rv["accent"])
	if stage_lbl != null:
		stage_lbl.text = "%s · %s" % [str(rv["chapter"]), str(rv["title"])]
	if relic_lbl != null:
		var tags: Array = []
		if bool(relics["vela"]):
			tags.append("Vela +1 Truco")
		if bool(relics["cinta"]):
			tags.append("Cinta +2 Envido")
		if int(relics["mate_charges"]) > 0:
			tags.append("Mate (+2 fósforos)")
		relic_lbl.text = " · ".join(tags)
	var show_onl: bool = (mode == "online" and not overlay.visible)
	if online_exit_btn != null:
		online_exit_btn.visible = show_onl
	if online_mic_btn != null:
		online_mic_btn.visible = show_onl
	if online_listen_btn != null:
		online_listen_btn.visible = show_onl
	if online_emote_btn != null:
		online_emote_btn.visible = show_onl
	if _emote_overlay != null:
		_emote_overlay.set_enabled(show_onl)

func _can_raise_envido(call: String) -> bool:
	if envido_stack.has("FALTA"):
		return false
	if call == "ENVIDO":
		return (not envido_stack.has("REAL")) and envido_stack.count("ENVIDO") < 2
	if call == "REAL":
		return not envido_stack.has("REAL")
	if call == "FALTA":
		return true
	return false

func _render_dock() -> void:
	for c in dock.get_children():
		c.queue_free()
	if hand_over:
		return
	if not pending.is_empty() and str(pending["by"]) == "rival":
		if str(pending["type"]) == "contraflor":
			dock.add_child(_make_wood_btn("¡CONTRAFLOR!", Color(0.50, 0.43, 0.20, 0.96), func():
				_resolve_contraflor(true)
			))
			dock.add_child(_make_wood_btn("ACHICO (+3)", Color(0.17, 0.16, 0.23, 0.96), func():
				_resolve_contraflor(false)
			))
			return
		if str(pending["type"]) == "envido":
			var p_flor_ok: bool = (online_flor if mode == "online" else true) and not flor_done and p_played.is_empty() and TrucoRules.has_flor(p_hand)
			if p_flor_ok:
				dock.add_child(_make_wood_btn("¡FLOR!", Color(0.48, 0.41, 0.20, 0.96), _player_flor))
			if _can_raise_envido("FALTA"):
				dock.add_child(_make_wood_btn("FALTA ENVIDO", Color(0.36, 0.24, 0.20, 0.96), func():
					_player_envido("FALTA")
				))
			if _can_raise_envido("REAL"):
				dock.add_child(_make_wood_btn("REAL ENVIDO", Color(0.29, 0.20, 0.19, 0.96), func():
					_player_envido("REAL")
				))
			if _can_raise_envido("ENVIDO"):
				dock.add_child(_make_wood_btn("ENVIDO", Color(0.21, 0.17, 0.17, 0.96), func():
					_player_envido("ENVIDO")
				))
			dock.add_child(_make_wood_btn("QUIERO", Color(0.15, 0.29, 0.23, 0.96), func():
				_resolve_envido(true)
			))
			dock.add_child(_make_wood_btn("NO QUIERO", Color(0.17, 0.16, 0.23, 0.96), func():
				_resolve_envido(false)
			))
			return
		var tr_lvl: int = int(pending["level"])
		# REGLA OFICIAL: El Envido/Flor está primero si todavía no se jugó en la 1ra baza!
		var can_env_over_truco: bool = (tr_lvl == 1 and not envido_done and not flor_done and p_played.is_empty() and r_played.size() <= 1)
		if can_env_over_truco:
			if TrucoRules.has_flor(p_hand):
				dock.add_child(_make_wood_btn("¡FLOR!", Color(0.48, 0.41, 0.20, 0.96), _player_flor))
			else:
				dock.add_child(_make_wood_btn("FALTA ENVIDO", Color(0.36, 0.24, 0.20, 0.96), func():
					_player_envido_over_truco("FALTA")
				))
				dock.add_child(_make_wood_btn("REAL ENVIDO", Color(0.29, 0.20, 0.19, 0.96), func():
					_player_envido_over_truco("REAL")
				))
				dock.add_child(_make_wood_btn("ENVIDO", Color(0.21, 0.17, 0.17, 0.96), func():
					_player_envido_over_truco("ENVIDO")
				))
		var nxt: int = tr_lvl + 1
		dock.add_child(_make_wood_btn("QUIERO", Color(0.15, 0.29, 0.23, 0.96), func():
			_resolve_truco(true)
		))
		if nxt <= 3:
			var nm: String = "RETRUCO" if nxt == 2 else "VALE 4"
			dock.add_child(_make_wood_btn(nm, Color(0.55, 0.10, 0.14, 0.96), func():
				_player_truco(nxt)
			))
		dock.add_child(_make_wood_btn("NO QUIERO", Color(0.17, 0.16, 0.23, 0.96), func():
			_resolve_truco(false)
		))
		return

	var my_turn: bool = not busy and pending.is_empty() and turn == "player"
	if not my_turn:
		return
	var flor_allowed: bool = (online_flor if mode == "online" else true)
	var p_flor: bool = flor_allowed and not flor_done and not envido_done and p_played.is_empty() and TrucoRules.has_flor(p_hand)
	var can_env: bool = not envido_done and (not flor_allowed or (not flor_done and not TrucoRules.has_flor(p_hand))) and truco_level == 0 and p_played.is_empty()
	var can_tru: bool = truco_level < 3 and (truco_owner == "" or truco_owner == "player")
	if p_flor:
		dock.add_child(_make_wood_btn("¡FLOR!", Color(0.48, 0.41, 0.20, 0.96), _player_flor))
	if can_env:
		dock.add_child(_make_wood_btn("FALTA ENVIDO", Color(0.21, 0.17, 0.17, 0.96), func():
			_player_envido("FALTA")
		))
		dock.add_child(_make_wood_btn("REAL ENVIDO", Color(0.21, 0.17, 0.17, 0.96), func():
			_player_envido("REAL")
		))
		dock.add_child(_make_wood_btn("ENVIDO", Color(0.21, 0.17, 0.17, 0.96), func():
			_player_envido("ENVIDO")
		))
	if can_tru:
		var lbl: String = "TRUCO" if truco_level == 0 else ("RETRUCO" if truco_level == 1 else "VALE 4")
		dock.add_child(_make_wood_btn(lbl, Color(0.55, 0.10, 0.14, 0.96), func():
			_player_truco(truco_level + 1)
		))
	dock.add_child(_make_wood_btn("AL MAZO", Color(0.15, 0.15, 0.21, 0.96), func():
		var mz_cid: String = _player_voice_char_id()
		if not (not mz_cid.is_empty() and AudioManager.play_char_voice(mz_cid, "voz_mazo", true)):
			AudioManager.play_voice("voz_mazo", 1.0, true)
		if mode == "online":
			OnlineClient.send_game({"type": "mazo", "pts": maxi(1, truco_level + 1)})
		_finish_hand("rival", maxi(1, truco_level + 1))
	))

func _on_player_card_tapped(cv: CardView) -> void:
	if hand_over or busy or not pending.is_empty() or turn != "player":
		return
	if p_played.size() > r_played.size():
		return
	busy = true
	idle_timer.stop()
	cv.is_playable = false
	var idx: int = p_card_views.find(cv)
	if idx == -1:
		busy = false
		return
	p_card_views.remove_at(idx)
	var data: Dictionary = cv.card_data
	p_hand.erase(data)
	p_played.append(data)
	cards_seen.append(data)
	played_views.append(cv)

	var gp: Vector2 = cv.global_position
	player_cards_layer.remove_child(cv)
	cards_layer.add_child(cv)
	cv.global_position = gp
	cv.set_table_shadow(true)

	var is_p_bomb: bool = TrucoRules.truco_power(data) >= 11
	_hand_kick(is_p_bomb)
	AudioManager.play_card_snap()
	_relayout_player_hand()
	if mode == "online":
		OnlineClient.send_game({"type": "play_card", "card": data})
		_save_online_snapshot()

	var slot_x: float = (vw * 0.5 - 198.0) + (p_played.size() - 1) * 132.0
	var slot_y: float = table_top + 196.0
	var target_pos: Vector2 = Vector2(slot_x, slot_y)
	var target_rot: float = randf_range(-6.5, 6.5) if is_p_bomb else randf_range(-4.8, 4.8)
	var apex_pos: Vector2 = gp.lerp(target_pos, 0.42) + Vector2(randf_range(-16.0, 16.0), -86.0 if is_p_bomb else -58.0)
	var tw: Tween = create_tween()
	tw.set_parallel(true)
	tw.tween_property(cv, "position", apex_pos, 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(cv, "scale", Vector2(1.13, 1.13) if is_p_bomb else Vector2(1.06, 1.06), 0.11).set_ease(Tween.EASE_OUT)
	tw.tween_property(cv, "rotation_degrees", target_rot * 1.9 + randf_range(-5.0, 5.0), 0.11)
	tw.chain().set_parallel(true)
	tw.tween_property(cv, "position", target_pos, 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_property(cv, "scale", Vector2(0.84, 0.84) if is_p_bomb else Vector2(0.86, 0.86), 0.16).set_ease(Tween.EASE_IN)
	tw.tween_property(cv, "rotation_degrees", target_rot, 0.16)
	var p_token: int = hand_reset_id
	var p_done: Array = [false]
	var finish_p := func():
		if p_done[0]:
			return
		p_done[0] = true
		if p_token == hand_reset_id and not hand_over:
			var p_pow: int = TrucoRules.truco_power(data)
			if mode == "campaign" and p_pow >= 11:
				CampaignSlamFX.play_card_impact(self, stage_root, cards_layer, cv.position + cv.size * 0.5, p_pow, str(_rival().get("base", _rival().get("id", "pulpero"))), false, vw, vh)
			else:
				_shake_table(8.2 if is_p_bomb else 4.8)
			var settle: Tween = create_tween()
			settle.tween_property(cv, "scale", Vector2(0.90, 0.90) if is_p_bomb else Vector2(0.88, 0.88), 0.04)
			settle.tween_property(cv, "scale", Vector2(0.86, 0.86), 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_after_play("player")
			if mode == "online":
				_save_online_snapshot()
	tw.chain().tween_callback(finish_p)
	get_tree().create_timer(0.45).timeout.connect(finish_p)

# ==========================================================
# IA TÁCTICA CON MEMORIA, PERSONALIDAD Y FALTA ENVIDO REAL
# ==========================================================
func _player_suspicion() -> float:
	var s: float = 0.0
	if p_envido_calls >= 2:
		var win_rate: float = float(p_envido_wins) / float(p_envido_calls)
		if win_rate < 0.45:
			s += (0.45 - win_rate) * 0.8
	if p_truco_calls >= 2:
		var bluff_rate: float = float(p_truco_weak_reveals) / float(p_truco_calls)
		s += bluff_rate * 0.45
	return clampf(s, 0.0, 0.60)

func _falta_envido_cost() -> int:
	var tgt: int = int(_rival()["target"])
	return maxi(1, tgt - maxi(p_score, r_score))

func _rival_hand_strength() -> float:
	return TrucoAIScript.eval_truco_strength(r_hand, baza_results, cards_seen, TrucoRules, p_played, r_played, mano_is_player)

func _count_high_cards_unseen() -> int:
	var high_total: int = 4 # 1E, 1B, 7E, 7O
	var seen_high: int = 0
	for c in cards_seen:
		if TrucoRules.truco_power(c) >= 11:
			seen_high += 1
	for c in r_hand:
		if TrucoRules.truco_power(c) >= 11:
			seen_high += 1
	return maxi(0, high_total - seen_high)

func _pick_rival_card_index() -> int:
	return TrucoAIScript.pick_card(r_hand, p_played, r_played, baza_results, cards_seen, _rival(), TrucoRules)

func _rival_play_card() -> void:
	if hand_over or r_hand.is_empty() or r_card_views.is_empty():
		busy = false
		return
	if r_played.size() > p_played.size():
		return
	busy = true
	var pick: int = clampi(_pick_rival_card_index(), 0, r_hand.size() - 1)
	var data: Dictionary = r_hand[pick]
	r_hand.remove_at(pick)
	var cv_idx: int = clampi(pick, 0, r_card_views.size() - 1)
	var cv: CardView = r_card_views[cv_idx]
	r_card_views.remove_at(cv_idx)
	cv.card_data = data
	cv._build_visuals()
	cv.face_up = false
	cv._sync_face()
	r_played.append(data)
	cards_seen.append(data)
	played_views.append(cv)

	var gp: Vector2 = cv.global_position
	rival_cards_layer.remove_child(cv)
	cards_layer.add_child(cv)
	cv.global_position = gp
	cv.set_table_shadow(true)

	var slot_x: float = (vw * 0.5 - 198.0) + (r_played.size() - 1) * 132.0
	var slot_y: float = table_top + 28.0

	var is_bomb: bool = TrucoRules.truco_power(data) >= 11
	_set_rival_pose("shout" if is_bomb else "play", 0.78 if is_bomb else 0.65)
	_rival_lean_in(is_bomb)
	AudioManager.play_card_snap()

	var r_target_pos: Vector2 = Vector2(slot_x, slot_y)
	var r_target_rot: float = randf_range(-7.5, 7.5) if is_bomb else randf_range(-5.5, 5.5)
	var r_apex_pos: Vector2 = gp.lerp(r_target_pos, 0.45) + Vector2(randf_range(-14.0, 14.0), -46.0 if is_bomb else -28.0)
	var tw: Tween = create_tween()
	tw.set_parallel(true)
	tw.tween_property(cv, "position", r_apex_pos, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(cv, "scale", Vector2(1.06, 1.06) if is_bomb else Vector2(0.98, 0.98), 0.12)
	tw.tween_property(cv, "rotation_degrees", r_target_rot * 1.8, 0.12)
	cv.flip_to(true, 0.20)
	tw.chain().set_parallel(true)
	tw.tween_property(cv, "position", r_target_pos, 0.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_property(cv, "scale", Vector2(0.82, 0.82), 0.15)
	tw.tween_property(cv, "rotation_degrees", r_target_rot, 0.15)
	var rv_token: int = hand_reset_id
	tw.chain().tween_callback(func():
		if rv_token == hand_reset_id and not hand_over:
			var r_pow: int = TrucoRules.truco_power(data)
			if mode == "campaign" and r_pow >= 11:
				CampaignSlamFX.play_card_impact(self, stage_root, cards_layer, cv.position + cv.size * 0.5, r_pow, str(_rival().get("base", _rival().get("id", "pulpero"))), true, vw, vh)
			else:
				_shake_table(9.0 if is_bomb else 5.8)
			var r_settle: Tween = create_tween()
			r_settle.tween_property(cv, "scale", Vector2(0.87, 0.87) if is_bomb else Vector2(0.85, 0.85), 0.04)
			r_settle.tween_property(cv, "scale", Vector2(0.82, 0.82), 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_after_play("rival")
			_save_online_snapshot()
	)

func _after_play(who: String) -> void:
	if hand_over:
		return
	if p_played.size() == r_played.size():
		var pp: int = TrucoRules.truco_power(p_played.back())
		var rp: int = TrucoRules.truco_power(r_played.back())
		if pp <= 4 and p_played.size() == 1:
			player_bluffed_this_hand = true
		var res: String = "player" if pp > rp else ("rival" if rp > pp else "tie")
		baza_results.append(res)
		var tgt_now: int = int(_rival()["target"])
		if res == "player":
			_rival_recoil()
			if (mode == "online" or mode == "practice") and not _rival_voice_char_id().is_empty() and randf() < 0.72:
				_rival_voice_sad_until = anim_t + 3.8
				AudioManager.play_char_voice(_rival_voice_char_id(), "pierde_baza")
			elif mode != "online" and mode != "practice":
				if pp <= 4 and randf() < 0.85:
					_show_dialogue(TrucoQuotesScript.pick_for(_rival_voice_id(), "low_win", TrucoQuotesScript.LOW_CARD_WIN), 3.0)
				elif tgt_now - p_score <= 3 and randf() < 0.70:
					_show_dialogue(TrucoQuotesScript.pick_for(_rival_voice_id(), "mp_danger", TrucoQuotesScript.MATCH_POINT_DANGER), 3.0)
				elif p_score - r_score >= 6 and randf() < 0.65:
					_show_dialogue(TrucoQuotesScript.pick_for(_rival_voice_id(), "losing_big", TrucoQuotesScript.LOSING_BIG), 3.0)
				elif randf() < 0.65:
					_show_dialogue(TrucoQuotesScript.pick_for(_rival_voice_id(), "lose", TrucoQuotesScript.LOSE_BAZA), 2.4)
		elif res == "rival":
			_set_rival_pose("wink", 1.1)
			_rival_lean_in()
			if (mode == "online" or mode == "practice") and not _rival_voice_char_id().is_empty():
				if tgt_now - r_score <= 3:
					if not AudioManager.play_char_voice(_rival_voice_char_id(), "match_point"):
						AudioManager.play_char_voice(_rival_voice_char_id(), "gana_baza")
				elif randf() < 0.72:
					AudioManager.play_char_voice(_rival_voice_char_id(), "gana_baza")
			elif mode != "online" and mode != "practice":
				if tgt_now - r_score <= 3 and randf() < 0.70:
					_show_dialogue(TrucoQuotesScript.pick_for(_rival_voice_id(), "match_point", TrucoQuotesScript.MATCH_POINT_AHEAD), 3.0)
				elif randf() < 0.65:
					_show_dialogue(TrucoQuotesScript.pick_for(_rival_voice_id(), "win", TrucoQuotesScript.WIN_BAZA), 2.4)
		# Safety guard: if all 3 bazas were played, never allow an empty winner deadlock
		var winner: String = _check_hand_winner()
		if winner == "" and p_played.size() >= 3 and r_played.size() >= 3:
			var pw_s: int = baza_results.count("player")
			var rw_s: int = baza_results.count("rival")
			winner = "player" if pw_s > rw_s else ("rival" if rw_s > pw_s else ("player" if mano_is_player else "rival"))
		if winner != "":
			busy = true
			_render_dock()
			var w_token: int = hand_reset_id
			get_tree().create_timer(0.72).timeout.connect(func():
				if w_token == hand_reset_id and not hand_over:
					_finish_hand(winner, maxi(1, truco_level + 1))
			)
			return
		turn = ("player" if mano_is_player else "rival") if res == "tie" else res
	else:
		turn = "rival" if who == "player" else "player"
	if not hand_over and turn == "rival":
		busy = true
		_render_dock()
		if mode != "online":
			var r_token: int = hand_reset_id
			get_tree().create_timer(0.65).timeout.connect(func():
				if r_token == hand_reset_id and not hand_over and turn == "rival" and pending.is_empty():
					busy = false
					_rival_act()
			)
	elif not hand_over:
		busy = false
		_render_dock()
		idle_timer.start()

func _check_hand_winner() -> String:
	if baza_results.size() < 2:
		return ""
	var pw: int = baza_results.count("player")
	var rw: int = baza_results.count("rival")
	if pw == 2:
		return "player"
	if rw == 2:
		return "rival"
	if baza_results.size() == 2:
		if baza_results[0] == "tie" and baza_results[1] != "tie":
			return str(baza_results[1])
		if baza_results[1] == "tie" and baza_results[0] != "tie":
			return str(baza_results[0])
		return ""
	if baza_results[2] != "tie":
		return str(baza_results[2])
	if baza_results[0] != "tie":
		return str(baza_results[0])
	return "player" if mano_is_player else "rival"

func _player_flor() -> void:
	idle_timer.stop()
	if not pending.is_empty() and str(pending.get("type", "")) == "truco":
		deferred_truco = pending.duplicate(true)
	pending.clear()
	flor_done = true
	envido_done = true
	_drama("¡FLOR!", "voz_flor", false)
	if mode == "online":
		online_flor_waiting_by = "player"
		OnlineClient.send_game({"type": "flor", "flor_val": TrucoRules.calc_flor(p_hand + p_played), "cards": (p_hand + p_played).duplicate(true)})
		busy = true
		_render_dock()
		_save_online_snapshot()
		return
	if TrucoRules.has_flor(r_hand):
		var rv_f: Dictionary = _rival()
		var pf: int = TrucoRules.calc_flor(p_hand + p_played)
		var rf: int = TrucoRules.calc_flor(r_hand + r_played)
		var rival_contra: bool = rf >= 30 or (rf >= 25 and randf() < float(rv_f["agg"]) + float(rv_f["bluff"]) * 0.45)
		if rival_contra:
			var w: String = "player" if pf > rf else ("rival" if rf > pf else ("player" if mano_is_player else "rival"))
			_show_dialogue("¡CONTRAFLOR! Los dos tienen Flor...", 2.8)
			_show_envido_card(pf, rf, w, 6)
			var tgt_pf: int = int(rv_f["target"])
			var ends_pf: bool = ((w == "player" and p_score + 6 >= tgt_pf) or (w == "rival" and r_score + 6 >= tgt_pf))
			if ends_pf:
				_reveal_rival_cards("FLOR DEL RIVAL: %d" % rf, 2.6)
			else:
				_pending_end_reveal_txt = "FLOR DEL RIVAL: %d" % rf
			_add_points(w, 6)
		else:
			_show_dialogue("Me achico con tu Flor... (+3 pa' vos)", 2.8)
			_add_points("player", 3)
	else:
		_show_dialogue("¡Y una Flor en el ojal! (+3)")
		_add_points("player", 3)
	if not deferred_truco.is_empty() and not hand_over:
		pending = deferred_truco.duplicate(true)
		deferred_truco.clear()
	_render_dock()
	if mode == "online":
		_save_online_snapshot()
	# FIX SOFTLOCK: si era turno del rival (ej. cantó envido y respondiste FLOR), retoma _rival_act()!
	if not hand_over and pending.is_empty() and turn == "rival":
		busy = true
		get_tree().create_timer(0.75).timeout.connect(func():
			busy = false
			_rival_act()
		)

func _player_envido_over_truco(call: String) -> void:
	# El envido está primero: guardamos el Truco pendiente y lo retomamos al terminar el tanto.
	if not pending.is_empty() and str(pending.get("type", "")) == "truco":
		deferred_truco = pending.duplicate(true)
		pending.clear()
	_player_envido(call)

func _player_envido(call: String) -> void:
	idle_timer.stop()
	if pending.is_empty():
		p_envido_calls += 1
	envido_stack.append(call)
	envido_reject = maxi(1, envido_accept)
	if call == "FALTA":
		envido_accept = _falta_envido_cost()
		_drama("¡FALTA ENVIDO!", "voz_falta", false)
	elif call == "REAL":
		envido_accept += 3
		_drama("¡REAL ENVIDO!", "voz_real", false)
	else:
		envido_accept += 2
		_drama("¡ENVIDO!", "p_envido", false)
	pending = {"type": "envido", "by": "player", "call": call}
	busy = true
	_render_dock()
	if mode == "online":
		_save_online_snapshot()
	if mode == "online":
		OnlineClient.send_game({"type": "envido", "call": call, "accept_pts": envido_accept, "reject_pts": envido_reject})
		return
	get_tree().create_timer(1.25).timeout.connect(func():
		_rival_respond_envido(call)
	)

func _rival_respond_envido(last_call: String) -> void:
	if not flor_done and p_played.is_empty() and r_played.is_empty() and TrucoRules.has_flor(r_hand):
		pending.clear()
		busy = false
		envido_done = true
		flor_done = true
		var f_quote: String = TrucoQuotesScript.pick_for(_rival_voice_id(), "flor", TrucoQuotesScript.FLORES)
		var f_has: bool = (mode != "practice") and (AudioManager.play_quote(_rival_voice_id(), f_quote) > 0.0)
		_drama("¡FLOR!", "voz_flor", true, not f_has)
		if mode != "practice":
			_show_dialogue_text_only(f_quote, 4.0)
		_add_points("rival", 3)
		_render_dock()
		return

	var rv: Dictionary = _rival()
	var tgt: int = int(rv["target"])
	var r_need: int = tgt - r_score
	var falta_cost: int = _falta_envido_cost()
	var re: int = TrucoRules.calc_envido(r_hand + r_played)
	var bluff: float = float(rv["bluff"])
	var style: String = str(rv["style"])
	var susp: float = _player_suspicion()

	var p_need: int = tgt - p_score
	var known_e: Array = cards_seen.duplicate()
	for c in r_hand:
		known_e.append(c)
	var unseen_e: Array = TrucoAIScript.build_unseen_deck(known_e)
	var p_fold_rate: float = clampf(float(p_folds) / maxf(1.0, float(p_folds + maxi(1, p_envido_calls + p_truco_calls))), 0.0, 1.0)
	var ev_action: String = TrucoAIScript.cfr_envido_response(
		re, not mano_is_player, maxi(1, envido_stack.size()),
		_can_raise_envido("ENVIDO"), _can_raise_envido("REAL"), _can_raise_envido("FALTA"),
		p_need, envido_reject
	)
	if ev_action == "":
		ev_action = TrucoAIScript.envido_ev_decision(
			re, r_hand, unseen_e, not mano_is_player,
			_can_raise_envido("ENVIDO"), _can_raise_envido("REAL"), _can_raise_envido("FALTA"),
			envido_accept, envido_reject, falta_cost, r_need, p_need,
			style, bluff, susp, p_fold_rate, TrucoRules
		)
	if ev_action == "ENVIDO" or ev_action == "REAL" or ev_action == "FALTA":
		envido_stack.append(ev_action)
		envido_reject = maxi(1, envido_accept)
		if ev_action == "ENVIDO":
			envido_accept += 2
		elif ev_action == "REAL":
			envido_accept += 3
		else:
			envido_accept = falta_cost
		pending = {"type": "envido", "by": "rival", "call": ev_action}
		busy = false
		var ev_label: String = "¡ENVIDO!" if ev_action == "ENVIDO" else ("¡REAL ENVIDO!" if ev_action == "REAL" else "¡FALTA ENVIDO!")
		var ev_vkey: String = "voz_envido" if ev_action == "ENVIDO" else ("voz_real" if ev_action == "REAL" else "voz_falta")
		var ev_q: String = TrucoQuotesScript.pick_for(_rival_voice_id(), "envido", TrucoQuotesScript.ENVIDOS)
		var ev_has: bool = (mode != "practice") and (AudioManager.play_quote(_rival_voice_id(), ev_q) > 0.0)
		_drama(ev_label, ev_vkey, true, not ev_has)
		if mode != "practice":
			_show_dialogue_text_only(ev_q, 4.0)
		_render_dock()
		return
	elif ev_action == "CALL":
		_drama("¡QUIERO!", "voz_quiero", true)
		get_tree().create_timer(0.95).timeout.connect(func():
			_resolve_envido(true)
		)
	else:
		_rival_recoil()
		_drama("NO QUIERO", "voz_noquiero", true)
		get_tree().create_timer(0.95).timeout.connect(func():
			_resolve_envido(false)
		)

func _resolve_contraflor(accept: bool) -> void:
	pending.clear()
	flor_done = true
	envido_done = true
	busy = false
	if mode == "online":
		OnlineClient.send_game({"type": "flor_resp", "contra": accept, "flor_val": TrucoRules.calc_flor(p_hand + p_played), "cards": (p_hand + p_played).duplicate(true)})
	if not accept:
		if _player_voice_char_id() == "matias":
			_drama("¡En tu culo hay olor!", "flor_achico", false)
		else:
			_drama("ACHICO", "p_noquiero", false)
		_add_points("rival", 3)
	else:
		var pf: int = TrucoRules.calc_flor(p_hand + p_played)
		var rf: int = TrucoRules.calc_flor(r_hand + r_played)
		var w: String = "player" if pf > rf else ("rival" if rf > pf else ("player" if mano_is_player else "rival"))
		_show_envido_card(pf, rf, w, 6)
		var tgt_cf: int = int(_rival()["target"])
		var ends_cf: bool = ((w == "player" and p_score + 6 >= tgt_cf) or (w == "rival" and r_score + 6 >= tgt_cf))
		if ends_cf:
			_reveal_rival_cards("FLOR DEL RIVAL: %d" % rf, 2.6)
			busy = true
			_render_dock()
			get_tree().create_timer(2.7).timeout.connect(func():
				busy = false
				_add_points(w, 6)
			)
			return
		_pending_end_reveal_txt = "FLOR DEL RIVAL: %d" % rf
		_add_points(w, 6)
	if not deferred_truco.is_empty() and not hand_over:
		pending = deferred_truco.duplicate(true)
		deferred_truco.clear()
	_render_dock()
	if mode == "online":
		_save_online_snapshot()
	if not hand_over and pending.is_empty() and turn == "rival" and mode != "online":
		busy = true
		get_tree().create_timer(0.65).timeout.connect(func():
			busy = false
			_rival_act()
		)

func _resolve_envido(accepted: bool) -> void:
	var caller: String = str(pending.get("by", "player"))
	pending.clear()
	envido_done = true
	busy = false
	if mode == "online":
		OnlineClient.send_game({"type": "envido_resp", "accept": accepted, "accept_pts": envido_accept, "reject_pts": maxi(1, envido_reject)})
	if not accepted:
		_drama("NO QUIERO", "voz_no_quiero_envido", caller == "player")
		_add_points(caller, maxi(1, envido_reject))
	else:
		var pe: int = TrucoRules.calc_envido(p_hand + p_played)
		if mode != "online" and bool(relics["cinta"]):
			pe = mini(33, pe + 2)
		var re: int = TrucoRules.calc_envido(r_hand + r_played)
		var w: String = "player" if pe > re else ("rival" if re > pe else ("player" if mano_is_player else "rival"))
		TrucoAIScript.record_player_event("hand", 1.0)
		if caller == "player":
			TrucoAIScript.record_player_event("envido_call", float(pe))
			if pe < 23:
				var _rb: Dictionary = TrucoAIScript.pick_reactive_phrase("bluff_caught")
				if not _rb.is_empty() and mode != "online":
					AudioManager.play_char_voice(_rival_voice_char_id(), str(_rb["key"]), false)
					_show_dialogue(str(_rb["text"]), 2.9)
		if w == "player" and caller == "player":
			p_envido_wins += 1
		if mode != "online":
			if w == "player" and pe >= 31 and randf() < 0.70:
				var _rh: Dictionary = TrucoAIScript.pick_reactive_phrase("envido_lost_high")
				if not _rh.is_empty():
					_show_dialogue_text_only(str(_rh["text"]), 3.4)
			elif w == "rival" and caller == "player" and randf() < 0.70:
				var _rw: Dictionary = TrucoAIScript.pick_reactive_phrase("envido_win_big")
				if not _rw.is_empty():
					_show_dialogue_text_only(str(_rw["text"]), 3.4)
		_show_envido_card(pe, re, w, envido_accept)
		var tgt_e: int = int(_rival()["target"])
		var ends_e: bool = ((w == "player" and p_score + envido_accept >= tgt_e) or (w == "rival" and r_score + envido_accept >= tgt_e))
		if ends_e:
			_reveal_rival_cards("ENVIDO DEL RIVAL: %d" % re, 2.6, _pick_envido_cards(r_played + r_hand))
			busy = true
			_render_dock()
			var ev_tok: int = hand_reset_id
			get_tree().create_timer(2.7).timeout.connect(func():
				if ev_tok == hand_reset_id:
					busy = false
					_add_points(w, envido_accept)
			)
			return
		_pending_end_reveal_txt = "ENVIDO DEL RIVAL: %d" % re
		_add_points(w, envido_accept)
	if not deferred_truco.is_empty() and not hand_over:
		pending = deferred_truco.duplicate(true)
		deferred_truco.clear()
		_show_dialogue("Ahora sí... ¡el Truco sigue en pie!", 2.4)
	_render_dock()
	if mode == "online":
		_save_online_snapshot()
	# FIX SOFTLOCK: si era turno del rival y no hay truco pendiente, retoma _rival_act()!
	if not hand_over and pending.is_empty() and turn == "rival" and mode != "online":
		busy = true
		get_tree().create_timer(0.75).timeout.connect(func():
			busy = false
			_rival_act()
		)

func _player_truco(lvl: int) -> void:
	idle_timer.stop()
	if pending.is_empty():
		p_truco_calls += 1
		if player_bluffed_this_hand:
			p_truco_weak_reveals += 1
	var nm: String = "¡TRUCO!" if lvl == 1 else ("¡RETRUCO!" if lvl == 2 else "¡VALE CUATRO!")
	var vk: String = "p_truco" if lvl == 1 else ("voz_retruco" if lvl == 2 else "voz_vale4")
	_drama(nm, vk, false)
	pending = {"type": "truco", "by": "player", "level": lvl}
	busy = true
	_render_dock()
	if mode == "online":
		_save_online_snapshot()
	if mode == "online":
		OnlineClient.send_game({"type": "truco", "lvl": lvl})
		return
	get_tree().create_timer(1.15).timeout.connect(func():
		_rival_respond_truco(lvl)
	)

func _rival_respond_truco(lvl: int) -> void:
	var rv: Dictionary = _rival()
	var str_val: float = _rival_hand_strength()
	var susp: float = _player_suspicion()
	var bluff: float = float(rv["bluff"])
	var agg: float = float(rv["agg"])
	var tgt: int = int(rv["target"])
	var won_first: bool = baza_results.size() >= 1 and baza_results[0] == "rival"
	var lost_first: bool = baza_results.size() >= 1 and baza_results[0] == "player"
	var style_now: String = str(rv.get("style", "conservador"))
	var is_last_baza: bool = (r_hand.size() <= 1 or baza_results.size() >= 2)
	var guaranteed: bool = TrucoAIScript.is_guaranteed_win(r_hand, p_played, r_played, baza_results, cards_seen, mano_is_player, TrucoRules)

	# Lectura exacta de la mesa: incluir también la carta que la IA YA tiró en esta baza
	var rival_on_table: bool = r_played.size() > p_played.size()
	var dead_hand: bool = false
	var best_r_pw: int = -1
	for c in r_hand:
		best_r_pw = maxi(best_r_pw, TrucoRules.truco_power(c))
	if rival_on_table and not r_played.is_empty():
		best_r_pw = maxi(best_r_pw, TrucoRules.truco_power(r_played.back()))
	if p_played.size() > r_played.size() and not r_hand.is_empty():
		var shown_pw: int = TrucoRules.truco_power(p_played.back())
		var tie_wins_me: bool = (won_first or (baza_results.size() == 2 and not mano_is_player))
		if best_r_pw < shown_pw or (best_r_pw == shown_pw and not tie_wins_me and (lost_first or is_last_baza)):
			if is_last_baza or (lost_first and r_hand.size() <= 2):
				dead_hand = true

	# Percentil real de la mejor carta activa (en mano o YA jugada en esta baza) contra el mazo no visto
	var known_now: Array = cards_seen.duplicate()
	for c in r_hand:
		known_now.append(c)
	for c in r_played:
		known_now.append(c)
	for c in p_played:
		known_now.append(c)
	var unseen_now: Array = TrucoAIScript.build_unseen_deck(known_now)
	var top_pct: float = 0.0
	for c in r_hand:
		top_pct = maxf(top_pct, TrucoAIScript.card_percentile(c, unseen_now, TrucoRules))
	if rival_on_table and not r_played.is_empty():
		var tbl_pct: float = TrucoAIScript.card_percentile(r_played.back(), unseen_now, TrucoRules)
		if is_last_baza and baza_results.size() == 2 and str(baza_results[0]) == "tie" and not mano_is_player:
			tbl_pct = minf(1.0, tbl_pct + 0.05)
		top_pct = maxf(top_pct, tbl_pct)

	# En mano muerta visible (no puede ni empatar la carta ya puesta), nunca pagar "QUIERO" gratis
	if dead_hand and not guaranteed:
		pending.clear()
		busy = false
		_rival_recoil()
		_drama("NO QUIERO", "voz_noquiero", true)
		_finish_hand("player", maxi(1, lvl))
		return

	# Ajustar umbral según personalidad, sospecha de mentira y ventaja de primera baza
	var threshold: float = 0.44 + (lvl - 1) * 0.14 - susp * 0.22 - bluff * 0.14
	if style_now == "conservador":
		threshold += 0.08
	elif style_now == "tramposo":
		threshold -= 0.06
	elif style_now == "calculador":
		threshold += 0.05 - susp * 0.10
	elif style_now == "matrero":
		threshold -= randf_range(-0.06, 0.10)
	if won_first:
		threshold -= 0.14
	elif lost_first:
		threshold += 0.10
	var tie_first: bool = (baza_results.size() == 1 and str(baza_results[0]) == "tie")
	if tie_first:
		threshold += 0.08
	if (is_last_baza or tie_first) and p_played.size() <= r_played.size():
		# En última baza o tras parda en primera, usar la mejor carta activa real (no el promedio)
		str_val = top_pct
	if tie_first and not guaranteed and p_played.size() <= r_played.size() and top_pct < 0.35:
		# En parda de primera, no pagar "QUIERO" pasivo con un 6 o menos
		if lvl >= 3 or randf() >= bluff * 0.25:
			pending.clear()
			busy = false
			_rival_recoil()
			var _lp_p: Dictionary = TrucoAIScript.pick_reactive_phrase("lo_hice_saltar")
			if not _lp_p.is_empty() and mode != "online":
				_show_dialogue_text_only(str(_lp_p["text"]), 3.4)
			_drama("NO QUIERO", "voz_noquiero", true)
			_finish_hand("player", maxi(1, lvl))
			return

	# ¿Te retruca con carta fuerte o ganando garantizado?
	if (guaranteed or str_val >= 0.72 or (won_first and str_val >= 0.56 and randf() < agg * 0.65)) and lvl < 3:
		var nxt: int = lvl + 1
		truco_level = lvl
		truco_owner = "rival"
		pending = {"type": "truco", "by": "rival", "level": nxt}
		busy = false
		var r_quote: String = TrucoQuotesScript.pick_for(_rival_voice_id(), "retruco", TrucoQuotesScript.RETRUCOS) if nxt == 2 else TrucoQuotesScript.pick_for(_rival_voice_id(), "vale4", TrucoQuotesScript.VALE4)
		var r_vkey: String = "voz_retruco" if nxt == 2 else "voz_vale4"
		var r_has: bool = (mode != "practice") and (AudioManager.play_quote(_rival_voice_id(), r_quote) > 0.0)
		_drama("¡RETRUCO!" if nxt == 2 else "¡VALE CUATRO!", r_vkey, true, not r_has)
		if mode != "practice":
			_show_dialogue_text_only(r_quote, 4.2)
		_render_dock()
		return

	# Farol picante de retruco en la última baza si tiene basura (en vez de aceptar como sonso con un 4)
	if is_last_baza and not guaranteed and p_played.size() <= r_played.size() and top_pct < 0.28 and lvl < 3:
		var safe_to_bluff: bool = (p_score + maxi(1, lvl + 1) < tgt)
		var bluff_chance: float = bluff * 0.42 + susp * 0.22
		if style_now == "matrero" or style_now == "tramposo":
			bluff_chance += 0.14
		elif style_now == "conservador":
			bluff_chance *= 0.4
		if safe_to_bluff and randf() < bluff_chance:
			var bnxt: int = lvl + 1
			truco_level = lvl
			truco_owner = "rival"
			pending = {"type": "truco", "by": "rival", "level": bnxt}
			busy = false
			var b_quote: String = TrucoQuotesScript.pick_for(_rival_voice_id(), "retruco", TrucoQuotesScript.RETRUCOS) if bnxt == 2 else TrucoQuotesScript.pick_for(_rival_voice_id(), "vale4", TrucoQuotesScript.VALE4)
			var b_vkey: String = "voz_retruco" if bnxt == 2 else "voz_vale4"
			var b_has: bool = (mode != "practice") and (AudioManager.play_quote(_rival_voice_id(), b_quote) > 0.0)
			_drama("¡RETRUCO!" if bnxt == 2 else "¡VALE CUATRO!", b_vkey, true, not b_has)
			if mode != "practice":
				_show_dialogue_text_only(b_quote, 4.2)
			_render_dock()
			return
		# Si no se anima a correrte mintiendo con basura, se va al mazo con dignidad
		pending.clear()
		busy = false
		_rival_recoil()
		_drama("NO QUIERO", "voz_noquiero", true)
		_finish_hand("player", maxi(1, lvl))
		return

	# Solo paga "QUIERO" si tiene cartas reales o una sospecha muy fuerte con carta media
	var accept: bool = guaranteed or str_val >= threshold or (str_val >= 0.36 and randf() < (bluff * 0.28 + susp * 0.32))
	if accept:
		truco_level = lvl
		truco_owner = "rival"
		pending.clear()
		_drama("¡QUIERO!", "voz_quiero", true)
		get_tree().create_timer(0.95).timeout.connect(func():
			busy = false
			_render_dock()
			if turn == "rival":
				_rival_act()
		)
	else:
		pending.clear()
		busy = false
		_rival_recoil()
		if mode != "online" and randf() < 0.75:
			var _ls: Dictionary = TrucoAIScript.pick_reactive_phrase("lo_hice_saltar")
			if not _ls.is_empty():
				_show_dialogue_text_only(str(_ls["text"]), 3.4)
		_drama("NO QUIERO", "voz_noquiero", true)
		_finish_hand("player", maxi(1, lvl))

func _resolve_truco(accept: bool) -> void:
	var lvl: int = int(pending.get("level", 1))
	pending.clear()
	if mode == "online":
		OnlineClient.send_game({"type": "truco_resp", "accept": accept, "lvl": lvl})
	if not accept:
		p_folds += 1
		if baza_results.is_empty():
			TrucoAIScript.record_player_event("truco_fold_baza1", 1.0)
			var _rf: Dictionary = TrucoAIScript.pick_reactive_phrase("fold_baza1")
			if not _rf.is_empty() and mode != "online":
				AudioManager.play_char_voice(_rival_voice_char_id(), str(_rf["key"]), false)
				_show_dialogue(str(_rf["text"]), 2.8)
		_drama("NO QUIERO", "p_noquiero")
		if mode != "online" and (lvl >= 2 or not baza_results.is_empty()):
			var _hs: Dictionary = TrucoAIScript.pick_reactive_phrase("hizo_saltar")
			if not _hs.is_empty():
				_show_dialogue_text_only(str(_hs["text"]), 3.5)
		_finish_hand("rival", maxi(1, lvl))
		return
	truco_level = lvl
	truco_owner = "player"
	_drama("¡QUIERO!", "p_quiero")
	_render_dock()
	if mode == "online":
		_save_online_snapshot()
	if turn == "rival" and mode != "online":
		_rival_act()

func _rival_act() -> void:
	if hand_over or busy or not pending.is_empty() or turn != "rival":
		return
	if AudioManager.is_voice_busy():
		var w_tok: int = hand_reset_id
		get_tree().create_timer(0.15).timeout.connect(func():
			if w_tok == hand_reset_id and not hand_over and turn == "rival" and pending.is_empty():
				_rival_act()
		)
		return
	var rv: Dictionary = _rival()
	var style: String = str(rv["style"])
	var bluff: float = float(rv["bluff"])
	var agg: float = float(rv["agg"])
	var tgt: int = int(rv["target"])
	var r_need: int = tgt - r_score
	var p_need: int = tgt - p_score

	if not flor_done and not envido_done and p_played.is_empty() and r_played.is_empty() and TrucoRules.has_flor(r_hand):
		flor_done = true
		envido_done = true
		var f_quote: String = TrucoQuotesScript.pick_for(_rival_voice_id(), "flor", TrucoQuotesScript.FLORES)
		var f_has: bool = (mode != "practice") and (AudioManager.play_quote(_rival_voice_id(), f_quote) > 0.0)
		_drama("¡FLOR!", "voz_flor", true, not f_has)
		if mode != "practice":
			_show_dialogue_text_only(f_quote, 4.0)
		if TrucoRules.has_flor(p_hand):
			pending = {"type": "contraflor", "by": "rival"}
			_render_dock()
			return
		if _player_voice_char_id() == "matias":
			get_tree().create_timer(1.15).timeout.connect(func():
				if not hand_over:
					AudioManager.play_char_voice("matias", "flor_achico", false)
					_show_dialogue("¡En tu culo hay olor!", 2.2)
			)
		var r_flor_pts: int = TrucoRules.calc_flor(r_hand + r_played)
		if r_score + 3 >= tgt:
			_reveal_rival_cards("FLOR DEL RIVAL: %d" % r_flor_pts, 2.5)
			busy = true
			_render_dock()
			get_tree().create_timer(2.6).timeout.connect(func():
				busy = false
				_add_points("rival", 3)
			)
			return
		_pending_end_reveal_txt = "FLOR DEL RIVAL: %d" % r_flor_pts
		_add_points("rival", 3)
		if hand_over:
			return

	if not envido_done and truco_level == 0 and p_played.is_empty() and r_played.is_empty():
		var re: int = TrucoRules.calc_envido(r_hand + r_played)
		var call_chance: float = 0.78 if style == "envidero" else 0.58
		if re >= 28 and randf() < call_chance:
			envido_stack = ["ENVIDO"]
			envido_accept = 2
			envido_reject = 1
			pending = {"type": "envido", "by": "rival", "call": "ENVIDO"}
			var e_quote: String = TrucoQuotesScript.pick_for(_rival_voice_id(), "envido", TrucoQuotesScript.ENVIDOS)
			var e_has: bool = (mode != "practice") and (AudioManager.play_quote(_rival_voice_id(), e_quote) > 0.0)
			_drama("¡ENVIDO!", "voz_envido", true, not e_has)
			if mode != "practice":
				_show_dialogue_text_only(e_quote, 4.2)
			_render_dock()
			return
		elif re >= 23 and (style == "envidero" or randf() < bluff * 0.65):
			envido_stack = ["ENVIDO"]
			envido_accept = 2
			envido_reject = 1
			pending = {"type": "envido", "by": "rival", "call": "ENVIDO"}
			var e_quote2: String = TrucoQuotesScript.pick_for(_rival_voice_id(), "envido", TrucoQuotesScript.ENVIDOS)
			var e_has2: bool = (mode != "practice") and (AudioManager.play_quote(_rival_voice_id(), e_quote2) > 0.0)
			_drama("¡ENVIDO!", "voz_envido", true, not e_has2)
			if mode != "practice":
				_show_dialogue_text_only(e_quote2, 4.2)
			_render_dock()
			return

	var str_val: float = _rival_hand_strength()
	var won_first: bool = baza_results.size() >= 1 and baza_results[0] == "rival"
	var desperate: bool = p_need <= 2 and r_need >= 4
	var want_truco: bool = (str_val >= 0.66 and randf() < agg) or (won_first and randf() < agg * 0.55) or (desperate and randf() < 0.6) or (randf() < bluff * 0.28)
	if truco_level < 3 and (truco_owner == "" or truco_owner == "rival") and want_truco:
		var nxt: int = truco_level + 1
		pending = {"type": "truco", "by": "rival", "level": nxt}
		var t_quote: String = TrucoQuotesScript.pick_for(_rival_voice_id(), "truco", TrucoQuotesScript.TRUCOS) if nxt == 1 else (TrucoQuotesScript.pick_for(_rival_voice_id(), "retruco", TrucoQuotesScript.RETRUCOS) if nxt == 2 else TrucoQuotesScript.pick_for(_rival_voice_id(), "vale4", TrucoQuotesScript.VALE4))
		var t_vkey: String = "voz_truco" if nxt == 1 else ("voz_retruco" if nxt == 2 else "voz_vale4")
		var t_has: bool = (mode != "practice") and (AudioManager.play_quote(_rival_voice_id(), t_quote) > 0.0)
		_drama("¡TRUCO!" if nxt == 1 else ("¡RETRUCO!" if nxt == 2 else "¡VALE CUATRO!"), t_vkey, true, not t_has)
		if mode != "practice":
			_show_dialogue_text_only(t_quote, 4.4)
		_render_dock()
		return
	_rival_play_card()

func _add_points(who: String, pts: int) -> void:
	if who == "player":
		p_score += pts
	else:
		r_score += pts
	_sync_hud()
	if mode == "online" and (p_score >= int(_rival()["target"]) or r_score >= int(_rival()["target"])):
		OnlineClient.clear_match_snapshot()
	var tgt: int = int(_rival()["target"])
	if p_score >= tgt or r_score >= tgt:
		hand_over = true
		idle_timer.stop()
		sena_timer.stop()
		var won: bool = p_score >= tgt
		get_tree().create_timer(1.0).timeout.connect(func():
			_end_battle(won)
		)

func _finish_hand(winner: String, pts: int) -> void:
	if hand_over:
		return
	var final_pts: int = pts
	if mode != "online" and winner == "player" and truco_level > 0 and bool(relics["vela"]):
		final_pts += 1
	hand_over = true
	idle_timer.stop()
	mano_is_player = not mano_is_player
	if winner == "rival":
		_rival_laugh()
	else:
		_rival_recoil()
	var w_msg: String = "Ganaste la mano (+%d)" % final_pts if winner == "player" else "Ganó %s (+%d)" % [str(_rival()["name"]), final_pts]
	_show_dialogue(w_msg, 1.55)
	_add_points(winner, final_pts)
	_render_dock()
	var reveal_delay: float = 1.65
	if _pending_end_reveal_txt != "":
		var _rev_cards: Array = _pending_end_reveal_cards.duplicate(true)
		if _pending_end_reveal_txt.begins_with("ENVIDO"):
			_rev_cards = _pick_envido_cards(_rev_cards if not _rev_cards.is_empty() else (r_played + r_hand))
		_reveal_rival_cards(_pending_end_reveal_txt, 2.35, _rev_cards)
		_pending_end_reveal_txt = ""
		_pending_end_reveal_cards = []
		reveal_delay = 2.50
	var tgt: int = int(_rival()["target"])
	if mode == "online":
		if p_score >= tgt or r_score >= tgt:
			OnlineClient.clear_match_snapshot()
		else:
			_save_online_snapshot()
	if p_score < tgt and r_score < tgt:
		hand_reset_id += 1
		var rid: int = hand_reset_id
		get_tree().create_timer(reveal_delay).timeout.connect(func():
			if rid == hand_reset_id and hand_over and not overlay.visible:
				_start_hand()
		)

func _end_battle(won: bool) -> void:
	var rv: Dictionary = _rival()
	var last_node: bool = node_idx >= _total_nodes() - 1
	if won and mode == "campaign":
		gold += int(rv["reward"])
		if not last_node:
			node_idx += 1
		max_node_idx = maxi(max_node_idx, node_idx)
		_save_campaign()
	_sync_hud()

	overlay.visible = true
	_clear_overlay()
	var shade: ColorRect = ColorRect.new()
	shade.set_anchors_preset(PRESET_FULL_RECT)
	shade.color = Color(0.02, 0.01, 0.01, 0.72)
	overlay.add_child(shade)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.position = Vector2(56, vh * 0.34)
	vb.size = Vector2(vw - 112, 420)
	vb.add_theme_constant_override("separation", 16)
	overlay.add_child(vb)

	var my_av_path: String = _my_avatar_path()
	if ResourceLoader.exists(my_av_path):
		var pav: TextureRect = TextureRect.new()
		pav.texture = load(my_av_path)
		pav.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pav.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pav.custom_minimum_size = Vector2(116, 116)
		pav.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		pav.mouse_filter = MOUSE_FILTER_IGNORE
		vb.add_child(pav)
	var t: Label = Label.new()
	t.text = "LIBERTAD" if (won and last_node and mode == "campaign") else ("VICTORIA" if won else "DERROTADO")
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_color_override("font_color", Color(0.85, 0.68, 0.53))
	t.add_theme_font_size_override("font_size", 46)
	vb.add_child(t)

	if mode == "campaign":
		_play_story_audio("res://assets/audio/%s/%s.mp3" % [_campaign_audio_slug(), "gana" if won else "pierde"])
	var quote: Label = Label.new()
	quote.text = str(rv["win_line"]) if won else str(rv["lose_line"])
	quote.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	quote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quote.add_theme_color_override("font_color", Color(0.89, 0.84, 0.78))
	quote.add_theme_font_size_override("font_size", 20)
	vb.add_child(quote)

	if won and mode == "campaign" and not last_node:
		var rew: Label = Label.new()
		rew.text = "+%d oros (Total: %d)" % [int(rv["reward"]), gold]
		rew.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rew.add_theme_color_override("font_color", Color(0.84, 0.66, 0.39))
		rew.add_theme_font_size_override("font_size", 18)
		vb.add_child(rew)
		vb.add_child(_make_btn("VER CAMINO DE POSTAS >", Color(0.34, 0.26, 0.21), func():
			_show_map()
		))
		vb.add_child(_make_btn("PULPERÍA DE MACUMBAS", Color(0.28, 0.38, 0.16), func():
			_show_shop()
		))
	elif won and last_node and mode == "campaign":
		vb.add_child(_make_btn("VER FINAL (CINEMÁTICA)", Color(0.52, 0.12, 0.16), func():
			_show_story_cutscene("final", func(): _show_intro())
		))
	elif not won and mode == "campaign":
		vb.add_child(_make_btn("REINTENTAR ESTA MESA", Color(0.52, 0.10, 0.15), func():
			_show_chapter()
		))
		vb.add_child(_make_btn("VOLVER AL INICIO", Color(0.19, 0.17, 0.17), _show_intro))
	elif mode == "practice":
		if not _rival_voice_char_id().is_empty():
			AudioManager.play_char_voice(_rival_voice_char_id(), "derrota" if won else "victoria")
		vb.add_child(_make_btn("REVANCHA (A %d)" % practice_target, Color(0.15, 0.29, 0.24), func():
			p_score = 0
			r_score = 0
			mano_is_player = true
			overlay.visible = false
			_clear_overlay()
			_load_rival_art()
			_start_hand()
		))
		vb.add_child(_make_btn("ELEGIR OTRO AMIGO", Color(0.26, 0.34, 0.44), _show_practice_picker))
		vb.add_child(_make_btn("VOLVER AL INICIO", Color(0.52, 0.10, 0.15), _show_intro))
	elif mode == "tutorial":
		vb.add_child(_make_btn("OTRA PRÁCTICA (A 12)", Color(0.15, 0.29, 0.24), func():
			p_score = 0
			r_score = 0
			mano_is_player = true
			overlay.visible = false
			_clear_overlay()
			_load_rival_art()
			_start_hand()
		))
		vb.add_child(_make_btn("VER REGLAS", Color(0.29, 0.25, 0.20), _show_tutorial_rules))
		vb.add_child(_make_btn("VOLVER AL INICIO", Color(0.52, 0.10, 0.15), _show_intro))
	elif mode == "online":
		if not _rival_voice_char_id().is_empty():
			AudioManager.play_char_voice(_rival_voice_char_id(), "derrota" if won else "victoria")
		vb.add_child(_make_btn("REVANCHA", Color(0.15, 0.29, 0.24), func():
			OnlineClient.send_game({"type": "rematch"})
			p_score = 0
			r_score = 0
			mano_is_player = OnlineClient.is_host
			overlay.visible = false
			_clear_overlay()
			_load_rival_art()
			_start_hand()
		))
		vb.add_child(_make_btn("VOLVER AL INICIO", Color(0.52, 0.10, 0.15), _show_intro))
	else:
		vb.add_child(_make_btn("VOLVER A LA NOCHE", Color(0.52, 0.10, 0.15), _show_intro))

func _show_shop() -> void:
	overlay.visible = true
	sena_timer.stop()
	idle_timer.stop()
	_clear_overlay()
	var shade: ColorRect = ColorRect.new()
	shade.set_anchors_preset(PRESET_FULL_RECT)
	shade.color = Color(0.04, 0.04, 0.06, 0.84)
	overlay.add_child(shade)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.position = Vector2(44, vh * 0.24)
	vb.size = Vector2(vw - 88, 680)
	vb.add_theme_constant_override("separation", 14)
	overlay.add_child(vb)

	var hdr: Label = Label.new()
	hdr.text = "PULPERÍA FOLKLÓRICA"
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_theme_color_override("font_color", Color(0.85, 0.68, 0.53))
	hdr.add_theme_font_size_override("font_size", 32)
	vb.add_child(hdr)

	var shop_rumor: String = TrucoQuotesScript.rumor_for_node(node_idx)
	AudioManager.play_quote("curandera", shop_rumor)
	var g_lbl: Label = Label.new()
	g_lbl.text = "Oros: %d  ·  “%s”" % [gold, shop_rumor]
	g_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	g_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	g_lbl.add_theme_color_override("font_color", Color(0.84, 0.66, 0.39))
	g_lbl.add_theme_font_size_override("font_size", 17)
	vb.add_child(g_lbl)

	for item in SHOP_ITEMS:
		var iid: String = str(item["id"])
		var cost: int = int(item["cost"])
		var owned: bool = (iid == "vela" and bool(relics["vela"])) or (iid == "cinta" and bool(relics["cinta"]))
		var row: PanelContainer = PanelContainer.new()
		var st: StyleBoxFlat = StyleBoxFlat.new()
		st.bg_color = Color(0.09, 0.08, 0.10, 0.94)
		st.border_color = Color(0.48, 0.43, 0.36, 0.85)
		st.set_border_width_all(2)
		st.set_corner_radius_all(8)
		st.content_margin_left = 14
		st.content_margin_right = 14
		st.content_margin_top = 10
		st.content_margin_bottom = 10
		row.add_theme_stylebox_override("panel", st)

		var hbox: HBoxContainer = HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 10)
		var info: VBoxContainer = VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var nm: Label = Label.new()
		nm.text = "%s (%d oros)" % [str(item["name"]), cost]
		nm.add_theme_color_override("font_color", Color(0.92, 0.85, 0.69))
		nm.add_theme_font_size_override("font_size", 18)
		info.add_child(nm)
		var ds: Label = Label.new()
		ds.text = str(item["desc"])
		ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ds.add_theme_color_override("font_color", Color(0.86, 0.78, 0.65))
		ds.add_theme_font_size_override("font_size", 14)
		info.add_child(ds)
		if item.has("lore"):
			var lr: Label = Label.new()
			lr.text = "“%s”" % str(item["lore"])
			lr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			lr.add_theme_color_override("font_color", Color(0.76, 0.64, 0.44))
			lr.add_theme_font_size_override("font_size", 12)
			info.add_child(lr)
		hbox.add_child(info)

		var btn_txt: String = "YA TENÉS" if owned else ("COMPRAR" if gold >= cost else "FALTA ORO")
		var btn_col: Color = Color(0.16, 0.19, 0.27) if (owned or gold < cost) else Color(0.17, 0.30, 0.24)
		var b: Button = _make_btn(btn_txt, btn_col, func():
			if owned or gold < cost:
				return
			gold -= cost
			if iid == "vela":
				relics["vela"] = true
			elif iid == "cinta":
				relics["cinta"] = true
			elif iid == "mate":
				relics["mate_charges"] = int(relics["mate_charges"]) + 1
			_save_campaign()
			_sync_hud()
			_show_shop()
		)
		b.custom_minimum_size = Vector2(130, 56)
		b.disabled = owned or gold < cost
		hbox.add_child(b)
		row.add_child(hbox)
		vb.add_child(row)

	vb.add_child(_make_btn("VOLVER AL CAMINO >", Color(0.55, 0.10, 0.15), _show_map))

func _on_rival_sena_tick() -> void:
	if mode == "online" or hand_over or overlay.visible or r_hand.is_empty():
		return
	var rv: Dictionary = _rival()
	var deception: float = float(rv["deception"])
	var best: int = 0
	for c in r_hand:
		best = maxi(best, TrucoRules.truco_power(c))
	# Seña falsa según picardía del jefe
	if randf() < deception:
		if best <= 6:
			_set_rival_pose("brows" if randf() < 0.5 else "wink", 1.15)
			_rival_lean_in()
		elif best >= 13:
			_set_rival_pose("angry", 0.90)
		return
	if best >= 13 and randf() < 0.65:
		_set_rival_pose("brows", 1.15)
		_rival_lean_in()
	elif best >= 11 and randf() < 0.55:
		_set_rival_pose("wink", 1.10)
	elif best <= 6 and randf() < 0.40:
		_set_rival_pose("angry", 0.85)

func _on_idle_taunt() -> void:
	if overlay.visible or hand_over or busy or turn != "player":
		return
	if mode == "online":
		if not _rival_voice_char_id().is_empty() and not AudioManager.is_voice_busy():
			AudioManager.play_char_voice(_rival_voice_char_id(), "apura")
		return
	if AudioManager.is_voice_busy():
		return
	var rv: Dictionary = _rival()
	var k: String = "voz_apura1" if taunt_idx % 2 == 0 else "voz_apura2"
	var txt: String = TrucoQuotesScript.boss_taunt(str(rv["id"]))
	taunt_idx += 1
	_set_rival_pose("shout", 1.10)
	var had_quote: bool = AudioManager.play_quote(str(rv["id"]), txt) > 0.0
	if had_quote:
		_show_dialogue_text_only(txt, 3.5)
	else:
		_show_dialogue(txt, 3.5)
		AudioManager.play_voice(k)
	_rival_lean_in()


# ==========================================================
# MODO 1v1 ONLINE (APK MATIAS / PWA SABRI)
# ==========================================================
func _show_online_lobby() -> void:
	overlay.visible = true
	sena_timer.stop()
	idle_timer.stop()
	_clear_overlay()

	var bg: TextureRect = TextureRect.new()
	bg.set_anchors_preset(PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.texture = load("res://assets/layers/bg_title_duo.jpg" if ResourceLoader.exists("res://assets/layers/bg_title_duo.jpg") else "res://assets/layers/bg_pulperia.jpg")
	overlay.add_child(bg)

	var shade: ColorRect = ColorRect.new()
	shade.set_anchors_preset(PRESET_FULL_RECT)
	shade.color = Color(0.04, 0.04, 0.06, 0.78)
	overlay.add_child(shade)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.position = Vector2(44, 96)
	vb.size = Vector2(vw - 88, vh - 140)
	vb.add_theme_constant_override("separation", 14)
	overlay.add_child(vb)

	var ttl: Label = Label.new()
	ttl.text = "DUELO 1v1 ONLINE"
	ttl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ttl.add_theme_color_override("font_color", Color(0.87, 0.71, 0.55))
	ttl.add_theme_font_size_override("font_size", 36)
	vb.add_child(ttl)

	var saved_snap: Dictionary = OnlineClient.load_match_snapshot()
	if not saved_snap.is_empty() and str(saved_snap.get("room_code", "")).length() >= 3:
		var res_btn: Button = _make_btn("VOLVER A SALA %s (%d - %d)" % [str(saved_snap.get("room_code", "")), int(saved_snap.get("p_score", 0)), int(saved_snap.get("r_score", 0))], Color(0.18, 0.38, 0.36), func():
			_resume_online_from_snapshot(saved_snap)
		)
		vb.add_child(res_btn)

	var who_lbl: Label = Label.new()
	var my_ch: Dictionary = OnlineRoster.get_by_id(OnlineClient.selected_char_id)
	who_lbl.text = "Jugás como: %s · %s" % [_my_display_name(), str(my_ch["name"])]
	who_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	who_lbl.add_theme_color_override("font_color", Color(0.86, 0.81, 0.73))
	who_lbl.add_theme_font_size_override("font_size", 18)
	vb.add_child(who_lbl)

	var pts_row: HBoxContainer = HBoxContainer.new()
	pts_row.add_theme_constant_override("separation", 10)
	var b15: Button = _make_btn("A 15 pts" + (" *" if online_target == 15 else ""), Color(0.40, 0.32, 0.23) if online_target == 15 else Color(0.16, 0.16, 0.18), func():
		online_target = 15
		_show_online_lobby()
	)
	var b30: Button = _make_btn("A 30 pts" + (" *" if online_target == 30 else ""), Color(0.40, 0.32, 0.23) if online_target == 30 else Color(0.16, 0.16, 0.18), func():
		online_target = 30
		_show_online_lobby()
	)
	b15.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b30.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pts_row.add_child(b15)
	pts_row.add_child(b30)
	vb.add_child(pts_row)

	var flor_row: HBoxContainer = HBoxContainer.new()
	flor_row.add_theme_constant_override("separation", 10)
	var bf_on: Button = _make_btn("CON CANTORA" + (" *" if online_flor else ""), Color(0.17, 0.29, 0.26) if online_flor else Color(0.16, 0.16, 0.18), func():
		online_flor = true
		_show_online_lobby()
	)
	var bf_off: Button = _make_btn("SIN CANTORA" + (" *" if not online_flor else ""), Color(0.52, 0.19, 0.16) if not online_flor else Color(0.16, 0.16, 0.18), func():
		online_flor = false
		_show_online_lobby()
	)
	bf_on.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bf_off.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	flor_row.add_child(bf_on)
	flor_row.add_child(bf_off)
	vb.add_child(flor_row)

	var char_btn: Button = _make_btn("PERSONAJE: %s  (%s)" % [str(my_ch["name"]).to_upper(), str(my_ch["tag"])], my_ch["accent"].darkened(0.35), _show_online_char_picker)
	char_btn.custom_minimum_size = Vector2(0, 50)
	vb.add_child(char_btn)

	var create_btn: Button = _make_btn("CREAR SALA NUEVA", Color(0.53, 0.09, 0.14), func():
		if not OnlineClient.is_configured():
			_show_online_server_config()
			return
		mode = "online"
		var code: String = OnlineClient.generate_room_code()
		if online_room_lbl != null:
			online_room_lbl.text = "SALA: %s" % code
		OnlineClient.connect_room(code, true)
	)
	create_btn.custom_minimum_size = Vector2(0, 62)
	vb.add_child(create_btn)

	online_room_lbl = Label.new()
	online_room_lbl.text = ""
	online_room_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	online_room_lbl.add_theme_color_override("font_color", Color(0.88, 0.72, 0.44))
	online_room_lbl.add_theme_font_size_override("font_size", 34)
	vb.add_child(online_room_lbl)

	var sep_lbl: Label = Label.new()
	sep_lbl.text = "— o entrá con el código —"
	sep_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sep_lbl.add_theme_color_override("font_color", Color(0.82, 0.74, 0.58))
	sep_lbl.add_theme_font_size_override("font_size", 16)
	vb.add_child(sep_lbl)

	var code_in: LineEdit = LineEdit.new()
	code_in.placeholder_text = "Ej: AB12"
	code_in.alignment = HORIZONTAL_ALIGNMENT_CENTER
	code_in.max_length = 6
	code_in.custom_minimum_size = Vector2(0, 56)
	code_in.add_theme_font_size_override("font_size", 26)
	vb.add_child(code_in)

	var join_btn: Button = _make_btn("UNIRSE A SALA", Color(0.14, 0.27, 0.23), func():
		if not OnlineClient.is_configured():
			_show_online_server_config()
			return
		var c: String = code_in.text.strip_edges().to_upper()
		if c.length() < 3:
			if is_instance_valid(online_status_lbl):
				online_status_lbl.text = "Escribí el código de sala (mínimo 3 letras)."
			return
		mode = "online"
		if online_room_lbl != null:
			online_room_lbl.text = "SALA: %s" % c
		OnlineClient.connect_room(c, false)
	)
	join_btn.custom_minimum_size = Vector2(0, 60)
	vb.add_child(join_btn)

	online_status_lbl = Label.new()
	online_status_lbl.text = "Servidor listo" if OnlineClient.is_configured() else "Primero configurá la URL gratis (Supabase o Worker)."
	online_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	online_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	online_status_lbl.add_theme_color_override("font_color", Color(0.51, 0.64, 0.72) if OnlineClient.is_configured() else Color(0.86, 0.60, 0.44))
	online_status_lbl.add_theme_font_size_override("font_size", 16)
	vb.add_child(online_status_lbl)

	var cfg_btn: Button = _make_btn("Configurar servidor gratis", Color(0.22, 0.24, 0.32), _show_online_server_config)
	cfg_btn.custom_minimum_size = Vector2(0, 50)
	vb.add_child(cfg_btn)

	var back_btn: Button = _make_btn("< VOLVER", Color(0.16, 0.15, 0.20), _show_intro)
	back_btn.custom_minimum_size = Vector2(0, 50)
	vb.add_child(back_btn)

func _show_online_server_config() -> void:
	overlay.visible = true
	_clear_overlay()
	var shade: ColorRect = ColorRect.new()
	shade.set_anchors_preset(PRESET_FULL_RECT)
	shade.color = Color(0.04, 0.05, 0.07, 0.94)
	overlay.add_child(shade)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.position = Vector2(40, 120)
	vb.size = Vector2(vw - 80, vh - 200)
	vb.add_theme_constant_override("separation", 14)
	overlay.add_child(vb)

	var ttl: Label = Label.new()
	ttl.text = "SERVIDOR GRATIS (1v1)"
	ttl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ttl.add_theme_color_override("font_color", Color(0.87, 0.71, 0.55))
	ttl.add_theme_font_size_override("font_size", 30)
	vb.add_child(ttl)

	var help: Label = Label.new()
	help.text = "Usá Supabase Realtime (gratis, sin PC prendida):
Pegá tu Project URL y tu anon public key.
(Si usás Cloudflare Worker, pegá wss://... y dejá la clave vacía)."
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	help.add_theme_color_override("font_color", Color(0.85, 0.80, 0.76))
	help.add_theme_font_size_override("font_size", 16)
	vb.add_child(help)

	var url_in: LineEdit = LineEdit.new()
	url_in.placeholder_text = "https://xxxxx.supabase.co"
	url_in.text = OnlineClient.relay_url
	url_in.custom_minimum_size = Vector2(0, 54)
	vb.add_child(url_in)

	var key_in: LineEdit = LineEdit.new()
	key_in.placeholder_text = "anon public key (opcional para Worker)"
	key_in.text = OnlineClient.api_key
	key_in.custom_minimum_size = Vector2(0, 54)
	vb.add_child(key_in)

	vb.add_child(_make_btn("GUARDAR", Color(0.14, 0.27, 0.23), func():
		OnlineClient.save_config(url_in.text, key_in.text)
		_show_online_lobby()
	))
	vb.add_child(_make_btn("< VOLVER AL LOBBY", Color(0.18, 0.17, 0.21), _show_online_lobby))

func _on_online_status(txt: String) -> void:
	if is_instance_valid(online_status_lbl):
		online_status_lbl.text = txt

func _on_online_error(reason: String) -> void:
	if is_instance_valid(_online_2v2_node):
		return # el 2v2 maneja su propia red
	if is_instance_valid(online_status_lbl):
		online_status_lbl.text = reason
		online_status_lbl.add_theme_color_override("font_color", Color(0.98, 0.48, 0.42))
	elif mode == "online" and not overlay.visible:
		_save_online_snapshot()
		_show_dialogue("Se cortó (%s). Reconectando..." % reason, 3.0)
		get_tree().create_timer(2.0).timeout.connect(func():
			if mode == "online" and not overlay.visible and not OnlineClient.connected:
				OnlineClient.reconnect_room()
		)

func _on_online_room_joined(code: String) -> void:
	if is_instance_valid(_online_2v2_node):
		return # el 2v2 maneja su propia red
	if mode == "online" and not overlay.visible and online_resuming:
		if OnlineClient.is_host:
			_show_dialogue("Reconectado a %s. Sincronizando con rival..." % code, 2.5)
			OnlineClient.send_game(_build_online_sync_snapshot())
		else:
			_show_dialogue("Reconectado a %s. Esperando estado..." % code, 2.5)
			OnlineClient.send_game({
				"type": "rejoin",
				"player_id": OnlineClient.player_id,
				"name": _my_display_name(),
			})
		return
	if OnlineClient.is_host:
		if is_instance_valid(online_status_lbl):
			online_status_lbl.text = "Pasale el código %s a tu rival. Esperando..." % code
	else:
		if is_instance_valid(online_status_lbl):
			online_status_lbl.text = "Entraste a %s. Esperando que empiece..." % code
		OnlineClient.send_game({
			"type": "join",
			"player_id": OnlineClient.player_id,
			"name": _my_display_name(),
			"is_web": _is_web_player(),
			"char_id": OnlineClient.selected_char_id,
		})

func _on_online_peer_ready(msg: Dictionary) -> void:
	if is_instance_valid(_online_2v2_node):
		return # el 2v2 maneja su propia red
	var t: String = str(msg.get("type", ""))
	if t == "rejoin" and OnlineClient.is_host:
		var rpid: String = str(msg.get("player_id", ""))
		if mode == "online" and not overlay.visible and (online_guest_player_id == "" or rpid == online_guest_player_id):
			if online_guest_player_id == "" and rpid != "":
				online_guest_player_id = rpid
			OnlineClient.send_game(_build_online_sync_snapshot())
			_show_dialogue("%s volvió a la partida." % online_peer_name, 2.2)
		return
	if t == "join" and OnlineClient.is_host:
		var incoming_pid: String = str(msg.get("player_id", ""))
		if not overlay.visible:
			# Partida en curso: solo dejamos reconectar al mismo invitado (player_id), nunca reiniciar a 0-0
			if mode == "online" and incoming_pid != "" and incoming_pid == online_guest_player_id:
				OnlineClient.send_game(_build_online_sync_snapshot())
				_show_dialogue("%s volvió a la partida." % online_peer_name, 2.2)
			return
		online_guest_player_id = incoming_pid
		online_peer_player_id = incoming_pid
		online_resuming = true
		online_peer_name = str(msg.get("name", "Rival"))
		online_peer_is_web = bool(msg.get("is_web", false))
		online_peer_char_id = str(msg.get("char_id", "toro"))
		mode = "online"
		p_score = 0
		r_score = 0
		mano_is_player = true
		var o_deck: Array = TrucoRules.make_deck()
		var h_cards: Array = o_deck.slice(0, 3)
		var g_cards: Array = o_deck.slice(3, 6)
		online_hand_seq = 1
		online_state_rev = 0
		online_flor_waiting_by = ""
		OnlineClient.clear_outbox()
		_last_online_next_hand_pkt = {
			"type": "next_hand",
			"hand_seq": online_hand_seq,
			"host_is_mano": true,
			"host_cards": h_cards,
			"guest_cards": g_cards,
		}
		OnlineClient.send_game({
			"type": "start",
			"player_id": OnlineClient.player_id,
			"hand_seq": online_hand_seq,
			"name": _my_display_name(),
			"is_web": _is_web_player(),
			"char_id": OnlineClient.selected_char_id,
			"target": online_target,
			"flor_enabled": online_flor,
			"host_is_mano": true,
			"host_cards": h_cards,
			"guest_cards": g_cards,
		})
		overlay.visible = false
		_clear_overlay()
		_load_rival_art()
		AudioManager.set_rival_profile(str(_rival().get("id", "online_matias")), false)
		if not _rival_voice_char_id().is_empty():
			AudioManager.play_char_voice(_rival_voice_char_id(), "char_intro")
		_start_online_hand_with_cards(h_cards, g_cards, true)
	elif t == "start" and not OnlineClient.is_host:
		online_peer_player_id = str(msg.get("sender", msg.get("player_id", "")))
		online_peer_name = str(msg.get("name", "Rival"))
		online_peer_is_web = bool(msg.get("is_web", false))
		online_peer_char_id = str(msg.get("char_id", "toro"))
		online_target = int(msg.get("target", 15))
		online_flor = bool(msg.get("flor_enabled", true))
		online_hand_seq = int(msg.get("hand_seq", 1))
		online_state_rev = 0
		online_flor_waiting_by = ""
		OnlineClient.clear_outbox()
		online_resuming = true
		mode = "online"
		p_score = 0
		r_score = 0
		var host_is_mano: bool = bool(msg.get("host_is_mano", true))
		var i_am_mano: bool = not host_is_mano
		overlay.visible = false
		_clear_overlay()
		_load_rival_art()
		AudioManager.set_rival_profile(str(_rival().get("id", "online_matias")), false)
		_start_online_hand_with_cards(msg.get("guest_cards", []), msg.get("host_cards", []), i_am_mano)

func _start_online_hand_with_cards(my_cards: Array, opp_cards: Array, i_am_mano: bool) -> void:
	online_waiting_next_hand = false
	if _voice_chat_1v1 != null and OnlineClient.room_code != "" and _voice_chat_1v1.active_room != OnlineClient.room_code:
		_voice_chat_1v1.start_session(OnlineClient.room_code, OnlineClient.player_id)
	_deal_stuck_timer = 0.0
	dealing = true
	hand_reset_id += 1
	_clear_cards()
	_set_rival_pose("idle")
	p_hand = my_cards.duplicate(true)
	r_hand = opp_cards.duplicate(true)
	mano_is_player = i_am_mano
	p_played.clear()
	r_played.clear()
	cards_seen.clear()
	baza_results.clear()
	truco_level = 0
	truco_owner = ""
	envido_done = false
	flor_done = not online_flor
	envido_stack.clear()
	envido_accept = 0
	envido_reject = 0
	player_bluffed_this_hand = false
	pending.clear()
	deferred_truco.clear()
	_pending_end_reveal_txt = ""
	_pending_end_reveal_cards = []
	hand_over = false
	busy = true
	turn = "player" if mano_is_player else "rival"
	deck_pos = _deck_target_pos()
	if mano_badge != null:
		mano_badge.text = "MANO: VOS" if mano_is_player else "MANO"
	var dtw: Tween = create_tween()
	dtw.tween_property(deck_node, "position", deck_pos, 0.30).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_render_dock()
	var deal_tok: int = hand_reset_id
	for i in range(3):
		var dp: float = i * 0.20
		get_tree().create_timer(dp).timeout.connect(func():
			if deal_tok == hand_reset_id and i < p_hand.size():
				_deal_player_card(i)
		)
		var dr: float = i * 0.20 + 0.10
		get_tree().create_timer(dr).timeout.connect(func():
			if deal_tok == hand_reset_id and i < r_hand.size():
				_deal_rival_card(i)
		)
	get_tree().create_timer(0.88).timeout.connect(func():
		if deal_tok != hand_reset_id:
			return
		dealing = false
		busy = (turn != "player")
		_render_dock()
		_save_online_snapshot()
		if turn == "player":
			idle_timer.start()
	)

func _on_online_game_msg(msg: Dictionary) -> void:
	if is_instance_valid(_online_2v2_node):
		return # el 2v2 maneja su propia red
	if mode != "online":
		return
	if str(msg.get("type", "")).begins_with("rtc_"):
		if _voice_chat_1v1 != null:
			_voice_chat_1v1.handle_signal(msg)
		return
	var t: String = str(msg.get("type", ""))
	var sender_pid: String = str(msg.get("sender", ""))
	if online_peer_player_id != "" and sender_pid != "" and sender_pid != online_peer_player_id:
		return
	if t == "next_hand":
		var seq: int = int(msg.get("hand_seq", -1))
		if seq != -1 and seq <= online_hand_seq:
			return
		if seq != -1:
			online_hand_seq = seq
		dealing = false
		hand_over = false
		var host_mano: bool = bool(msg.get("host_is_mano", true))
		_start_online_hand_with_cards(msg.get("guest_cards", []), msg.get("host_cards", []), not host_mano)
	elif t == "req_next_hand" and OnlineClient.is_host:
		if not _last_online_next_hand_pkt.is_empty():
			if p_played.is_empty() and r_played.is_empty():
				OnlineClient.send_game(_last_online_next_hand_pkt)
			elif int(msg.get("hand_seq", 0)) < online_hand_seq:
				OnlineClient.send_game(_build_online_sync_snapshot())
	elif t == "play_card":
		var c: Variant = msg.get("card", {})
		if c is Dictionary:
			_rival_play_remote_card(c)
	elif t == "emote":
		var eid: String = str(msg.get("emote", ""))
		if _emote_overlay != null and not eid.is_empty():
			_emote_overlay.show_emote(eid, true)
	elif t == "mazo":
		_drama("AL MAZO", "voz_mazo", true)
		_finish_hand("player", int(msg.get("pts", maxi(1, truco_level + 1))))
	elif t == "truco":
		var lvl: int = int(msg.get("lvl", 1))
		var nm: String = "¡TRUCO!" if lvl == 1 else ("¡RETRUCO!" if lvl == 2 else "¡VALE CUATRO!")
		_drama(nm, "p_truco" if lvl == 1 else ("voz_retruco" if lvl == 2 else "voz_vale4"), true)
		pending = {"type": "truco", "by": "rival", "level": lvl}
		busy = false
		_render_dock()
		_save_online_snapshot()
	elif t == "truco_resp":
		var acc: bool = bool(msg.get("accept", false))
		var lvl: int = int(msg.get("lvl", 1))
		pending.clear()
		if not acc:
			_drama("NO QUIERO", "p_noquiero", true)
			_finish_hand("player", maxi(1, lvl))
		else:
			truco_level = lvl
			truco_owner = "rival"
			_drama("¡QUIERO!", "p_quiero", true)
			busy = (turn != "player")
			_render_dock()
			_save_online_snapshot()
	elif t == "envido":
		if str(pending.get("type", "")) == "truco" and deferred_truco.is_empty():
			deferred_truco = pending.duplicate(true)
		var call: String = str(msg.get("call", "ENVIDO"))
		envido_accept = int(msg.get("accept_pts", envido_accept + 2))
		envido_reject = int(msg.get("reject_pts", 1))
		envido_stack.append(call)
		_drama("¡%s!" % call, "voz_falta" if call == "FALTA" else ("voz_real" if call == "REAL" else "p_envido"), true)
		pending = {"type": "envido", "by": "rival", "call": call}
		busy = false
		_render_dock()
		_save_online_snapshot()
	elif t == "envido_resp":
		var acc: bool = bool(msg.get("accept", false))
		var a_pts: int = int(msg.get("accept_pts", envido_accept))
		var r_pts: int = int(msg.get("reject_pts", maxi(1, envido_reject)))
		pending.clear()
		envido_done = true
		if not acc:
			_drama("NO QUIERO", "voz_no_quiero_envido", true)
			_add_points("player", r_pts)
		else:
			_drama("¡QUIERO!", "p_quiero", true)
			var pe: int = TrucoRules.calc_envido(p_hand + p_played)
			var re: int = TrucoRules.calc_envido(r_hand + r_played)
			var w: String = "player" if pe > re else ("rival" if re > pe else ("player" if mano_is_player else "rival"))
			_show_envido_card(pe, re, w, a_pts)
			var tgt_e: int = int(_rival()["target"])
			if (w == "player" and p_score + a_pts >= tgt_e) or (w == "rival" and r_score + a_pts >= tgt_e):
				_reveal_rival_cards("ENVIDO DEL RIVAL: %d" % re, 2.6, _pick_envido_cards(r_played + r_hand))
				var ev_tok2: int = hand_reset_id
				get_tree().create_timer(2.7).timeout.connect(func():
					if ev_tok2 == hand_reset_id:
						_add_points(w, a_pts)
				)
				return
			if not _rival_voice_char_id().is_empty():
				if w != "rival": _rival_voice_sad_until = anim_t + 3.6
				AudioManager.play_char_voice(_rival_voice_char_id(), "envido_gana" if w == "rival" else "envido_pierde")
			_pending_end_reveal_txt = "ENVIDO DEL RIVAL: %d" % re
			_add_points(w, a_pts)
		_resume_deferred_truco_if_any()
		_render_dock()
		_save_online_snapshot()
	elif t == "flor":
		if str(pending.get("type", "")) == "truco" and deferred_truco.is_empty():
			deferred_truco = pending.duplicate(true)
		# FIX DEADLOCK: limpiar SIEMPRE pending previo (ej. envido) cuando el rival responde FLOR
		pending.clear()
		flor_done = true
		envido_done = true
		_drama("¡FLOR!", "voz_flor", true)
		var _rf_cards: Array = msg.get("cards", [])
		var _rf_val: int = int(msg.get("flor_val", TrucoRules.calc_flor(_rf_cards if not _rf_cards.is_empty() else (r_hand + r_played))))
		# Guardar para revelar al FINALIZAR la mano (nunca revelar cartas antes de tiempo)
		_pending_end_reveal_txt = "FLOR DEL RIVAL: %d" % _rf_val
		_pending_end_reveal_cards = _rf_cards.duplicate(true) if not _rf_cards.is_empty() else []
		if TrucoRules.has_flor(p_hand):
			online_flor_waiting_by = "rival"
			pending = {"type": "contraflor", "by": "rival"}
			busy = false
			_render_dock()
		else:
			online_flor_waiting_by = ""
			busy = false
			if _player_voice_char_id() == "matias":
				get_tree().create_timer(1.15).timeout.connect(func():
					if not hand_over:
						AudioManager.play_char_voice("matias", "flor_achico", false)
						_show_dialogue("¡En tu culo hay olor!", 2.2)
				)
			OnlineClient.send_game({"type": "flor_resp", "contra": false})
			_add_points("rival", 3)
			if not hand_over:
				_resume_deferred_truco_if_any()
				_render_dock()
		_save_online_snapshot()
	elif t == "flor_resp":
		online_flor_waiting_by = ""
		var contra: bool = bool(msg.get("contra", false))
		pending.clear()
		flor_done = true
		envido_done = true
		busy = false
		if not contra:
			if _rival_voice_char_id() == "matias":
				_drama("¡En tu culo hay olor!", "flor_achico", true)
			else:
				_drama("ACHICO", "p_noquiero", true)
			_add_points("player", 3)
		else:
			var _rc_f: Array = msg.get("cards", [])
			var pf: int = TrucoRules.calc_flor(p_hand + p_played)
			var rf: int = int(msg.get("flor_val", TrucoRules.calc_flor(_rc_f if not _rc_f.is_empty() else (r_hand + r_played))))
			var w: String = "player" if pf > rf else ("rival" if rf > pf else ("player" if mano_is_player else "rival"))
			_show_envido_card(pf, rf, w, 6)
			_pending_end_reveal_txt = "FLOR DEL RIVAL: %d" % rf
			_pending_end_reveal_cards = _rc_f.duplicate(true) if not _rc_f.is_empty() else []
			_add_points(w, 6)
		if not hand_over:
			_resume_deferred_truco_if_any()
			_render_dock()
		_save_online_snapshot()
	elif t == "rematch":
		p_score = 0
		r_score = 0
		overlay.visible = false
		_clear_overlay()
		_load_rival_art()
		if OnlineClient.is_host:
			mano_is_player = true
			_start_hand()
		else:
			_show_dialogue("Revancha aceptada. Esperando cartas...", 2.5)
	elif t == "sync_state" and not OnlineClient.is_host:
		_apply_online_sync_snapshot(msg)
	elif t == "req_sync" and OnlineClient.is_host:
		OnlineClient.send_game(_build_online_sync_snapshot())
	elif t == "leave":
		OnlineClient.clear_match_snapshot()
		online_resuming = false
		online_guest_player_id = ""
		_show_dialogue("%s salió de la sala. Volviendo al lobby..." % online_peer_name, 2.2)
		get_tree().create_timer(2.0).timeout.connect(func():
			if mode == "online":
				OnlineClient.disconnect_room(false)
				mode = "campaign"
				_show_online_lobby()
		)

func _resume_deferred_truco_if_any() -> void:
	if not deferred_truco.is_empty() and not hand_over:
		pending = deferred_truco.duplicate(true)
		deferred_truco.clear()
		_show_dialogue("Ahora sí... ¡el Truco sigue en pie!", 2.4)
		busy = (str(pending.get("by", "")) == "player")
	else:
		busy = (turn != "player")

func _build_online_sync_snapshot() -> Dictionary:
	return {
		"type": "sync_state",
		"room_code": OnlineClient.room_code,
		"is_host": OnlineClient.is_host,
		"peer_name": online_peer_name,
		"peer_is_web": online_peer_is_web,
		"peer_char_id": online_peer_char_id,
		"peer_player_id": online_peer_player_id,
		"guest_player_id": online_guest_player_id,
		"target": online_target,
		"flor_enabled": online_flor,
		"hand_seq": online_hand_seq,
		"state_rev": online_state_rev,
		"flor_waiting_by": online_flor_waiting_by,
		"p_score": p_score,
		"r_score": r_score,
		"mano_is_player": mano_is_player,
		"turn": turn,
		"hand_over": hand_over,
		"p_hand": p_hand.duplicate(true),
		"r_hand": r_hand.duplicate(true),
		"p_played": p_played.duplicate(true),
		"r_played": r_played.duplicate(true),
		"baza_results": baza_results.duplicate(true),
		"truco_level": truco_level,
		"truco_owner": truco_owner,
		"envido_done": envido_done,
		"flor_done": flor_done,
		"envido_stack": envido_stack.duplicate(true),
		"envido_accept": envido_accept,
		"envido_reject": envido_reject,
		"pending": pending.duplicate(true),
		"deferred_truco": deferred_truco.duplicate(true),
	}

func _save_online_snapshot() -> void:
	if mode != "online" or overlay.visible or OnlineClient.room_code == "":
		return
	var tgt: int = int(_rival()["target"])
	if p_score >= tgt or r_score >= tgt:
		OnlineClient.clear_match_snapshot()
		return
	if OnlineClient.is_host:
		online_state_rev += 1
	OnlineClient.save_match_snapshot(_build_online_sync_snapshot())

func _swap_side(s: String) -> String:
	return "rival" if s == "player" else ("player" if s == "rival" else s)

func _rebuild_played_views_from_state() -> void:
	for i in range(p_played.size()):
		var cv: CardView = CardView.new()
		cv.setup(p_played[i], true)
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.scale = Vector2(0.86, 0.86)
		cv.position = Vector2((vw * 0.5 - 198.0) + i * 132.0, table_top + 196.0)
		cv.set_table_shadow(true)
		cards_layer.add_child(cv)
		played_views.append(cv)
	for i in range(r_played.size()):
		var cv2: CardView = CardView.new()
		cv2.setup(r_played[i], true)
		cv2.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv2.scale = Vector2(0.82, 0.82)
		cv2.position = Vector2((vw * 0.5 - 198.0) + i * 132.0, table_top + 28.0)
		cv2.set_table_shadow(true)
		cards_layer.add_child(cv2)
		played_views.append(cv2)

func _schedule_resume_next_hand() -> void:
	if not hand_over:
		return
	var tgt_r: int = int(_rival()["target"])
	if p_score >= tgt_r or r_score >= tgt_r:
		OnlineClient.clear_match_snapshot()
		return
	var r_tok: int = hand_reset_id
	get_tree().create_timer(0.9).timeout.connect(func():
		if r_tok == hand_reset_id and mode == "online" and hand_over:
			if OnlineClient.is_host:
				_start_hand()
			else:
				OnlineClient.send_game({"type": "req_next_hand", "hand_seq": online_hand_seq})
	)

func _apply_online_sync_snapshot(msg: Dictionary) -> void:
	# El host manda el estado desde SU punto de vista; el invitado invierte player<->rival
	var inc_seq: int = int(msg.get("hand_seq", online_hand_seq))
	var inc_rev: int = int(msg.get("state_rev", 0))
	if inc_seq < online_hand_seq or (inc_seq == online_hand_seq and inc_rev > 0 and inc_rev < online_state_rev):
		return
	online_target = int(msg.get("target", online_target))
	online_flor = bool(msg.get("flor_enabled", online_flor))
	online_hand_seq = inc_seq
	online_state_rev = maxi(online_state_rev, inc_rev)
	online_flor_waiting_by = _swap_side(str(msg.get("flor_waiting_by", "")))
	p_score = int(msg.get("r_score", p_score))
	r_score = int(msg.get("p_score", r_score))
	mano_is_player = not bool(msg.get("mano_is_player", true))
	turn = _swap_side(str(msg.get("turn", "player")))
	hand_over = bool(msg.get("hand_over", false))
	p_hand = (msg.get("r_hand", []) as Array).duplicate(true)
	r_hand = (msg.get("p_hand", []) as Array).duplicate(true)
	p_played = (msg.get("r_played", []) as Array).duplicate(true)
	r_played = (msg.get("p_played", []) as Array).duplicate(true)
	baza_results.clear()
	for br in (msg.get("baza_results", []) as Array):
		baza_results.append(_swap_side(str(br)))
	truco_level = int(msg.get("truco_level", 0))
	truco_owner = _swap_side(str(msg.get("truco_owner", "")))
	envido_done = bool(msg.get("envido_done", false))
	flor_done = bool(msg.get("flor_done", not online_flor))
	envido_stack = (msg.get("envido_stack", []) as Array).duplicate(true)
	envido_accept = int(msg.get("envido_accept", 0))
	envido_reject = int(msg.get("envido_reject", 0))
	var raw_pend: Dictionary = msg.get("pending", {}) if msg.get("pending", {}) is Dictionary else {}
	pending = raw_pend.duplicate(true)
	if pending.has("by"):
		pending["by"] = _swap_side(str(pending["by"]))
	var raw_def: Dictionary = msg.get("deferred_truco", {}) if msg.get("deferred_truco", {}) is Dictionary else {}
	deferred_truco = raw_def.duplicate(true)
	if deferred_truco.has("by"):
		deferred_truco["by"] = _swap_side(str(deferred_truco["by"]))
	hand_reset_id += 1
	dealing = false
	overlay.visible = false
	_clear_overlay()
	_clear_cards()
	_load_rival_art()
	for i in range(p_hand.size()):
		_deal_player_card(i)
	for i in range(r_hand.size()):
		_deal_rival_card(i)
	_relayout_player_hand()
	_rebuild_played_views_from_state()
	busy = (online_flor_waiting_by == "player") or ((turn != "player") if pending.is_empty() else (str(pending.get("by", "")) == "player"))
	_sync_hud()
	_render_dock()
	_show_dialogue("¡Partida recuperada!", 1.8)
	_schedule_resume_next_hand()

func _resume_online_from_snapshot(snap: Dictionary) -> void:
	var rc: String = str(snap.get("room_code", "")).strip_edges().to_upper()
	if rc.length() < 3:
		OnlineClient.clear_match_snapshot()
		return
	var was_host: bool = bool(snap.get("is_host", false))
	mode = "online"
	online_resuming = true
	online_peer_name = str(snap.get("peer_name", "Rival"))
	online_peer_is_web = bool(snap.get("peer_is_web", false))
	online_peer_char_id = str(snap.get("peer_char_id", "toro"))
	online_peer_player_id = str(snap.get("peer_player_id", ""))
	online_guest_player_id = str(snap.get("guest_player_id", ""))
	online_target = int(snap.get("target", 15))
	online_flor = bool(snap.get("flor_enabled", true))
	online_hand_seq = int(snap.get("hand_seq", 1))
	online_state_rev = int(snap.get("state_rev", 0))
	online_flor_waiting_by = str(snap.get("flor_waiting_by", ""))
	p_score = int(snap.get("p_score", 0))
	r_score = int(snap.get("r_score", 0))
	mano_is_player = bool(snap.get("mano_is_player", true))
	turn = str(snap.get("turn", "player"))
	hand_over = bool(snap.get("hand_over", false))
	p_hand = (snap.get("p_hand", []) as Array).duplicate(true)
	r_hand = (snap.get("r_hand", []) as Array).duplicate(true)
	p_played = (snap.get("p_played", []) as Array).duplicate(true)
	r_played = (snap.get("r_played", []) as Array).duplicate(true)
	baza_results = (snap.get("baza_results", []) as Array).duplicate(true)
	truco_level = int(snap.get("truco_level", 0))
	truco_owner = str(snap.get("truco_owner", ""))
	envido_done = bool(snap.get("envido_done", false))
	flor_done = bool(snap.get("flor_done", not online_flor))
	envido_stack = (snap.get("envido_stack", []) as Array).duplicate(true)
	envido_accept = int(snap.get("envido_accept", 0))
	envido_reject = int(snap.get("envido_reject", 0))
	pending = (snap.get("pending", {}) as Dictionary).duplicate(true) if snap.get("pending", {}) is Dictionary else {}
	deferred_truco = (snap.get("deferred_truco", {}) as Dictionary).duplicate(true) if snap.get("deferred_truco", {}) is Dictionary else {}
	overlay.visible = false
	_clear_overlay()
	_clear_cards()
	_load_rival_art()
	for i in range(p_hand.size()):
		_deal_player_card(i)
	for i in range(r_hand.size()):
		_deal_rival_card(i)
	_relayout_player_hand()
	_rebuild_played_views_from_state()
	busy = (online_flor_waiting_by == "player") or ((turn != "player") if pending.is_empty() else (str(pending.get("by", "")) == "player"))
	_sync_hud()
	_render_dock()
	_show_dialogue("Reconectando a sala %s..." % rc, 2.5)
	_schedule_resume_next_hand()
	OnlineClient.connect_room(rc, was_host, false)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if is_instance_valid(_online_2v2_node):
			_online_2v2_node.queue_free()
			_online_2v2_node = null
			_show_intro()
			return
		if not overlay.visible:
			if mode == "campaign":
				_show_map()
			else:
				_show_intro()
			return
		_show_intro()
		return
	if is_instance_valid(_online_2v2_node):
		return # el 2v2 maneja su propia red
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_CLOSE_REQUEST:
		if mode == "online" and not overlay.visible:
			_save_online_snapshot()
	elif what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		if mode == "online" and not overlay.visible:
			if not OnlineClient.connected or not OnlineClient.joined_channel:
				online_resuming = true
				_show_dialogue("Reconectando con la sala...", 2.2)
				OnlineClient.reconnect_room()
			elif OnlineClient.is_host:
				get_tree().create_timer(1.0).timeout.connect(func():
					if mode == "online" and not overlay.visible and OnlineClient.is_host and OnlineClient.joined_channel:
						OnlineClient.send_game(_build_online_sync_snapshot())
				)
			else:
				OnlineClient.send_game({"type": "req_sync"})

func _setup_web_visibility_hook() -> void:
	if not Engine.has_singleton("JavaScriptBridge"):
		return
	var jsb: Object = Engine.get_singleton("JavaScriptBridge")
	var doc: Variant = jsb.call("get_interface", "document")
	if doc == null:
		return
	_web_vis_cb = jsb.call("create_callback", _on_web_visibility_change)
	doc.addEventListener("visibilitychange", _web_vis_cb)
	var win: Variant = jsb.call("get_interface", "window")
	if win != null:
		win.addEventListener("pagehide", _web_vis_cb)

func _on_web_visibility_change(_args: Array) -> void:
	if not Engine.has_singleton("JavaScriptBridge"):
		return
	var jsb: Object = Engine.get_singleton("JavaScriptBridge")
	var doc: Variant = jsb.call("get_interface", "document")
	if doc == null:
		return
	if str(doc.visibilityState) == "hidden":
		if mode == "online" and not overlay.visible:
			_save_online_snapshot()
	elif str(doc.visibilityState) == "visible":
		if mode == "online" and not overlay.visible:
			if not OnlineClient.connected or not OnlineClient.joined_channel:
				online_resuming = true
				_show_dialogue("Reconectando con la sala...", 2.2)
				OnlineClient.reconnect_room()
			elif OnlineClient.is_host:
				get_tree().create_timer(1.0).timeout.connect(func():
					if mode == "online" and not overlay.visible and OnlineClient.is_host and OnlineClient.joined_channel:
						OnlineClient.send_game(_build_online_sync_snapshot())
				)
			else:
				OnlineClient.send_game({"type": "req_sync"})

func _rival_play_remote_card(card_dict: Dictionary) -> void:
	if hand_over or r_hand.is_empty() or r_card_views.is_empty():
		return
	var pick: int = 0
	var want_suit: String = str(card_dict.get("s", card_dict.get("suit", "")))
	var want_rank: int = int(card_dict.get("n", card_dict.get("rank", -1)))
	var matched: bool = false
	for i in range(r_hand.size()):
		var rs: String = str(r_hand[i].get("s", r_hand[i].get("suit", "")))
		var rn: int = int(r_hand[i].get("n", r_hand[i].get("rank", -1)))
		if rs == want_suit and rn == want_rank:
			pick = i
			matched = true
			break
	busy = true
	var data: Dictionary = r_hand[pick] if matched else {"n": want_rank, "s": want_suit}
	r_hand.remove_at(pick)
	var cv_idx: int = clampi(pick, 0, r_card_views.size() - 1)
	var cv: CardView = r_card_views[cv_idx]
	r_card_views.remove_at(cv_idx)
	cv.card_data = data
	cv._build_visuals()
	cv.face_up = false
	cv._sync_face()
	r_played.append(data)
	cards_seen.append(data)
	played_views.append(cv)

	var gp: Vector2 = cv.global_position
	rival_cards_layer.remove_child(cv)
	cards_layer.add_child(cv)
	cv.global_position = gp
	cv.set_table_shadow(true)

	var slot_x: float = (vw * 0.5 - 198.0) + (r_played.size() - 1) * 132.0
	var slot_y: float = table_top + 28.0
	var is_bomb: bool = TrucoRules.truco_power(data) >= 11
	_set_rival_pose("shout" if is_bomb else "play", 0.78 if is_bomb else 0.65)
	_rival_lean_in(is_bomb)
	if is_bomb and not _rival_voice_char_id().is_empty():
		AudioManager.play_char_voice(_rival_voice_char_id(), "carta_alta")
	AudioManager.play_card_snap()

	var tw: Tween = create_tween().set_parallel(true)
	tw.tween_property(cv, "position", Vector2(slot_x, slot_y), 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_property(cv, "scale", Vector2(0.82, 0.82), 0.26)
	tw.tween_property(cv, "rotation_degrees", randf_range(-6.0, 6.0), 0.26)
	cv.flip_to(true, 0.22)
	var rv_token: int = hand_reset_id
	var rv_done: Array = [false]
	var finish_rv := func():
		if rv_done[0]:
			return
		rv_done[0] = true
		if rv_token == hand_reset_id and not hand_over:
			_shake_table(6.5)
			_after_play("rival")
			if mode == "online":
				_save_online_snapshot()
	tw.chain().tween_callback(finish_rv)
	get_tree().create_timer(0.45).timeout.connect(finish_rv)


# ==========================================================
# TUTORIAL: REGLAS + PRÁCTICA A 12 VS EL GATO GAUCHO
# ==========================================================
func _show_tutorial_rules() -> void:
	overlay.visible = true
	sena_timer.stop()
	idle_timer.stop()
	_clear_overlay()

	var bg: TextureRect = TextureRect.new()
	bg.set_anchors_preset(PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.texture = load("res://assets/layers/bg_pulperia.jpg")
	overlay.add_child(bg)

	var shade: ColorRect = ColorRect.new()
	shade.set_anchors_preset(PRESET_FULL_RECT)
	shade.color = Color(0.04, 0.04, 0.06, 0.86)
	overlay.add_child(shade)

	var root_vb: VBoxContainer = VBoxContainer.new()
	root_vb.position = Vector2(36, 56)
	root_vb.size = Vector2(vw - 72, vh - 104)
	root_vb.add_theme_constant_override("separation", 12)
	overlay.add_child(root_vb)

	var ttl: Label = Label.new()
	ttl.text = "CÓMO JUGAR AL TRUCO"
	ttl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ttl.add_theme_color_override("font_color", Color(0.87, 0.71, 0.55))
	ttl.add_theme_font_size_override("font_size", 32)
	root_vb.add_child(ttl)

	var sub: Label = Label.new()
	sub.text = "Repaso rápido y después práctica a 12 contra El Gato Gaucho"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_color_override("font_color", Color(0.85, 0.78, 0.69))
	sub.add_theme_font_size_override("font_size", 16)
	root_vb.add_child(sub)

	var sc: ScrollContainer = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_vb.add_child(sc)

	var rules_vb: VBoxContainer = VBoxContainer.new()
	rules_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rules_vb.add_theme_constant_override("separation", 12)
	sc.add_child(rules_vb)

	var sections: Array = [
		["1. OBJETIVO", "Ganar la partida sumando puntos (en esta práctica se juega a 12; en el clásico, a 15 o 30). Cada mano reparte 3 cartas por jugador."],
		["2. FUERZA DE LAS CARTAS (DE MAYOR A MENOR)", "1 Espadas (Ancho) > 1 Bastos (Ancho) > 7 Espadas > 7 Oros > 3 > 2 > 1 Copas / 1 Oros > 12 > 11 > 10 > 7 Copas / 7 Bastos > 6 > 5 > 4."],
		["3. CÓMO SE GANA LA MANO", "Se juegan 3 bazas (rondas). Gana quien gana 2 bazas. Si empatan (parda) la 1ra, gana quien gane la 2da. Si empatan la 2da o 3ra, gana quien ganó la 1ra."],
		["4. ENVIDO (EL TANTO)", "Solo se canta en la 1ra baza. Dos cartas del mismo palo suman 20 + su valor (10, 11 y 12 valen 0). Si no tenés dos del mismo palo, vale tu carta más alta. Máximo: 33 (7 y 6).
• Envido: 2 pts (no quiero: 1)
• Real Envido: 3 pts
• Falta Envido: lo que le falta al puntero."],
		["5. FLOR", "Si tenés las 3 cartas del mismo palo, tenés Flor (+3 pts). Si los dos tienen Flor, pueden ir a Contraflor (+6 pts)."],
		["6. TRUCO, RETRUCO Y VALE 4", "Suben el valor de la mano:
• Truco: 2 pts (no quiero: 1)
• Retruco: 3 pts (no quiero: 2)
• Vale 4: 4 pts (no quiero: 3)
Solo puede volver a subir quien dijo «Quiero»."],
		["7. SER MANO", "Quien empieza la mano es «mano». En caso de empate en Envido, Flor o triple parda, gana quien es mano."],
	]
	for sec in sections:
		var card: PanelContainer = PanelContainer.new()
		var sb: StyleBoxFlat = StyleBoxFlat.new()
		sb.bg_color = Color(0.08, 0.09, 0.12, 0.88)
		sb.border_color = Color(0.76, 0.56, 0.28, 0.65)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(10)
		sb.content_margin_left = 14
		sb.content_margin_right = 14
		sb.content_margin_top = 10
		sb.content_margin_bottom = 10
		card.add_theme_stylebox_override("panel", sb)
		var cvb: VBoxContainer = VBoxContainer.new()
		cvb.add_theme_constant_override("separation", 4)
		var st_lbl: Label = Label.new()
		st_lbl.text = str(sec[0])
		st_lbl.add_theme_color_override("font_color", Color(0.87, 0.69, 0.52))
		st_lbl.add_theme_font_size_override("font_size", 18)
		cvb.add_child(st_lbl)
		var bd_lbl: Label = Label.new()
		bd_lbl.text = str(sec[1])
		bd_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bd_lbl.add_theme_color_override("font_color", Color(0.88, 0.84, 0.82))
		bd_lbl.add_theme_font_size_override("font_size", 16)
		cvb.add_child(bd_lbl)
		card.add_child(cvb)
		rules_vb.add_child(card)

	var play_tut: Button = _make_btn("EMPEZAR PRÁCTICA A 12 (vs Gato Gaucho)", Color(0.14, 0.27, 0.23), func():
		mode = "tutorial"
		p_score = 0
		r_score = 0
		mano_is_player = true
		overlay.visible = false
		_clear_overlay()
		_load_rival_art()
		_show_dialogue("¡Buenas, paisano! Te juego a 12 pa' practicar.", 3.0)
		_start_hand()
	)
	play_tut.custom_minimum_size = Vector2(0, 62)
	play_tut.add_theme_font_size_override("font_size", 19)
	root_vb.add_child(play_tut)

	var back_btn: Button = _make_btn("< VOLVER AL INICIO", Color(0.18, 0.17, 0.21), _show_intro)
	back_btn.custom_minimum_size = Vector2(0, 50)
	root_vb.add_child(back_btn)

func _show_practice_picker() -> void:
	overlay.visible = true
	_clear_overlay()
	var shade: ColorRect = ColorRect.new()
	shade.set_anchors_preset(PRESET_FULL_RECT)
	shade.color = Color(0.04, 0.05, 0.07, 0.94)
	overlay.add_child(shade)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.position = Vector2(36, 70)
	vb.size = Vector2(vw - 72, vh - 108)
	vb.add_theme_constant_override("separation", 10)
	overlay.add_child(vb)

	var ttl: Label = Label.new()
	ttl.text = "PRÁCTICA vs AMIGOS"
	ttl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ttl.add_theme_color_override("font_color", Color(0.87, 0.71, 0.55))
	ttl.add_theme_font_size_override("font_size", 28)
	vb.add_child(ttl)

	var sub: Label = Label.new()
	sub.text = "Elegí el puntaje y contra quién probar las 13 poses, voz y cantos contra la IA."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_color_override("font_color", Color(0.86, 0.78, 0.64))
	sub.add_theme_font_size_override("font_size", 15)
	vb.add_child(sub)

	var pts_row: HBoxContainer = HBoxContainer.new()
	pts_row.add_theme_constant_override("separation", 12)
	var b15: Button = _make_btn(
		("A 15 PUNTOS *" if practice_target == 15 else "A 15 PUNTOS"),
		Color(0.17, 0.33, 0.30) if practice_target == 15 else Color(0.15, 0.17, 0.25),
		func():
			practice_target = 15
			_show_practice_picker()
	)
	b15.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b15.custom_minimum_size = Vector2(0, 50)
	var b30: Button = _make_btn(
		("A 30 PUNTOS *" if practice_target == 30 else "A 30 PUNTOS"),
		Color(0.17, 0.33, 0.30) if practice_target == 30 else Color(0.15, 0.17, 0.25),
		func():
			practice_target = 30
			_show_practice_picker()
	)
	b30.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b30.custom_minimum_size = Vector2(0, 50)
	pts_row.add_child(b15)
	pts_row.add_child(b30)
	vb.add_child(pts_row)

	var sc: ScrollContainer = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(sc)

	var list_vb: VBoxContainer = VBoxContainer.new()
	list_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_vb.add_theme_constant_override("separation", 10)
	sc.add_child(list_vb)

	for ch in OnlineRoster.CHARS:
		var cid: String = str(ch["id"])
		var acc: Color = ch["accent"]
		var cantos: Dictionary = ch.get("cantos", {})
		var btn_txt: String = "%s  —  %s\n\"%s\"" % [
			str(ch["name"]).to_upper(),
			str(ch["tag"]),
			str(cantos.get("truco", "¡Truco!"))
		]
		var b: Button = _make_btn(btn_txt, acc.darkened(0.45), func():
			AudioManager.start_music()
			practice_char_id = cid
			mode = "practice"
			p_score = 0
			r_score = 0
			mano_is_player = true
			overlay.visible = false
			_clear_overlay()
			_load_rival_art()
			_show_dialogue(str(cantos.get("truco", "¡A jugar!")) + " (a %d)" % practice_target, 2.2)
			_start_hand()
		)
		b.custom_minimum_size = Vector2(0, 74)
		b.add_theme_font_size_override("font_size", 16)
		list_vb.add_child(b)

	var back_btn: Button = _make_btn("< VOLVER AL INICIO", Color(0.18, 0.17, 0.21), _show_intro)
	back_btn.custom_minimum_size = Vector2(0, 52)
	vb.add_child(back_btn)

func _show_online_char_picker() -> void:
	overlay.visible = true
	_clear_overlay()
	var shade: ColorRect = ColorRect.new()
	shade.set_anchors_preset(PRESET_FULL_RECT)
	shade.color = Color(0.04, 0.05, 0.07, 0.94)
	overlay.add_child(shade)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.position = Vector2(36, 72)
	vb.size = Vector2(vw - 72, vh - 110)
	vb.add_theme_constant_override("separation", 10)
	overlay.add_child(vb)

	var ttl: Label = Label.new()
	ttl.text = "ELEGÍ TU PERSONAJE (1v1)"
	ttl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ttl.add_theme_color_override("font_color", Color(0.87, 0.71, 0.55))
	ttl.add_theme_font_size_override("font_size", 28)
	vb.add_child(ttl)

	var sub: Label = Label.new()
	sub.text = "Cada uno elige voz, cantos y animación. Los dibujos reales los cambiamos cuando mandes las fotos."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_color_override("font_color", Color(0.86, 0.78, 0.64))
	sub.add_theme_font_size_override("font_size", 15)
	vb.add_child(sub)

	var sc: ScrollContainer = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(sc)

	var list_vb: VBoxContainer = VBoxContainer.new()
	list_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_vb.add_theme_constant_override("separation", 10)
	sc.add_child(list_vb)

	for ch in OnlineRoster.CHARS:
		var cid: String = str(ch["id"])
		var selected: bool = (cid == OnlineClient.selected_char_id)
		var acc: Color = ch["accent"]
		var cantos: Dictionary = ch.get("cantos", {})
		var btn_txt: String = "%s%s  —  %s\n\"%s\"" % [
			"* " if selected else "",
			str(ch["name"]).to_upper(),
			str(ch["tag"]),
			str(cantos.get("truco", "¡Truco!"))
		]
		var b: Button = _make_btn(btn_txt, acc.darkened(0.18 if selected else 0.55), func():
			OnlineClient.save_char_id(cid)
			AudioManager.set_rival_profile(cid, false)
			AudioManager.play_voice("p_truco", float(ch["voice_pitch"]), true)
			_show_online_lobby()
		)
		b.custom_minimum_size = Vector2(0, 74)
		list_vb.add_child(b)

	var back_b: Button = _make_btn("< VOLVER AL LOBBY", Color(0.18, 0.17, 0.21), _show_online_lobby)
	back_b.custom_minimum_size = Vector2(0, 50)
	vb.add_child(back_b)


# ==============================================================================
# AUTO-CHECK DE ACTUALIZACIONES (SOLO ANDROID / DESKTOP)
# ==============================================================================
var _update_http: HTTPRequest = null
var _update_modal: Control = null

func _schedule_app_update_check() -> void:
	if OS.has_feature("web") or AppVersion.CODE <= 0:
		return
	var t: Timer = Timer.new()
	t.wait_time = 1.4
	t.one_shot = true
	t.timeout.connect(func():
		t.queue_free()
		_check_for_app_update()
	)
	add_child(t)
	t.start()

func _check_for_app_update() -> void:
	if _update_http != null and is_instance_valid(_update_http):
		return
	_update_http = HTTPRequest.new()
	_update_http.timeout = 8.0
	_update_http.request_completed.connect(_on_update_check_completed)
	add_child(_update_http)
	var url: String = "%s?t=%d" % [AppVersion.UPDATE_URL, int(Time.get_unix_time_from_system())]
	var err: Error = _update_http.request(url, ["User-Agent: TrucoSinPatron/1.0"])
	if err != OK:
		_update_http.queue_free()
		_update_http = null

func _on_update_check_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if _update_http != null and is_instance_valid(_update_http):
		_update_http.queue_free()
		_update_http = null
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		return
	var txt: String = body.get_string_from_utf8()
	var parsed = JSON.parse_string(txt)
	if not (parsed is Dictionary):
		return
	var d: Dictionary = parsed
	var remote_code: int = int(d.get("version_code", 0))
	var remote_name: String = str(d.get("version_name", "1.0.%d" % remote_code))
	var apk_url: String = str(d.get("apk_url", AppVersion.APK_URL))
	if remote_code > AppVersion.CODE and not apk_url.is_empty():
		_show_update_popup(remote_name, apk_url)

func _show_update_popup(remote_name: String, apk_url: String) -> void:
	if _update_modal != null and is_instance_valid(_update_modal):
		return
	var bg: ColorRect = ColorRect.new()
	bg.color = Color(0.04, 0.04, 0.06, 0.82)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	bg.z_index = 200
	add_child(bg)
	_update_modal = bg

	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(minf(vw - 64.0, 520.0), 0.0)
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.10, 0.09, 0.12, 0.98)
	sb.border_color = Color(0.74, 0.54, 0.39, 0.95)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(18)
	sb.content_margin_left = 26
	sb.content_margin_right = 26
	sb.content_margin_top = 24
	sb.content_margin_bottom = 24
	panel.add_theme_stylebox_override("panel", sb)
	panel.position = Vector2((vw - panel.custom_minimum_size.x) * 0.5, vh * 0.34)
	bg.add_child(panel)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	panel.add_child(vb)

	var ttl: Label = Label.new()
	ttl.text = "ACTUALICEN PUTOS"
	ttl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ttl.add_theme_font_size_override("font_size", 28)
	ttl.add_theme_color_override("font_color", Color(0.86, 0.71, 0.52))
	vb.add_child(ttl)

	var msg: Label = Label.new()
	msg.text = "Salió la versión v%s.\nTocá ACTUALIZAR para bajar el APK e instalarlo encima (no perdés tus datos)." % remote_name
	msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg.add_theme_font_size_override("font_size", 20)
	msg.add_theme_color_override("font_color", Color(0.88, 0.84, 0.82))
	vb.add_child(msg)

	var btn_up: Button = _make_btn("ACTUALIZAR AHORA", Color(0.17, 0.39, 0.36), func():
		OS.shell_open(apk_url)
	)
	vb.add_child(btn_up)

	var btn_later: Button = _make_btn("AHORA NO", Color(0.24, 0.20, 0.25), func():
		if _update_modal != null and is_instance_valid(_update_modal):
			_update_modal.queue_free()
			_update_modal = null
	)
	vb.add_child(btn_later)


var _online_2v2_node: Control = null

func _open_online_2v2() -> void:
	if _online_2v2_node != null and is_instance_valid(_online_2v2_node):
		return
	overlay.visible = false
	var scr = load("res://scripts/Online2v2Screen.gd")
	var inst: Control = scr.new()
	inst.vw = vw
	inst.vh = vh
	inst.z_index = 180
	inst.closed.connect(func():
		if _online_2v2_node != null and is_instance_valid(_online_2v2_node):
			_online_2v2_node.queue_free()
			_online_2v2_node = null
		overlay.visible = true
		_show_intro()
	)
	add_child(inst)
	_online_2v2_node = inst

var _online_3v3_node: Control = null

func _open_online_3v3() -> void:
	if _online_3v3_node != null and is_instance_valid(_online_3v3_node):
		return
	overlay.visible = false
	var scr = load("res://scripts/Online3v3Screen.gd")
	var inst: Control = scr.new()
	inst.vw = vw
	inst.vh = vh
	inst.target_pts = 30
	inst.flor_enabled = true
	inst.z_index = 180
	inst.closed.connect(func():
		if _online_3v3_node != null and is_instance_valid(_online_3v3_node):
			_online_3v3_node.queue_free()
			_online_3v3_node = null
		overlay.visible = true
		_show_intro()
	)
	add_child(inst)
	_online_3v3_node = inst

# === MINI-CINEMÁTICAS Y AUDIOS DE HISTORIA (Prólogo / Final / Relatos) ===
var _story_audio_player: AudioStreamPlayer = null

func _play_story_audio(res_path: String) -> void:
	AudioManager.stop_voice()
	if _story_audio_player == null:
		_story_audio_player = AudioStreamPlayer.new()
		add_child(_story_audio_player)
	_story_audio_player.stop()
	if ResourceLoader.exists(res_path):
		var st = load(res_path)
		if st:
			_story_audio_player.stream = st
			_story_audio_player.play()

func _show_story_cutscene(kind: String, on_done: Callable) -> void:
	if is_instance_valid(_active_cutscene):
		return
	AudioManager.stop_voice()
	if _story_audio_player != null:
		_story_audio_player.stop()
	var cs = StoryCutsceneScript.new()
	_active_cutscene = cs
	cs.finished.connect(func():
		if _active_cutscene == cs:
			_active_cutscene = null
	)
	add_child(cs)
	if kind == "prologo":
		cs.setup("Prólogo", [
			{"img": "res://assets/cutscenes/prologo_1.webp", "text": "Velamos a tu madre con cuatro velas, porque para más no daba. Cerca de la medianoche sonó una campana. En el pago no había iglesia.", "duration": 12.0},
			{"img": "res://assets/cutscenes/prologo_2.webp", "text": "Ella abrió los ojos, buscó las alpargatas y salió sin apuro. En la puerta te dijo: «No me sigas. A vos no te conocen». A la mañana, sus huellas seguían frescas en el barro.", "duration": 20.2},
		], "res://assets/audio/narrador/prologo.mp3", on_done)
	else:
		cs.setup("Final", [
			{"img": "res://assets/cutscenes/final_1.webp", "text": "Echás la libreta al fogón. La campana suena una vez más, torcida, como rajada por dentro, y se calla. Tu madre deja la escoba, te reconoce y te pregunta si comiste.", "duration": 19.5},
			{"img": "res://assets/cutscenes/final_2.webp", "text": "El Tata sigue junto al fogón, cebando un mate que nadie le recibe. Desde esa noche los muertos se quedan donde los dejan. Algunos lo festejan. Otros todavía rezan bajito, por las dudas, y esperan que no conteste nadie.", "duration": 24.2},
		], "res://assets/audio/narrador/final.mp3", on_done)

func _campaign_audio_slug() -> String:
	var slugs: Array = ["parroquiano","pulpero","dama","caballero","soldado_realista","oficial_realista","miliciano","patriota","resero","payador","rastreador","matrero","lechuza","bruja","diablo_menor","mandinga","capataz","tata"]
	return slugs[clampi(node_idx, 0, slugs.size() - 1)]
