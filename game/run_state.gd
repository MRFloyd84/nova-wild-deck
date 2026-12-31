class_name RunState
extends RefCounted
## Vollständiger Zustand eines Durchlaufs. Alle Spieleraktionen laufen über diese Klasse,
## prüfen ihre Eingaben und verändern den Zustand sofort und vollständig. Animationen
## spielen anschließend nur die zurückgegebenen Ereignisse ab.

const FIELDS := ["seed_text", "deck_id", "phase", "sector", "stage", "endless", "money", "cards", "next_id",
	"draw", "hand", "discard_pile", "graveyard", "anomalies", "consumables", "levels", "plays", "modules", "extra",
	"hands_left", "discards_left", "hands_used", "discards_used", "round_types", "score", "target", "bosses",
	"boss_null", "stasis_uid", "start_size", "destroyed", "bosses_beaten", "cards_scored", "global_x", "bonus_hands",
	"bonus_discards", "shop_items", "rerolls", "module_offer", "probe", "pack", "reward", "sort_mode", "best_hand",
	"best_mult", "stats", "recorded", "seen_resonances", "started_at", "difficulty", "contracts", "last_hand",
	"round_scored", "round_income", "hidden", "track", "news", "era", "turn", "seen_syn", "route", "route_offer",
	"event", "seen_events", "workshop", "discount", "next_discount", "next_target", "points", "playtime", "assist_used",
	"custom_seed", "secrets", "boss_alt", "lost_anoms", "scored", "shop_bonus", "recent", "sys", "sys_offer", "directive", "over_uid",
	"temp", "glitch", "legends", "legend_due", "round_cards", "new_phase", "round_target"]

var seed_text := ""
var deck_id := "standard"
## briefing, round, reward, shop, pack, won, lost
var phase := "briefing"
var sector := 1
var stage := 0
var endless := false
var money := 0
var cards := {}
var next_id := 0
var draw := []
var hand := []
var discard_pile := []
var graveyard := []
var anomalies := []
var consumables := []
var levels := {}
var plays := {}
var modules := []
var extra := {}
var hands_left := 0
var discards_left := 0
var hands_used := 0
var discards_used := 0
var round_types := []
var score := [0.0, 0]
var target := [0.0, 0]
var bosses := {}
var boss_null := false
var stasis_uid := -1
var start_size := 52
var destroyed := 0
var bosses_beaten := 0
var cards_scored := 0
var global_x := 1.0
var bonus_hands := 0
var bonus_discards := 0
var shop_items := []
var rerolls := 0
var module_offer := ""
var probe := []
var pack := {}
var reward := {}
var sort_mode := "rank"
var best_hand := [0.0, 0]
var best_mult := [0.0, 0]
var stats := {"cards_played": 0, "discarded": 0, "earned": 0, "destroyed": 0, "bosses": []}
var recorded := false
var seen_resonances := []
var started_at := 0
var difficulty := "arcade"
## Laufende Verträge aus dem Shop: [{id, left}]
var contracts := []
var last_hand := ""
var round_scored := 0
var round_income := 0
## Verdeckte Handkarten (Black Screen)
var hidden := []
## Verlauf für die Herausforderungen
var track := {"max_r": -1, "rerolls": 0, "discards": 0, "low": 0, "scored": 0, "classes": []}
## Meldungen aus Verträgen für die Belohnungsansicht: [[Kennung, Betrag]]
var news := []
## 5 = mit den Mechaniken aus 0.5.0, 6 = dazu Legendäre und neuer Endlosmodus. Ältere Durchläufe behalten ihren Wert und damit ihre alten Regeln.
var era := 0
## Gespielte Hände der Runde, erst nach der Wertung erhöht (Black Cassette, Ghost Protocol)
var turn := 0
var seen_syn := []
var route := "std"
var route_offer := {}
var event := {}
var seen_events := []
var workshop := {}
var discount := 1.0
var next_discount := 1.0
var next_target := 1.0
## Summe aller Handwertungen, Grundlage der Rangliste
var points := [0.0, 0]
var playtime := 0.0
var assist_used := 0
var custom_seed := false
var secrets := []
var boss_alt := {}
var lost_anoms := 0
## Ranglisten, in die dieser Durchlauf schon eingetragen ist
var scored := []
## Die letzten drei gespielten Kombinationen, auch über Runden hinweg
var recent := []
## Aktive Systemanomalien des Endlossektors: {ids, cls?} und die beiden Angebote
var sys := {}
var sys_offer := []
## Freiwillige Aufgabe des Endlossektors: {id, rew}
var directive := {}
## Anomalie, die durch Signal Overload in der nächsten Hand ausfällt
var over_uid := -1
## Vorübergehend veränderte Karten: {id: [Material, Eigenschaft]}
var temp := {}
## Angekündigte Verwandlungen im Glitchdeck: {id: [Wert, Farbe]}
var glitch := {}
## Legendäre Anomalien, die in diesem Durchlauf erscheinen können
var legends := []
## Preisfaktor eines zugesagten legendären Angebots, 0 = keines
var legend_due := 0.0
var round_cards := 0
## Gerade erreichte Endlosphase, für Anzeige und Kapsel
var new_phase := ""
## Ziel zu Rundenbeginn, Bezug für Deckelung und Tiefen
var round_target := [0.0, 0]
var rng := SeedRng.new()

