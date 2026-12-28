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
	"best_mult", "stats", "recorded", "seen_resonances", "started_at"]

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
var rng := SeedRng.new()

## Nur zur Laufzeit
var preview := false
var quiet := false


# ---------------------------------------------------------------- Aufbau

static func create(deck: String, seed_in: String) -> RunState:
	Content.load_all()
	var r := RunState.new()
	r.deck_id = deck if Content.decks.has(deck) else "standard"
	r.seed_text = SeedRng.clean_seed(seed_in)
	if r.seed_text == "":
		r.seed_text = SeedRng.random_seed()
	r.rng.setup(r.seed_text + "|" + r.deck_id)
	r.started_at = int(Time.get_unix_time_from_system())
	var d: Dictionary = Content.decks[r.deck_id]
	r.money = d.get("money", Content.balance.money)
	for h in Content.hands:
		r.levels[h.id] = 1
		r.plays[h.id] = 0
	for s in 4:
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
	for s in d.get("rng", {}):
		r.rng.state[s] = d.rng[s]
	return r if r.is_valid() else null


func is_valid() -> bool:
	if not Content.decks.has(deck_id) or not phase in ["briefing", "round", "reward", "shop", "pack", "won", "lost"]:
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
			t += Content.anomalies[a.id].get("passive", {}).get(key, 0)
	return t


## Summe aus Grundwert, Deck, Modulen, Anomalien und Dauer-Effekten.
func stat(key: String) -> int:
	var t: int = Content.balance.get(key, 0)
	t += Content.decks[deck_id].get("mods", {}).get(key, 0)
	for m in modules:
		t += Content.modules[m].mods.get(key, 0)
	t += extra.get(key, 0)
	t += passive(key)
	return t


func slots() -> int:
	return maxi(1, stat("slots"))


func hand_size() -> int:
	var b := boss()
	var t := stat("hand_size")
	if b.get("rule", "") == "hand_size":
		t += b.v
	return maxi(3, t)


## Aktive Boss-Regel der laufenden Runde (leer außerhalb von Boss-Runden).
func boss() -> Dictionary:
	if stage != 2 or boss_null or bosses.is_empty():
		return {}
	return Content.bosses[bosses.id]


func boss_def() -> Dictionary:
	return Content.bosses[bosses.id]


func is_disabled(a: Dictionary) -> bool:
	return phase == "round" and a.uid == stasis_uid


func anomaly_index(uid: int) -> int:
	for i in anomalies.size():
		if anomalies[i].uid == uid:
			return i
	return -1


func card_debuffed(c: Dictionary) -> bool:
	if phase != "round":
		return false
	match boss().get("rule", ""):
		"debuff_suit":
			return Poker.suit_of(c) == bosses.suit
		"debuff_face":
			return c.r >= 11 and c.r <= 13 and c.trait != "wild"
	return false


func target_for(sec: int, st: int) -> BigNumber:
	var bal := Content.balance
	var t: BigNumber
	if sec <= bal.targets.size():
		t = BigNumber.of(float(bal.targets[sec - 1]))
	else:
		var k := float(sec - bal.targets.size())
		var lg := log(float(bal.targets[-1])) / log(10.0)
		lg += k * log(bal.endless_growth) / log(10.0) + k * k * float(bal.endless_accel)
		t = BigNumber.pow10(lg)
	t.mulf(bal.stage_mult[st])
	if st == 2 and not boss_null and not bosses.is_empty():
		t.mulf(boss_def().get("target", 1.0))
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
	return maxi(1, stat("reroll") + (rerolls - passive("free_reroll")) * int(Content.balance.reroll_step))


func sell_value(a: Dictionary) -> int:
	return maxi(1, int(Content.shop.rarities[Content.anomalies[a.id].r].price) / 2) + int(a.val)


func random_mod(kind: String, stream: String) -> String:
	return rng.pick(stream, Content.mods[kind].keys())


# ---------------------------------------------------------------- Ablauf

func _setup_sector() -> void:
	boss_null = false
	var pool := []
	for id in Content.bosses:
		var b: Dictionary = Content.bosses[id]
		var is_final: bool = b.get("final", false)
		if sector == int(Content.balance.sectors):
			if is_final:
				pool.append(id)
		elif not is_final and b.min <= sector and not id in stats.bosses.slice(-6):
			pool.append(id)
	bosses = {"id": rng.pick("boss", pool), "suit": rng.below("boss", 4), "hand": ""}
	var mp := most_played(true)
	bosses.hand = mp if mp != "" else String(rng.pick("boss", ["pair", "two_pair", "three", "flush"]))
	module_offer = ""
	var left := []
	for id in Content.modules:
		if not id in modules:
			left.append(id)
	if not left.is_empty():
		module_offer = rng.pick("shop", left)


