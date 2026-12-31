class_name Dock
extends Control
## Detailkarte unterhalb der Anomalien-Leiste. Anders als ein normales Fenster lässt sie die Leiste sichtbar und
## antippbar, damit Wechselwirkungen direkt an den eigenen Karten zu sehen sind. Liest nur.

const TOP := 226.0

var g: GameScreen
var kind := ""
var id := ""
var inst := {}
## {uid: [Beziehungen]} zu den eigenen Anomalien
var rel := {}
## Spielkarten, auf die die Anomalie anspricht, und gültige Ziele einer Verbrauchskarte
var cards := []
var aims := []
var picked := -1
var pop: Control
var info: RichTextLabel
var lines: Control
var buttons := []
var extra: Control


static func full() -> bool:
	return Meta.settings.syn >= 2


## Blendet aus, was der Spieler in den Einstellungen abgewählt hat.
static func wanted(r: Dictionary) -> Dictionary:
	var o := {}
	for u in r:
		var l: Array = r[u].filter(func(q): return (q.s > 0 or Meta.settings.syn_neg) and (q.k != "fusion" or Meta.settings.syn_fuse))
		if not l.is_empty(): o[u] = l
	return o


static func open(screen: GameScreen, k: String, i: String, b: Array, a := {}, x: Control = null) -> Dock:
	var d := Dock.new()
	d.g = screen
	d.kind = k
	d.id = i
	d.inst = a
	d.buttons = b
	d.extra = x
	var run := screen.run
	d.rel = wanted(Interplay.scan(run, i, a.get("uid", -1)) if k == "anomaly" else Interplay.scan_offer(run, k, i))
	if k == "anomaly" and run.phase == "round": d.cards = Interplay.matching(run, i, run.hand)
	if k == "consumable": d.aims = Interplay.targets(run, i)
	d._build()
	return d


func _build() -> void:
	var run := g.run
	var round_: bool = run.phase == "round"
	var lane := 16.0 if full() and not rel.is_empty() else 0.0
	var w := minf(1200.0, g.size.x - 8)
	var h := g.size.y - 212.0 - TOP - lane if round_ else minf(372.0, g.size.y - TOP - lane - 8)
	size = g.main.layer.size
	mouse_filter = MOUSE_FILTER_IGNORE
	var p := Ui.panel(ItemView.color(kind, id), Color(0.055, 0.025, 0.115, 0.98), 12)
	p.position = Vector2((g.size.x - w) / 2, TOP + lane)
	p.custom_minimum_size = Vector2(w, h)
	p.size = Vector2(w, h)
	add_child(p)
	var row := Ui.hbox(18)
	p.add_child(row)
	var z := 1.12 if round_ else 1.3
	var holder := Control.new()
	holder.custom_minimum_size = ItemView.SIZE * z
	var iv := ItemView.make(kind, id)
	iv.pivot_offset = Vector2.ZERO
	iv.home_scale = z
	iv.scale = Vector2(z, z)
	iv.mouse_filter = MOUSE_FILTER_IGNORE
	holder.add_child(iv)
	row.add_child(holder)
	var body := Ui.vbox(5)
	Screens.item_body(body, kind, id, run, inst, 0.0, 19 if round_ else 20, true)
	if extra: body.add_child(extra)
	var sc := Ui.scroll(body)
	sc.size_flags_stretch_ratio = 1.3
	row.add_child(sc)
	var side := Ui.vbox(6)
	side.custom_minimum_size.x = 420
	side.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(side)
	if Meta.settings.syn_count or run.phase == "round": side.add_child(Ui.rich("[b]%s[/b]" % SynText.counts(rel, not inst.is_empty()), 20))
	info = Ui.rich("", 17)
	side.add_child(Ui.scroll(info))
	_text()
	var br := Ui.hbox(8)
	side.add_child(br)
	for b in buttons + [[T.t("example"), Ui.CYAN, _example, true, true]] if kind == "anomaly" and CardInfo.example(id) != "" else buttons:
		var bt := Ui.button(b[0], b[1], 19, Vector2(100, 54))
		bt.size_flags_horizontal = SIZE_EXPAND_FILL
		bt.disabled = b.size() > 3 and not b[3]
		bt.pressed.connect(func():
			if b.size() <= 4: g.main.close(pop)
			b[2].call())
		br.add_child(bt)
	var cb := Ui.button(T.t("close"), Ui.LINE.lightened(0.3), 19, Vector2(100, 54))
	cb.size_flags_horizontal = SIZE_EXPAND_FILL
	cb.pressed.connect(func(): g.main.close(pop))
	br.add_child(cb)
	if full():
		lines = Control.new()
		lines.mouse_filter = MOUSE_FILTER_IGNORE
		lines.size = size
		lines.draw.connect(_lines)
		add_child(lines)
	# Leuchtende Handkarten bleiben hell, auch wenn sie gerade nicht wählbar sind
	pop = g.main.dock(self, _holes(), func(): g.unfocus(self), [Rect2(190, g.size.y - 210, g.size.x - 380, 210)] if not cards.is_empty() else [])