## Nur zur Laufzeit
var preview := false
var quiet := false
var shop_bonus := 0


# ---------------------------------------------------------------- Aufbau

static func create(deck: String, seed_in: String, diff := "arcade") -> RunState:
	Content.load_all()
	var r := RunState.new()
	r.era = 6
	r.legends = open_legends()
	r.custom_seed = seed_in.strip_edges() != ""
	r.deck_id = deck if Content.decks.has(deck) else "standard"
	r.difficulty = diff if Content.difficulties.has(diff) else "arcade"
	r.seed_text = SeedRng.clean_seed(seed_in)
	if r.seed_text == "":
		r.seed_text = SeedRng.random_seed()
	r.rng.setup(r.seed_text + "|" + r.deck_id)
	r.started_at = int(Time.get_unix_time_from_system())
	var d: Dictionary = Content.decks[r.deck_id]
	r.money = maxi(0, int(d.get("money", Content.balance.money)) + int(r.diff().mods.get("money", 0)))
	for h in Content.hands:
		r.levels[h.id] = 1
		r.plays[h.id] = 0
	for s in d.get("suits", [0, 1, 2, 3]):
		for v in range(2, 15):
			if v in d.get("skip_ranks", []):
				continue
			if d.get("random", false):
				r.add_card(r.rng.below("cards", 13) + 2, r.rng.below("cards", 4))
			else:
				r.add_card(v, s)
	for i in d.get("remove", 0):
		r.cards.erase(r.rng.pick("cards", r.cards.keys()))
	if d.has("mat"):
		var ids: Array = r.cards.keys()
		r.rng.shuffle("cards", ids)
		for i in d.mat[1]:
			r.cards[ids[i]].mat = r.random_mod("material", "cards") if d.mat[0] == "?" else d.mat[0]
	r.start_size = 52 if d.has("remove") else r.cards.size()
	for a in d.get("anomalies", []):
		r.gain_anomaly(a)
	r._setup_sector()
	return r


## Vom Spieler freigeschaltete Legendäre, von Meta gesetzt. Leer = alle (Simulation, Tests).
static var legend_filter := []


static func open_legends() -> Array:
	return Content.special.legend.filter(func(x): return legend_filter.is_empty() or x in legend_filter)


func add_card(rank: int, suit: int, mat := "", trait_id := "", seal := "") -> Dictionary:
	var c := {"id": next_id, "r": rank, "s": suit, "mat": mat, "trait": trait_id, "seal": seal, "bonus": 0, "wear": 0,
		"guard": 3 if trait_id == "anchored" else 0}
	cards[next_id] = c
	next_id += 1
	return c


func to_dict() -> Dictionary:
	var d := {}
	for f in FIELDS:
		var v = get(f)
		d[f] = v.duplicate(true) if (v is Array or v is Dictionary) else v
	d["rng"] = rng.state.duplicate()
	return d


static func from_dict(d: Dictionary) -> RunState:
	Content.load_all()
	var r := RunState.new()
	for f in FIELDS:
		if d.has(f) and (typeof(d[f]) == typeof(r.get(f)) or (d[f] is int and r.get(f) is float)):
			r.set(f, d[f].duplicate(true) if (d[f] is Array or d[f] is Dictionary) else d[f])
	r.rng.setup(r.seed_text + "|" + r.deck_id)
	if not r.bosses.is_empty() and Content.bosses.has(r.bosses.id) and not r.bosses.has("rules"):
		r.bosses["rules"] = r._boss_rules(Content.bosses[r.bosses.id])
	for s in d.get("rng", {}):
		r.rng.state[s] = d.rng[s]
	return r if r.is_valid() else null


func is_valid() -> bool:
	if not Content.difficulties.has(difficulty) or (not bosses.is_empty() and not Content.bosses.has(bosses.id)):
		return false
	if not Content.decks.has(deck_id) or not phase in ["briefing", "round", "reward", "shop", "pack", "event", "won", "lost"]:
		return false
	if phase == "event" and not Content.event.has(event.get("id", "")):
		return false
	if not Routes.DATA.has(route):
		return false
	for pile in [draw, hand, discard_pile, probe]:
		for id in pile:
			if not cards.has(id):
				return false
	for a in anomalies:
		if not Content.anomalies.has(a.id):
			return false
	for c in consumables:
		if not Content.consumables.has(c):
			return false
	return sector >= 1 and stage in [0, 1, 2]


