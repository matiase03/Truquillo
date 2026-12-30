extends RefCounted

# Cerebro táctico de Truco argentino con conteo de mazo restante,
# resolución exacta de 2-de-3 bazas y valor esperado (EV) de Envido/Truco.

const ALL_SUITS := ["espada", "basto", "oro", "copa"]
const ALL_NUMS := [1, 2, 3, 4, 5, 6, 7, 10, 11, 12]

static func _card_key(c: Dictionary) -> String:
	return "%d_%s" % [int(c["n"]), str(c["s"])]

static func build_unseen_deck(known_cards: Array) -> Array:
	var seen := {}
	for c in known_cards:
		seen[_card_key(c)] = true
	var out: Array = []
	for s in ALL_SUITS:
		for n in ALL_NUMS:
			var d := {"n": n, "s": s}
			if not seen.has(_card_key(d)):
				out.append(d)
	return out

static func card_percentile(card: Dictionary, unseen: Array, rules: Node) -> float:
	if unseen.is_empty():
		return 0.5
	var pw: int = rules.truco_power(card)
	var beat: int = 0
	var tie: int = 0
	for u in unseen:
		var upw: int = rules.truco_power(u)
		if pw > upw:
			beat += 1
		elif pw == upw:
			tie += 1
	return (float(beat) + float(tie) * 0.5) / float(unseen.size())

static func envido_win_prob(my_envido: int, my_hand: Array, unseen: Array, i_am_mano: bool, rules: Node, trials: int = 120, min_opp_envido: int = 0) -> float:
	if unseen.size() < 3:
		return 0.5
	var wins: float = 0.0
	var counted: int = 0
	var n: int = unseen.size()
	var max_iters: int = trials * 6
	var it: int = 0
	while counted < trials and it < max_iters:
		it += 1
		var a: int = randi() % n
		var b: int = randi() % (n - 1)
		if b >= a:
			b += 1
		var c: int = randi() % (n - 2)
		var lo: int = mini(a, b)
		var hi: int = maxi(a, b)
		if c >= lo:
			c += 1
		if c >= hi:
			c += 1
		var opp: Array = [unseen[a], unseen[b], unseen[c]]
		var oe: int = rules.calc_envido(opp)
		# Filtro de rango real: si el rival cantó envido/real/falta, no suele tener basura
		if min_opp_envido > 0 and oe < min_opp_envido:
			continue
		counted += 1
		if my_envido > oe:
			wins += 1.0
		elif my_envido == oe and i_am_mano:
			wins += 1.0
	if counted == 0:
		return envido_win_prob(my_envido, my_hand, unseen, i_am_mano, rules, trials, 0)
	return wins / float(counted)

