extends RefCounted

# Versos gauchescos, cantos clásicos de Truco y dichos camperos por situación y rival.
# Usa bolsas sin repetición para que nunca te repita la misma frase seguida.

const TRUCOS: Array = [
	"Te noto muy asustado, ¿o será que viste al cuco? Si te queda algo de sangre, ¡bancate este TRUCO!",
	"Tengo apuro por ganar y no quiero padecer, ¡TRUCO te voy a cantar para poderte vencer!",
	"Dejate de cacarear haciéndote el gaucho pituco, que te vas a quedar quietito cuando te cante este ¡TRUCO!",
	"Al truco estamos jugando, dijo el viejo a toda voz: si me aceptás este convite ¡te parto el ojete en dos!",
	"Los gauchos de la pampa peleaban con trabuco, yo peleo con tres cartas porque estoy jugando al ¡TRUCO!",
	"Una carrera corrieron el sapo y la comadreja, y el sapo, al aventajarle, le gritó ¡TRUCO en la oreja!",
	"Si a mí no me asusta el cuco ni la bruja con joroba, sobre el palo de una escoba menos me amilana el ¡TRUCO!",
	"Ya que el pintor pintó la luna con pincel de soledad, ¡te canto TRUCO, paisano, a ver si aguantás la verdad!",
	"Si el perro ladra en el monte y la lechuza chistó, ¡TRUCO te grito en la cara, pa' ver quién se acobardó!",
	"Con la cruz de mi facón grabada en este mostrador, ¡te canto TRUCO, forastero, sin miedo ni temor!",
	"En la pampa del olvido no se llora ni se pide perdón... ¡TRUCO, carajo, y mostrame qué tenés en el corazón!",
	"Dijo el zorro al peludo cuando le vio la cueva chica: ¡TRUCO le canto al valiente que con poco se achica!",
	"Por las sombras del sendero y el brillo del facón, ¡aquí le planto un TRUCO pa' probarle el corazón!",
]

const RETRUCOS: Array = [
	"A ver, a ver... mi olfato me dice que te gasto si me aceptás un ¡QUIERO RETRUCO, che!",
	"Pensaste que me achicaba o que iba a salir corriendo... te voy a dar flor de biaba, ¡quiero RETRUCO mintiendo!",
	"No temas al diablo ni le temas al cuco; si tenés naipes buenos, ¡quereme este QUIERO RETRUCO!",
	"Con las cartas que yo tengo tampoco me asusta el cuco, y si es que no me detengo le digo ¡QUIERO y RETRUCO!",
	"¡Ah, qué lindo se puso el baile! ¡RETRUCO, y suba la apuesta!",
	"Con la suerte de mi lado y el cuero bien curtido... ¡RETRUCO, paisano, que no me he rendido!",
	"Me gusta cuando me apuran, que así se templa el acero... ¡RETRUCO, y agarre viaje si no tiene miedo!",
	"Tanto ruido pa' tan pocas nueces... ¡Quiero RETRUCO y a cobrar!",
]

const VALE4: Array = [
	"Mi china se recostó con un sospechoso sapo, y cuando despertó le dijo: ¡mi amor, quiero VALE CUATRO!",
	"¡Qué bronca, qué maltrato! Ya te voy a dar... digo ¡QUIERO VALE CUATRO!",
	"¡Todo o nada en esta noche! ¡VALE CUATRO, que el cielo decida!",
	"Ya quemamos los pastos, no queda marcha atrás... ¡VALE CUATRO, forastero!",
	"Si se anima al abismo, ponga el alma en la mesa... ¡VALE CUATRO!",
]

const ENVIDOS: Array = [
	"Caminando por mis pagos me sorprendió un alarido... yo creiba que era Mandinga, ¡y no, era mi ENVIDO!",
	"La pata tiene su pato, la esposa tiene marido, ¿y vos, chitrulo barato, me aguantás este ENVIDO?",
	"Cuando vine de la pampa traje un lazo retorcido, en él enlacé tres cartas, y con dos canto el ¡ENVIDO!",
	"Un pintor pintó una flor con lágrimas de rocío, ¡con el tanto que yo traigo le canto ENVIDO al desafío!",
	"En el pago donde canto no hay guapo que me gane... ¡ENVIDO le tiro al pecho aunque la noche se me apague!",
	"Por los ojos de la luna que alumbran este corral, ¡ENVIDO, paisano, que el punto es mío al final!",
	"Tome mate bien amargo pa' aguantar el sacudón... ¡ENVIDO le canto fuerte con toda mi devoción!",
]

const FLORES: Array = [
	"Del cielo bajó un pintor, pintó la luna y el sol... ¡y con estas tres del palo te clavo una FLOR!",
	"Ayer pasé por tu casa y me tiraste con una flor... ¡hoy paso de nuevo, sin maceta por favor!",
	"En la estancia del querer no hay animal que se pierda, ni gaucho que no le cante una ¡FLOR a esta mesa de mierda!",
	"Por el río Paraná venía navegando un piojo, con un hachazo en el ojo y una ¡FLOR en el ojal!",
	"Del jardín de las ánimas una flor me brotó... ¡FLOR, paisano, que la suerte me sonrió!",
	"Por el campo solitario tres del mismo palo hallé... ¡FLOR le canto en la cara, a ver si aguanta de pie!",
	"¡Tres pétalos de sombra y un corazón de acero! ¡FLOR en el ojal!",
]