func clone() -> RunState:
	return from_dict(to_dict())


# ---------------------------------------------------------------- Abgeleitete Werte

func passive(key: String) -> int:
	var t := 0
	for a in anomalies:
		if not is_disabled(a):
			var d: Dictionary = Content.anomalies[a.id]
			t += d.get("passive", {}).get(key, 0)
			if d.has("stages"):
				for s in d.stages:
					if a.n >= s.n: t += s.passive.get(key, 0)
	return t


## Summe aus Grundwert, Deck, Modulen, Anomalien und Dauer-Effekten.
func stat(key: String) -> int:
	var t: int = Content.balance.get(key, 0)
	t += Content.decks[deck_id].get("mods", {}).get(key, 0)
	if key != "money":
		t += diff().mods.get(key, 0)
	for m in modules:
		t += Content.modules[m].mods.get(key, 0)
	t += extra.get(key, 0)
	t += passive(key)
	return t


func diff() -> Dictionary:
	return Content.difficulties[difficulty]


func slots() -> int:
	return maxi(1, stat("slots"))


func hand_size() -> int:
	var t := stat("hand_size")
	if has_rule("hand_size"):
		t += int(rule("hand_size"))
	if phase == "round" and has_rule("leak"):
		t = maxi(mini(t, int(rule("leak"))), t - hands_used)
	if phase == "round" and stage < 2:
		t += int(Routes.val(self, "hand_size"))
	return maxi(4, t)


## Gilt diese Boss-Regel gerade?
func has_rule(name: String) -> bool:
	if stage != 2 or boss_null or bosses.is_empty(): return false
	return bosses.rules.has(name) or shifting().get("name", "") == name


## Gerade geltende Wechselregel: je Hand (rotate) oder nach Fortschritt (depth).
func shifting() -> Dictionary:
	var q: Array = []
	if bosses.rules.has("rotate"): q = bosses.rules.rotate[turn % bosses.rules.rotate.size()]
	elif bosses.rules.has("depth"): q = bosses.rules.depth[depth()]
	return {} if q.is_empty() else {"name": q[0], "v": q[1]}


## 0, 1 oder 2: wie viele Drittel des Ziels schon erreicht sind.
func depth() -> int:
	if phase != "round": return 0
	var t := BigNumber.from_array(round_target)
	var s := BigNumber.from_array(score)
	if s.gte(t.copy().mulf(2.0 / 3.0)): return 2
	return 1 if s.gte(t.copy().mulf(1.0 / 3.0)) else 0


func sys_on(id: String) -> bool:
	return not sys.is_empty() and id in sys.ids


func rule(name: String):
	return bosses.rules[name] if bosses.rules.has(name) else shifting().v


## Regeln eines Bosses mit den Werten des Schwierigkeitsgrads.
func _boss_rules(b: Dictionary) -> Dictionary:
	var lv: int = diff().boss
	var out := {}
	var src: Dictionary = b.rules.duplicate()
	if b.has("combos"):
		var c: Array = rng.pick("boss", b.combos)
		for i in mini(int(diff().protocol), c.size()):
			src[c[i]] = b.values.get(c[i], 1)
	for k in src:
		var v = src[k]
		if v is Array and v.size() == 3 and not v[0] is Array:
			v = v[lv]
		if not (k in ["target", "hands", "rising"] and v == 0):
			out[k] = v
	if diff().get("double", false) and not b.has("combos"):
		var pool: Array = Content.balance.double_rules.filter(func(k): return not out.has(k) and not (b.get("endless", false) and k != "target" and Content.endless.extra_no[k].any(func(q): return out.has(q))))
		var k: String = rng.pick("boss", pool)
		out[k] = Content.balance.double_values.get(k, 1)
	return out


func boss_def() -> Dictionary:
	return Content.bosses[bosses.id]


func is_disabled(a: Dictionary) -> bool:
	if phase != "round": return false
	if a.uid == over_uid or (not sys.is_empty() and sys.has("cls") and sys.cls in Content.anomalies[a.id].cls): return true
	if a.uid == stasis_uid or (has_rule("sys_failure") and a.uid == bosses.get("uid", -1)): return true
	var i := anomaly_index(a.uid)
	if i > 0:
		var left: Dictionary = Content.anomalies[anomalies[i - 1].id]
		if turn % 2 == 1 and left.get("jam", false): return true
		# Tote Frequenz schaltet nur ab, solange sie selbst sendet
		if left.get("mute", false) and not is_disabled(anomalies[i - 1]): return true
	return false