static func pick_card(r_hand: Array, p_played: Array, r_played: Array, baza_results: Array, cards_seen: Array, rv: Dictionary, rules: Node) -> int:
	if r_hand.size() <= 1:
		return 0

	var style: String = str(rv.get("style", "conservador"))
	var agg: float = float(rv.get("agg", 0.45))
	var known: Array = cards_seen.duplicate()
	for c in r_hand:
		known.append(c)
	var unseen: Array = build_unseen_deck(known)

	var sorted_idx: Array = []
	for i in range(r_hand.size()):
		sorted_idx.append(i)
	sorted_idx.sort_custom(func(a, b):
		return rules.truco_power(r_hand[a]) < rules.truco_power(r_hand[b])
	)
	var weakest: int = int(sorted_idx[0])
	var strongest: int = int(sorted_idx[sorted_idx.size() - 1])
	var middle: int = int(sorted_idx[sorted_idx.size() / 2])

	var responding: bool = p_played.size() > r_played.size()
	if responding:
		var target_pw: int = rules.truco_power(p_played.back())
		var best_win_idx: int = -1
		var best_win_pw: int = 999
		var best_tie_idx: int = -1
		for i in range(r_hand.size()):
			var pw: int = rules.truco_power(r_hand[i])
			if pw > target_pw and pw < best_win_pw:
				best_win_pw = pw
				best_win_idx = i
			elif pw == target_pw and best_tie_idx == -1:
				best_tie_idx = i

		# Caso 1: Primera baza empatada -> ganar esta segunda gana la mano
		if baza_results.size() == 1 and str(baza_results[0]) == "tie":
			return best_win_idx if best_win_idx != -1 else weakest

		# Caso 2: Ya gané la primera -> empatar la segunda me da la mano al instante!
		if baza_results.size() == 1 and str(baza_results[0]) == "rival":
			if best_tie_idx != -1:
				return best_tie_idx
			if best_win_idx != -1:
				return best_win_idx
			return weakest

		# Caso 3: Perdí la primera -> obligado a ganar o empatar para seguir vivo
		if baza_results.size() == 1 and str(baza_results[0]) == "player":
			if best_win_idx != -1:
				return best_win_idx
			if best_tie_idx != -1:
				return best_tie_idx
			return weakest

		# Caso 4: Primera baza respondiendo
		if best_win_idx != -1:
			# Si la carta ganadora más baja es un 1E/1B y el jugador tiró algo muy bajo (<4),
			# a veces conviene no regalar la "segunda" con el ancho: evaluar empate o descarte
			var win_pw: int = rules.truco_power(r_hand[best_win_idx])
			if win_pw >= 13 and target_pw <= 4 and best_tie_idx != -1:
				return best_tie_idx
			if win_pw >= 13 and target_pw <= 3 and style == "calculador" and r_hand.size() == 3:
				# Si mi otra carta fuerte es >= 10, puedo "matar bajo" guardando el ancho
				if rules.truco_power(r_hand[middle]) >= 10:
					return weakest
			return best_win_idx
		if best_tie_idx != -1:
			return best_tie_idx
		return weakest

	# Saliendo (leading)
	if r_played.size() == 0:
		# Si tengo mano con 2 cartas muy fuertes (ej. 1E/1B/7E/7O/3), juego la segunda más fuerte para "asegurar primera"
		if r_hand.size() == 3:
			var p_top: float = card_percentile(r_hand[strongest], unseen, rules)
			var p_mid: float = card_percentile(r_hand[middle], unseen, rules)
			if p_mid >= 0.72:
				return middle
			if p_top >= 0.90 and randf() < agg * 0.45:
				return strongest
			# En primera mano, el calculador y el conservador cuidan la mejor carta
			if style == "calculador" or style == "conservador":
				return middle if p_mid >= 0.45 else weakest
			# El matrero puede salir fuerte para presionar
			if style == "matrero" and randf() < 0.55:
				return strongest
			return middle
		return middle

	# Segunda baza saliendo:
	if baza_results.size() == 1:
		var prev: String = str(baza_results[0])
		if prev == "tie":
			return strongest
		if prev == "rival":
			# Gané primera: si mi carta baja es decente (>=6), guardo la fuerte para tercera
			if rules.truco_power(r_hand[weakest]) >= 7 and style != "matrero":
				return weakest
			return strongest
		if prev == "player":
			# Perdí primera: obligado a meter presión con la más fuerte
			return strongest

	return strongest

