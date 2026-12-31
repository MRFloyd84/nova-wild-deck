class_name SynText
extends RefCounted
## Kurze Sätze zu den Beziehungen aus Interplay. {x} wirkt, {y} hat etwas davon.

const LINES := {
	"destroy+": ["{x} zerstört Karten. Das stärkt {y}.", "{x} destroys cards. That strengthens {y}."],
	"destroy-": ["{x} zerstört Karten. {y} braucht ein großes Deck.", "{x} destroys cards. {y} needs a large deck."],
	"material+": ["{x} verändert Karten. Das belohnt {y}.", "{x} modifies cards. {y} rewards that."],
	"strip-": ["{x} entfernt Modifikationen, die {y} braucht.", "{x} removes modifications that {y} needs."],
	"money+": ["{x} bringt Lumen für {y}.", "{x} earns lumen for {y}."],
	"money-": ["{x} kostet Lumen, die {y} braucht.", "{x} costs lumen that {y} needs."],
	"discards+": ["{x} gibt mehr Abwürfe. Das hilft {y}.", "{x} grants more discards. That helps {y}."],
	"discards-": ["{x} kostet Abwürfe, die {y} braucht.", "{x} costs discards that {y} needs."],
	"hands+": ["{x} gibt mehr Hände. Das hilft {y}.", "{x} grants more hands. That helps {y}."],
	"hands-": ["{x} kostet Hände, die {y} braucht.", "{x} costs hands that {y} needs."],
	"hand_size+": ["{x} gibt mehr Handkarten. Das hilft {y}.", "{x} gives you a larger hand. That helps {y}."],
	"hand_size-": ["{x} kostet Handkarten, die {y} braucht.", "{x} shrinks the hand that {y} needs."],
	"luck+": ["{x} verdoppelt die Chance von {y}.", "{x} doubles the odds of {y}."],
	"luck-": ["{x} verdoppelt auch das Risiko, dass {y} zerfällt.", "{x} also doubles the risk that {y} decays."],
	"copies+": ["{x} vergrößert dein Deck. Das stärkt {y}.", "{x} grows your deck. That strengthens {y}."],
	"copies-": ["{x} vergrößert dein Deck. Das schwächt {y}.", "{x} grows your deck. That weakens {y}."],
	"offline+": ["{x} schaltet Anomalien ab. {y} zählt sie mit.", "{x} switches anomalies off. {y} counts them."],
	"cursed+": ["{x} ist verflucht. Das stärkt {y}.", "{x} is cursed. That strengthens {y}."],
	"slot-": ["{x} belegt einen Platz. {y} braucht freie Plätze.", "{x} takes up a slot. {y} needs free slots."],
	"slot+": ["{x} schafft einen freien Platz. Das stärkt {y}.", "{x} opens up a slot. That strengthens {y}."],
	"points+": ["{x} bringt Punkte, die {y} teilweise speichert.", "{x} adds points that {y} partly stores."],
	"kind:evolution+": ["{y} wächst mit jeder Evolutionskarte.", "{y} grows with every evolution card."],
	"amp": ["{x} verstärkt {y} um {0} %.", "{x} boosts {y} by {0}%."],
	"sun": ["{x} verstärkt die Vorteile von {y} um {0} %.", "{x} boosts the benefits of {y} by {0}%."],
	"copy": ["{y} kopiert die Fähigkeit von {x}.", "{y} copies the ability of {x}."],
	"alt": ["{y} kopiert {x} jede zweite Hand, um {0} % verstärkt.", "{y} copies {x} every other hand, boosted by {0}%."],
	"ghost": ["Verkaufst du {x}, spielt {y} die Fähigkeit weiter.", "If you sell {x}, {y} keeps playing its ability."],
	"recall": ["{x} merkt sich Kombinationen. {y} zählt dadurch öfter.", "{x} remembers hand types. {y} counts more often."],
	"again": ["{x} löst Karten erneut aus. {y} wirkt dann noch einmal.", "{x} retriggers cards. {y} then works again."],
	"reso_count": ["Eine Resonanz mit {x} stärkt {y} zusätzlich.", "A resonance with {x} strengthens {y} further."],
	"reso_twice": ["{x} verdoppelt diese Resonanz.", "{x} doubles this resonance."],
	"reso_grow": ["Durch die Resonanz wächst {y} doppelt so stark.", "The resonance makes {y} grow twice as fast."],
	"evo_destroy": ["{x} bringt die Entwicklung von {y} voran.", "{x} advances the evolution of {y}."],
	"evo_reso": ["Die Resonanz zählt für die Entwicklung von {y}.", "The resonance counts towards the evolution of {y}."],
	"fusion": ["Fusion in der Werkstatt möglich.", "Can be fused in the workshop."],
	"sh_destroyed": ["Beide profitieren von Kartenzerstörung.", "Both benefit from destroyed cards."],
	"sh_modified": ["Beide belohnen veränderte Karten.", "Both reward modified cards."],
	"sh_first_hand": ["Beide wirken in der ersten Hand.", "Both work on the first hand."],
	"sh_last_hand": ["Beide wirken in der letzten Hand.", "Both work on the final hand."],
	"sh_single": ["Beide belohnen eine einzeln gespielte Karte.", "Both reward playing a single card."],
	"sh_variety": ["Beide belohnen wechselnde Kombinationen.", "Both reward varied hand types."],
	"sh_repeat": ["Beide belohnen wiederholte Kombinationen.", "Both reward repeated hand types."],
	"sh_early": ["Beide belohnen einen frühen Rundensieg.", "Both reward winning a round early."],
	"sh_saving": ["Beide belohnen gesparte Abwürfe.", "Both reward unused discards."],
	"sh_hand": ["Beide belohnen dieselbe Kombination.", "Both reward the same hand type."],
	"sh_flush": ["Ein Flush in der richtigen Farbe löst beide aus.", "A flush in the right suit triggers both."],
	"sh_card": ["Beide belohnen dieselben Karten.", "Both reward the same cards."],
	"sh_sale": ["Beide profitieren vom Verkauf einer Anomalie.", "Both benefit from selling an anomaly."],
	"bad_high": ["Mit {x} zählen hohe Karten nicht. {y} braucht sie.", "With {x} high cards do not score. {y} needs them."],
	"bad_parity": ["Eine verlangt Bildkarten, die andere verbietet sie.", "One needs face cards, the other forbids them."],
	"bad_repeat": ["Eine will Wiederholungen, die andere Abwechslung.", "One wants repeats, the other wants variety."],
	"bad_discard": ["Eine will Abwürfe, die andere will sie sparen.", "One wants discards, the other wants to save them."],
	"bad_last": ["Eine wirkt in der letzten Hand, die andere will früher gewinnen.", "One works on the final hand, the other wants to win earlier."],
	"bad_mute": ["{x} schaltet {y} ab, solange sie rechts daneben liegt.", "{x} switches {y} off while it sits to its right."],
	"bad_jam": ["{x} schaltet {y} in jeder zweiten Hand ab.", "{x} switches {y} off every other hand."],
	"level": ["Stärkt die Kombination, die {y} belohnt.", "Strengthens the hand type that {y} rewards."],
	"suit": ["Mehr passende Karten für {y}.", "More matching cards for {y}."],
	"to_flush": ["Macht Flushes für {y} leichter.", "Makes flushes easier for {y}."],
	"holo_suit": ["Die Karte zählt als jede Farbe, auch für {y}.", "The card counts as every suit, also for {y}."],
	"wild_rank": ["Die Karte zählt als jeder Wert, auch für {y}.", "The card counts as every rank, also for {y}."]}

