class_name PokerAssistant
extends RefCounted
## Findet alle spielbaren Kombinationen der sichtbaren Hand.
##
## Nutzt ausschließlich Poker.evaluate und Scoring.preview, also dieselben Regeln wie das Ausspielen.
## Liest den Durchlauf nur, zieht keinen Zufall und kennt keine verdeckten Karten. Die Suche läuft in
## kleinen Portionen (work), damit große Hände kein Bild kosten, und startet nur bei echten Änderungen.

## So viele Varianten je Kombination werden durchgerechnet. Mehr entstehen erst bei sehr großen Händen.
const VARIANTS := 24
## Obergrenze geprüfter Auswahlen; reicht für jede Hand bis 16 Karten.
const MAX_SETS := 7000

var run: RunState
var key := 0
var done := false
## Kombination -> Varianten [{hand, ids, total, uncertain, blocked}], beste zuerst
var by_hand := {}

var _ids := []
var _idx := []
var _found := {}
var _queue := []
var _phase := 0
var _count := 0


## Fingerabdruck von allem, was das Ergebnis beeinflusst.
static func fingerprint(r: RunState) -> int:
	return hash([r.phase, r.hand, r.hand.map(func(i): return r.cards[i]), r.hidden, r.anomalies, r.levels, r.plays, r.hands_left, r.hands_used, r.discards_left, r.discards_used,
		r.turn, r.stasis_uid, r.money, r.round_types, r.bosses, r.boss_null, r.global_x, r.cards.size(), r.destroyed, r.last_hand, r.cards_scored, r.round_scored, r.round_income, r.seen_syn.size(), r.recent, r.sys, r.over_uid, r.score])


## Beginnt neu, wenn sich etwas geändert hat. Liefert true, wenn gearbeitet werden muss.
func update(r: RunState) -> bool:
	var k := fingerprint(r)
	if k == key and run == r: return not done
	run = r
	key = k
	by_hand = {}
	_found = {}
	_queue = []
	_phase = 0
	_count = 0
	_ids = r.hand.filter(func(i): return not i in r.hidden) if r.phase == "round" and r.hands_left > 0 else []
	_idx = []
	done = _ids.is_empty()
	return not done


## Rechnet höchstens budget Mikrosekunden. Liefert true, wenn alles fertig ist.
func work(budget := 3000) -> bool:
	var t := Time.get_ticks_usec()
	while not done and (budget <= 0 or Time.get_ticks_usec() - t < budget):
		if _phase == 0: _search()
		else: _score()
	return done


func finish() -> void: work(0)


## Nächste Auswahl in fester Reihenfolge (Tiefensuche über aufsteigende Positionen).
func _advance() -> bool:
	var n := _ids.size()
	var top := mini(int(Content.balance.play_max), n)
	if _idx.is_empty():
		_idx = [0]
		return true
	if _idx.size() < top and _idx[-1] < n - 1:
		_idx.append(_idx[-1] + 1)
		return true
	while not _idx.is_empty():
		_idx[-1] += 1
		if _idx[-1] < n: return true
		_idx.pop_back()
	return false


func _search() -> void:
	_count += 1
	if _count > MAX_SETS or not _advance():
		for h in _found:
			var l: Array = _found[h]
			l.sort_custom(func(a, b): return a[1] > b[1])
			for x in l.slice(0, VARIANTS): _queue.append([h, x[0]])
		_phase = 1
		if _queue.is_empty(): done = true
		return
	var sel := _idx.map(func(i): return _ids[i])
	var cs := sel.map(func(i): return run.cards[i])
	var e := Poker.evaluate(cs)
	# Nur Auswahlen, in denen jede Karte zur Kombination gehört. Beikarten entscheidet der Spieler.
	if e.idx.size() != sel.size(): return
	var w := 0.0
	for c in cs: w += Events.worth(c) - (30.0 if run.card_debuffed(c) else 0.0)
	if not _found.has(e.id): _found[e.id] = []
	_found[e.id].append([sel, w])


func _score() -> void:
	if _queue.is_empty():
		done = true
		return
	var q: Array = _queue.pop_back()
	var r := Scoring.preview(run, q[1])
	if not by_hand.has(q[0]): by_hand[q[0]] = []
	by_hand[q[0]].append({"hand": q[0], "ids": q[1], "total": r.total, "uncertain": r.uncertain, "blocked": r.blocked})
	if _queue.is_empty():
		for h in by_hand: by_hand[h].sort_custom(_better)
		done = true


## Höhere sichere Punktzahl zuerst, dann weniger Karten, dann feste Reihenfolge.
static func _better(a: Dictionary, b: Dictionary) -> bool:
	if a.blocked != b.blocked: return b.blocked
	var c: int = a.total.cmp(b.total)
	if c != 0: return c > 0
	if a.ids.size() != b.ids.size(): return a.ids.size() < b.ids.size()
	return hash(a.ids) < hash(b.ids)


## Varianten einer Kombination, die alle ausgewählten Karten enthalten.
func variants(hand: String, sel := []) -> Array:
	return by_hand.get(hand, []).filter(func(o): return sel.all(func(i): return i in o.ids))


## Alle Kombinationen in Rangfolge der Pokerhände, passend zur Auswahl.
func hands(sel := []) -> Array:
	return Content.hands.map(func(h): return h.id).filter(func(h): return not variants(h, sel).is_empty())


## Empfehlung: höchste sichere Punktzahl. Kombinationen, die unter den geltenden Regeln nichts zählen, werden nie empfohlen.
func best(sel := []) -> Dictionary:
	var out := {}
	for h in by_hand:
		for o in variants(h, sel):
			if o.blocked or o.total.m <= 0.0: continue
			if out.is_empty() or _better(o, out): out = o
	return out
