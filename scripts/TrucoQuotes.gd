extends RefCounted

# Versos oscuros, cantos de Truco psicológico y amenazas por situación y rival.
# Usa bolsas sin repetición para que nunca te repita la misma frase seguida.

const TRUCOS: Array = [
	"No respires tan fuerte, que el candil te delata. Si te queda pulso todavía, ¡bancate este TRUCO!",
	"Se apagan las velas de a una y tus manos ya tiemblan. ¡TRUCO, a ver cuánto te dura la cordura!",
	"Dejá de mirar por encima del hombro... lo que te sigue ya está sentado en esta mesa. ¡TRUCO!",
	"Tres cartas gastadas y un silencio que aprieta la garganta. Si te animás a mirar, ¡quiero ver tu alma en este TRUCO!",
	"En esta mesa no se apuesta plata, se apuesta lo que te queda de voz. ¡TRUCO!",
	"El frío te entró por las uñas y no va a salir fácil. ¡TRUCO en la oscuridad!",
	"¿Escuchás cómo cruje la madera debajo de tu silla? Es tu turno de perder. ¡TRUCO!",
	"No hace falta que mientas con la boca; tus ojos ya perdieron hace rato. ¡TRUCO!",
	"Cuando se termine este mazo no va a amanecer. ¡TRUCO, a ver si aguantás!",
	"Las sombras ya eligieron quién se queda sentado acá. ¡TRUCO, forastero!",
	"Acá no hay suerte ni perdón, solo lo que no te animás a nombrar. ¡TRUCO!",
	"Me encanta cuando dudás dos segundos de más... ¡TRUCO!",
	"Un susurro atrás de tu nuca dice que esta mano es mía. ¡TRUCO!",
]

const RETRUCOS: Array = [
	"¿Te creíste vivo por levantar la voz? ¡Quiero RETRUCO, y pagalo con el sueño de esta noche!",
	"Tu miedo tiene olor a humo viejo... ¡QUIERO RETRUCO, no te achiques ahora!",
	"Me gusta que te agrandes justo antes de caer. ¡Quiero RETRUCO!",
	"Con la sangre fría y la mesa inclinada... ¡QUIERO y RETRUCO!",
	"¡Ah, así que todavía te queda resto! ¡RETRUCO, y que tiemble la vela!",
	"Seguí empujando la puerta oscura si te animás... ¡RETRUCO!",
	"Tanto silencio para decir tan poco... ¡Quiero RETRUCO y a cobrar!",
	"Ya no podés volver atrás, che. ¡RETRUCO!",
]

const VALE4: Array = [
	"Si todavía pensás que esto es un juego, poné el alma sobre la mesa... ¡VALE CUATRO!",
	"¡Se pudrió la noche entera! ¡QUIERO VALE CUATRO!",
	"¡Todo o nada antes de que se apague el último fósforo! ¡VALE CUATRO!",
	"Ya cerramos la puerta por dentro... no hay vuelta atrás. ¡VALE CUATRO!",
	"Mirá la carta, no me mires a mí... ¡VALE CUATRO!",
]

const ENVIDOS: Array = [
	"Contá despacio, que los dedos se equivocan cuando hay frío... ¡ENVIDO!",
	"Dos cartas manchadas y un número que no te va a gustar. ¡ENVIDO!",
	"En la oscuridad se cuenta mejor de lo que pensás... ¡ENVIDO!",
	"El pulso en tu cuello ya me cantó tu tanto. ¡ENVIDO!",
	"No mires el techo pidiendo ayuda... ¡ENVIDO!",
	"Dos suspiros helados y el punto es mío. ¡ENVIDO!",
	"Guardá la saliva, que vas a necesitarla. ¡ENVIDO!",
]

const FLORES: Array = [
	"Tres sombras del mismo palo en una mesa sin Dios... ¡FLOR!",
	"Algo frío brotó entre los naipes gastados... ¡FLOR!",
	"Tres pétalos negros con olor a tierra húmeda... ¡FLOR!",
	"¿Sentís ese olor a vela recién apagada? Son tres del mismo palo. ¡FLOR!",
	"Ni rezando te salvás de esto... ¡FLOR!",
	"Tres marcas idénticas en la piel del mazo... ¡FLOR!",
	"¡Tres ojos abiertos mirándote desde mi mano! ¡FLOR!",
]

const WIN_BAZA: Array = [
	"Mucho teatro para terminar temblando con una carta muerta.",
	"Así se apaga a los que se creen despiertos.",
	"Tomá, guardá ese silencio para la próxima.",
	"Otro pedazo de tu calma que se queda en esta mesa.",
	"Esa carta tenía filo frío.",
	"¡Se te apagó el candil!",
	"Ni la miraste venir.",
]

const LOSE_BAZA: Array = [
	"¿Qué clase de ojete negro tenés? Ni en mis pesadillas entraba esa.",
	"Te la llevaste por un suspiro... pero la noche recién empieza.",
	"No sonrías todavía; falta lo peor.",
	"Me raspaste el cuero, lo reconozco.",
	"Guardá ese aliento para la tercera.",
	"Todavía respiro, y todavía miro tus cartas.",
]