const COLORS := {"green": "6dff9e", "reso": "2fe6ff", "fusion": "c77dff", "gold": "ffd84d", "red": "ff4a5c", "grey": "9a90b8"}
const STATES := {"on": ["AKTIV", "ACTIVE"], "can": ["MÖGLICH", "POSSIBLE"], "if": ["BEDINGT", "CONDITIONAL"], "no": ["BLOCKIERT", "BLOCKED"]}
const WHY := {"off": ["Eine der beiden ist gerade abgeschaltet", "One of them is switched off right now"], "mute": ["Tote Frequenz schaltet eine der beiden ab", "Dead Frequency switches one of them off"],
	"boss": ["Boss-Regel aktiv", "Boss rule active"], "system": ["Systemanomalie aktiv", "System anomaly active"]}
const CONTEXT := {"reach": ["Wirkt auf {0} von {1} Karten in deinem Deck.", "Works on {0} of {1} cards in your deck."], "deck_curse": ["Dein Fluchdeck gibt dafür zusätzlich <x>×{0} Multiplikator</>.", "Your Cursed Deck adds <x>×{0} multiplier</> for it."],
	"deck_sealed": ["Dein Deck löst neue Karten sofort auf.", "Your deck dissolves new cards at once."], "boss_face": ["Der Boss dieses Sektors wertet keine Bildkarten.", "This sector's boss does not score face cards."],
	"boss_suit": ["Der Boss dieses Sektors wertet {suit} nicht.", "This sector's boss does not score {suit}."], "boss_reso": ["Der Boss dieses Sektors verhindert Resonanzen.", "This sector's boss prevents resonances."],
	"boss_copy": ["Der Boss dieses Sektors blockiert Kopien.", "This sector's boss blocks copies."]}


