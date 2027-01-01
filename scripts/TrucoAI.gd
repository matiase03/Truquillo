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


# ==============================================================================
# CEREBRO CFR+ (1.000.000 iteraciones) + MEMORIA ADAPTATIVA LOCAL (user://)
# ==============================================================================
const CFR_PATH := "res://assets/ai/truco_cfr.json"
const PROFILE_PATH := "user://perfil_jugador.json"

static var _cfr_loaded: bool = false
static var _cfr: Dictionary = {}
static var _profile_loaded: bool = false
static var _profile: Dictionary = {}

static func _ensure_cfr_loaded() -> void:
	if _cfr_loaded:
		return
	_cfr_loaded = true
	if not FileAccess.file_exists(CFR_PATH):
		return
	var f := FileAccess.open(CFR_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) == TYPE_DICTIONARY:
		_cfr = parsed

static func _default_profile() -> Dictionary:
	return {
		"hands_played": 0,
		"envido_calls": 0,
		"envido_bluffs": 0,
		"truco_calls": 0,
		"truco_folds_baza1": 0,
		"avg_envido_called": 26.0,
		"recent_events": [],
	}

static func _ensure_profile_loaded() -> void:
	if _profile_loaded:
		return
	_profile_loaded = true
	_profile = _default_profile()
	if not FileAccess.file_exists(PROFILE_PATH):
		return
	var f := FileAccess.open(PROFILE_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) == TYPE_DICTIONARY:
		for k in _profile.keys():
			if parsed.has(k):
				_profile[k] = parsed[k]

static func save_profile() -> void:
	_ensure_profile_loaded()
	var f := FileAccess.open(PROFILE_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(_profile))
	f.close()

static func get_profile() -> Dictionary:
	_ensure_profile_loaded()
	return _profile

static func record_player_event(kind: String, value: float = 0.0) -> void:
	_ensure_profile_loaded()
	match kind:
		"hand":
			_profile["hands_played"] = int(_profile.get("hands_played", 0)) + 1
		"envido_call":
			_profile["envido_calls"] = int(_profile.get("envido_calls", 0)) + 1
			if value > 0.0:
				var old_avg: float = float(_profile.get("avg_envido_called", 26.0))
				_profile["avg_envido_called"] = old_avg * 0.80 + value * 0.20
				if value < 23.0:
					_profile["envido_bluffs"] = int(_profile.get("envido_bluffs", 0)) + 1
		"truco_call":
			_profile["truco_calls"] = int(_profile.get("truco_calls", 0)) + 1
		"truco_fold_baza1":
			_profile["truco_folds_baza1"] = int(_profile.get("truco_folds_baza1", 0)) + 1
	var evs: Array = _profile.get("recent_events", [])
	evs.append({"k": kind, "v": value})
	if evs.size() > 25:
		evs = evs.slice(evs.size() - 25)
	_profile["recent_events"] = evs
	save_profile()

static func player_bluff_ratio() -> float:
	_ensure_profile_loaded()
	var calls: float = maxf(1.0, float(_profile.get("envido_calls", 0)))
	return clampf(float(_profile.get("envido_bluffs", 0)) / calls, 0.0, 1.0)

static func player_fold_baza1_ratio() -> float:
	_ensure_profile_loaded()
	var hands: float = maxf(1.0, float(_profile.get("hands_played", 0)))
	return clampf(float(_profile.get("truco_folds_baza1", 0)) / hands, 0.0, 1.0)

static func _envido_bucket(e: int) -> String:
	if e <= 7:
		return "0_7"
	if e <= 22:
		return "20_22"
	if e <= 25:
		return "23_25"
	if e <= 27:
		return "26_27"
	if e <= 29:
		return "28_29"
	if e <= 31:
		return "30_31"
	return "32_33"

static func _hand_strength_bucket(hand: Array, rules: Node) -> String:
	if hand.is_empty():
		return "S0_baja"
	var pws: Array = []
	for c in hand:
		pws.append(float(rules.truco_power(c)))
	pws.sort()
	pws.reverse()
	var score: float = float(pws[0]) * 0.55
	if pws.size() > 1:
		score += float(pws[1]) * 0.30
	if pws.size() > 2:
		score += float(pws[2]) * 0.15
	if score < 5.0:
		return "S0_baja"
	if score < 7.5:
		return "S1_media"
	if score < 9.5:
		return "S2_buena"
	if score < 11.5:
		return "S3_alta"
	return "S4_monstruo"