const WIN_BAZA: Array = [
	"Miralo al vivo... mucho verso, poca carta, ¡y a cobrar que se enfría el mate!",
	"Tanto bulto al pedo y al final arrugaste como un cagón.",
	"¡Tome pa' que aprenda!",
	"¡A llorar al campito, paisano!",
	"Así se juega en el pago, che.",
	"Esa carta tenía filo.",
	"¡Se le apagó el candil!",
]

const LOSE_BAZA: Array = [
	"¡Qué orto tenés, hermano! Ni con las cartas marcadas me ligaba esa.",
	"Bien jugada... pero todavía falta.",
	"No cante victoria antes del mate.",
	"Me raspaste el cuero, lo reconozco.",
	"Guardá el festejo para la tercera.",
	"Aún respira el toro en el brete.",
]

# --- Líneas contextuales según lo que pasó en la mesa ---
const LOW_CARD_WIN: Array = [
	"¿Con esa chirola me venís a ganar la baza? Qué vergüenza pa' el naipe...",
	"¡Mirá con qué palito me bajás! Hasta la suerte se ríe de mí.",
	"Una basura bien tirada vale más que un ancho dormido, te la doy.",
]

const BIG_FOLD: Array = [
	"Tanto cacareo pa' salir corriendo como gallina asustada.",
	"Volvete al rancho con el rabo entre las patas, que hoy no te dio la nafta.",
	"Mucho ruido pa' recular tan feo, paisano.",
	"Se achicó cuando quemaron las papas. ¡Así me gusta!",
	"Guardá las cartas pa' el domingo, que hoy el monte está áspero.",
]

const LOSING_BIG: Array = [
	"Me tenés contra el alambrado, che... pero el gallo viejo aún patea.",
	"Andás derecho como palo de pique, pero la noche recién empieza.",
	"Ya se te va a torcer la taba, no te agrandés.",
]

const MATCH_POINT_DANGER: Array = [
	"A un paso de ganarme... mostrame si no te tiembla el pulso en la última.",
	"Si me matás acá, te sacás el yugo. ¡Jugá si sos hombre!",
	"El candil está por apagarse... vamos a ver quién respira último.",
]

const MATCH_POINT_AHEAD: Array = [
	"Ya siento el olor a victoria... prepará el sombrero pa' irte.",
	"Un tantito más y quedás pagando en este mostrador.",
	"Esta mano te entierra, forastero.",
]

const BOSS_TAUNTS: Dictionary = {
	"pulpero": [
		"¿Y? ¿Te dormiste o se te enfrió el coraje?",
		"Dale, forastero, que me cierran la pulpería.",
		"No mires tanto las cartas, que no van a cambiar solas.",
		"Acá el que piensa demasiado paga doble.",
		"El candil se consume y vos seguís dudando.",
	],
	"payador": [
		"La guitarra ya me contó el final de esta copla.",
		"Cantá de una vez, que se apaga el fogón del cruce.",
		"¿Se te acabaron los versos, paisano?",
		"Tirá un naipe antes de que te haga una payada.",
		"La noche canta despacio, pero no espera a los flojos.",
	],
	"matrero": [
		"En el monte, el que duda queda pa' los caranchos.",
		"Mostrá si tenés acero o pura lengua.",
		"¡Dale, che! Ni que estuvieras eligiendo caballo.",
		"Si te tiembla la mano, mejor andate al pueblo.",
		"Acá se juega con agallas, no con rezos.",
	],
	"bruja": [
		"Las velas no mienten, paisano... y la tuya ya está chisporroteando.",
		"¿Te asustó el humo o se te acabaron las cartas buenas?",
		"Tirá de una vez, que el monte escucha y no tiene paciencia.",
		"Leí tus cartas en el humo antes de que las levantaras.",
	],
	"mandinga": [
		"¿Sentís el azufre? Ya te va llegando la hora.",
		"Jugá tranquilo... igual tu alma ya tiene dueño.",
		"El Tata te va a masticar peor que yo.",
		"Cada segundo que dudás es una brasa más en la cueva.",
		"Qué lindo es ver a un mortal mirando tres cartas con miedo.",
	],
	"tata": [
		"Todo lo que pisás, respirás y jugás es mío.",
		"Inclinate ante la estancia eterna, peón.",
		"¿De verdad creés que un naipe rompe mis cadenas?",
		"El tiempo me pertenece; tu turno ya está contado.",
		"Tirá tu última carta antes de volver al corral.",
	],
}