# --- Líneas contextuales según lo que pasó en la mesa ---
const LOW_CARD_WIN: Array = [
	"¿Con esa mugre me venís a ganar la baza? Qué humillación para el mazo...",
	"Hasta un papel roto mata cuando el miedo pesa más.",
	"Una basura bien tirada duele el doble, te la doy.",
]

const BIG_FOLD: Array = [
	"Tanto temblor para salir huyendo al primer ruido.",
	"Guardá las cartas y volvete a lo oscuro antes de que sea tarde.",
	"Mucho ruido para achicarte así cuando quemó la vela.",
	"Se achicó justo cuando empezaba lo divertido.",
	"Bien. A veces huir es lo único inteligente.",
]

const LOSING_BIG: Array = [
	"Me tenés contra la pared... pero todavía no escuchaste lo último.",
	"Andás frío como cuchillo esta noche, pero esto no cerró.",
	"Ya se te va a quebrar el pulso, no te confíes.",
]

const MATCH_POINT_DANGER: Array = [
	"Un paso más y te salís de acá... mostrámelo si no te tiemblan los dedos.",
	"El candil está por reventar... veamos quién queda despierto.",
	"A un suspiro del final. Jugá.",
]

const MATCH_POINT_AHEAD: Array = [
	"Ya siento el olor a derrota en tu ropa.",
	"Un tantito más y te quedás sentado acá para siempre.",
	"Esta mano te cierra la puerta en la cara.",
]

const BOSS_TAUNTS: Dictionary = {
	"pulpero": [
		"Sentate derecho, que acá todo se anota y nada se fía.",
		"No te apures: el interés corre mientras mirás las cartas.",
		"Este delantal no se manchó con vino, pibe. Jugá.",
		"Mirá el libro abierto: ya tenés una deuda antes de cantar.",
		"Acá el que tiembla no pierde la mano: pierde la casa.",
	],
	"payador": [
		"Ya te compuse la décima; solo falta que me des el final.",
		"Cada silencio tuyo me afina mejor la guitarra.",
		"Cantá de una vez, que el verso no espera a los dudosos.",
		"No hace falta gritar para dejarte mudo delante de todos.",
		"Qué linda pausa… suena igual a un tipo que ya perdió.",
	],
	"matrero": [
		"No hace falta alzar la voz cuando uno está acostumbrado a cobrar.",
		"Yo no corro de la ley: la hago esperar del lado de afuera.",
		"Si te pesa la mano, dejá el mazo y volvé por donde viniste.",
		"Mirame cuando jugás; al que esquiva la vista se lo cobra doble.",
		"Acá no hay testigos, pero tampoco te iba a servir gritar.",
	],
	"oficial_realista": [
		"No vine a divertirme: vine a poner orden en esta mesa.",
		"Su silencio es insubordinación. Presente su carta.",
		"El acta ya lleva su nombre; solo me falta estampar el sello.",
		"La disciplina no negocia con el miedo.",
	],
	"patriota": [
		"Los discursos se mueren antes del amanecer; la deuda queda.",
		"Mirame a los ojos cuando te canto, pibe. No te escondas.",
		"Yo ya perdí cosas más caras que tres cartas. Jugá.",
		"Dudar nos salió carísimo una vez. No voy a darte el gusto.",
	],
	"bruja": [
		"No uso humo ni trucos: solo leo lo que escondés atrás de los ojos.",
		"Vení, sentate derecho. Ya sé qué viniste a tapar.",
		"No te asustes; las cartas dicen siempre la verdad más incómoda.",
		"Qué fácil se te lee la culpa cuando te quedás callado.",
	],
	"caballero": [
		"La etiqueta exige compostura, incluso cuando se pierde todo.",
		"Permítame recordarle que los guantes limpios no se manchan con lástima.",
		"Su silencio resulta tan predecible como el final de esta partida.",
		"Juegue, por favor. La educación me impide aburrirme tanto tiempo.",
	],
	"mandinga": [
		"Firmá cómodo, que hoy no traigo azufre: traigo paciencia.",
		"Qué elegante te ponés cuando te das cuenta de que no tenés salida.",
		"Relajate… el peor error de los mortales es creer que el diablo se apura.",
		"Cada segundo que dudás me recuerda por qué me gusta este negocio.",
		"El Tata te va a tratar con mucha menos cortesía que yo.",
	],
	"tata": [
		"No soy un monstruo, hijo. Soy el dueño de la mesa donde naciste.",
		"El reloj en mi chaleco ya contó hasta el final de tu turno.",
		"No vine a asustarte: vine a recordarte quién te prestó el aire.",
		"Todo lo que cuidás, mirás y llamás tuyo está a mi nombre.",
		"Tirá tu última carta con respeto. Esta partida se escribió antes de que llegues.",
	],
}

# Rumores de la Pulpería según el capítulo actual (sin spoilers de la historia)
const PULPERIA_RUMORS: Array = [
	"Dicen que el pulpero anota con tinta roja a los que se sientan sin plata ni coraje.",
	"En el cruce del norte se oye una guitarra afinada perfecta, aunque no haya nadie tocando.",
	"El Matrero no le levanta la voz a nadie: cuando sonríe, es porque ya decidió cobrar.",
	"Mandinga nunca pierde la compostura ni el saco limpio. Dicen que lo único que odia es esperar.",
	"Arriba no hay fuego ni gritos: solo un hombre de traje impecable mirando su reloj de bolsillo.",
]