static func _sample_probs(probs: Array, actions: Array) -> String:
	if probs.is_empty() or actions.is_empty():
		return ""
	var r: float = randf()
	var acc: float = 0.0
	for i in range(mini(probs.size(), actions.size())):
		acc += float(probs[i])
		if r <= acc:
			return str(actions[i])
	return str(actions.back())

static func cfr_envido_response(re: int, i_am_mano: bool, bet_level: int, can_envido: bool, can_real: bool, can_falta: bool, p_need: int, reject_pts: int) -> String:
	# Regla dura absoluta: nunca pagar con <20 salvo que rechazar pierda el partido
	if re < 20 and p_need > maxi(1, reject_pts):
		return "FOLD"
	_ensure_cfr_loaded()
	var tbl: Dictionary = _cfr.get("envido_resp", {})
	if tbl.is_empty():
		return ""
	var role: String = "M" if i_am_mano else "P"
	var lvl_key: String = "L1" if bet_level <= 1 else "L2"
	var key: String = "%s|%s|%s" % [_envido_bucket(re), role, lvl_key]
	if not tbl.has(key):
		return ""
	var raw_p: Array = tbl[key]
	var acts: Array = ["FOLD", "CALL", "ENVIDO", "REAL", "FALTA"]
	var probs: Array = [0.0, 0.0, 0.0, 0.0, 0.0]
	for i in range(mini(5, raw_p.size())):
		probs[i] = float(raw_p[i])
	var bluff_r: float = player_bluff_ratio()
	if re >= 23 and bluff_r >= 0.35:
		probs[1] += bluff_r * 0.25
		probs[0] = maxf(0.0, probs[0] - bluff_r * 0.20)
	if not can_envido:
		probs[2] = 0.0
	if not can_real:
		probs[3] = 0.0
	if not can_falta:
		probs[4] = 0.0
	var s: float = 0.0
	for v in probs:
		s += float(v)
	if s <= 0.001:
		return "FOLD" if re < 24 else "CALL"
	for i in range(probs.size()):
		probs[i] = float(probs[i]) / s
	return _sample_probs(probs, acts)

static func cfr_truco_response(r_hand: Array, i_am_mano: bool, want_level: int, rules: Node) -> String:
	_ensure_cfr_loaded()
	var key_tbl: String = "truco_resp" if want_level <= 1 else "truco_vs_raise"
	var tbl: Dictionary = _cfr.get(key_tbl, {})
	if tbl.is_empty():
		return ""
	var role: String = "M" if i_am_mano else "P"
	var lvl_tag: String = "L1" if want_level <= 1 else "VR2"
	var key: String = "%s|%s|%s" % [_hand_strength_bucket(r_hand, rules), role, lvl_tag]
	if not tbl.has(key):
		return ""
	var acts: Array = ["FOLD", "CALL", "RAISE"] if want_level <= 1 else ["FOLD", "CALL", "VALE4"]
	return _sample_probs(tbl[key], acts)