static func p(a: Array) -> String:
	return a[0] if T.de() else a[1]


static func color(tone: String) -> Color:
	return Color(COLORS[tone])


static func name_of(q) -> String:
	return q if q is String else T.n(Content.anomalies[q.id])


## Satz ohne Zustand. a und b: Anomalie-Instanzen oder Namen.
static func line(r: Dictionary, a, b) -> String:
	var x := name_of(a if r.from != 1 else b)
	var y := name_of(b if r.from != 1 else a)
	match r.key:
		"reso":
			var d: Dictionary = Content.resonance[r.args[0]]
			return "[color=#2fe6ff]%s %s:[/color] %s" % [T.t("resonance"), T.n(d), T.desc(d)]
		"secret":
			var s: Dictionary = Content.synergy[r.args[0]]
			return "[color=#c9a2ff]%s:[/color] %s" % [T.n(s), T.desc(s)]
		"fusion":
			if r.args[0] in Meta.found.fusions: return p(["Fusion zu %s in der Werkstatt möglich.", "Can be fused into %s in the workshop."]) % T.n(Content.anomalies[r.args[0]])
	var key: String = "evo_destroy" if r.key in ["evo_money", "evo_hands"] else r.key
	if not LINES.has(key): return ""
	return p(LINES[key]).replace("{x}", x).replace("{y}", y).replace("{0}", T.num(r.args[0]) if not r.args.is_empty() and not r.args[0] is String else "")


## Zustand als farbiges Wort, dazu die fehlende Voraussetzung
static func state(r: Dictionary) -> String:
	var need := ""
	match r.st:
		"no": need = p(WHY.get(r.get("why", "off"), WHY.off))
		"can":
			if r.k == "fusion": need = p(["Werkstatt nötig", "needs the workshop"])
			elif r.get("now", false): need = p(["liegt nach dem Kauf daneben", "sits next to it after buying"])
			elif r.pos == "adj": need = p(["direkt nebeneinander platzieren", "place them side by side"])
			elif r.pos == "right": need = p(["direkt rechts daneben platzieren", "place it directly to the right"])
		"if": need = conditions(r.c)
	if r.k == "fusion" and r.st == "on": need = p(["Werkstatt ist offen", "the workshop is open"])
	if r.get("via", false): need = p(["über den Bauplan", "through the Masterplan"])
	var col := "red" if r.s < 0 else {"on": "green", "can": "reso", "if": "gold", "no": "grey"}[r.st] as String
	return "[color=#%s]%s[/color]%s" % [COLORS[col], p(STATES[r.st]), ("[color=#a294c8]: %s[/color]" % need) if need != "" else ""]