static var _bags: Dictionary = {}

static func pick(category: String, pool: Array) -> String:
	if pool.is_empty():
		return ""
	if not _bags.has(category) or (_bags[category] as Array).is_empty():
		var bag: Array = pool.duplicate()
		bag.shuffle()
		_bags[category] = bag
	var arr: Array = _bags[category]
	var out: String = str(arr.pop_back())
	_bags[category] = arr
	return out

static func boss_taunt(boss_id: String) -> String:
	var pool: Array = BOSS_TAUNTS.get(boss_id, BOSS_TAUNTS["pulpero"])
	return pick("taunt_" + boss_id, pool)

static func rumor_for_node(node_idx: int) -> String:
	var idx: int = clampi(node_idx / 2, 0, PULPERIA_RUMORS.size() - 1)
	return str(PULPERIA_RUMORS[idx])


const EXCLUSIVE_QUOTES: Dictionary = {
	"resero": {
		"truco": [
			"Ni una sola cabeza de mi tropa hace ruido al caminar. ¡TRUCO!",
			"¿Escuchás el silencio del cruce? Es porque todos dejaron de respirar. ¡TRUCO!",
			"El camino que sigue se paga con silencio y paciencia. ¡TRUCO!",
			"La tropa cruza esta noche, aunque no quede nadie arriba. ¡TRUCO!",
			"Nada frena lo que viene atrás mío. ¡TRUCO!",
		],
		"retruco": [
			"A lo que arrastra cadenas en la niebla no lo frenás con palabras. ¡Quiero RETRUCO!",
			"Ni la tormenta seca me hace bajar la vista. ¡Quiero RETRUCO!",
			"Ya vi cosas peores en el camino abierto. ¡Quiero RETRUCO!",
		],
		"envido": [
			"En la huella larga aprendí a contar sombras. ¡ENVIDO!",
			"Conté cada paso bajo la llovizna helada. ¡ENVIDO!",
			"No se me pierde ni una sola alma en la niebla. ¡ENVIDO!",
		],
		"win": [
			"Seguimos la huella, que todavía falta oscuridad.",
			"Te pasó por encima la tropa muda.",
			"El que camina adelante siempre cobra primero.",
		],
		"lose": [
			"Se me espantó la tropa entre el humo... mano brava.",
			"Me cortaste el paso por una cabeza. Bien jugada.",
			"Pasaste esta vez... pero el camino se pone helado.",
		],
		"fold": [
			"Pegá la vuelta antes de que caiga la helada negra.",
			"Si no te da para cruzar, quedate en la orilla.",
		],
		"match_point": [
			"Un tanto más y te quedás vagando en este cruce conmigo.",
			"Ya casi terminamos este arreo, forastero.",
			"Ya se cierra el corral y quedaste afuera.",
		],
		"vale4": [
			"¡A todo galope por la niebla! ¡VALE CUATRO!",
			"¡Que corra la tropa entera! ¡VALE CUATRO!",
		],
		"flor": [
			"Tres sombras del mismo pelo en mi corral. ¡FLOR!",
			"Tres luceros fríos me marcan el paso. ¡FLOR!",
		],
		"low_win": [
			"Con una carta flaca igual se llega al final.",
			"Hasta el paso más lento llega al corral.",
		],
		"mp_danger": [
			"Si me tumbás acá, seguís adelante... pero no te descuides.",
		],
		"losing_big": [
			"Me dejaste atrás esta vez, forastero. No te confíes.",
		],
	},
	"rastreador": {
		"truco": [
			"Ni el monte cerrado esconde tu mentira. ¡TRUCO!",
			"Seguí el temblor en tus pupilas... ya sé qué tenés. ¡TRUCO!",
			"En lo oscuro no se me escapa ni un suspiro. ¡TRUCO!",
			"No tapes esa carta; ya le sentí el olor. ¡TRUCO!",
			"Dejaste olor a miedo en toda la mesa. ¡TRUCO!",
		],
		"retruco": [
			"Pisaste mal, forastero. ¡Quiero RETRUCO!",
			"Pisaste justo donde puse la trampa. ¡Quiero RETRUCO!",
			"Te vi dudar antes de tocar el mazo. ¡Quiero RETRUCO!",
		],
		"envido": [
			"El viento húmedo me trajo tu cuenta. ¡ENVIDO!",
			"La huella del pulgar siempre delata el tanto. ¡ENVIDO!",
			"Escuché tu respiración cortarse. ¡ENVIDO!",
		],
		"win": [
			"Otro paso más cerca de tu final.",
			"Las huellas nunca mienten. Tu cara tampoco.",
			"No hay espesura que te salve de mi ojo.",
		],
		"lose": [
			"Se me perdió el rastro entre los pastos... bien jugada.",
			"Me borraste la huella esta vez.",
			"Caminaste en silencio... buen truco.",
		],
		"fold": [
			"Dejaste la huella limpia para salir corriendo.",
			"Si no sabés leer el monte, mejor volvete.",
		],
		"match_point": [
			"Un paso más y te dejo perdido entre los talas.",
			"Ya te acorralé contra el barranco.",
			"La caza termina en esta carta.",
		],
		"vale4": [
			"¡Te tengo rodeado! ¡VALE CUATRO!",
			"¡Se acabó la huella, no tenés salida! ¡VALE CUATRO!",
		],
		"flor": [
			"Tres huellas idénticas en el barro frío. ¡FLOR!",
			"Tres señales claras en lo oscuro. ¡FLOR!",
		],
		"low_win": [
			"La pisada más chica también engaña.",
			"Una rama quebrada alcanza para ganar la caza.",
		],
		"mp_danger": [
			"Si me ganás esta, seguís el rastro... si te da el cuero.",
		],
		"losing_big": [
			"Caminás demasiado limpio esta noche.",
		],
	},
	"diablo_menor": {
		"truco": [
			"¡Ojo que te quemas los dedos! ¡TRUCO!",
			"¡Je, je! ¿Querés bajar más? Pagá el peaje... ¡TRUCO!",
			"¡Se quema el mazo y vos ni pestañeás! ¡TRUCO!",
			"¡Se te van a derretir las uñas! ¡TRUCO!",
			"¡Sentí ese olor a pelo quemado! ¡TRUCO!",
		],
		"retruco": [
			"¡Uy, qué valiente! ¡Quiero RETRUCO con olor a brasa!",
			"¡Je, je! ¿Te animás al calor? ¡Quiero RETRUCO!",
			"¡Cómo me divierte verte transpirar frío! ¡Quiero RETRUCO!",
		],
		"envido": [
			"A que tengo más fiebre en la mano que vos... ¡ENVIDO!",
			"¡A que te quemo el tanto! ¡ENVIDO!",
			"¡Con dos cartas exactas te dejo sin respuesta! ¡ENVIDO!",
		],
		"win": [
			"¡Mandinga se va a reír cuando le cuente!",
			"¡Ja! Si no me ganás a mí, lo que sigue te come crudo.",
			"¡Te cociné despacio!",
		],
		"lose": [
			"¡Epa! Me pisaste el orgullo, guacho.",
			"¡Ay, me chamuscaste la mano! Tramposo.",
			"¡Tch! Me apagaste el chiste de un golpe.",
		],
		"fold": [
			"¿Ya te rajaste? Ni llegaste a ver el humo bueno.",
			"¡Qué frío te dio! Saliste disparando.",
		],
		"match_point": [
			"¡Un puntito más y te tiro a las brasas de cabeza!",
			"¡Ya preparo el carbón!",
			"¡Un puntito más y adentro!",
		],
		"vale4": [
			"¡Que arda todo! ¡VALE CUATRO!",
			"¡Que salten las chispas! ¡VALE CUATRO!",
		],
		"flor": [
			"¡Tres chispas del mismo horno! ¡FLOR!",
			"¡Tres brasas encendidas en mi bolsillo! ¡FLOR!",
		],
		"low_win": [
			"¡Je, je! Te bajé con una brasa chiquita.",
			"¡Te quemé con un fósforo gastado!",
		],
		"mp_danger": [
			"Si me ganás, pasás al que no perdona...",
		],
		"losing_big": [
			"¡Pará un poco! Me estás apagando las brasas.",
		],
	},
	"capataz": {
		"truco": [
			"Firmes contra la tranquera. ¡TRUCO!",
			"De acá no pasa nadie sin la marca del Patrón. ¡TRUCO!",
			"Las órdenes de arriba se cumplen sin discutir. ¡TRUCO!",
			"En este portón no entran los que tiemblan. ¡TRUCO!",
			"No me pagan para ser blando. ¡TRUCO!",
		],
		"retruco": [
			"Con esa cara no durás ni media jornada. ¡Quiero RETRUCO!",
			"¿Me levantás la voz en mi portón? ¡Quiero RETRUCO!",
			"¡Conmigo no se discute la orden! ¡Quiero RETRUCO!",
		],
		"envido": [
			"Mostrá lo que escondés antes de cruzar. ¡ENVIDO!",
			"Poné las manos sobre la tabla. ¡ENVIDO!",
			"Mostrame si tenés crédito para pasar. ¡ENVIDO!",
		],
		"win": [
			"El portón sigue cerrado.",
			"No hace falta molestar al de adentro con flojos.",
			"Otro que vuelve con la cabeza baja.",
		],
		"lose": [
			"¡Carajo! Nadie me había desafiado así en años.",
			"Tenés más agallas que el resto.",
			"¡Mierda! Se me escapó el control por un segundo.",
		],
		"fold": [
			"Media vuelta y volvé a la sombra, cobarde.",
			"Volvé cuando no te tiemblen las rodillas.",
		],
		"match_point": [
			"Un tanto más y te pongo los grilletes en la tranquera.",
			"Ya cierro el candado. No pasás.",
			"Firmá la derrota y volvé al corral.",
		],
		"vale4": [
			"¡En nombre de esta estancia entera, VALE CUATRO!",
			"¡Acá se defiende con firmeza! ¡VALE CUATRO!",
		],
		"flor": [
			"Tres marcas de hierro en mi mano. ¡FLOR!",
			"Tres fierros calientes sobre la mesa. ¡FLOR!",
		],
		"low_win": [
			"Con un rebenque gastado me sobra para pararte.",
			"Hasta el golpe chico deja marca.",
		],
		"mp_danger": [
			"Si abrís este portón, lo que te espera no tiene piedad.",
		],
		"losing_big": [
			"Tenés el cuero duro... pero todavía sigo parado.",
		],
	},
	"tata": {
		"truco": [
			"Ante el dueño del silencio no hay carta que te salve. ¡TRUCO!",
			"Ni el cielo ni la tierra escapan a mi sentencia. ¡TRUCO!",
			"Inclinate ante la mesa eterna. ¡TRUCO!",
			"No hay alambrado que te libre de mi mano. ¡TRUCO!",
			"En esta estancia no se respira sin mi permiso. ¡TRUCO!",
		],
		"retruco": [
			"¿Te creés igual al Patrón? ¡Quiero RETRUCO y te aplasto!",
			"¿Alzaste la voz en mi casa? Quiero RETRUCO y aprendé tu lugar.",
			"¿Todavía no entendés quién manda acá? ¡Quiero RETRUCO!",
		],
		"envido": [
			"El destino ya escribió mis tantos. ¡ENVIDO!",
			"Las cadenas ya cuentan lo que te queda. ¡ENVIDO!",
			"Mis tierras y mis tantos no tienen límite. ¡ENVIDO!",
		],
		"win": [
			"Tu lugar siempre estuvo bajo mis botas.",
			"El patrón siempre cobra al final.",
			"El orden siempre vuelve. Agachá la cabeza.",
		],
		"lose": [
			"¡Silencio! Eso fue suerte... no va a repetirse.",
			"¡Basta! ¿Cómo te atrevés a tocar mi mesa?",
			"Una chispa en la tormenta... no te confundas.",
		],
		"fold": [
			"Retroceder es lo único sensato que hiciste.",
			"Agachá la cabeza y volvé al surco.",
		],
		"match_point": [
			"Se acaba tu rebeldía. Volvés a las cadenas.",
			"Tu libertad muere en esta carta.",
			"Bienvenido de vuelta a tus cadenas.",
		],
		"vale4": [
			"¡Insolente! Sentenciaste tu propio final. ¡VALE CUATRO!",
			"¡Arrodillate ante el dueño de la noche! ¡VALE CUATRO!",
		],
		"flor": [
			"Tres sellos negros en la mano del Patrón. ¡FLOR!",
			"Tres estrellas muertas brillan en mi mesa. ¡FLOR!",
		],
		"low_win": [
			"Hasta una migaja de mi mesa basta para quebrarte.",
			"Hasta mi carta más humilde pesa más que vos.",
		],
		"mp_danger": [
			"Si rompés mis cadenas, veremos si soportás lo que queda.",
		],
		"losing_big": [
			"Las tranqueras crujen... pero mi nombre todavía manda.",
		],
	},
	"lechuza": {
		"truco": [
			"Desde arriba se ve mejor cómo te tiembla la mano. ¡TRUCO!",
			"Chist... Desde el alero te vi respirar mal. ¡TRUCO!",
			"La noche tiene ojos grandes... y yo ya elegí tu carta. ¡TRUCO!",
			"Te vi esconder la mirada cuando miraste el mazo. ¡TRUCO!",
			"Chist... ya te elegí el final. ¡TRUCO!",
		],
		"retruco": [
			"¿Querés entrar con tan poco? ¡Quiero RETRUCO!",
			"Qué pichón atrevido salió el forastero. ¡Quiero RETRUCO!",
			"Qué valiente en la oscuridad... ¡Quiero RETRUCO!",
		],
		"envido": [
			"Antes de que se abra la puerta, cantame los tantos. ¡ENVIDO!",
			"Mis ojos ven en la sombra lo que vos callás. ¡ENVIDO!",
			"Desde lo alto cuento mejor que vos. ¡ENVIDO!",
		],
		"win": [
			"La noche siempre mira mejor que el día.",
			"Pobre pichón, ni viste de dónde cayó la sombra.",
			"Cayó la sombra justo sobre tu naipe.",
		],
		"lose": [
			"Me encandilaste los ojos... no te hagas el vivo.",
			"¡Tch! Me raspaste las plumas... pero la puerta sigue cerrada.",
			"Me tiraste tierra en los ojos... ya me voy a desquitar.",
		],
		"fold": [
			"Volate antes de que despierte lo de adentro.",
			"Qué rápido escondés el pico cuando oscurece.",
		],
		"match_point": [
			"Un chillido más y ni llegás a golpear.",
			"Un aleteo más y te saco del camino.",
			"Se apaga el sendero y te quedás en lo oscuro.",
		],
		"vale4": [
			"¡Te arranco las alas si aceptás! ¡VALE CUATRO!",
			"¡Abrí las alas si te animás a caer! ¡VALE CUATRO!",
		],
		"flor": [
			"Tres plumas negras del mismo alero. ¡FLOR!",
			"Tres plumas frías en mi nido. ¡FLOR!",
		],
		"low_win": [
			"¡Chist! Con un suspiro te robé la baza.",
			"Una pluma alcanza para taparte la boca.",
		],
		"mp_danger": [
			"Si me pasás, adentro ya te están esperando.",
		],
		"losing_big": [
			"Vuela alto el pajarito... veremos cuánto dura.",
		],
	},
	"parroquiano": {
		"truco": [
			"¡No me mires el vaso vacío, igual te limpio! ¡TRUCO!",
			"¡Hic! No tiembles tanto que me mareás. ¡TRUCO!",
			"¿Creés que porque veo doble no veo tu miedo? ¡TRUCO!",
			"¡Me tomé la última y estoy filoso! ¡TRUCO!",
			"¡Si te quedás mucho rato acá te volvés como yo! ¡TRUCO!",
		],
		"retruco": [
			"Servime otra caña que esto se pone oscuro: ¡Quiero RETRUCO!",
			"¿Me corrés con la copa vacía? ¡Quiero RETRUCO!",
			"¡No me sacás de esta mesa ni a palos! ¡Quiero RETRUCO!",
		],
		"envido": [
			"¡Envido! Por la primera copa y por no acordarme cómo llegué acá.",
			"Si gano este envido, me dejás dormir en la sombra. ¡ENVIDO!",
			"¡Envido! Que el alcohol por lo menos me apaga los ruidos.",
		],
		"win": [
			"¡Otra vuelta que el recién llegado paga!",
			"¡Ja! Y eso que ya casi no siento los dedos.",
			"¡Viste! Tomar me calma el pulso.",
		],
		"lose": [
			"¡Uf! Me mareaste peor que el vino amargo.",
			"Hoy tengo la suerte torcida como alambre viejo.",
			"¡Pucha! Me hiciste volcar el vaso del susto.",
		],
		"fold": [
			"¡Bah! No me hagas gastar el último trago al pedo.",
			"Tanto alboroto para rajarte así.",
		],
		"match_point": [
			"Un tantito más y te sentás a beber conmigo para siempre.",
			"¡Que me sirvan otra que ya te limpio el alma!",
			"¡Andá preparando el bolsillo que esta es mía!",
		],
		"vale4": [
			"¡Hic! ¡Por la vuelta eterna, VALE CUATRO!",
			"¡A todo o nada, que igual nunca amanece! ¡VALE CUATRO!",
		],
		"flor": [
			"¡Hasta roto me salió una FLOR!",
			"¡Mirá qué tres copas negras me tocaron! ¡FLOR!",
		],
		"low_win": [
			"¡Salud! Con un cuatro sucio también se brinda.",
			"¡Ja! Con esta basura te hice pagar la ronda.",
		],
		"mp_danger": [
			"Si me ganás esta, no le digas al Pulpero que me acordé de mi nombre.",
		],
		"losing_big": [
			"Jugás lindo... pero yo ya ni encuentro la puerta.",
		],
	},
	"bruja": {
		"truco": [
			"La luna está enferma sobre esta casa. ¡TRUCO!",
			"El humo negro ya rodeó tus tobillos. ¡TRUCO!",
			"Tu propia cara me cantó la mano antes de que la toques… ¡TRUCO!",
			"¿Escuchás raspar las uñas en la pared? Es tu suerte muriendo. ¡TRUCO!",
			"Entraste demasiado lejos, criatura. ¡TRUCO!",
		],
		"retruco": [
			"¡Qué dulce es verte caer sin darte cuenta! ¡Quiero RETRUCO!",
			"¡Pobre criatura! Quiero RETRUCO y te leo el final en el polvo.",
			"¿Te creés más vivo que el fuego viejo? ¡Quiero RETRUCO!",
		],
		"envido": [
			"Ya sé qué cartas escondés antes de que las toques. ¡ENVIDO!",
			"Mis cartas ya estaban marcadas antes de que nacieras. ¡ENVIDO!",
			"Tres velas negras me cantaron tu número. ¡ENVIDO!",
		],
		"win": [
			"El monte siempre cobra su tributo, criatura.",
			"Las cenizas nunca se equivocan conmigo.",
			"Nunca se engaña a quien mira lo que vos no ves.",
		],
		"lose": [
			"Me quemaste los dedos con esa mano... no lo olvido.",
			"Alguien te nombró bien fuerte esta noche.",
			"¡Maldita estampa! Me torciste el trabajo por un suspiro.",
		],
		"fold": [
			"Andá a esconderte bajo las sábanas y rezá que no te escuchen.",
			"Volvé atrás... todavía no estás listo para esto.",
		],
		"match_point": [
			"Un suspiro más y te guardo en un frasco junto a la ventana.",
			"Un último soplo sobre la vela y quedás en lo negro.",
			"Tu llama ya se puso azul... preparate.",
		],
		"vale4": [
			"¡Atrevido! Pongo mi sombra entera... ¡VALE CUATRO!",
			"¡Que se quiebre el espejo y entre el frío! ¡VALE CUATRO!",
		],
		"flor": [
			"Tres hierbas muertas del mismo rincón. ¡FLOR!",
			"Tres flores de ceniza me brotaron en la palma. ¡FLOR!",
		],
		"low_win": [
			"Un hilo negro alcanza para atarte toda la noche.",
			"¡Je! Hasta con una hoja seca te ato el destino.",
		],
		"mp_danger": [
			"Si me apagás la vela, vas a necesitar mucho más que suerte allá abajo.",
		],
		"losing_big": [
			"Se me torció el humo... pero todavía queda una maldición guardada.",
		],
	},
	"mandinga": {
		"truco": [
			"Te aviso antes de cantar: el malo no soy yo, es el de arriba. ¡TRUCO!",
			"Yo solo hago negocios; el que te aprieta el cuello vive arriba. ¡TRUCO!",
			"Firmá conmigo si querés sobrevivir al que te espera allá arriba. ¡TRUCO!",
			"No me mires mal, che… yo por lo menos te dejo jugar. ¡TRUCO!",
			"Qué fácil es culparme a mí cuando el patrón nunca dio la cara. ¡TRUCO!",
		],
		"retruco": [
			"Astuto el pibe… pero guardá esa bronca para el de arriba. ¡Quiero RETRUCO!",
			"¿Me desafiás a mí? Él sí que no perdona. ¡Quiero RETRUCO!",
			"Me cae bien cuando dudás del que te puso en esta mesa. ¡Quiero RETRUCO!",
		],
		"envido": [
			"Yo leo la letra chica; el de arriba escribe las reglas. ¡ENVIDO!",
			"En este trato yo juego limpio, él nunca. ¡ENVIDO!",
			"Apostá tranquilo: el peor acreedor todavía no bajó. ¡ENVIDO!",
		],
		"win": [
			"Tranqui, que yo cobro justo. El de arriba cobra todo.",
			"Un punto para mí… y una advertencia gratis para vos.",
			"Viste qué distinto es perder contra alguien que te respeta.",
		],
		"lose": [
			"¡Bien jugada! Si le hacés eso al de arriba, te aplaudo.",
			"Me ganaste limpio. Ojalá te alcance contra el que manda.",
			"¡Ja! Astuto. Guardate esa mano para cuando subas.",
		],
		"fold": [
			"Qué lástima… si te achicás conmigo, allá arriba no durás nada.",
			"Mejor perder una mano acá que el alma con el patrón.",
		],
		"match_point": [
			"Cerramos el trato ahora y te ahorro encontrarte con él.",
			"Un tanto más y te quedás conmigo; te juro que es más cómodo.",
			"Pensalo bien: abajo hay trato, arriba solo hay órdenes.",
		],
		"vale4": [
			"¡Así me gusta, aprendé a pelearle al dueño! ¡VALE CUATRO!",
			"¡Que se escuche hasta el cielo que no somos los únicos! ¡VALE CUATRO!",
		],
		"flor": [
			"Tres cartas limpias, sin trampa… como nunca juega él. ¡FLOR!",
			"¡Tres gestos de cortesía! Ya vas a ver cómo reparte el de arriba. ¡FLOR!",
		],
		"low_win": [
			"Hasta con poco te doy una lección que allá arriba te cuesta caro.",
			"Fijate: yo con poco te enseño; él con todo te aplasta.",
		],
		"mp_danger": [
			"Si me ganás, te abro la puerta… pero acordate quién es el verdadero hdp.",
		],
		"losing_big": [
			"Seguí así, che… aunque te juro que el enemigo real está más arriba.",
		],
	},
	"payador": {
		"truco": [
			"Con la garganta rota te tiro la brava. ¡TRUCO!",
			"En esta noche sin luna mi copla corta más hondo. ¡TRUCO!",
			"Con esta rima te ato y con mi carta te apago. ¡TRUCO!",
			"Suena la prima sola en la oscuridad... ¡TRUCO!",
			"Cuando calla la guitarra, hablan las tres cartas. ¡TRUCO!",
		],
		"retruco": [
			"¿Así contestás a un canto viejo? ¡Quiero RETRUCO!",
			"Afiná el oído que viene la respuesta: ¡Quiero RETRUCO!",
			"Con esa voz flojita no me movés ni una cuerda. ¡Quiero RETRUCO!",
		],
		"envido": [
			"Dos cartas del mismo palo, como verso que no erra. ¡ENVIDO!",
			"Seis cuerdas gastadas y un tanto que no falla. ¡ENVIDO!",
			"El compás del miedo ya marcó tu número. ¡ENVIDO!",
		],
		"win": [
			"Esta copla la firmo con tu silencio.",
			"Otro verso que se lleva el viento frío.",
			"Perdiste el compás; me sirve tu susto de coro.",
		],
		"lose": [
			"Me ganaste de contrapunto... pero no de sombra.",
			"Cantaste justo cuando no debía.",
			"Me cortaste una cuerda... pero la noche todavía es mía.",
		],
		"fold": [
			"El que no canta cuando debe, muere callado.",
			"Cuando no da la garganta, mejor guardar el silencio.",
		],
		"match_point": [
			"Termina la milonga y te quedás sin voz.",
			"Un último acorde y tu nombre se borra.",
			"Se apaga el fogón y se cierra tu copla.",
		],
		"vale4": [
			"¡Que revienten las seis cuerdas! ¡VALE CUATRO!",
			"¡Que retumbe la noche en este cruce! ¡VALE CUATRO!",
		],
		"flor": [
			"Tres rosas negras nacieron en la caja de mi guitarra. ¡FLOR!",
			"Tres versos del mismo frío en mi mano. ¡FLOR!",
		],
		"low_win": [
			"A veces el silencio pesa más que el ancho de espada.",
			"Hasta con una nota muerta te cierro la payada.",
		],
		"mp_danger": [
			"A un compás del silencio... mostrame si sabés cerrar una copla.",
		],
		"losing_big": [
			"Me dejaste sin rima y sin fuego... pero sigo tocando.",
		],
	},
	"matrero": {
		"truco": [
			"¿Querés ver brillo frío en el monte? ¡TRUCO, carajo!",
			"A ver si sos tan guapo cuando no hay testigos. ¡TRUCO!",
			"¡Truco! Y si te queda resto, lo arreglamos afuera en la oscuridad.",
			"Acá en el monte no hay ley ni testigo... ¡TRUCO!",
			"El que no aguanta el frío se queda en el pasto. ¡TRUCO!",
		],
		"retruco": [
			"¡Qué ganas de cobrar que tengo! ¡Quiero RETRUCO!",
			"¿Me apuraste a mí? Quiero RETRUCO, atrevido.",
			"Te voy a dejar mirando al suelo. ¡Quiero RETRUCO!",
		],
		"envido": [
			"A mí no me corrés con cara pálida. ¡ENVIDO!",
			"¡Envido! Entre los árboles muertos siempre ligo bien.",
			"Me sobran agallas y cicatrices. ¡ENVIDO!",
		],
		"win": [
			"Aprendé a respetar el monte, gil.",
			"Otra muesca en el cuero.",
			"Acá se juega en serio o no se vuelve.",
		],
		"lose": [
			"¡Me cago en la baraja! Alguna noche te encuentro sin cartas.",
			"¡La puta madre! Te la dejé servida.",
			"¡Qué mano ligaste! No te acostumbrés.",
		],
		"fold": [
			"Corré antes de que te saque el aire también.",
			"Volvete donde haya luz, cagón.",
		],
		"match_point": [
			"Ya te tengo en la mira... despedite.",
			"Un punto más y te dejo mirando el cielo desde el pasto.",
			"Rezale a quien quieras, que esta mano cierra.",
		],
		"vale4": [
			"¡Todo o nada, carajo! ¡VALE CUATRO!",
			"¡Si tenés huevos, firmame este VALE CUATRO!",
		],
		"flor": [
			"¡Mirá qué belleza fría! ¡FLOR en el monte!",
			"¡Tres del mismo palo en plena sombra, FLOR!",
		],
		"low_win": [
			"¡Ja! Hasta una carta muerta te pone de rodillas.",
			"Te dormiste y te bajé con un palo seco.",
		],
		"mp_danger": [
			"Si me ganás esta, pasás... pero primero tenés que quebrarme.",
		],
		"losing_big": [
			"Me tenés acorralado... pero no me entrego quieto.",
		],
	},
	"pulpero": {
		"truco": [
			"¡Dejá de mirar la puerta trancada! ¡TRUCO!",
			"Poné lo tuyo sobre el roble manchado y dejá de dar vueltas. ¡TRUCO!",
			"¡Truco! Y si perdés, te quedás atrás del mostrador para siempre.",
			"Acá la casa nunca pierde, che... ¡TRUCO!",
			"Cerré la puerta con llave y guardé el libro. ¡TRUCO!",
		],
		"retruco": [
			"¡Mirá qué picante salió el que entra de noche! ¡Quiero RETRUCO!",
			"¡Qué atrevido! Quiero RETRUCO y te anoto el nombre en la libreta negra.",
			"Si perdés esta, no volvés a ver la vereda. ¡Quiero RETRUCO!",
		],
		"envido": [
			"Si perdés este envido, pagás el silencio de toda la mesa. ¡ENVIDO!",
			"¡Envido! Por lo que te serví y por el fiado que no te acordás.",
			"A que tengo más cuentas pendientes que botellas sucias. ¡ENVIDO!",
		],
		"win": [
			"Acá el que reparte y el que cobra soy yo.",
			"Anotate otra deuda en la pared.",
			"Eso te pasa por mirar el espejo en vez de las cartas.",
		],
		"lose": [
			"¡Qué orto tenés! Me rompiste el mostrador con esa carta.",
			"Me dejaste sin vuelto y con bronca.",
			"¡Maldita sea! Me sacaste la ronda del mostrador.",
		],
		"fold": [
			"Mejor seguí callado que al truco no te da.",
			"Arrugaste más rápido que cliente cuando cierro la llave.",
		],
		"match_point": [
			"Andá buscando cómo pagar la última.",
			"Un tantito más y te bajo la persiana encima.",
			"Último trago de la noche... hoy no salís.",
		],
		"vale4": [
			"¿Querés llevarte la llave del mostrador? ¡VALE CUATRO!",
			"¡Todo sobre la tabla! ¡VALE CUATRO!",
		],
		"flor": [
			"¡Tres del mismo palo como tres frascos oscuros! ¡FLOR!",
			"¡Brindemos por estas tres sombras iguales! ¡FLOR!",
		],
		"low_win": [
			"Un cuatro mugriento bien puesto vale oro en este boliche.",
			"¡Ja! Con la peor mano igual te cobro la ronda.",
		],
		"mp_danger": [
			"Si me ganás acá, te dejo pasar para atrás... pero no te lo recomiendo.",
		],
		"losing_big": [
			"Me estás dejando la caja vacía y el pulso seco.",
		],
	},
}

static func pick_for(char_id: String, category: String, fallback_pool: Array) -> String:
	var cdata: Dictionary = EXCLUSIVE_QUOTES.get(char_id, {})
	var excl: Array = cdata.get(category, [])
	if not excl.is_empty() and (randf() < 0.72 or fallback_pool.is_empty()):
		return pick(char_id + "_" + category, excl)
	return pick(category, fallback_pool)