## Frei bleiben die Anomalien-Leiste und, wenn Zielkarten zu wählen sind, die Hand.
func _holes() -> Array:
	var o := [Rect2(0, 62, g.size.x, TOP - 64)]
	if g.run.phase == "round" and not aims.is_empty(): o.append(Rect2(190, g.size.y - 210, g.size.x - 380, 210))
	return o


func _exit_tree() -> void:
	if is_instance_valid(g): g.unfocus(self)


func _example() -> void:
	var q := Ui.panel(Ui.CYAN)
	var v := Ui.vbox(14)
	q.add_child(v)
	v.add_child(Ui.label("%s: %s" % [T.t("example"), T.n(Content.anomalies[id])], 26, Ui.CYAN, Ui.bold))
	v.add_child(Ui.rich(T.icons(CardInfo.example(id)), 23, 620))
	var b := Ui.button(T.t("close"), Ui.LINE.lightened(0.3), 22, Vector2(150, 58))
	v.add_child(b)
	var m := g.main
	var up := m.popup(q)
	b.pressed.connect(func(): m.close(up))


func me():
	if kind == "anomaly": return inst if not inst.is_empty() else {"id": id, "uid": -1}
	return T.n(ItemView.data(kind, id))


## Erklärung der angetippten Karte, im erweiterten Modus sonst alle, dazu Verkaufshinweis und Umfeld.
func _text() -> void:
	var run := g.run
	var o := []
	var i := run.anomaly_index(picked)
	if i >= 0 and rel.has(picked):
		o.append("[b]%s[/b]" % T.n(Content.anomalies[run.anomalies[i].id]))
		for r in rel[picked].slice(0, 4): o.append(SynText.full(r, me(), run.anomalies[i]))
	else:
		if not inst.is_empty() and kind == "anomaly" and run.can_sell(inst):
			var s := SynText.sale(run, inst.uid)
			if s != "": o.append("[color=#ff9fb0]%s[/color]" % s)
		if kind == "anomaly":
			for q in Interplay.context(run, id): o.append(SynText.context(q))
		if full():
			for a in run.anomalies:
				if rel.has(a.uid): o.append("[b]%s[/b]  %s" % [T.n(Content.anomalies[a.id]), SynText.full(Interplay.lead(rel[a.uid]), me(), a)])
		elif not rel.is_empty(): o.append("[color=#a294c8]%s[/color]" % T.t("syn_tap"))
		if not aims.is_empty(): o.append("[color=#5cf5c0]%s[/color]" % (T.t("syn_aims") % aims.size()))
		elif kind == "consumable" and int(Content.consumables[id].get("targets", 0)) > 0 and run.phase == "round": o.append("[color=#ff9fb0]%s[/color]" % T.t("syn_noaim"))
	info.text = T.rich("\n".join(o)).replace(" %", "\u00a0%")


## Eine Karte der Leiste wurde angetippt. Liefert false, wenn sie nichts mit der Auswahl zu tun hat.
func explain(uid: int) -> bool:
	if not rel.has(uid): return false
	picked = -1 if picked == uid else uid
	_text()
	info.get_parent().scroll_vertical = 0
	return true


## Verbindungen im erweiterten Modus: von der Auswahl zu jedem Partner, nur solange die Detailkarte offen ist.
func _lines() -> void:
	if rel.is_empty(): return
	var src: float = g.size.x / 2
	if not inst.is_empty() and g.anom_views.has(inst.get("uid", -1)): src = g.anom_views[inst.uid].home.x + 60
	var y := TOP + 6
	for u in rel:
		if not g.anom_views.has(u): continue
		var x: float = g.anom_views[u].home.x + 60
		var r := Interplay.lead(rel[u])
		var c := SynText.color(Interplay.tone(r))
		c.a = 1.0 if picked == u or picked < 0 else 0.35
		var pts := PackedVector2Array([Vector2(src, y), Vector2(x, y), Vector2(x, y - 14)])
		lines.draw_polyline(pts, Color(c, c.a * 0.25), 8)
		lines.draw_polyline(pts, c, 2.5)
		y += 2.0
	lines.draw_circle(Vector2(src, TOP + 6), 5, Ui.BONE)