static func full(r: Dictionary, a, b) -> String:
	return "%s\n%s" % [line(r, a, b), state(r)]


## Kurzform einer Bedingungsliste, höchstens drei Teile
static func conditions(c: Array) -> String:
	var o := []
	for q in c:
		var t := condition(q)
		if t != "" and not t in o: o.append(t)
	return ", ".join(o.slice(0, 3))


static func condition(q: Array) -> String:
	match q[0]:
		"contains": return p(["spiele %s", "play a %s"]) % T.n(Content.hand[q[1]])
		"earlier": return p(["%s in dieser Runde schon gespielt", "%s already played this round"]) % T.n(Content.hand[q[1]])
		"suit": return p(["werte %s", "score %s"]) % T.suit(q[1])
		"face": return p(["Bildkarten", "face cards"])
		"rank", "rank_in": return p(["Werte %s", "ranks %s"]) % rank_list(q.slice(1))
		"material": return p(["Karte mit Material", "card with a material"])
		"modified": return p(["veränderte Karte", "modified card"])
		"first_hand": return p(["erste Hand", "first hand"])
		"last_hand": return p(["letzte Hand", "final hand"])
		"same_hand": return p(["Kombination wiederholen", "repeat the hand type"])
		"diff_hand", "fresh", "new_type_round": return p(["andere Kombination", "different hand type"])
		"favorite": return p(["meistgespielte Kombination", "most played hand type"])
		"first_discard": return p(["erster Abwurf", "first discard"])
		"discard_count": return p(["genau %d Karte abwerfen", "discard exactly %d card"]) % q[1]
		"played_count": return p(["genau 1 Karte spielen", "play exactly 1 card"]) if q[1] == 1 else p(["genau %d Karten spielen", "play exactly %d cards"]) % q[1]
		"scored_count": return p(["genau %d gewertete Karten", "exactly %d scored cards"]) % q[1]
		"first": return p(["erste gewertete Karte", "first scored card"])
		"index_max": return p(["erste %d gewertete Karten", "first %d scored cards"]) % q[1]
		"round_card_max": return p(["erste %d Karten der Runde", "first %d cards of the round"]) % q[1]
		"every": return p(["jede %d. gewertete Karte", "every %d. scored card"]) % q[1]
		"hands_left_min": return p(["Sieg mit mindestens %d übrigen Händen", "win with at least %d hands left"]) % q[1] if q[1] > 1 else p(["Sieg vor der letzten Hand", "win before the final hand"])
		"no_discards_used": return p(["nicht abwerfen", "no discards used"])
		"stack_min": return p(["ab %d Masse", "from %d mass"]) % q[1]
		"deck_min": return p(["mindestens %d Karten im Deck", "at least %d cards in the deck"]) % q[1]
		"chance": return p(["Chance %d:%d", "chance %d:%d"]) % [q[1], q[2]]
		"destroying": return p(["Karten zerstören", "destroy cards"])
		"sold": return p(["erst nach einem Verkauf", "only after a sale"])
		"active": return p(["Sieg mit %d aktiven Resonanzen", "win with %d active resonances"]) % q[1]
	return ""


static func rank_list(l: Array) -> String:
	return ", ".join(l.map(func(v): return T.rank(v)))


static func context(q: Array) -> String:
	var t := T.rich(p(CONTEXT[q[1]]))
	for i in q[2].size():
		if q[1] == "boss_suit": t = t.replace("{suit}", T.suit(q[2][i]))
		t = t.replace("{%d}" % i, T.num(q[2][i]))
	return ("[color=#%s]%s[/color] " % [COLORS.red, "!"] if q[0] < 0 else "") + t


