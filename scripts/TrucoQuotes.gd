extends RefCounted

# Versos gauchescos, cantos clásicos de Truco y dichos camperos por situación y rival.
# Usa bolsas sin repetición para que nunca te repita la misma frase seguida.

const TRUCOS: Array = [
	"Ya que el pintor pintó la luna con pincel de soledad, ¡te canto TRUCO, paisano, a ver si aguantás la verdad!",
	"Si el perro ladra en el monte y la lechuza chistó, ¡TRUCO te grito en la cara, pa' ver quién se acobardó!",
	"Con la cruz de mi facón grabada en este mostrador, ¡te canto TRUCO, forastero, sin miedo ni temor!",
	"En la pampa del olvido no se llora ni se pide perdón... ¡TRUCO, carajo, y mostrame qué tenés en el corazón!",
	"Dijo el zorro al peludo cuando le vio la cueva chica: ¡TRUCO le canto al valiente que con poco se achica!",
	"Por las sombras del sendero y el brillo del facón, ¡aquí le planto un TRUCO pa' probarle el corazón!",
]

const RETRUCOS: Array = [
	"¡Ah, qué lindo se puso el baile! ¡RETRUCO, y suba la apuesta!",
	"Con la suerte de mi lado y el cuero bien curtido... ¡RETRUCO, paisano, que no me he rendido!",
	"Me gusta cuando me apuran, que así se templa el acero... ¡RETRUCO, y agarre viaje si no tiene miedo!",
	"Tanto ruido pa' tan pocas nueces... ¡Quiero RETRUCO y a cobrar!",
]

const VALE4: Array = [
	"¡Todo o nada en esta noche! ¡VALE CUATRO, que el cielo decida!",
	"Ya quemamos los pastos, no queda marcha atrás... ¡VALE CUATRO, forastero!",
	"Si se anima al abismo, ponga el alma en la mesa... ¡VALE CUATRO!",
]

const ENVIDOS: Array = [
	"Un pintor pintó una flor con lágrimas de rocío, ¡con el tanto que yo traigo le canto ENVIDO al desafío!",
	"En el pago donde canto no hay guapo que me gane... ¡ENVIDO le tiro al pecho aunque la noche se me apague!",
	"Por los ojos de la luna que alumbran este corral, ¡ENVIDO, paisano, que el punto es mío al final!",
	"Tome mate bien amargo pa' aguantar el sacudón... ¡ENVIDO le canto fuerte con toda mi devoción!",
]

const FLORES: Array = [
	"Del jardín de las ánimas una flor me brotó... ¡FLOR, paisano, que la suerte me sonrió!",
	"Por el campo solitario tres del mismo palo hallé... ¡FLOR le canto en la cara, a ver si aguanta de pie!",
	"¡Tres pétalos de sombra y un corazón de acero! ¡FLOR en el ojal!",
]

const WIN_BAZA: Array = [
	"¡Tome pa' que aprenda!",
	"¡A llorar al campito, paisano!",
	"Así se juega en el pago, che.",
	"Esa carta tenía filo.",
	"¡Se le apagó el candil!",
]

const LOSE_BAZA: Array = [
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