static func eval_truco_strength(r_hand: Array, baza_results: Array, cards_seen: Array, rules: Node, p_played: Array = [], r_played: Array = [], mano_is_player: bool = true) -> float:
	var rival_on_table: bool = r_played.size() > p_played.size()
	if r_hand.is_empty() and not rival_on_table:
		return 0.0
	var known: Array = cards_seen.duplicate()
	for c in r_hand:
		known.append(c)
	for c in r_played:
		known.append(c)
	for c in p_played:
		known.append(c)
	var unseen: Array = build_unseen_deck(known)

	var active_cards: Array = r_hand.duplicate()
	if rival_on_table:
		active_cards.append(r_played.back())

	var sum_p: float = 0.0
	var best_p: float = 0.0
	for c in active_cards:
		var cp: float = card_percentile(c, unseen, rules)
		sum_p += cp
		best_p = maxf(best_p, cp)
	var avg_p: float = sum_p / float(active_cards.size())

	# Si el rival ya tiró carta en esta baza, ponderar esa carta en mesa
	if rival_on_table:
		var table_p: float = card_percentile(r_played.back(), unseen, rules)
		if baza_results.size() == 2:
			# Tercera baza: la carta en mesa lo define todo
			avg_p = table_p
			if str(baza_results[0]) == "tie" and not mano_is_player:
				avg_p += 0.06
		else:
			avg_p = avg_p * 0.45 + table_p * 0.55

	# Bonus / penalización por bazas previas y condición de mano
	if baza_results.size() >= 1 and str(baza_results[0]) == "rival":
		avg_p += 0.16
	elif baza_results.size() >= 1 and str(baza_results[0]) == "player":
		avg_p -= 0.14
	elif baza_results.size() >= 1 and str(baza_results[0]) == "tie":
		# En parda, la carta más alta (en mano o en mesa) importa más que el promedio
		avg_p = best_p + (0.04 if not mano_is_player else 0.0)
	elif not mano_is_player and baza_results.is_empty():
		avg_p += 0.03

	return clampf(avg_p, 0.0, 1.0)

static func is_guaranteed_win(r_hand: Array, p_played: Array, r_played: Array, baza_results: Array, cards_seen: Array, mano_is_player: bool, rules: Node) -> bool:
	# Detecta si la IA YA tiene la mano ganada matemáticamente (¡nunca debe decir NO QUIERO!)
	var known: Array = cards_seen.duplicate()
	for c in r_hand:
		known.append(c)
	var unseen: Array = build_unseen_deck(known)
	var max_opp_pw: int = 0
	for u in unseen:
		max_opp_pw = maxi(max_opp_pw, rules.truco_power(u))

	# Caso A: rival ya jugó carta en la baza actual y el jugador todavía no respondió
	if r_played.size() > p_played.size():
		var my_pw: int = rules.truco_power(r_played.back())
		# Si primera empató -> ganar o empatar esta baza cuando el rival no puede superar mi carta
		if baza_results.size() == 1 and str(baza_results[0]) == "tie":
			if my_pw > max_opp_pw:
				return true
		# Si el rival ya ganó primera -> basta empatar o que el jugador no pueda superar mi carta
		if baza_results.size() == 1 and str(baza_results[0]) == "rival":
			if my_pw >= max_opp_pw:
				return true
		# En tercera baza: si nadie puede superar mi carta (o empatar si gané primera / soy mano)
		if baza_results.size() == 2:
			if my_pw > max_opp_pw:
				return true
			if my_pw == max_opp_pw and (str(baza_results[0]) == "rival" or (str(baza_results[0]) == "tie" and not mano_is_player)):
				return true

	# Caso B: ambos jugaron igual cantidad y la IA aún tiene en mano una carta imbatible
	var best_hand_pw: int = 0
	for c in r_hand:
		best_hand_pw = maxi(best_hand_pw, rules.truco_power(c))
	if baza_results.size() == 1 and str(baza_results[0]) == "rival" and best_hand_pw >= max_opp_pw:
		return true
	if baza_results.size() == 1 and str(baza_results[0]) == "tie" and best_hand_pw > max_opp_pw:
		return true
	if baza_results.size() == 2 and best_hand_pw > max_opp_pw:
		return true
	# También si es el 1 de Espada (14) en cualquier baza definitoria
	if best_hand_pw == 14 and baza_results.size() >= 1:
		if str(baza_results[0]) == "rival" or str(baza_results[0]) == "tie" or baza_results.size() == 2:
			return true
	return false