func anomaly_index(uid: int) -> int:
	for i in anomalies.size():
		if anomalies[i].uid == uid:
			return i
	return -1


func card_debuffed(c: Dictionary) -> bool:
	if phase != "round":
		return false
	if has_rule("debuff_suit") and Poker.suit_of(c) == bosses.suit:
		return true
	if c.r >= 11 and c.trait != "wild" and anomalies.any(func(a): return Content.anomalies[a.id].get("dead_high", false) and not is_disabled(a)):
		return true
	return has_rule("debuff_face") and c.r >= 11 and c.r <= 13 and c.trait != "wild"


## Corrupted Data: gehört die Karte zur beschädigten Gruppe?
func card_corrupted(c: Dictionary) -> bool:
	if phase != "round" or not has_rule("corrupted") or c.trait == "wild":
		return false
	match bosses.group:
		"even": return c.r % 2 == 0 and c.r <= 10
		"odd": return c.r % 2 == 1 and c.r <= 9
		"high": return c.r >= 10
	return c.r <= 5


func target_for(sec: int, st: int) -> BigNumber:
	var bal := Content.balance
	var t: BigNumber
	if sec <= bal.targets.size():
		t = BigNumber.of(float(bal.targets[sec - 1]))
	else:
		var k := float(sec - bal.targets.size())
		var lg := log(float(bal.targets[-1])) / log(10.0)
		if era >= 6: lg += k * float(Content.endless.growth) + k * k * float(Content.endless.accel)
		else: lg += k * log(bal.endless_growth) / log(10.0) + k * k * float(bal.endless_accel)
		t = BigNumber.pow10(lg)
	t.mulf(bal.stage_mult[st] * diff().target * pow(diff().growth, sec - 1))
	if st == 2 and sec == sector and not boss_null and not bosses.is_empty():
		t.mulf(1.0 + float(bosses.rules.get("target", 0.0)))
		if bosses.rules.has("collector"):
			t.mulf(1.0 + minf(0.5, float(bosses.rules.collector) * (SecretBoss.modified(self) + maxi(0, cards.size() - start_size))))
	if st == 2 and sec == sector:
		t.mulf(1.0 + passive("boss_target") / 100.0)
	if st == stage and sec == sector:
		t.mulf(next_target * float(Routes.val(self, "target", 1.0)))
	return t.floored()


func most_played(exclude_high := false) -> String:
	var best := ""
	for h in Content.hands:
		if exclude_high and h.id == "high":
			continue
		if plays[h.id] > 0 and (best == "" or plays[h.id] > plays[best]):
			best = h.id
	return best


func earn(n: int) -> void:
	money = maxi(0, money + n)
	if n > 0:
		stats.earned += n


func reroll_cost() -> int:
	if rerolls < passive("free_reroll"):
		return 0
	var n := rerolls - passive("free_reroll")
	return maxi(1, stat("reroll") + n + n * (n - 1) / 2)


## Geld aus Kartenwertungen; pro Runde gedeckelt, damit keine Geldmaschine entsteht.
func earn_scored(n: int) -> int:
	n = clampi(n, 0, maxi(0, int(Content.balance.round_income_cap) - round_income))
	round_income += n
	earn(n)
	return n


func sell_value(a: Dictionary) -> int:
	return (maxi(1, int(Content.shop.rarities[Content.anomalies[a.id].r].price) / 3) + int(a.val)) * (2 if Shop.market(self) else 1)


func random_mod(kind: String, stream: String) -> String:
	return rng.pick(stream, mod_ids(kind))


## Auslosbare Modifikationen; schädliche entstehen nur durch Ereignisse.
func mod_ids(kind: String) -> Array:
	return Content.mods[kind].keys().filter(func(k): return not Content.mods[kind][k].get("bad", false))


# ---------------------------------------------------------------- Ablauf

