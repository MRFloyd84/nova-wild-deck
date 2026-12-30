class_name Poker
extends RefCounted
## Erkennt Pokerkombinationen, auch mit Jokern (jeder Wert), Hologrammen (jede Farbe)
## und farblosen Karten.

const ANY := -1
const NONE := -2


static func rank_of(c: Dictionary) -> int:
	return 0 if c.trait == "wild" else int(c.r)


static func suit_of(c: Dictionary) -> int:
	if c.mat == "holo":
		return ANY
	return NONE if c.mat == "obsidian" else int(c.s)


static func points_of(c: Dictionary) -> int:
	if c.trait == "burned":
		return 0
	if c.trait == "wild":
		return 11
	return 11 if c.r == 14 else mini(c.r, 10)


## Ergebnis: {id, idx (gewertete Positionen), contains}
static func evaluate(cards: Array) -> Dictionary:
	var n := cards.size()
	if n == 0 or n > 5:
		return {"id": "", "idx": [], "contains": {}}
	var counts := {}
	var wild := 0
	for c in cards:
		var r := rank_of(c)
		if r == 0:
			wild += 1
		else:
			counts[r] = counts.get(r, 0) + 1
	var best_n := 0
	var best_r := 0
	var pairs := []
	for r in counts:
		if counts[r] > best_n or (counts[r] == best_n and r > best_r):
			best_n = counts[r]
			best_r = r
		if counts[r] >= 2:
			pairs.append(r)
	var group := best_n + wild
	var fl := n == 5 and _is_flush(cards)
	var st := 0
	if n == 5:
		st = _straight(counts, wild)
	var full := false
	if n == 5:
		full = group >= 5 or (counts.size() <= 2 and best_n <= 3 and group >= 3)
	var two := pairs.size() >= 2 or full or group >= 4 or (pairs.size() == 1 and wild >= 1 and n >= 4)
	var id := "high"
	if group >= 5:
		id = "flush_five" if fl else "five"
	elif full and fl:
		id = "flush_house"
	elif st > 0 and fl:
		id = "royal_flush" if st == 14 else "straight_flush"
	elif group >= 4:
		id = "four"
	elif full:
		id = "full_house"
	elif fl:
		id = "flush"
	elif st > 0:
		id = "straight"
	elif group >= 3:
		id = "three"
	elif pairs.size() >= 2:
		id = "two_pair"
	elif group >= 2:
		id = "pair"
	var idx := []
	match id:
		"high":
			var b := 0
			for i in n:
				if rank_of(cards[i]) > rank_of(cards[b]):
					b = i
			idx = [b]
		"pair", "three", "four":
			for i in n:
				var r := rank_of(cards[i])
				if r == 0 or r == best_r:
					idx.append(i)
		"two_pair":
			for i in n:
				if rank_of(cards[i]) in pairs:
					idx.append(i)
		_:
			idx = range(n)
	return {"id": id, "idx": idx, "contains": {
		"pair": group >= 2, "two_pair": two and n >= 4, "three": group >= 3, "four": group >= 4,
		"straight": st > 0, "flush": fl, "full_house": full}}


static func _is_flush(cards: Array) -> bool:
	var suit := ANY
	for c in cards:
		var s := suit_of(c)
		if s == NONE:
			return false
		if s == ANY:
			continue
		if suit == ANY:
			suit = s
		elif suit != s:
			return false
	return true


## Höchster Wert der bestmöglichen Straße aus 5 Karten, sonst 0.
static func _straight(counts: Dictionary, wild: int) -> int:
	if counts.size() + wild != 5:
		return 0
	for top in range(14, 4, -1):
		var ok := true
		for r in counts:
			var in_window: bool = (r <= top and r > top - 5) or (r == 14 and top == 5)
			if not in_window:
				ok = false
				break
		if ok:
			return top
	return 0
