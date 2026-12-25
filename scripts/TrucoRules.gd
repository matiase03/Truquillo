extends Node

const SUITS := ["espada", "basto", "oro", "copa"]
const NUMS := [1, 2, 3, 4, 5, 6, 7, 10, 11, 12]

func make_deck() -> Array:
	var deck := []
	for s in SUITS:
		for n in NUMS:
			deck.append({"n": n, "s": s})
	deck.shuffle()
	return deck

func truco_power(card: Dictionary) -> int:
	var n: int = card["n"]
	var s: String = card["s"]
	if n == 1 and s == "espada": return 14
	if n == 1 and s == "basto": return 13
	if n == 7 and s == "espada": return 12
	if n == 7 and s == "oro": return 11
	if n == 3: return 10
	if n == 2: return 9
	if n == 1: return 8
	if n == 12: return 7
	if n == 11: return 6
	if n == 10: return 5
	if n == 7: return 4
	if n == 6: return 3
	if n == 5: return 2
	return 1

func envido_val(n: int) -> int:
	return 0 if n >= 10 else n

func has_flor(cards: Array) -> bool:
	return cards.size() == 3 and cards[0]["s"] == cards[1]["s"] and cards[1]["s"] == cards[2]["s"]

func calc_flor(cards: Array) -> int:
	var sum := 20
	for c in cards:
		sum += envido_val(c["n"])
	return sum

func calc_envido(cards: Array) -> int:
	var by_suit := {}
	for c in cards:
		var s: String = c["s"]
		if not by_suit.has(s):
			by_suit[s] = []
		by_suit[s].append(envido_val(c["n"]))
	var best := 0
	for s in by_suit.keys():
		var arr: Array = by_suit[s]
		arr.sort()
		arr.reverse()
		if arr.size() >= 2:
			best = max(best, 20 + int(arr[0]) + int(arr[1]))
		elif arr.size() == 1:
			best = max(best, int(arr[0]))
	return best