func _setup_sector() -> void:
	boss_null = false
	var pool := []
	# Jeder vierte Endlossektor gehört einem der Endlosbosse
	var special: bool = Endless.on(self) and sector % 4 == 0
	for id in Content.bosses:
		var b: Dictionary = Content.bosses[id]
		if b.get("secret", false) or (b.get("endless", false) and not Endless.on(self)) or (special and not b.get("endless", false)): continue
		var is_final: bool = b.get("final", false)
		if sector == int(Content.balance.sectors):
			if is_final and (id == "core" or diff().order > 0) and (id != "core" or diff().order < 3):
				pool.append(id)
		elif not is_final and b.min <= sector and not id in stats.bosses.slice(-6):
			pool.append(id)
	if pool.is_empty(): pool = Content.bosses.keys().filter(func(id): return Content.bosses[id].get("endless", false) and Content.bosses[id].min <= sector)
	bosses = {"id": rng.pick("boss", pool), "suit": 0, "hand": "", "uid": -1, "group": rng.pick("boss", ["even", "odd", "low", "high"])}
	bosses.suit = rng.pick("boss", Content.decks[deck_id].get("suits", [0, 1, 2, 3]))
	bosses["rules"] = _boss_rules(Content.bosses[bosses.id])
	var mp := most_played(true)
	bosses.hand = mp if mp != "" else String(rng.pick("boss", ["pair", "two_pair", "three", "flush"]))
	module_offer = ""
	var left := []
	for id in Content.modules:
		if not id in modules:
			left.append(id)
	if not left.is_empty():
		module_offer = rng.pick("shop", left)
	boss_alt = {}
	Routes.roll(self)
	Endless.roll(self)


## System Failure legt sich vor der Runde auf eine Anomalie fest und zeigt sie an.
func prepare_boss() -> void:
	if not has_rule("sys_failure") or anomaly_index(bosses.uid) >= 0:
		return
	bosses.uid = -1 if anomalies.is_empty() else int(anomalies[rng.below("boss", anomalies.size())].uid)


func start_round() -> Dictionary:
	if phase != "briefing":
		return fail()
	prepare_boss()
	round_scored = 0
	round_income = 0
	hidden = []
	news = []
	phase = "round"
	stasis_uid = -1
	hands_used = 0
	turn = 0
	discards_used = 0
	round_types = []
	score = [0.0, 0]
	target = target_for(sector, stage).to_array()
	round_target = target.duplicate()
	round_cards = 0
	Endless.round_start(self)
	hands_left = maxi(1, stat("hands") + bonus_hands + (int(rule("hands")) if has_rule("hands") else 0))
	discards_left = maxi(0, stat("discards") + bonus_discards + int(Routes.val(self, "discards")) - (1 if sys_on("shortage") else 0))
	bonus_hands = 0
	bonus_discards = 0
	var ev := Scoring.fire(self, "round_start")
	draw = cards.keys()
	hand = []
	discard_pile = []
	rng.shuffle("deck", draw)
	if has_rule("collapse"):
		draw = draw.slice(0, maxi(mini(16, draw.size()), ceili(draw.size() * (1.0 - rule("collapse")))))
	if has_rule("confiscate"): _confiscate(float(rule("confiscate")))
	_gravity_first()
	_pick_stasis()
	_refill()
	_mark_glitch()
	return {"ok": true, "events": ev}


## The Archivist: die wertvollsten Karten fehlen, bei Gleichstand die ältere.
func _confiscate(share: float) -> void:
	var l := confiscated(share)
	draw = draw.filter(func(i): return not i in l)


func confiscated(share: float) -> Array:
	var ids: Array = cards.keys()
	ids.sort_custom(func(a, b):
		var wa := Events.worth(cards[a])
		var wb := Events.worth(cards[b])
		return wa > wb if wa != wb else a < b)
	return ids.slice(0, mini(floori(ids.size() * share), maxi(0, ids.size() - 16)))


## Glitchdeck: kündigt an, welche Handkarten sich nach der nächsten Aktion verwandeln.
func _mark_glitch() -> void:
	glitch = {}
	var n: int = Content.decks[deck_id].get("glitch", 0)
	if n == 0 or phase != "round": return
	var ids := hand.duplicate()
	ids.sort()
	rng.shuffle("glitch", ids)
	for id in ids.slice(0, n):
		var r := rng.below("glitch", 13) + 2
		# In der Hälfte der Fälle zieht es die Karte zu einem Wert, der schon auf der Hand liegt
		if rng.below("glitch", 2) == 0: r = int(cards[ids[rng.below("glitch", ids.size())]].r)
		var s := rng.below("glitch", 4)
		if r == cards[id].r and s == cards[id].s: s = (s + 1) % 4
		glitch[id] = [r, s]


## Verwandelt alle angekündigten Karten, die noch auf der Hand sind.
func _apply_glitch(ev: Array) -> void:
	for id in glitch:
		if not id in hand or not cards.has(id): continue
		cards[id].r = glitch[id][0]
		cards[id].s = glitch[id][1]
		cards[id].bonus = mini(int(cards[id].bonus) + int(Content.decks[deck_id].glitch_points), 1_000_000)
		ev.append({"k": "glitch", "v": 0, "src": "", "card": id})
	glitch = {}