# Motor EV + Monte Carlo (240 manos simuladas) para decisiones óptimas de Envido / Real / Falta
static func envido_ev_decision(
	re: int,
	r_hand: Array,
	unseen: Array,
	i_am_mano: bool,
	can_envido: bool,
	can_real: bool,
	can_falta: bool,
	envido_accept: int,
	envido_reject: int,
	falta_cost: int,
	r_need: int,
	p_need: int,
	style: String,
	bluff: float,
	susp: float,
	p_fold_rate: float,
	rules: Node
) -> String:
	# Regla dura de Truco real: sin tanto (< 20, o sea 0-7) NO se paga jamás un envido,
	# salvo que rechazar pierda el partido de inmediato (p_need <= envido_reject).
	if re < 20 and p_need > maxi(1, envido_reject):
		return "FOLD"

	# Estimar rango mínimo del rival según cuánto apostó (nadie suele cantar Real con 7)
	var min_opp: int = 0
	if envido_accept >= 6 or envido_reject >= 4:
		min_opp = 26
	elif envido_accept >= 4 or envido_reject >= 2:
		min_opp = 23
	elif envido_accept >= 2:
		min_opp = 18

	var win_p: float = envido_win_prob(re, r_hand, unseen, i_am_mano, rules, 240, min_opp)
	# Solo la sospecha de bluff influye si tenemos una mano jugable (>= 23)
	var susp_bonus: float = (susp * 0.10) if re >= 23 else 0.0
	var adj_p: float = clampf(win_p + susp_bonus, 0.01, 0.98)

	# Regla práctica realista: con 20-23 solo pagar si somos mano y cuesta barato (<=2)
	if re < 24 and envido_accept >= 3 and p_need > maxi(1, envido_reject):
		return "FOLD"

	var ev_fold: float = -float(maxi(1, envido_reject))
	var ev_call: float = adj_p * float(envido_accept) - (1.0 - adj_p) * float(envido_accept)

	# Jugada maestra: si Falta cuesta menos que el envido actual y me falta poco, presionar
	if can_falta and falta_cost < envido_accept and r_need <= 2 and re >= 25:
		return "FALTA"

	var fe: float = clampf(0.18 + p_fold_rate * 0.35, 0.12, 0.52)

	var best_action: String = "CALL" if ev_call >= ev_fold else "FOLD"
	var best_ev: float = maxf(ev_call, ev_fold)

	# Evaluar subir a ENVIDO (+2)
	if can_envido and p_need > envido_accept + 2:
		var new_acc: float = float(envido_accept + 2)
		var win_on_call: float = adj_p * 0.85
		var ev_raise: float = fe * float(maxi(1, envido_accept)) + (1.0 - fe) * (win_on_call * new_acc - (1.0 - win_on_call) * new_acc)
		if style == "envidero":
			ev_raise += 0.30
		elif style == "conservador":
			ev_raise -= 0.25
		if re >= 27 and ev_raise > best_ev:
			best_ev = ev_raise
			best_action = "ENVIDO"

	# Evaluar subir a REAL ENVIDO (+3)
	if can_real and p_need > envido_accept + 3:
		var r_acc: float = float(envido_accept + 3)
		var r_win: float = adj_p * 0.80
		var r_fe: float = clampf(fe + 0.10, 0.18, 0.60)
		var ev_real: float = r_fe * float(maxi(1, envido_accept)) + (1.0 - r_fe) * (r_win * r_acc - (1.0 - r_win) * r_acc)
		if style == "envidero":
			ev_real += 0.40
		elif style == "calculador" and re < 29:
			ev_real -= 0.40
		if re >= 28 and ev_real > best_ev:
			best_ev = ev_real
			best_action = "REAL"

	# Evaluar FALTA ENVIDO con tanto altísimo (31-33) o desesperación matemática
	if can_falta:
		var f_acc: float = float(falta_cost)
		var f_fe: float = clampf(fe + 0.22, 0.25, 0.72)
		var ev_falta: float = f_fe * float(maxi(1, envido_accept)) + (1.0 - f_fe) * (adj_p * f_acc - (1.0 - adj_p) * f_acc)
		if (re >= 31 or (p_need <= 3 and r_need >= 8 and re >= 28)) and ev_falta > best_ev:
			best_ev = ev_falta
			best_action = "FALTA"

	# Solo pagar "picante" si realmente hay chance razonable (re >= 24 y adj_p >= 0.42)
	if best_action == "FOLD" and re >= 24 and adj_p >= 0.42 and (ev_call > ev_fold - 0.50) and randf() < bluff * 0.30:
		best_action = "CALL"

	return best_action
