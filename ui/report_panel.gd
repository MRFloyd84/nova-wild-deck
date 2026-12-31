class_name ReportPanel
extends RefCounted
## Ausführlicher Bericht zum Durchlauf. Zeigt nur, was während des Spiels gemessen wurde.
##
## Beitrag einer Anomalie: um welchen Faktor hat sie den Zwischenstand Punkte × Multiplikator im Schnitt vergrößert,
## gemessen in der tatsächlichen Reihenfolge jeder Hand. Wiederholungen, Kopien und Resonanzen stehen getrennt,
## weil sich ihr Anteil keiner einzelnen Karte zurechnen lässt.


static func best_type(run: RunState) -> String:
	var out := ""
	var top := BigNumber.new()
	for h in run.stats.get("hand_points", {}):
		var v := BigNumber.from_array(run.stats.hand_points[h])
		if v.cmp(top) > 0:
			top = v
			out = h
	return out


## [[Kennung, mittlerer Faktor, Hände]] der Anomalien, größter Gesamtbeitrag zuerst
static func top(run: RunState, prefix := "a:") -> Array:
	var c: Dictionary = run.stats.get("contrib", {})
	var l := []
	for k in c:
		if k.begins_with(prefix) and c[k][1] > 0 and c[k][0] > 0.0: l.append([k.substr(2), c[k][0], c[k][1]])
	l.sort_custom(func(a, b): return a[1] > b[1] if a[1] != b[1] else a[0] < b[0])
	return l.map(func(x): return [x[0], pow(10.0, minf(x[1] / x[2], 300.0)), x[2]])


static func open(main: Main, run: RunState) -> void:
	var p := Ui.panel(Ui.CYAN)
	var v := Ui.vbox(10)
	p.add_child(v)
	v.add_child(Ui.label(T.t("report"), 30, Ui.CYAN, Ui.pixel))
	var h := Ui.hbox(34)
	var w := minf(1080.0, main.layer.size.x - 90)
	var sc := Ui.scroll(h)
	sc.custom_minimum_size = Vector2(w, minf(500, main.layer.size.y - 190))
	v.add_child(sc)
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 22)
	g.add_theme_constant_override("v_separation", 5)
	h.add_child(g)
	for r in rows(run):
		g.add_child(Ui.label(r[0], 18, Ui.DIM))
		g.add_child(Ui.label(r[1], 20, r[2], Ui.bold))
	var q := Ui.vbox(8)
	q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(q)
	q.add_child(Ui.label(T.t("rp_top"), 22, Ui.BONE, Ui.bold))
	var l := top(run)
	if l.is_empty(): q.add_child(Ui.rich("[color=#a294c8]%s[/color]" % T.t("rp_none"), 18))
	for x in l.slice(0, 5):
		var d: Dictionary = Content.anomalies[x[0]]
		var row := Ui.hbox(12)
		row.add_child(Ui.icon("an_" + x[0], Vector2(48, 48)))
		var t := Ui.rich("[b]%s[/b]\n%s" % [T.n(d), T.rich(T.t("rp_line") % [T.num(snappedf(x[1], 0.01)) if x[1] < 1e6 else T.big(BigNumber.of(x[1])), x[2]])], 18)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(t)
		q.add_child(row)
	q.add_child(Ui.rich("[color=#a294c8]%s[/color]" % T.t("rp_how"), 16))
	q.add_child(Ui.label(T.t("rp_mix"), 20, Ui.BONE, Ui.bold))
	var mix := []
	for x in top(run, "r:").slice(0, 3): mix.append("%s %s" % [T.n(Content.resonance[x[0]]), T.rich("<x>×%s</>" % T.num(snappedf(x[1], 0.01)))])
	var s := T.t("rp_again") % int(run.stats.get("again", 0))
	if not mix.is_empty(): s += "\n%s: %s" % [T.t("resonances"), ", ".join(mix)]
	q.add_child(Ui.rich(s, 18))
	var b := Ui.button(T.t("close"), Ui.LINE.lightened(0.3), 22, Vector2(150, 58))
	v.add_child(b)
	var pop := main.popup(p)
	b.pressed.connect(func(): main.close(pop))


## [Bezeichnung, Wert, Farbe]
static func rows(run: RunState) -> Array:
	var s := run.stats
	var o := [[T.t("deck"), T.n(Content.decks[run.deck_id]), Ui.BONE], [T.t("difficulty"), T.n(run.diff()), Color(run.diff().color)],
		[T.t("reached"), "%s %d" % [T.t("sector"), run.sector], Ui.BONE]]
	if run.endless:
		var ph := Endless.phase(run)
		o.append([T.t("phase"), T.n(ph) if not ph.is_empty() else T.t("m_endless"), Color(ph.get("color", "ffffff"))])
	var bt := best_type(run)
	o.append_array([[T.t("best_hand"), T.big_a(run.best_hand), Ui.CYAN], [T.t("best_mult"), T.big_a(run.best_mult, 1), Ui.ORANGE],
		[T.t("rp_type"), T.n(Content.hand[bt]) if bt != "" else "–", Ui.BONE],
		[T.t("rp_hands"), str(int(s.get("hands", 0))) if s.has("hands") else "–", Ui.BONE],
		[T.t("s_bosses"), str(run.bosses_beaten), Ui.CORAL], [T.t("s_earned"), str(s.earned), Ui.GOLD],
		[T.t("synergies"), ", ".join(run.seen_syn.map(func(x): return T.n(Content.synergy[x]))) if not run.seen_syn.is_empty() else "–", Color("c9a2ff")],
		[T.t("fusions"), ", ".join(s.get("fused", []).map(func(x): return T.n(Content.anomalies[x]))) if not s.get("fused", []).is_empty() else "–", Color("ff8fc0")],
		[T.t("s_time"), "%d:%02d h" % [int(run.playtime) / 3600, int(run.playtime) / 60 % 60], Ui.BONE], ["Seed", run.seed_text, Ui.DIM]])
	return o