## Gezogen wird vom Ende; Gravitationssiegel wandern stabil dorthin.
func _gravity_first() -> void:
	var a := []
	var g := []
	for id in draw:
		(g if cards[id].seal == "gravity" else a).append(id)
	draw = a + g


func _pick_stasis() -> void:
	stasis_uid = -1
	if has_rule("stasis") and anomalies.size() > 1:
		stasis_uid = anomalies[rng.below("boss", anomalies.size())].uid


func _refill() -> void:
	while hand.size() < hand_size() and not draw.is_empty():
		var id: int = draw.pop_back()
		hand.append(id)
		if has_rule("black_screen") and hands_used + discards_used > 0:
			hidden.append(id)
	apply_sort()


func apply_sort() -> void:
	if sort_mode == "rank":
		hand.sort_custom(func(a, b): return _key(a, false) > _key(b, false))
	elif sort_mode == "suit":
		hand.sort_custom(func(a, b): return _key(a, true) > _key(b, true))


func _key(id: int, by_suit: bool) -> int:
	var c: Dictionary = cards[id]
	return (4 - c.s) * 100000 + c.r * 1000 - id if by_suit else c.r * 100000 + (4 - c.s) * 1000 - id


func set_sort(mode: String) -> void:
	sort_mode = mode
	apply_sort()


func reorder_hand(order: Array) -> bool:
	var a := order.duplicate()
	var b := hand.duplicate()
	a.sort()
	b.sort()
	if a != b:
		return false
	hand = order.duplicate()
	sort_mode = "manual"
	return true


func move_anomaly(from: int, to: int) -> bool:
	if from < 0 or to < 0 or from >= anomalies.size() or to >= anomalies.size():
		return false
	var a = anomalies[from]
	anomalies.remove_at(from)
	anomalies.insert(to, a)
	return true


## Prüft eine Auswahl und liefert sie in Handreihenfolge.
func _selection(ids: Array) -> Array:
	var out := []
	for id in hand:
		if id in ids:
			out.append(id)
	return out if out.size() == ids.size() and out.size() >= 1 and out.size() <= int(Content.balance.play_max) else []


func play(ids: Array) -> Dictionary:
	if phase != "round" or hands_left <= 0:
		return fail()
	var sel := _selection(ids)
	if sel.is_empty():
		return fail()
	var res := Scoring.play_hand(self, sel)
	if preview:
		return res
	for id in sel:
		hand.erase(id)
		if cards.has(id):
			discard_pile.append(id)
	stats.cards_played += sel.size()
	var bn: BigNumber = res.total
	if bn.cmp(BigNumber.from_array(best_hand)) > 0:
		best_hand = bn.to_array()
	score = BigNumber.from_array(score).add(bn).to_array()
	points = BigNumber.from_array(points).add(bn).to_array()
	turn += 1
	round_cards += sel.size()
	stats["hands"] = int(stats.get("hands", 0)) + 1
	recent.append(res.hand)
	recent = recent.slice(-3)
	over_uid = -1
	if sys_on("overload") and bn.gte(BigNumber.from_array(round_target).mulf(0.6)) and not anomalies.is_empty():
		over_uid = anomalies[0].uid
		var pay: int = Endless.system("overload").v
		earn(pay)
		res.events.append({"k": "overload", "v": pay, "src": "a:%d" % over_uid, "card": -1})
	if has_rule("reflect") and int(res.get("again", 0)) > 0 and not won_round():
		target = BigNumber.from_array(target).mulf(1.0 + float(rule("reflect")) * int(res.again)).floored().to_array()
	for id in sel: hidden.erase(id)
	if has_rule("rising") and not won_round():
		target = BigNumber.from_array(target).mulf(1.0 + rule("rising")).floored().to_array()
	if won_round():
		_win_round(res.events)
	elif hands_left <= 0:
		phase = "lost"
	else:
		_apply_glitch(res.events)
		_pick_stasis()
		_refill()
		_mark_glitch()
		if hand.is_empty():
			phase = "lost"
	res["won"] = phase == "reward"
	res["lost"] = phase == "lost"
	return res


func won_round() -> bool:
	return BigNumber.from_array(score).gte(BigNumber.from_array(target))


func discard(ids: Array) -> Dictionary:
	if phase != "round" or discards_left <= 0:
		return fail()
	var sel := _selection(ids)
	if sel.is_empty():
		return fail()
	var rewound := discards_used == 0 and sel.size() <= 3 and passive("rewind") > 0
	if not rewound:
		discards_left -= 1
	track.discards += 1
	var ev := Scoring.discard_cards(self, sel)
	if rewound:
		ev.append({"k": "rewind"})
	for id in sel: hidden.erase(id)
	discards_used += 1
	for id in sel:
		hand.erase(id)
		if cards.has(id):
			discard_pile.append(id)
	stats.discarded += sel.size()
	ev.append_array(Scoring.fire(self, "discard_done"))
	_apply_glitch(ev)
	_refill()
	_mark_glitch()
	if hand.is_empty():
		phase = "lost"
	return {"ok": true, "events": ev, "lost": phase == "lost"}