static func pick_reactive_phrase(event_kind: String) -> Dictionary:
	_ensure_profile_loaded()
	var hands: int = int(_profile.get("hands_played", 0))
	var pools: Dictionary = {
		"bluff_caught": [
			"¡Otra vez me venís mintiendo el envido! Ya te saqué la ficha.",
			"¿Ya me vas a cantar envido sin nada otra vez? No te la creo más.",
			"Mirá el tanto que traías... dejá de vender humo.",
			"Te conozco de memoria ya, cantás envido con aire.",
		],
		"fold_baza1": [
			"¿Otra vez al mazo en primera? Dale, jugá.",
			"Ni bien arranca la mano y ya te tirás para atrás.",
			"Mucho miedo en primera, ¿no? Te corrí sin mostrar nada.",
			"Si te vas en primera siempre, la mesa es mía.",
		],
		"envido_lost_high": [
			"Qué culo tenés hoy hermano, no te puedo creer.",
			"¿Justo ahora ligás treinta y pico? Andá...",
			"Con esas cartas cualquiera se agranda.",
			"Bien ligada esa, no te me confíes.",
		],
		"envido_win_big": [
			"Con ese tanto me ibas a querer apurar... ja.",
			"¿A mí me venís a correr con eso? Tomá.",
			"Te lo canté por algo, dormiste.",
			"A casa el tanto, aprendé.",
		],
		"hizo_saltar": [
			"¡Te hice saltar! A llorar al campito.",
			"¿Viste cómo aflojaste? Te corrí con pura presencia.",
			"¡Saltaste solo! Qué fácil te tengo.",
			"Al mazo calladito, así me gusta.",
		],
		"lo_hice_saltar": [
			"Uff... me hiciste saltar esta vez.",
			"Me corriste justo, te la dejo pasar.",
			"Aflojé porque no tenía nada, no te agrandes.",
			"Bueno, bien jugada... me sacaste de la mano.",
		],
	}
	if event_kind == "bluff_caught" and int(_profile.get("envido_bluffs", 0)) < 2:
		return {}
	if event_kind == "fold_baza1" and (player_fold_baza1_ratio() < 0.30 or hands < 2):
		return {}
	if not pools.has(event_kind):
		return {}
	var opts: Array = pools[event_kind]
	var key_map: Dictionary = {
		"bluff_caught": "react_bluff",
		"fold_baza1": "react_mazo",
		"envido_lost_high": "react_envido_alto",
		"envido_win_big": "react_ya_sabia",
		"hizo_saltar": "react_hizo_saltar",
		"lo_hice_saltar": "react_lo_hice_saltar",
	}
	return {"key": str(key_map.get(event_kind, "react_bluff")), "text": str(opts[randi() % opts.size()])}

# === IA POR EQUIPOS (2v2 · 3v3 REDONDO · 3v3 PUNTA Y HACHA) — CFR+ 1M ===
const TEAM_CFR_PATH: String = "res://assets/ai/truco_cfr_equipos.json"
static var _team_cfr: Dictionary = {}
static var _team_cfr_loaded: bool = false

static func _ensure_team_cfr_loaded() -> void:
	if _team_cfr_loaded:
		return
	_team_cfr_loaded = true
	if FileAccess.file_exists(TEAM_CFR_PATH):
		var txt: String = FileAccess.get_file_as_string(TEAM_CFR_PATH)
		var parsed = JSON.parse_string(txt)
		if typeof(parsed) == TYPE_DICTIONARY:
			_team_cfr = parsed

static func _best_pw_bucket(best_pw: int) -> String:
	if best_pw <= 5:
		return "BASURA"
	if best_pw <= 9:
		return "MEDIA"
	if best_pw <= 11:
		return "BUENA"
	return "MONSTRUO"

static func cfr_team_envido_open(mode: String, is_pie: bool, my_env: int, ally_hint: String) -> String:
	_ensure_team_cfr_loaded()
	var tbl: Dictionary = _team_cfr.get("envido_open", {})
	if tbl.is_empty():
		return ""
	var role: String = "DUEL" if mode == "3v3_PICAPICA" else ("PIE" if is_pie else "NO_PIE")
	var hint: String = "SOLO" if mode == "3v3_PICAPICA" else ally_hint
	var key: String = "%s|%s|%s|%s" % [mode, role, _envido_bucket(my_env), hint]
	if not tbl.has(key):
		return ""
	return _sample_probs(tbl[key], ["PASS", "ENVIDO", "REAL"])

static func cfr_team_envido_resp(mode: String, is_pie: bool, my_env: int, ally_hint: String, bet_level: int) -> String:
	# Guardia de cordura: en v2.0 envido_resp sobre-sube con mano floja; nunca aceptar/subir < 24 sin respaldo
	if my_env < 24 and ally_hint != "ALTO":
		return "FOLD"
	if my_env >= 31:
		return "RAISE"
	_ensure_team_cfr_loaded()
	var tbl: Dictionary = _team_cfr.get("envido_resp", {})
	if tbl.is_empty():
		return "CALL" if my_env >= 26 else "FOLD"
	var role: String = "DUEL" if mode == "3v3_PICAPICA" else ("PIE" if is_pie else "NO_PIE")
	var hint: String = "SOLO" if mode == "3v3_PICAPICA" else ally_hint
	var lvl: String = "L1" if bet_level <= 1 else "L2"
	var key: String = "%s|%s|%s|%s|%s" % [mode, role, _envido_bucket(my_env), hint, lvl]
	if not tbl.has(key):
		return "CALL" if my_env >= 26 else "FOLD"
	var raw_p: Array = tbl[key]
	var act: String = _sample_probs(raw_p, ["FOLD", "CALL", "RAISE"])
	# Proteger al bot de subir envido con 24-26 flojo
	if act == "RAISE" and my_env < 28 and ally_hint != "ALTO":
		return "CALL" if my_env >= 26 else "FOLD"
	return act