# Rumores de la Pulpería de Macumbas según el capítulo actual (conectan toda la historia con El Tata)
const PULPERIA_RUMORS: Array = [
	"Dicen que el viejo del mostrador ya no le cobra al que nombra al Tata.",
	"En el cruce del norte se escucha una guitarra aunque no haya nadie tocando.",
	"El Matrero no le teme al comisario, pero baja la voz cuando sopla viento de la estancia.",
	"Mandinga perdió una partida contra El Tata hace cien años. Todavía busca quién le cobre la vuelta.",
	"Estás a un paso de la Estancia del Cielo Negro. Que San La Muerte te afine el ojo.",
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
			"Ni el viento norte frena mi tropa. ¡TRUCO!",
			"¿Ves mi tropa en el cruce? Ninguna hace ruido... ¡TRUCO!",
			"El camino al Payador se paga con coraje. ¡TRUCO, forastero!",
			"La tropa cruza el río esta noche o no cruza. ¡TRUCO!",
			"Con esta tropa no hay vado que me frene. ¡TRUCO!",
		],
		"retruco": [
			"A los arreos bravos no se los frena con palabras. ¡Quiero RETRUCO!",
			"No me asusta ni la tormenta seca. ¡Quiero RETRUCO!",
			"Ya pasé peores tormentas en campo abierto. ¡Quiero RETRUCO!",
		],
		"envido": [
			"En la huella larga aprendí a contar bien. ¡ENVIDO!",
			"Conté cada cabeza bajo la lluvia. ¡ENVIDO!",
			"No se pierde ni un novillo bajo mi mirada. ¡ENVIDO!",
		],
		"win": [
			"Seguimos la huella, que todavía falta camino.",
			"Te pasó por arriba la hacienda, pibe.",
			"El que va de punta siempre cobra primero.",
		],
		"lose": [
			"Se me espantó la hacienda... qué mano brava.",
			"Me cortaste el rodeo por una cabeza. Bien jugada.",
			"Me ganaste el paso... pero el camino sigue largo.",
		],
		"fold": [
			"Mejor pegá la vuelta antes de que caiga la helada.",
			"Si no te da pa' cruzar, quedate en la orilla.",
		],
		"match_point": [
			"Un tanto más y te quedás vagando en este cruce conmigo.",
			"Ya casi terminamos este arreo, forastero.",
			"Ya se cierra el corral y quedaste afuera, paisano.",
		],
		"vale4": [
			"¡A todo galope por el cruce! ¡VALE CUATRO!",
			"¡Arre, tropa, que esta noche llegamos al corral! ¡VALE CUATRO!",
		],
		"flor": [
			"Tres reses del mismo pelo en mi corral. ¡FLOR!",
			"Tres luceros del mismo rumbo me alumbran el paso. ¡FLOR!",
		],
		"low_win": [
			"Con un ternero flaco también se llega al pueblo.",
			"Hasta el matungo más viejo llega al corral.",
		],
		"mp_danger": [
			"Si me tumbás acá, pasás al Payador... pero no te descuides.",
		],
		"losing_big": [
			"Me dejaste atrás en la polvareda, paisano.",
		],
	},
	"rastreador": {
		"truco": [
			"Ni el monte espeso esconde tu mentira. ¡TRUCO!",
			"Seguí el rastro en tus ojos... ya sé qué carta escondés. ¡TRUCO!",
			"En la oscuridad no se me escapa ni un suspiro. ¡TRUCO!",
			"Ni te molestes en tapar esa carta, ya le vi el filo. ¡TRUCO!",
			"Dejaste olor a miedo en toda la mesa. ¡TRUCO!",
		],
		"retruco": [
			"Pisaste en falso, paisano. ¡Quiero RETRUCO!",
			"Pisaste el lazo justo donde te esperaba. ¡Quiero RETRUCO!",
			"Te vi dudar antes de tocar el mazo. ¡Quiero RETRUCO!",
		],
		"envido": [
			"El viento me trajo tu puntaje. ¡ENVIDO!",
			"La huella del pulgar siempre delata el tanto. ¡ENVIDO!",
			"La brisa me trajo la cuenta exacta. ¡ENVIDO!",
		],
		"win": [
			"Otro paso más cerca de tu final.",
			"Las huellas nunca mienten. Tu cara tampoco.",
			"No hay espesura que te salve de mi ojo.",
		],
		"lose": [
			"Se me perdió el olor entre los pastos... bien jugada.",
			"Me borrate el rastro esta vez... nada mal.",
			"Caminaste en silencio esta vez... buen truco, paisano.",
		],
		"fold": [
			"Dejaste la huella limpia pa' salir corriendo.",
			"Si no sabés leer el monte, mejor volvete.",
		],
		"match_point": [
			"Un paso más y te dejo perdido entre los talas.",
			"Ya te acorralé contra el barranco, forastero.",
			"La caza termina en esta carta, forastero.",
		],
		"vale4": [
			"¡Te tengo rodeado! ¡VALE CUATRO!",
			"¡Se acabó la huella, no tenés salida! ¡VALE CUATRO!",
		],
		"flor": [
			"Tres huellas idénticas en el barro. ¡FLOR!",
			"Tres señales claras en el sendero. ¡FLOR!",
		],
		"low_win": [
			"A veces la pisada más chica engaña al más vivo.",
			"Una rama quebrada alcanza para ganar la caza.",
		],
		"mp_danger": [
			"Te ganaste el derecho a buscar al Matrero... si cerrás esta mano.",
		],
		"losing_big": [
			"Caminás muy limpio esta noche, forastero.",
		],
	},
	"diablo_menor": {
		"truco": [
			"¡Ojo que te quemas los dedos! ¡TRUCO!",
			"¡Je, je! ¿Querés pasar a la cueva? Pagá el peaje... ¡TRUCO!",
			"¡Se quema el mazo, paisano! ¡TRUCO!",
			"¡Se te van a derretir las patas! ¡TRUCO, salame!",
			"¡Agarrá el mate frío porque acá se pudre todo! ¡TRUCO!",
		],
		"retruco": [
			"¡Uy, qué bravucón! ¡Quiero RETRUCO y le pongo pimienta a la brasa!",
			"¡Je, je! ¿Te animás al calor? ¡Quiero RETRUCO!",
			"¡Uh, cómo me divierte verte transpirar! ¡Quiero RETRUCO!",
		],
		"envido": [
			"A que tengo más calor en la mano que vos... ¡ENVIDO!",
			"¡A que me salen brasas más grandes! ¡ENVIDO!",
			"¡Con dos cartas calientes te quemo el tanto! ¡ENVIDO!",
		],
		"win": [
			"¡Mandinga se va a cagar de risa cuando le cuente!",
			"¡Ja! Si no me ganás a mí, Mandinga te come crudo.",
			"¡Te cociné a fuego lento, gil!",
		],
		"lose": [
			"¡Epa! Me pisaste los cuernos, guacho.",
			"¡Ay, me chamuscaste la cola! Tramposo de mierda.",
			"¡Ufa! Me apagaste el chiste de un baldazo.",
		],
		"fold": [
			"¿Ya te rajaste? Ni llegaste a ver el humo bueno.",
			"¡Uh, qué frío te dio! Saliste disparando.",
		],
		"match_point": [
			"¡Un puntito más y te tiro a las brasas de cabeza!",
			"¡Ya preparo el carbón pa' tu bienvenida!",
			"¡Un puntito más y te mandás de cabeza al horno!",
		],
		"vale4": [
			"¡Arde la cueva entera! ¡VALE CUATRO, carajo!",
			"¡Que se pudra la cueva y salten las chispas! ¡VALE CUATRO!",
		],
		"flor": [
			"¡Tres chispas del mismo fogón! ¡FLOR!",
			"¡Tres brasas encendidas en el bolsillo! ¡FLOR, salame!",
		],
		"low_win": [
			"¡Je, je! Te bajé con una brasa chiquita, zonzo.",
			"¡Te quemé la mano con un fósforo gastado!",
		],
		"mp_danger": [
			"Si me ganás, pasás al jefe... ¡y él sí que no perdona!",
		],
		"losing_big": [
			"¡Pará un poco! Me estás apagando las brasas a patadas.",
		],
	},
	"capataz": {
		"truco": [
			"Firmes contra la tranquera, peón. ¡TRUCO!",
			"De acá no pasa nadie sin permiso del Patrón. ¡TRUCO!",
			"Las órdenes del Tata se cumplen con sangre. ¡TRUCO!",
			"En esta tranquera no entran los flojos. ¡TRUCO!",
			"El Patrón no me paga para ser blando. ¡TRUCO!",
		],
		"retruco": [
			"Con ese carácter no durás ni media jornada. ¡Quiero RETRUCO!",
			"¿Me venís a levantar la voz en mi portón? ¡Quiero RETRUCO!",
			"¡Conmigo no se discute la orden! ¡Quiero RETRUCO!",
		],
		"envido": [
			"Mostrá lo que traés en las manos antes de pisar la tranquera. ¡ENVIDO!",
			"Poné los papeles sobre la tabla, peón. ¡ENVIDO!",
			"Mostrame si tenés crédito para cruzar. ¡ENVIDO!",
		],
		"win": [
			"El portón sigue cerrado, forastero.",
			"El Tata no precisa entretenerse con flojos.",
			"Otro que vuelve cabizbajo por la huella.",
		],
		"lose": [
			"¡Carajo! Nadie me había desafiado así en años.",
			"Maldita sea... tenés más agallas que el resto de los peones.",
			"¡Mierda! Se te escapó el respeto de la mano.",
		],
		"fold": [
			"Media vuelta y volvé a la huella, cobarde.",
			"Volvé al potrero cuando te crezcan agallas.",
		],
		"match_point": [
			"Un tanto más y te pongo los grilletes en la tranquera.",
			"Ya cierro el candado, forastero. No pasás.",
			"Firmá la derrota y volvé al corral, peón.",
		],
		"vale4": [
			"¡En nombre de la estancia entera, VALE CUATRO!",
			"¡La estancia entera se defiende con sangre! ¡VALE CUATRO!",
		],
		"flor": [
			"Tres marcas de hierro en mi mano. ¡FLOR!",
			"Tres fierros calientes en mi mano. ¡FLOR!",
		],
		"low_win": [
			"Con una espuela chica también te freno el paso.",
			"Con un rebenque viejo me sobra pa' pararte.",
		],
		"mp_danger": [
			"Si abrís esta tranquera, el Tata te espera... que Dios te ayude.",
		],
		"losing_big": [
			"Tenés el cuero duro... pero todavía estoy de pie.",
		],
	},
	"tata": {
		"truco": [
			"Ante el dueño del cielo no hay truco que te salve. ¡TRUCO!",
			"Ni el cielo ni la tierra se salvan de mi sentencia. ¡TRUCO!",
			"Inclinate ante la mesa, peón. ¡TRUCO en nombre de la estancia eterna!",
			"No hay alambrado que te salve de mi mano. ¡TRUCO!",
			"En esta estancia no se respira sin mi permiso. ¡TRUCO!",
		],
		"retruco": [
			"¿Te creés igual al Patrón? ¡Quiero RETRUCO y te aplasto!",
			"¿Alzaste la voz en mi casa? Quiero RETRUCO y aprendé cuál es tu lugar.",
			"¿Todavía no entendés quién manda? ¡Quiero RETRUCO y te rompo!",
		],
		"envido": [
			"El destino ya escribió mis tantos en oro. ¡ENVIDO!",
			"Las cadenas de oro ya cuentan tus tantos. ¡ENVIDO!",
			"Mis tierras y mis tantos no tienen límite. ¡ENVIDO!",
		],
		"win": [
			"Tu lugar siempre estuvo bajo mis botas.",
			"El patrón siempre cobra al final de la jornada.",
			"El orden siempre se restablece. Volvé a arrodillarte.",
		],
		"lose": [
			"¡Silencio! Ese golpe fue suerte... no volverá a ocurrir.",
			"¡Basta! ¿Cómo te atrevés a tocar mi mesa con esas manos?",
			"Una chispa en la tormenta... no te confundas, todavía sos mi esclavo.",
		],
		"fold": [
			"Retroceder ante tu amo es lo único sensato que hiciste.",
			"Agachá la cabeza y volvé al surco. Así me gusta.",
		],
		"match_point": [
			"Se acaba el motín, peón. Volvés a las cadenas.",
			"Tu libertad muere en esta carta. Mirá cómo se cierra la tranquera.",
			"Se terminó tu rebeldía, peón... bienvenido a tus cadenas.",
		],
		"vale4": [
			"¡Insolente! Sentenciaste tu propio destino. ¡VALE CUATRO!",
			"¡Arrodillate ante el dueño del cielo! ¡VALE CUATRO!",
		],
		"flor": [
			"Tres sellos de oro en la mano del Patrón. ¡FLOR!",
			"Tres estrellas negras brillan en mi mesa. ¡FLOR!",
		],
		"low_win": [
			"Hasta una migaja de mi mesa basta para quebrarte.",
			"Hasta mi carta más humilde pesa más que tu rebeldía.",
		],
		"mp_danger": [
			"Si rompés mis cadenas, serás dueño de la noche... pero no vas a poder.",
		],
		"losing_big": [
			"Las tranqueras crujen... pero mi nombre todavía manda en este cielo.",
		],
	},
	"lechuza": {
		"truco": [
			"Desde arriba se ve mejor tu miedo. ¡TRUCO!",
			"Chist... Desde el alero te vi temblar. ¡TRUCO!",
			"La noche tiene ojos grandes... y yo ya elegí tu carta. ¡TRUCO!",
			"Desde el techo te vi esconder la sonrisa. ¡TRUCO!",
			"Chist... ya te elegí la carta ganadora. ¡TRUCO!",
		],
		"retruco": [
			"¿Querés entrar a la tapera con tan poco? ¡Quiero RETRUCO!",
			"Qué pollito atrevido salió el forastero. ¡Quiero RETRUCO!",
			"Qué valiente resultó el pichón de la noche. ¡Quiero RETRUCO!",
		],
		"envido": [
			"Antes de que la Bruja te mire, cantame los tantos. ¡ENVIDO!",
			"Mis ojos ven en la sombra lo que vos callás. ¡ENVIDO!",
			"Desde la oscuridad cuento mejor que vos. ¡ENVIDO!",
		],
		"win": [
			"La noche siempre mira mejor que el día.",
			"Pobre pichón, ni viste de dónde cayó la sombra.",
			"Cayó la sombra justo sobre tu naipe.",
		],
		"lose": [
			"Me encandilaste los ojos... no te hagas el vivo.",
			"¡Tch! Me raspaste las plumas... pero la tapera todavía está cerrada.",
			"Me tiraste tierra en los ojos... ya me voy a desquitar.",
		],
		"fold": [
			"Volate antes de que despierte la señora del rancho.",
			"Qué rápido escondés el pico cuando oscurece.",
		],
		"match_point": [
			"Un chillido más y ni llegás a golpear la puerta.",
			"Un aleteo más y te saco del camino.",
			"Se apaga el sendero y te quedás en lo oscuro.",
		],
		"vale4": [
			"¡Te arranco las alas si aceptás! ¡VALE CUATRO!",
			"¡Abrí las alas si te animás a volar! ¡VALE CUATRO!",
		],
		"flor": [
			"Tres plumas negras del mismo alero. ¡FLOR!",
			"Tres plumas de luna en mi nido. ¡FLOR!",
		],
		"low_win": [
			"¡Chist! Con un suspiro te robé la baza.",
			"Una pluma liviana alcanza para taparte la boca.",
		],
		"mp_danger": [
			"Si me pasás, la Bruja ya te preparó el mate amargo.",
		],
		"losing_big": [
			"Vuela alto el pajarito... veremos cuánto te dura.",
		],
	},
	"parroquiano": {
		"truco": [
			"¡Mirá que con medio litro encima igual te limpio! ¡TRUCO!",
			"¡Hic! No me mires el vaso que igual te gano. ¡TRUCO!",
			"¿Creés que porque estoy chupado no veo las cartas? ¡TRUCO, carajo!",
			"¡Me tomé la última y estoy filoso! ¡TRUCO!",
			"¡Ya me tomé la del estribo y veo triple, así que agarrate! ¡TRUCO!",
		],
		"retruco": [
			"Servime otra caña que esto se pone lindo: ¡Quiero RETRUCO!",
			"¿A mí me vas a correr con la copa vacía? ¡Quiero RETRUCO!",
			"¡No me sacás la botella ni a palo! ¡Quiero RETRUCO, carajo!",
		],
		"envido": [
			"¡Envido! Por la primera copa y por la última que voy a tomar.",
			"Si gano este envido, me dejás dormir en la mesa. ¡ENVIDO!",
			"¡Envido! Que si gano me tomo hasta el fondo del barril.",
		],
		"win": [
			"¡Otra copita que el forastero paga!",
			"¡Ja! Y eso que veo las cartas dobles, pibe.",
			"¡Viste, pibe! El alcohol me afina el ojo.",
		],
		"lose": [
			"¡Uf! Me mareaste más que el vino patero.",
			"Me cago en la caña... hoy tengo la suerte torcida como alambrado viejo.",
			"¡Pucha! Me hiciste volcar la caña del susto.",
		],
		"fold": [
			"¡Bah! No me hagas gastar el último trago al pedo.",
			"Tanto alboroto pa' tomarte un vaso de agua.",
		],
		"match_point": [
			"Un tantito más y me pagás la vuelta entera, forastero.",
			"¡Que me sirvan otra que ya te limpio el bolsillo!",
			"¡Andá pidiendo el fiado pa' la vuelta que esta es mía!",
		],
		"vale4": [
			"¡Hip! ¡Por la vuelta de la casa, VALE CUATRO!",
			"¡A todo o nada, que mañana no laburo! ¡VALE CUATRO!",
		],
		"flor": [
			"¡Hasta borracho me salió una FLOR de la puta madre!",
			"¡Mirá qué trío de copas me tocó, hermano! ¡FLOR!",
		],
		"low_win": [
			"¡Salud! Con un cuatro roñoso también se brinda.",
			"¡Ja! Con esta basura te hice pagar la ronda entera.",
		],
		"mp_danger": [
			"Si me ganás esta, haceme el favor y no le digas al Pulpero que perdí sobrio.",
		],
		"losing_big": [
			"Che, jugás lindo... pero yo ya ni encuentro mi sombrero.",
		],
	},
	"bruja": {
		"truco": [
			"La luna sangra esta noche sobre la tapera. ¡TRUCO!",
			"El caldero ya hirvió tu suerte. ¡TRUCO!",
			"El humo de la yerba me dijo tu mano... ¡TRUCO bajo la luna!",
			"¿Escuchás la lechuza en el alero? Es tu suerte muriendo. ¡TRUCO!",
			"El humo negro ya rodeó tu silla. ¡TRUCO, criatura!",
		],
		"retruco": [
			"¡Qué dulce es verte caer en mi trampa! ¡Quiero RETRUCO!",
			"¡Ay, pobre criatura! Quiero RETRUCO y te leo el destino en las cenizas.",
			"¿Te creés más vivo que el fuego? ¡Quiero RETRUCO y te leo la suerte!",
		],
		"envido": [
			"Tiré las cartas en la yerba antes de que llegaras. ¡ENVIDO!",
			"Mis cartas ya estaban marcadas antes de que nacieras. ¡ENVIDO!",
			"Tres velas me cantaron tu número antes de sentarte. ¡ENVIDO!",
		],
		"win": [
			"El monte siempre cobra su tributo, criatura.",
			"Las cenizas nunca se equivocan conmigo.",
			"Nunca se engaña a quien mira más allá del fuego.",
		],
		"lose": [
			"Me quemaste los dedos con esa mano... no lo olvido.",
			"Alguien te rezó bien fuerte esta noche... maldita suerte.",
			"¡Maldita estampa! Me torciste el gualicho por un suspiro.",
		],
		"fold": [
			"Andá a esconderte bajo las sábanas de tu madre.",
			"Volvé al pueblo a pedirle agua bendita al cura.",
		],
		"match_point": [
			"Una respiración más y te guardo en un frasco junto a la ventana.",
			"Un último soplo sobre la vela y quedás en la oscuridad.",
			"Tu vela ya no da más... preparate para el frasco.",
		],
		"vale4": [
			"¡Atrevido! Pongo mi sombra y mi tapera... ¡VALE CUATRO!",
			"¡Que se quiebre el espejo y arda el monte! ¡VALE CUATRO!",
		],
		"flor": [
			"Tres yerbas malditas del mismo monte. ¡FLOR!",
			"Tres flores de ceniza me brotaron en el humo. ¡FLOR!",
		],
		"low_win": [
			"Un hilo negro alcanza para atarte toda la noche.",
			"¡Je! Hasta con una hoja seca te ato el destino.",
		],
		"mp_danger": [
			"Si me apagás la vela, vas a necesitar mucho más que suerte allá abajo.",
		],
		"losing_big": [
			"Se me torció el humo... pero todavía queda una maldición en la manga.",
		],
	},
	"mandinga": {
		"truco": [
			"Jugamos por tu sombra y tu último suspiro. ¡TRUCO!",
			"Apostá el alma entera, cobarde. ¡TRUCO!",
			"¡Truco, mortal! El contrato ya está firmado con tu propio sudor.",
			"Huelemos a azufre y a miedo... ¡TRUCO en La Salamanca!",
			"Qué lindo olor a desesperación hay en la cueva. ¡TRUCO!",
		],
		"retruco": [
			"¡Qué divertido cuando creés que podés ganarme! ¡Quiero RETRUCO!",
			"¿Te creés vivo por desafiar al diablo? ¡Quiero RETRUCO y me llevo tu sombra!",
			"¡Adoro cuando el mortal se agranda antes de caer! ¡Quiero RETRUCO!",
		],
		"envido": [
			"Las brasas me susurraron tu número. ¡ENVIDO!",
			"En esta cueva hasta los tantos arden. ¡ENVIDO!",
			"Apostemos tu orgullo contra mis brasas. ¡ENVIDO!",
		],
		"win": [
			"Un poquito más de tu orgullo que me llevo al fuego.",
			"Cada carta mía te cuesta una noche sin dormir.",
			"Qué dulce es cuando un mortal cae por su propia soberbia.",
		],
		"lose": [
			"¡Bah! Qué milagro barato... ya vas a pagar el interés.",
			"¡Maldito humano suertudo! Me sacaste chispa de verdad.",
			"¡Bah! Disfrutá la brasa mientras puedas... el incendio recién empieza.",
		],
		"fold": [
			"¿Ya te arrodillás sin pelear? Qué aburrido sos, mortal.",
			"Corré, corderito, que igual nos encontramos al final del camino.",
		],
		"match_point": [
			"Firmá aquí abajo que ya es hora de cerrar el trato.",
			"Un solo tanto y tu alma pasa a ser parte de mi colección.",
			"El contrato ya está seco, mortal... entregame tu sombra.",
		],
		"vale4": [
			"¡Así me gusta, que arda el infierno! ¡VALE CUATRO!",
			"¡Que suene el bombo en el infierno entero! ¡VALE CUATRO, mortal!",
		],
		"flor": [
			"Tres lenguas de fuego en mi mano. ¡FLOR!",
			"¡Tres llamas negras en la mano del diablo! ¡FLOR!",
		],
		"low_win": [
			"Hasta el hollín del infierno sirve para humillarte.",
			"Hasta con una ceniza te robo el orgullo, mortal.",
		],
		"mp_danger": [
			"Si me ganás, te dejo ir... pero el Tata no tiene mi paciencia.",
		],
		"losing_big": [
			"Te agrandás demasiado para alguien que todavía respira humo.",
		],
	},
	"payador": {
		"truco": [
			"Con el alma en la garganta te tiro la brava. ¡TRUCO!",
			"En esta noche sin luna mi copla vale doble. ¡TRUCO!",
			"Con esta copla te ato y con mi carta te mato: ¡TRUCO junto al fogón!",
			"Suena la prima y la bordona... ¡TRUCO te canto, alma solitaria!",
			"Cuando calla la guitarra, hablan las tres cartas. ¡TRUCO!",
		],
		"retruco": [
			"¿Así contestás a un canto viejo? ¡Quiero RETRUCO!",
			"Afiná el oído que viene la respuesta: ¡Quiero RETRUCO en rima y en hueso!",
			"Con esa rima flojita no me movés ni un pelo. ¡Quiero RETRUCO!",
		],
		"envido": [
			"Tres décimas te debo y dos cartas te clavo. ¡ENVIDO!",
			"Dos cartas del mismo palo, como verso que no erra: ¡ENVIDO bajo las estrellas!",
			"Seis cuerdas tengo afinadas y un tanto que no falla. ¡ENVIDO!",
		],
		"win": [
			"Esta copla la firmo con tu derrota, paisano.",
			"Otro verso que se lleva el viento a mi favor.",
			"Perdiste el compás, forastero; tu silencio me sirve de coro.",
		],
		"lose": [
			"Me ganaste de contrapunto... pero no de corazón.",
			"Cantaste justo cuando no debía... me duele el alma.",
			"Me cortaste una cuerda... pero la noche todavía es mía.",
		],
		"fold": [
			"El que no canta cuando debe, muere callado.",
			"Cuando no da la garganta, mejor callarse y guardar la viola.",
		],
		"match_point": [
			"Termina la milonga y te quedás sin voz en la huella.",
			"Un último acorde y tu nombre se pierde en la huella.",
			"Se apaga el fogón y se cierra tu copla, viajero.",
		],
		"vale4": [
			"¡Que ardan las seis cuerdas y que tiemble el fogón! ¡VALE CUATRO!",
			"¡Que retumbe la noche entera en este cruce! ¡VALE CUATRO!",
		],
		"flor": [
			"Tres rosas negras nacieron en mi guitarra. ¡FLOR!",
			"Tres versos del mismo fuego me brotaron en la mano. ¡FLOR!",
		],
		"low_win": [
			"A veces el silencio pesa más que el ancho de espada.",
			"Hasta con una nota chiquita te cierro la payada.",
		],
		"mp_danger": [
			"A un compás del silencio... mostrame si sabés cerrar una milonga.",
		],
		"losing_big": [
			"Me dejaste sin rima y sin fuego... pero sigo cantando.",
		],
	},
	"matrero": {
		"truco": [
			"¿Querés ver brillo de acero? ¡TRUCO, carajo!",
			"A ver si sos tan guapo como parecés. ¡TRUCO, cagón!",
			"¡Truco, carajo! Y si no te gusta, arreglamos con el facón afuera.",
			"Acá en el monte no hay ley ni patrón... ¡TRUCO y a bancársela!",
			"En este monte mando yo y el que no aguanta se raja. ¡TRUCO, carajo!",
		],
		"retruco": [
			"¡Qué ganas de cobrar que tengo! ¡Quiero RETRUCO!",
			"¿Me quisiste apurar a mí? Quiero RETRUCO, pedazo de atrevido.",
			"¿Te hacés el guapo? Te voy a dejar sin poncho y sin dientes. ¡Quiero RETRUCO!",
		],
		"envido": [
			"A mí no me corrés con caras largas. ¡ENVIDO!",
			"¡Envido! Que entre las sombras del tala siempre ligo bien.",
			"A mí me sobran agallas y cartas. ¡ENVIDO, pelotudo!",
		],
		"win": [
			"Aprendé a respetar al monte, gil de mierda.",
			"Otra muesca en el facón, forastero.",
			"Seguí participando, botón. En el monte se juega en serio.",
		],
		"lose": [
			"¡Me cago en la baraja! Un día te encuentro afuera sin cartas.",
			"¡La puta madre! Te la dejé picando como un pelotudo.",
			"¡Hijo de puta, qué mano me ligaste! No te acostumbrés.",
		],
		"fold": [
			"Corré antes de que te saque el poncho también.",
			"Volvete con la policía, cagón, que esto te queda grande.",
		],
		"match_point": [
			"Ya te tengo en la mira... despedite de tu suerte.",
			"Un punto más y te dejo mirando el cielo desde los pastos.",
			"Rezale a quien quieras, que esta mano te entierro acá mismo.",
		],
		"vale4": [
			"¡Todo o nada, carajo! ¡VALE CUATRO y que ruede la cabeza!",
			"¡Si tenés huevos, firmame este VALE CUATRO ahora mismo!",
		],
		"flor": [
			"¡Mirá qué belleza, pedazo de gil! ¡FLOR en el monte!",
			"¡Comela doblada! ¡Tres del mismo palo en pleno monte, FLOR!",
		],
		"low_win": [
			"¡Ja! Hasta una carta muerta te pone de rodillas.",
			"Te dormiste y te bajé con un palo seco, salame.",
		],
		"mp_danger": [
			"Si me ganás esta, llevate mi poncho... pero antes tenés que matarme.",
		],
		"losing_big": [
			"Me tenés acorralado, hijo de puta... pero no me entrego vivo.",
		],
	},
	"pulpero": {
		"truco": [
			"¡Dejá de dar vueltas como perro pa' echarse! ¡TRUCO!",
			"Poné la plata sobre el roble y dejá de dar vueltas. ¡TRUCO!",
			"¡Truco, paisano! Y si perdés, lavás los vasos hasta el amanecer.",
			"Acá la casa nunca pierde, che... ¡TRUCO en el mostrador!",
			"Ya guardé los vasos y saqué el facón del cajón. ¡TRUCO!",
		],
		"retruco": [
			"¡Mirá qué picante salió el paisano! ¡Quiero RETRUCO!",
			"¡Qué atrevido el forastero! Quiero RETRUCO y te anoto la deuda en la libreta.",
			"Si perdés esta, te pongo a barrer la pulpería toda la semana. ¡Quiero RETRUCO!",
		],
		"envido": [
			"Si perdés este envido, pagás el vino de toda la mesa. ¡ENVIDO!",
			"¡Envido! Por la caña que te serví y el fiado que me debés.",
			"A que tengo más puntos que botellas en mi estante. ¡ENVIDO!",
		],
		"win": [
			"Acá el que reparte y el que cobra soy yo, muchacho.",
			"Anotate otra deuda en el pizarrón, muchacho.",
			"Eso te pasa por mirar la botella en vez de las cartas.",
		],
		"lose": [
			"¡Qué orto tenés! Me rompiste el mostrador con esa carta.",
			"¡Qué mano me metiste! Me dejaste sin vuelto pa' la semana.",
			"¡Maldita sea! Me sacaste hasta el último peso del cajón.",
		],
		"fold": [
			"Mejor seguí tomando mate que al truco no te da.",
			"Arrugaste más rápido que cliente cuando canto la cuenta.",
		],
		"match_point": [
			"Andá buscando las monedas que ya te cobro la última.",
			"Un tantito más y te echo a patadas por la tranquera.",
			"Último trago de la noche, paisano... hoy dormís afuera.",
		],
		"vale4": [
			"¿Querés llevarte el barril entero? ¡VALE CUATRO, carajo!",
			"¡La caja fuerte sobre el mostrador! ¡VALE CUATRO, forastero!",
		],
		"flor": [
			"¡Tres del mismo palo como tres botellas llenas! ¡FLOR en la pulpería!",
			"¡Brindemos por estas tres damas del mismo palo! ¡FLOR en el mostrador!",
		],
		"low_win": [
			"Un cuatro mugriento bien puesto vale oro en este boliche.",
			"¡Ja! Con la porquería más chica igual te cobro la ronda.",
		],
		"mp_danger": [
			"Si me ganás acá, te regalo la llave del mostrador... pero no te la doy fácil.",
		],
		"losing_big": [
			"¡Pucha! Me estás dejando la caja vacía y la garganta seca.",
		],
	},
}

static func pick_for(char_id: String, category: String, fallback_pool: Array) -> String:
	var cdata: Dictionary = EXCLUSIVE_QUOTES.get(char_id, {})
	var excl: Array = cdata.get(category, [])
	if not excl.is_empty() and (randf() < 0.72 or fallback_pool.is_empty()):
		return pick(char_id + "_" + category, excl)
	return pick(category, fallback_pool)