func _win_round(ev: Array) -> void:
	var was_boss := stage == 2
	var b: Array = Content.balance.rewards
	var gold := 0
	for id in hand:
		if cards[id].mat == "gold":
			gold += 3
	reward = {"base": b[stage] + int(diff().reward) + (mini(sector / 3, 3) if was_boss else 0), "hands": mini(hands_left, int(Content.balance.hand_bonus_max)), "gold": gold,
		"interest": mini(money / int(Content.balance.interest_per), stat("interest_cap")), "boss": was_boss}
	ev.append_array(Scoring.fire(self, "round_won"))
	if was_boss:
		bosses_beaten += 1
		stats.bosses.append(bosses.id)
		if bosses.get("secret", false):
			secrets.append(bosses.id)
			reward["secret"] = SecretBoss.REWARD
		ev.append_array(Scoring.fire(self, "boss_defeated"))
		var gift: String = Content.decks[deck_id].get("boss_gift", "")
		if gift != "" and gain_consumable(gift): ev.append({"k": "consumable", "v": 0, "src": "", "card": -1, "id": gift})
	reward["upkeep"] = maxi(0, anomalies.size() - int(diff().upkeep)) if diff().has("upkeep") else 0
	for a in anomalies:
		var cap: int = Content.anomalies[a.id].get("own_upkeep", 0)
		if cap > 0: reward.upkeep += mini(cap, 1 + int(a.get("age", 0)) / 2)
	ev.append_array(Evolution.round_won(self, was_boss))
	reward["route"] = int(Routes.val(self, "reward"))
	next_target = 1.0
	if sys_on("shortage"): reward["system"] = discards_left * int(Endless.system("shortage").v)
	var done := Endless.settle(self)
	if done != "": reward["directive"] = done
	Endless.round_end(self)
	glitch = {}
	_contracts()
	stasis_uid = -1
	draw = []
	hand = []
	hidden = []
	discard_pile = []
	phase = "reward"


## Verträge abrechnen. Zahlungen stehen als "contracts" in der Belohnung.
func _contracts() -> void:
	news = []
	var sum := 0
	var keep := []
	for c in contracts:
		if c.id == "debt":
			c.left -= 1
			sum -= int(c.due)
			news.append(["debt", -int(c.due)])
			if c.left > 0: keep.append(c)
			continue
		var d: Dictionary = Content.invest[c.id]
		c.left -= 1
		if c.id == "futures":
			var pay: int = d.pay if hands_left >= 1 else 0
			sum += pay
			news.append(["futures", pay])
		elif c.left <= 0:
			news.append(["loan", -int(d.due)])
			sum -= int(d.due)
		else:
			keep.append(c)
	contracts = keep
	reward["contracts"] = sum


func reward_total() -> int:
	return int(reward.base) + int(reward.hands) + int(reward.gold) + int(reward.interest) + int(reward.get("contracts", 0)) + int(reward.get("secret", 0)) + int(reward.get("route", 0)) + int(reward.get("system", 0)) - int(reward.get("upkeep", 0))


func collect_reward() -> Dictionary:
	if phase != "reward":
		return fail()
	var sum := reward_total()
	if money + sum < 0 and not anomalies.is_empty():
		# Pfändung: die wertvollste Anomalie geht statt des fehlenden Geldes
		var top: Dictionary = anomalies[0]
		for a in anomalies:
			if sell_value(a) > sell_value(top): top = a
		lose_anomaly(top)
		news.append(["seized", top.id])
	earn(sum)
	reward = {}
	if Routes.val(self, "gift", false):
		var id := Shop.random_consumable(self, "event", "", consumables)
		if gain_consumable(id): news.append(["gift", id])
	next_discount = minf(next_discount, float(Routes.val(self, "discount", 1.0)))
	var more: int = Routes.val(self, "extra")
	var forced: String = route_offer.get("event", "") if Routes.val(self, "event", false) else ""
	route = "std"
	if stage == route_offer.get("stage", -1): route_offer = {}
	shop_bonus = more
	if stage == 2:
		if sector == int(Content.balance.sectors) and not endless:
			phase = "won"
			return {"ok": true}
		stage = 0
		sector += 1
		_setup_sector()
		_phase_entry()
	else:
		stage += 1
	if era >= 5 and (forced != "" or rng.unit("event") < Events.CHANCE):
		Events.start(self, forced if forced != "" else Events.roll(self, "event"))
	else:
		_enter_shop()
	return {"ok": true}