func start_round() -> Dictionary:
	if phase != "briefing":
		return fail()
	phase = "round"
	stasis_uid = -1
	hands_used = 0
	discards_used = 0
	round_types = []
	score = [0.0, 0]
	target = target_for(sector, stage).to_array()
	hands_left = maxi(1, stat("hands") + bonus_hands + (int(boss().v) if boss().get("rule", "") == "hands" else 0))
	discards_left = maxi(0, stat("discards") + bonus_discards)
	bonus_hands = 0
	bonus_discards = 0
	var ev := Scoring.fire(self, "round_start")
	draw = cards.keys()
	hand = []
	discard_pile = []
	rng.shuffle("deck", draw)
	if boss().get("rule", "") == "collapse":
		draw = draw.slice(0, maxi(10, ceili(draw.size() * (1.0 - boss().v))))
	_gravity_first()
	_pick_stasis()
	_refill()
	return {"ok": true, "events": ev}


## Gezogen wird vom Ende; Gravitationssiegel wandern stabil dorthin.
func _gravity_first() -> void:
	var a := []
	var g := []
	for id in draw:
		(g if cards[id].seal == "gravity" else a).append(id)
	draw = a + g


func _pick_stasis() -> void:
	stasis_uid = -1
	if boss().get("rule", "") in ["stasis", "core"] and anomalies.size() > 1:
		stasis_uid = anomalies[rng.below("boss", anomalies.size())].uid


func _refill() -> void:
	while hand.size() < hand_size() and not draw.is_empty():
		hand.append(draw.pop_back())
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
	if boss().get("rule", "") in ["rising", "core"] and not won_round():
		target = BigNumber.from_array(target).mulf(1.0 + boss().v).floored().to_array()
	if won_round():
		_win_round(res.events)
	elif hands_left <= 0:
		phase = "lost"
	else:
		_pick_stasis()
		_refill()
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
	discards_left -= 1
	var ev := Scoring.discard_cards(self, sel)
	discards_used += 1
	for id in sel:
		hand.erase(id)
		if cards.has(id):
			discard_pile.append(id)
	stats.discarded += sel.size()
	_refill()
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
	reward = {"base": b[stage] + (mini(sector / 3, 3) if was_boss else 0), "hands": hands_left, "gold": gold,
		"interest": mini(money / int(Content.balance.interest_per), stat("interest_cap")), "boss": was_boss}
	ev.append_array(Scoring.fire(self, "round_won"))
	if was_boss:
		bosses_beaten += 1
		stats.bosses.append(bosses.id)
		ev.append_array(Scoring.fire(self, "boss_defeated"))
	stasis_uid = -1
	draw = []
	hand = []
	discard_pile = []
	phase = "reward"


func reward_total() -> int:
	return int(reward.base) + int(reward.hands) + int(reward.gold) + int(reward.interest)


func collect_reward() -> Dictionary:
	if phase != "reward":
		return fail()
	earn(reward_total())
	reward = {}
	if stage == 2:
		if sector == int(Content.balance.sectors) and not endless:
			phase = "won"
			return {"ok": true}
		stage = 0
		sector += 1
		_setup_sector()
	else:
		stage += 1
	_enter_shop()
	return {"ok": true}


func continue_endless() -> Dictionary:
	if phase != "won":
		return fail()
	endless = true
	stage = 0
	sector += 1
	_setup_sector()
	_enter_shop()
	return {"ok": true}


func _enter_shop() -> void:
	phase = "shop"
	rerolls = 0
	Shop.stock(self, true)
	Scoring.fire(self, "shop_enter")
	new_probe()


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
	return {"ok": true}


func give_up() -> void:
	if phase != "won":
		phase = "lost"


static func fail(why := "invalid") -> Dictionary:
	return {"ok": false, "err": why, "events": []}


# ---------------------------------------------------------------- Bestand

func gain_anomaly(id: String) -> bool:
	if anomalies.size() >= slots():
		return false
	anomalies.append({"uid": next_id, "id": id, "n": 0.0, "val": 0})
	next_id += 1
	return true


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
	return true
