class_name AnalysisPanel
extends RefCounted
## Zeigt die Berechnung der letzten Hand aus den echten Wertungsdaten.

static var steps := false


## Text eines Beitrags: "+20 Punkte", "+5 Multiplikator", "×2 Multiplikator"
static func effect(l: Dictionary) -> String:
	var de := T.de()
	match l.k:
		"points": return "<p>%s%s %s</>" % ["+" if l.v >= 0 else "", T.num(l.v), "Punkte" if de else "points"]
		"card_bonus": return "<p>+%s %s</>" % [T.num(l.v), "Punkte (dauerhaft)" if de else "points (permanent)"]
		"xpoints": return "<p>×%s %s</>" % [T.num(l.v), "Punkte" if de else "points"]
		"mult": return "<m>%s%s %s</>" % ["+" if l.v >= 0 else "", T.num(l.v), T.mult()]
		"xmult": return "<x>×%s %s</>" % [T.num(l.v), T.mult()]
		"money": return "<l>%s%d Lumen</>" % ["+" if l.v > 0 else "", int(l.v)]
		"again": return "<g>%s</>" % ("erneut ausgelöst" if de else "triggered again")
		"debuffed": return "<o>%s</>" % T.t("an_deb")
		"level": return "<g>%s +1</>" % T.t("level")
		"grow": return "<g>%s%s</>" % [T.t("an_grow"), " +" + T.num(l.v)] if l.v > 0 else "<g>%s</>" % ("speichert Punkte" if de else "stores points")
		"reset": return "<b>%s</>" % T.t("reset")
		"tax": return "<b>-1 %s</>" % T.t("discard")
		"blocked": return "<b>%s</>" % T.t("no_points")
	return ""


static func source(src: String, card: int, ctx: Dictionary) -> String:
	if src.begins_with("a:"): return T.n(Content.anomalies[ctx.anoms[int(src.substr(2))]]) if ctx.anoms.has(int(src.substr(2))) else "?"
	if src.begins_with("r:"):
		var i := int(src.substr(2))
		return ("Resonanz " if T.de() else "Resonance ") + (T.n(Content.resonance[ctx.links[i]]) if i < ctx.links.size() and ctx.links[i] != "" else "")
	if src.begins_with("b:"): return ("Brücke " if T.de() else "Bridge ") + (T.n(Content.resonance[ctx.bridges[int(src.substr(2))]]) if ctx.get("bridges", {}).has(int(src.substr(2))) else "")
	if src == "deck": return T.n(Content.decks[ctx.deck]) if ctx.has("deck") else "Deck"
	if src.begins_with("s:"): return ("Synergie " if T.de() else "Synergy ") + T.n(Content.synergy[src.substr(2)])
	if src == "boss": return T.n(Content.bosses[ctx.boss]) if Content.bosses.has(ctx.boss) else "Boss"
	if src == "global": return T.t("perm")
	if card >= 0 and ctx.cards.has(card): return "%s %s" % [T.suit(ctx.cards[card].s), T.rank(ctx.cards[card].r)]
	return "Karten" if T.de() else "Cards"


static func overview(log: Dictionary) -> String:
	var o := []
	for s in Analysis.summary(log): o.append("[b]%s[/b]   %s" % [T.t("card_values") if s.src == "" else source(s.src, -1, log.ctx), parts(s)])
	return T.icons(T.rich("\n".join(o)))


## Alle Beiträge einer Quelle in einer Zeile
static func parts(s: Dictionary) -> String:
	var e := []
	if s.points != 0.0: e.append(effect({"k": "points", "v": s.points}))
	if s.xp != 1.0: e.append(effect({"k": "xpoints", "v": s.xp}))
	if s.mult != 0.0: e.append(effect({"k": "mult", "v": s.mult}))
	if s.x != 1.0: e.append(effect({"k": "xmult", "v": s.x}))
	if s.money != 0.0: e.append(effect({"k": "money", "v": s.money}))
	if s.again > 0: e.append("<g>%s</>" % (T.t("an_again") % s.again))
	if s.grow != 0.0: e.append(effect({"k": "grow", "v": s.grow}))
	return ", ".join(e)


static func sequence(log: Dictionary) -> String:
	var o := []
	var i := 0
	for l in log.lines:
		i += 1
		if i > 120:
			o.append("…")
			break
		var line := "[color=#a294c8]%d.[/color] [b]%s[/b]   %s" % [i, source(l.src, l.card, log.ctx), effect(l)]
		if l.k in ["points", "mult", "xmult", "xpoints", "card_bonus", "level"]: line += "   [color=#a294c8]>  %s × %s[/color]" % [T.big_a(l.P), T.big_a(l.M, 2)]
		o.append(line)
	return T.icons(T.rich("\n".join(o)))


static func head(log: Dictionary) -> String:
	return T.rich("[b]%s[/b], %s %d: <p>%s %s</> × <m>%s</>" % [T.n(Content.hand[log.hand]), T.t("level"), log.lvl, T.big_a(log.base[0]), "Punkte" if T.de() else "points", T.big_a(log.base[1], 2)])


static func foot(log: Dictionary) -> String:
	if log.blocked: return "[color=#ff5a6e]%s[/color]" % T.t("an_none")
	return T.rich("[b]%s:[/b] <p>%s</> × <m>%s</> = <c>%s %s</>" % [T.t("result"), T.big_a(log.final[0]), T.big_a(log.final[1], 2), T.big_a(log.final[2]), "Punkte" if T.de() else "points"])


static func open(main: Main, log: Dictionary) -> void:
	var p := Ui.panel(Ui.CYAN)
	var v := Ui.vbox(10)
	p.add_child(v)
	var top := Ui.hbox(12)
	v.add_child(top)
	var tl := Ui.label(T.t("an_title"), 30, Ui.CYAN, Ui.pixel)
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(tl)
	var w := minf(860, main.layer.size.x - 90)
	v.add_child(Ui.rich(head(log), 22, w))
	var body := Ui.rich("", 20)
	var sc := Ui.scroll(body)
	sc.custom_minimum_size = Vector2(w, minf(330, main.layer.size.y - 330))
	var tabs := []
	var show := func():
		body.text = sequence(log) if steps else overview(log)
		for i in 2: Ui.paint(tabs[i], Ui.CYAN if steps == (i == 1) else Ui.LINE.lightened(0.2))
	for i in 2:
		var b := Ui.button(T.t("an_steps" if i else "an_sum"), Ui.CYAN, 19, Vector2(150, 50))
		b.pressed.connect(func():
			steps = i == 1
			show.call())
		tabs.append(b)
		top.add_child(b)
	v.add_child(sc)
	v.add_child(Ui.rich(foot(log), 25, w))
	var c := Ui.button(T.t("close"), Ui.LINE.lightened(0.3), 22, Vector2(150, 58))
	v.add_child(c)
	show.call()
	var pop := main.popup(p)
	c.pressed.connect(func(): main.close(pop))