func continue_endless() -> Dictionary:
	if phase != "won":
		return fail()
	endless = true
	# Ein Durchlauf aus 0.5.x bekommt den neuen Endlosmodus, weil er hier ohnehin eine neue Phase beginnt
	if era == 5:
		era = 6
		legends = open_legends()
	stage = 0
	sector += 1
	_setup_sector()
	_phase_entry()
	_enter_shop()
	return {"ok": true}


## Erster Sektor einer Endlosphase: Meldung und Signal-Kapsel.
func _phase_entry() -> void:
	var p := Endless.phase(self)
	if not p.is_empty() and p.from == sector: new_phase = p.id


func _enter_shop() -> void:
	phase = "shop"
	rerolls = 0
	discount = next_discount
	next_discount = 1.0
	Shop.stock(self, true)
	for i in shop_bonus:
		var it := Shop._anomaly_item(self)
		if not it.is_empty(): shop_items.append(it)
	shop_bonus = 0
	Scoring.fire(self, "shop_enter")
	new_probe()
	Workshop.roll(self)
	if new_phase != "": Shop.open_signal(self)


## Kartenauswahl für Transmutationen außerhalb der Runde.
func new_probe() -> void:
	var ids: Array = cards.keys()
	rng.shuffle("cards", ids)
	probe = ids.slice(0, 8)


func leave_shop() -> Dictionary:
	if phase != "shop":
		return fail()
	phase = "briefing"
	shop_items = []
	probe = []
	workshop = {}
	discount = 1.0
	return {"ok": true}


func give_up() -> void:
	if phase != "won":
		phase = "lost"


static func fail(why := "invalid") -> Dictionary:
	return {"ok": false, "err": why, "events": []}


# ---------------------------------------------------------------- Bestand

## Nimmt eine neue Spielkarte ins Deck auf. Ein versiegeltes Deck löst sie in Lumen auf und liefert {}.
func accept_card(c: Dictionary) -> Dictionary:
	if sealed():
		earn(3)
		return {}
	var n := add_card(c.r, c.s, c.mat, c.trait, c.seal)
	n.bonus = c.bonus
	return n


func sealed() -> bool:
	return Content.decks[deck_id].get("sealed", false)


## Verfluchte Anomalien des Fluchdecks sind gebunden.
func can_sell(a: Dictionary) -> bool:
	return not (Content.decks[deck_id].has("curse_x") and Content.anomalies[a.id].get("cat", "") == "cursed")


func gain_anomaly(id: String) -> bool:
	if anomalies.size() >= slots():
		return false
	anomalies.append(make_anomaly(id))
	var debt: Dictionary = Content.anomalies[id].get("debt", {})
	if not debt.is_empty():
		earn(debt.pay)
		contracts.append({"id": "debt", "left": debt.left, "due": debt.due})
	return true


func make_anomaly(id: String) -> Dictionary:
	var a := {"uid": next_id, "id": id, "n": 0.0, "val": 0}
	next_id += 1
	note_classes(id)
	return a


func note_classes(id: String) -> void:
	var d: Dictionary = Content.anomalies[id]
	track.max_r = maxi(track.max_r, d.r)
	for k in d.cls:
		if not k in track.classes: track.classes.append(k)


## Entfernt eine Anomalie; "Ghost in the Machine" merkt sich ihre Wertungseffekte.
func lose_anomaly(a: Dictionary) -> void:
	anomalies.erase(a)
	lost_anoms += 1
	var d: Dictionary = Content.anomalies[a.id]
	if d.has("ghost") or d.get("copy", false) or d.get("alt", false):
		return
	for g in anomalies:
		if Content.anomalies[g.id].has("ghost"):
			var l: Array = g.get("ghosts", [])
			l.append({"uid": -1, "id": a.id, "n": a.n, "val": 0})
			g["ghosts"] = l.slice(-int(Content.anomalies[g.id].ghost))


func gain_consumable(id: String) -> bool:
	if consumables.size() >= stat("cons_slots"):
		return false
	consumables.append(id)
	return true


func destroy_card(id: int) -> bool:
	if not cards.has(id):
		return false
	var c: Dictionary = cards[id]
	if c.mat == "titanium":
		return false
	if c.guard > 0:
		c.guard -= 1
		if c.guard == 0 and c.trait == "anchored":
			c.trait = ""
		return false
	cards.erase(id)
	for pile in [draw, hand, discard_pile, probe]:
		pile.erase(id)
	graveyard.append(c)
	if graveyard.size() > 12:
		graveyard.pop_front()
	destroyed += 1
	stats.destroyed += 1
	Evolution.card_destroyed(self)
	return true