static func cfr_team_truco_open(mode: String, role: String, baza_idx: int, my_hand: Array, ally_state: String, team_bazas: String, rules: Node) -> String:
	_ensure_team_cfr_loaded()
	var tbl: Dictionary = _team_cfr.get("truco_open", {})
	if tbl.is_empty():
		return ""
	var b_tag: String = "B%d" % clampi(baza_idx, 0, 2)
	var r_tag: String = "DUEL" if mode == "3v3_PICAPICA" else role
	var a_tag: String = "SOLO_DUEL" if mode == "3v3_PICAPICA" else ally_state
	var key: String = "%s|%s|%s|%s|%s|%s" % [mode, r_tag, b_tag, _hand_strength_bucket(my_hand, rules), a_tag, team_bazas]
	if not tbl.has(key):
		return ""
	return _sample_probs(tbl[key], ["CHECK", "TRUCO", "MAZO_SOLO"])

static func cfr_team_truco_resp(mode: String, my_hand: Array, ally_state: String, baza_idx: int, want_level: int, rules: Node) -> String:
	_ensure_team_cfr_loaded()
	var tbl: Dictionary = _team_cfr.get("truco_resp", {})
	if tbl.is_empty():
		return ""
	var b_tag: String = "B%d" % clampi(baza_idx, 0, 2)
	var a_tag: String = "SOLO_DUEL" if mode == "3v3_PICAPICA" else ally_state
	var lvl: String = "L%d" % clampi(want_level, 1, 3)
	var key: String = "%s|%s|%s|%s|%s" % [mode, _hand_strength_bucket(my_hand, rules), a_tag, b_tag, lvl]
	if not tbl.has(key):
		return ""
	return _sample_probs(tbl[key], ["FOLD", "CALL", "RAISE"])

static func cfr_team_mazo_solo(mode: String, my_best_pw: int, rival_high: bool, ally_active_cnt: int, ally_winning: bool, hide_val: bool) -> bool:
	if mode == "3v3_PICAPICA" or ally_active_cnt <= 0:
		return false
	_ensure_team_cfr_loaded()
	var tbl: Dictionary = _team_cfr.get("mazo_solo", {})
	if tbl.is_empty():
		return false
	var aa: int = mini(ally_active_cnt, 2)
	var key: String = "%s|%s|R%d|AA%d|AW%d|H%d" % [mode, _best_pw_bucket(my_best_pw), 1 if rival_high else 0, aa, 1 if ally_winning else 0, 1 if hide_val else 0]
	if not tbl.has(key):
		return false
	return _sample_probs(tbl[key], ["STAY", "MAZO_SOLO"]) == "MAZO_SOLO"

static func cfr_team_play(mode: String, baza_idx: int, my_best_pw: int, ally_winning: bool, rival_high: bool) -> String:
	_ensure_team_cfr_loaded()
	var tbl: Dictionary = _team_cfr.get("play", {})
	if tbl.is_empty():
		return ""
	var b_tag: String = "B%d" % clampi(baza_idx, 0, 2)
	var aw: int = 0 if mode == "3v3_PICAPICA" else (1 if ally_winning else 0)
	var key: String = "%s|%s|%s|AW%d|R%d" % [mode, b_tag, _best_pw_bucket(my_best_pw), aw, 1 if rival_high else 0]
	if not tbl.has(key):
		return ""
	return _sample_probs(tbl[key], ["DUMP_LOW", "WIN_LOW", "TIE_SAFE", "SAVE_HIGH"])