## „2 mögliche Synergien“ und was sonst zählt
static func counts(rel: Dictionary, owned: bool) -> String:
	var c := Interplay.count(rel)
	var o := []
	var add := func(n: int, one: Array, many: Array, col: String) -> void:
		if n > 0: o.append("[color=#%s]%s[/color]" % [COLORS[col], p(one) if n == 1 else p(many) % n])
	if owned: add.call(c.syn, ["1 Wechselwirkung", "1 interaction"], ["%d Wechselwirkungen", "%d interactions"], "green")
	else: add.call(c.syn, ["1 mögliche Synergie", "1 possible synergy"], ["%d mögliche Synergien", "%d possible synergies"], "green")
	add.call(c.fusion, ["1 Fusion", "1 fusion"], ["%d Fusionen", "%d fusions"], "fusion")
	add.call(c.reso, ["1 Resonanz", "1 resonance"], ["%d Resonanzen", "%d resonances"], "reso")
	if Meta.settings.syn_neg: add.call(c.bad, ["1 Konflikt", "1 conflict"], ["%d Konflikte", "%d conflicts"], "red")
	return "  ".join(o.map(func(x): return x.replace("color=", "\u0001").replace(" ", "\u00a0").replace("\u0001", "color="))) if not o.is_empty() else "[color=#a294c8]%s[/color]" % p(["Keine Wechselwirkung mit deinen Anomalien", "No interaction with your anomalies"])


## Zeilen zu einem Unterschied in der Anordnung
static func change(q: Dictionary, plus: bool) -> String:
	if q.get("s", 1) < 0: plus = not plus
	var col: String = COLORS["reso" if q.k == "reso" else "green"] if plus else COLORS.red
	var nm := T.n(Content.anomalies[q.id]) if q.k != "reso" else ""
	var t := ""
	match q.k:
		"reso": t = "%s %s" % [T.t("resonance"), T.n(Content.resonance[q.id])]
		"amp": t = p(["%s verstärkt", "%s boosted"]) % nm
		"copy": t = p(["%s kopiert %s", "%s copies %s"]) % [nm, T.n(Content.anomalies[q.of])]
		"mute", "jam":
			t = p(["%s arbeitet wieder", "%s works again"]) % nm if plus else (p(["%s fällt aus", "%s goes offline"]) if q.k == "mute" else p(["%s fällt jede zweite Hand aus", "%s goes offline every other hand"])) % nm
			return "[color=#%s]%s %s[/color]" % [col, "+" if plus else "–", t]
	return "[color=#%s]%s %s[/color]" % [col, "+" if plus else "–", t]


## Kurzer Hinweis vor dem Verkauf
static func sale(run: RunState, uid: int) -> String:
	var s := Interplay.sale(run, uid)
	var o := []
	var rl: Array = s.lose.filter(func(q): return q.k == "reso")
	if rl.size() == 1: o.append(p(["Der Verkauf beendet die Resonanz %s.", "Selling ends the resonance %s."]) % T.n(Content.resonance[rl[0].id]))
	elif rl.size() > 1: o.append(p(["Durch den Verkauf gehen %d aktive Resonanzen verloren.", "Selling loses %d active resonances."]) % rl.size())
	var other: int = s.lose.filter(func(q): return not q.k in ["reso", "mute", "jam"]).size() + s.active.size()
	if other > 0: o.append(p(["Weitere aktive Wechselwirkungen, die enden: %d.", "Other active interactions that end: %d."]) % other)
	var g: Array = s.gain.filter(func(q): return q.k == "reso")
	if not g.is_empty(): o.append(p(["Dafür entsteht: %s.", "In return you get: %s."]) % ", ".join(g.map(func(q): return T.n(Content.resonance[q.id]))))
	if not s.fusion.is_empty() and Meta.settings.syn_fuse: o.append(p(["Sie ermöglicht momentan eine Fusion.", "It currently enables a fusion."]))
	return " ".join(o)
