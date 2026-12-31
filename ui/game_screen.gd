class_name GameScreen
extends Control
## Spielansicht. Zeigt den Zustand aus RunState und spielt Ereignislisten als Animation ab.

var main: Main
var run: RunState
var busy := false
var skip := false
var sel := []
var hand_views := {}
var order := []
var played_views := []
var anom_views := {}
var link_views := []
var cons_views := []

var l_sector: Label
var l_score: Label
var l_target: Label
var beam: Beam
var lumen_box: HBoxContainer
var rail: Control
var table: Control
var fx: Control
var readout: Control
var l_hand: Label
var l_p: Label
var l_m: Label
var row_pm: Control
var box_p: PanelContainer
var box_m: PanelContainer
var l_prev: Label
var b_play: Button
var b_disc: Button
var b_rank: Button
var b_suit: Button
var b_deck: Button
var b_menu: Button
var b_an: Button
var banner: SignalBanner
## Symbole der aktiven Systemanomalien
var chips: HBoxContainer
var boss_box: PanelContainer
var boss_text: RichTextLabel
var boss_icon: TextureRect
var sheet: PanelContainer
var sheet_phase := ""
var sheet_views := []
var shown_score := BigNumber.new()
var pitch := 0
var sheet_tween: Tween
var asst := PokerAssistant.new()
var asst_panel: AssistPanel
var l_tip: Label
## Im erweiterten Modus gewählte Kombination und Variante
var combo := ""
var variant := 0
var tip := {}


func _ready() -> void:
	run = main.run
	_build()
	layout()
	sync(true)
	if not Meta.settings.tutorial:
		Meta.settings.tutorial = true
		Meta.save()
		_welcome()


func _process(dt: float) -> void:
	if not run.phase in ["won", "lost"]: run.playtime += dt
	# Nur solange eine neue Lage noch nicht fertig gerechnet ist, höchstens 3 ms je Bild
	if not asst.done and not busy and Meta.settings.assist > 0 and run.phase == "round" and asst.run == run:
		if asst.work(): _show_tip()
	# Container wachsen beim Umbruch kurz über ihr Ziel hinaus; hier wird die Größe gehalten.
	if sheet.visible:
		sheet.size = Vector2(size.x, size.y - 228)


## Erster Start: Regeln lesen oder gleich mitmachen.
func _welcome() -> void:
	var p := Ui.panel(Ui.AMBER)
	var v := Ui.vbox(16)
	p.add_child(v)
	v.add_child(Ui.label(T.t("learn"), 34, Ui.AMBER, Ui.pixel))
	v.add_child(Ui.rich(T.t("learn_d"), 22, 560))
	var h := Ui.hbox(12)
	v.add_child(h)
	var pop := [null]
	for k in [["learn", Ui.MINT, func(): main.go("learn")], ["help", Ui.CYAN, _help], ["skip", Ui.LINE.lightened(0.35), func(): pass]]:
		var b := Ui.button(T.t(k[0]), k[1], 22, Vector2(180, 64))
		b.pressed.connect(func():
			main.close(pop[0])
			k[2].call())
		h.add_child(b)
	pop[0] = main.popup(p)


func _help() -> void:
	var p := Ui.panel(Ui.AMBER)
	var v := Ui.vbox(12)
	p.add_child(v)
	v.add_child(Ui.label(T.t("help"), 32, Ui.AMBER, Ui.pixel))
	var s := Ui.scroll(Ui.rich(T.help(), 21))
	s.custom_minimum_size = Vector2(minf(900, size.x - 120), 440)
	v.add_child(s)
	var b := Ui.button(T.t("next"), Ui.AMBER)
	v.add_child(b)
	var pop := main.popup(p)
	b.pressed.connect(func(): main.close(pop))


# ---------------------------------------------------------------- Aufbau

func _build() -> void:
	b_menu = Ui.button("II", Ui.LINE.lightened(0.35), 24, Vector2(64, 56))
	b_menu.pressed.connect(pause)
	add_child(b_menu)
	l_sector = Ui.label("", 21, Ui.BONE, Ui.bold)
	Ui.outline(l_sector)
	add_child(l_sector)
	beam = Beam.new()
	add_child(beam)
	l_score = Ui.label("0", 38, Ui.BONE, Ui.pixel)
	Ui.outline(l_score)
	add_child(l_score)
	l_target = Ui.label("", 23, Ui.DIM.lightened(0.2), Ui.bold)
	Ui.outline(l_target)
	l_target.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(l_target)
	lumen_box = Ui.lumen(0, 36)
	add_child(lumen_box)
	rail = Control.new()
	rail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rail)
	table = Control.new()
	table.mouse_filter = Control.MOUSE_FILTER_IGNORE
	table.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(table)

	boss_box = Ui.panel(Ui.CORAL, Color("24081c"), 10)
	boss_box.mouse_filter = Control.MOUSE_FILTER_STOP
	var bh := Ui.hbox(10)
	bh.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_icon = Ui.icon("boss_core", Vector2(64, 64))
	bh.add_child(boss_icon)
	boss_text = Ui.rich("", 18)
	boss_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bh.add_child(boss_text)
	boss_box.add_child(bh)
	boss_box.gui_input.connect(func(e):
		if e is InputEventMouseButton and not e.pressed:
			Screens.item_popup(main, "boss", run.bosses.id, [], run))
	table.add_child(boss_box)

	readout = Ui.vbox(4)
	readout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	table.add_child(readout)
	l_hand = Ui.label("", 26, Ui.BONE, Ui.bold)
	Ui.outline(l_hand)
	l_hand.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	readout.add_child(l_hand)
	var rh := Ui.hbox(10)
	rh.alignment = BoxContainer.ALIGNMENT_CENTER
	readout.add_child(rh)
	row_pm = rh
	box_p = _num_box(Ui.CYAN)
	l_p = box_p.get_child(0)
	box_m = _num_box(Ui.ORANGE)
	l_m = box_m.get_child(0)
	rh.add_child(box_p)
	rh.add_child(Ui.label("×", 32, Ui.BONE, Ui.pixel))
	rh.add_child(box_m)
	l_prev = Ui.label("", 22, Ui.AMBER, Ui.bold)
	Ui.outline(l_prev)
	l_prev.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	table.add_child(l_prev)
	l_tip = Ui.label("", 20, Color("c9a2ff"), Ui.bold)
	Ui.outline(l_tip)
	l_tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	table.add_child(l_tip)
	asst_panel = AssistPanel.new()
	asst_panel.visible = false
	asst_panel.chosen.connect(func(h):
		combo = h
		variant = 0
		_show_tip())
	asst_panel.stepped.connect(func(d):
		variant += d
		_show_tip())
	asst_panel.applied.connect(_apply_tip)
	table.add_child(asst_panel)

	b_disc = Ui.button("", Ui.CORAL, 23, Vector2(186, 108))
	b_disc.pressed.connect(_on_discard)
	table.add_child(b_disc)
	b_play = Ui.button("", Ui.AMBER, 23, Vector2(186, 108))
	b_play.pressed.connect(_on_play)
	table.add_child(b_play)
	b_rank = Ui.button(T.t("rank"), Ui.LINE.lightened(0.35), 19, Vector2(89, 58))
	b_rank.pressed.connect(func(): _sort("rank"))
	table.add_child(b_rank)
	b_suit = Ui.button(T.t("suit"), Ui.LINE.lightened(0.35), 19, Vector2(89, 58))
	b_suit.pressed.connect(func(): _sort("suit"))
	table.add_child(b_suit)
	b_an = Ui.button(T.t("analysis"), Ui.CYAN, 18, Vector2(186, 48))
	b_an.pressed.connect(func(): if not busy and not main.last_log.is_empty(): AnalysisPanel.open(main, main.last_log))
	table.add_child(b_an)
	b_deck = Ui.button("", Ui.LINE.lightened(0.35), 19, Vector2(186, 58))
	b_deck.pressed.connect(deck_view)
	table.add_child(b_deck)

	sheet = Ui.panel(Ui.LINE, Color(0.055, 0.025, 0.115, 0.95), 16)
	sheet.visible = false
	add_child(sheet)
	fx = Control.new()
	fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fx)
	banner = SignalBanner.new()
	add_child(banner)
	chips = Ui.hbox(4)
	add_child(chips)


func _num_box(col: Color) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Ui.box(col.lerp(Ui.BG, 0.8), col, 2, 8, 6))
	p.custom_minimum_size = Vector2(170, 52)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := Ui.label("0", 34, col.lightened(0.25), Ui.pixel)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	p.add_child(l)
	return p


func layout() -> void:
	var w := size.x
	var h := size.y
	b_menu.position = Vector2(0, 4)
	b_menu.size = Vector2(64, 56)
	l_sector.position = Vector2(80, 4)
	l_score.position = Vector2(w * 0.27, -4)
	beam.position = Vector2(w * 0.27, 46)
	beam.size = Vector2(w * 0.50, 14)
	l_target.position = Vector2(w * 0.27 + w * 0.5 - 300, 12)
	l_target.size = Vector2(300, 30)
	lumen_box.position = Vector2(w - 150, 8)
	lumen_box.size = Vector2(150, 44)
	chips.position = Vector2(w * 0.77 + 12, 6)
	rail.position = Vector2(0, 76)
	rail.size = Vector2(w, 142)
	boss_box.position = Vector2(0, 234)
	boss_box.size = Vector2(minf(370, w * 0.29), 100)
	readout.size = Vector2(420, 90)
	readout.position = Vector2((w - 420) / 2, 226)
	l_prev.size = Vector2(500, 30)
	l_prev.position = Vector2((w - 500) / 2, 322)
	l_tip.size = Vector2(500, 28)
	l_tip.position = Vector2((w - 500) / 2, 356)
	asst_panel.position = Vector2(w - 384, 230)
	asst_panel.size = Vector2(384, h - 452)
	asst_panel.custom_minimum_size = asst_panel.size
	var by := h - 116
	b_disc.position = Vector2(0, by)
	b_play.position = Vector2(w - 186, by)
	b_rank.position = Vector2(0, by - 68)
	b_suit.position = Vector2(97, by - 68)
	b_deck.position = Vector2(w - 186, by - 68)
	b_an.position = Vector2(0, by - 126)
	sheet.position = Vector2(0, 226)
	sheet.size = Vector2(w, h - 228)
	_place_hand()
	_place_rail()
	if sheet_phase != "":
		_open_sheet(sheet_phase, false)


func _place_hand() -> void:
	var n := order.size()
	if n == 0: return
	var w := size.x - 2 * 200
	var gap := minf(114.0, (w - CardView.SIZE.x) / maxf(1, n - 1))
	var x0 := size.x / 2 - gap * (n - 1) / 2 - 60
	for i in n:
		var v: CardView = hand_views[order[i]]
		var o := i - (n - 1) / 2.0
		v.home = Vector2(x0 + i * gap, size.y - 192 + o * o * 1.1 - (34 if v.selected else 0))
		v.home_rot = o * 0.011
		v.home_scale = 1.0
		v.float_amp = 2.5 if v.selected else 0.0
		if not v.dragging:
			table.move_child(v, -1)


func _place_rail() -> void:
	var line := rail_order()
	var n := line.size()
	for a in line:
		if not anom_views.has(a.uid): return
	var cw := 100.0
	var cons := maxf(1, run.stat("cons_slots"))
	var cgap := minf(104.0, 330.0 / cons)
	var room := size.x - cgap * cons - 40
	var gap := minf(cw + 36, (room - cw) / maxf(1, maxi(n, run.slots()) - 1))
	for i in n:
		var v: ItemView = anom_views[line[i].uid]
		v.home = Vector2(i * gap - 10, -14)
		v.home_scale = 0.83
	for i in link_views.size():
		var l: LinkView = link_views[i]
		var lw := maxf(30.0, gap - cw)
		l.position = Vector2(i * gap + cw + (gap - cw - lw) / 2, 26)
		l.size = Vector2(lw, 84)
	for i in cons_views.size():
		cons_views[i].home = Vector2(size.x - cgap * (cons - i) - 8 + (cgap - 100), -14)
		cons_views[i].home_scale = 0.83
	rail.set_meta("gap", gap)
	rail.set_meta("cgap", cgap)
	rail.queue_redraw()
	if not rail.draw.is_connected(_draw_rail):
		rail.draw.connect(_draw_rail)


## Leere Plätze als Umrisse.
func _draw_rail() -> void:
	var gap: float = rail.get_meta("gap")
	var cgap: float = rail.get_meta("cgap")
	var cons := run.stat("cons_slots")
	var slot := func(x: float, col: Color) -> void:
		rail.draw_polyline(PackedVector2Array([Vector2(x + 8, 1), Vector2(x + 92, 1), Vector2(x + 100, 9), Vector2(x + 100, 131), Vector2(x + 92, 139), Vector2(x + 8, 139), Vector2(x, 131), Vector2(x, 9), Vector2(x + 8, 1)]), col, 2)
	for i in range(run.anomalies.size(), run.slots()):
		slot.call(i * gap, Color(Ui.LINE, 0.55))
	for i in range(run.consumables.size(), cons):
		slot.call(size.x - cgap * (cons - i) + cgap - 100, Color(Ui.MINT, 0.28))
	# Brücke des Bauplans: verbindet seine beiden Nachbarn unterhalb der Reihe
	for q in Resonance.bridges(run):
		var c := Color(Content.shop.classes[Content.resonance[q.id].pair[0]].color)
		var a := Vector2((q.i - 1) * gap + 50, 141)
		var b := Vector2((q.i + 1) * gap + 50, 141)
		rail.draw_polyline(PackedVector2Array([a, a + Vector2(8, 7), b + Vector2(-8, 7), b]), Color(c, 0.3), 7)
		rail.draw_polyline(PackedVector2Array([a, a + Vector2(8, 7), b + Vector2(-8, 7), b]), c.lightened(0.2), 2.5)


# ---------------------------------------------------------------- Abgleich mit dem Spielstand

func sync(first := false) -> void:
	_sync_rail()
	var in_round := run.phase == "round"
	table.visible = in_round
	for id in hand_views.keys():
		if not id in run.hand:
			hand_views[id].queue_free()
			hand_views.erase(id)
	sel = sel.filter(func(i): return i in run.hand)
	var fresh := 0
	order = run.hand.duplicate()
	for id in order:
		if not hand_views.has(id):
			var v := CardView.make(run.cards[id])
			v.draggable = true
			v.position = Vector2(size.x + 60, size.y - 300)
			v.rotation = 0.8
			v.delay = 0.05 + fresh * 0.06
			fresh += 1
			v.tapped.connect(_tap_card)
			v.held.connect(func(x):
				if not x.veiled: Screens.card_popup(main, x.card, x.debuffed, [x.becoming] if not x.becoming.is_empty() else []))
			v.drag_move.connect(_drag_card)
			v.drag_end.connect(_drop_card)
			table.add_child(v)
			hand_views[id] = v
			get_tree().create_timer(v.delay / maxf(0.5, Meta.settings.speed) if Meta.settings.speed > 0 else 0.01).timeout.connect(func(): Sound.play("deal", randf_range(0.9, 1.15), 0.8))
		var c: CardView = hand_views[id]
		c.set_card(run.cards[id])
		c.selected = id in sel
		c.debuffed = run.card_debuffed(run.cards[id]) or run.card_corrupted(run.cards[id])
		c.veiled = id in run.hidden
		c.becoming = run.glitch.get(id, [])
		c.queue_redraw()
	if first and Meta.settings.speed <= 0:
		for v in hand_views.values(): v.delay = 0
	_place_hand()
	_top()
	_readout()
	var m := "calm"
	if run.phase in ["shop", "pack", "reward", "event"]: m = "shop"
	elif run.stage == 2 and run.phase == "round": m = "boss"
	main.energy_goal = 1.0 if m == "boss" else 0.0
	_music(m)
	main.bg.show_scene("room" if m == "shop" else (["void", "city", "cosmic", "void", "cosmic"][clampi(Endless.index(run.sector) - 1, 0, 4)] if Endless.on(run) else "cosmic" if run.endless else ["highway", "city", "void", "cosmic"][mini((run.sector - 1) / 2, 3)]))
	if run.stage == 2 and run.phase == "briefing":
		run.prepare_boss()
	for a in run.anomalies:
		var cat: String = Content.anomalies[a.id].get("cat", "")
		if cat in ["cursed", "evolved"]: Meta.discover(cat, a.id)
		elif cat == "legend": Meta.discover("legends", a.id)
	if in_round:
		_close_sheet()
	else:
		_open_sheet(run.phase, sheet_phase != run.phase)
	_hints()
	_chips()
	_signals()


## Meldet Mechaniken, die der Spieler gerade zum ersten Mal vor sich hat.
func _hints() -> void:
	var h := main.hints
	match run.phase:
		"round":
			h.tell("round")
			if run.stage == 2: h.tell("boss")
			if run.hands_left == 1 and run.hands_used > 0: h.tell("last_hand")
			if not main.last_log.is_empty() and Meta.settings.analysis: h.tell("analysis")
			if run.hand.any(func(i): return not i in run.hidden and (run.cards[i].mat != "" or run.cards[i].trait != "" or run.cards[i].seal != "")): h.tell("mods")
		"shop":
			h.tell("shop")
			if run.money >= int(Content.balance.interest_per): h.tell("interest")
			if run.workshop.get("open", false):
				h.tell("workshop")
				if not Fusion.available(run).is_empty(): h.tell("fusion")
			if run.shop_items.any(func(i): return i.kind == "invest" and not i.sold): h.tell("invest")
			if run.shop_items.any(func(i): return i.has("cursed") and not i.sold): h.tell("cursed")
		"briefing":
			if not Routes.offered(run).is_empty(): h.tell("route")
			if SecretBoss.available(run) != "": h.tell("secret_boss")
		"event": h.tell("event")
	if not run.phase in ["round", "shop", "briefing"]: return
	if Resonance.links(run).any(func(x): return x != ""): h.tell("resonance")
	if not run.consumables.is_empty(): h.tell("consumable")
	for a in run.anomalies:
		if Content.anomalies[a.id].get("cat", "") == "cursed": h.tell("cursed")
		if a.n > 0.0: h.tell("growth")
		if Evolution.progress(a) > 0.0: h.tell("evolution")


## Stück und Ebenen passend zur Lage. Zufallsauswahl betrifft nur normale Runden.
func _music(m: String) -> void:
	_mood = m
	var t := Sound.pick(["endless", "endless1", "endless2", "endless", "endless4", "endless1"][Endless.index(run.sector)] if Endless.on(run) else "endless" if run.endless else ("calm" if run.sector <= 3 else "deep"), run.sector)
	if Meta.settings.shuffle:
		if _pick_for != [run.sector, run.stage, Meta.settings.soundtrack]:
			_pick_for = [run.sector, run.stage, Meta.settings.soundtrack]
			_picked = Sound.round_tracks().pick_random()
		t = _picked
	if Meta.settings.repeat_track and Sound.me.track in Sound.round_tracks() and m == "calm": t = Sound.me.track
	match run.phase:
		"won": t = "beyond_system" if "machine" in run.secrets and Meta.settings.soundtrack != "retro" else Sound.pick("won")
		"lost": t = Sound.pick("lost")
		"shop", "pack": t = Sound.pick("workshop" if _in_workshop else "shop", run.sector)
		"event": t = Sound.pick(Content.event[run.event.id].music, run.sector)
		"reward":
			# Sieg über einen geheimen Boss: eigenes Stück für besondere Entdeckungen
			if run.reward.has("secret") and Meta.settings.soundtrack != "retro":
				_layers()
				return Sound.music("beyond_system")
			return Sound.round_state(1.0, 4, false, false, true)
		"round":
			if m == "boss": t = Sound.pick("secret" if run.bosses.get("secret", false) else "final" if run.boss_def().get("final", false) else "boss", run.sector)
	_layers()
	Sound.music(t)


var _mood := "calm"
var _in_workshop := false
var _pick_for := []
var _picked := ""


func _layers() -> void:
	if run.phase == "round": Sound.round_state(beam.goal, run.hands_left, run.hands_used == 0, run.stage == 2)
	else: Sound.round_state(0.5, 4, true, false)


func _sync_rail() -> void:
	var alive := {}
	for a in run.anomalies:
		alive[a.uid] = true
		if not anom_views.has(a.uid):
			var v := ItemView.make("anomaly", a.id)
			v.uid = a.uid
			v.draggable = true
			v.position = Vector2(size.x / 2, 300)
			v.tapped.connect(_tap_anomaly)
			v.held.connect(_tap_anomaly)
			v.drag_move.connect(_drag_anomaly)
			v.drag_end.connect(_drop_anomaly)
			rail.add_child(v)
			anom_views[a.uid] = v
		var q: ItemView = anom_views[a.uid]
		var note := ""
		for f in Content.anomalies[a.id].fx:
			if f.v is Array and f.v.size() > 2 and not f.v[2] in ["scored_before", "fib_pairs", "rank"] and note == "":
				if f.get("if", []).any(func(c): return (c[0] == "stack_min" and a.n < c[1]) or (c[0] == "stack_max" and a.n > c[1])): continue
				note = {"points": "+", "mult": "+", "xmult": "×"}.get(f["do"], "") + T.num(Scoring.value(run, f.v, a))
				q.note_col = {"points": Ui.CYAN, "mult": Ui.ORANGE}.get(f["do"], Ui.VIOLET)
		if note == "" or Content.anomalies[a.id].has("series"): note = CardInfo.badge(a, note)
		if q.note != note or q.off != run.is_disabled(a):
			q.note = note
			q.off = run.is_disabled(a)
			q.queue_redraw()
	for u in anom_views.keys():
		if not alive.has(u):
			var v: ItemView = anom_views[u]
			anom_views.erase(u)
			v.mouse_filter = Control.MOUSE_FILTER_IGNORE
			v.set_process(false)
			var tw := create_tween()
			tw.tween_property(v, "modulate:a", 0.0, 0.2)
			tw.tween_callback(v.queue_free)
	var links := Resonance.links(run)
	while link_views.size() > links.size(): link_views.pop_back().queue_free()
	while link_views.size() < links.size():
		var l := LinkView.new()
		l.tapped.connect(_tap_link)
		rail.add_child(l)
		link_views.append(l)
	for i in links.size():
		if link_views[i].reso != links[i]:
			if links[i] != "":
				link_views[i].flash = 1.0
				Sound.play("resonance", 1.0, 0.7)
			link_views[i].reso = links[i]
			link_views[i].queue_redraw()
		link_views[i].index = i
	var same := cons_views.size() == run.consumables.size()
	for i in cons_views.size():
		same = same and i < run.consumables.size() and cons_views[i].id == run.consumables[i]
	if not same:
		var old := {}
		for v in cons_views:
			old[v.id] = v.position
			v.queue_free()
		cons_views = []
		for i in run.consumables.size():
			var v := ItemView.make("consumable", run.consumables[i])
			v.position = old.get(v.id, Vector2(size.x / 2, 300))
			v.scale = Vector2(0.83, 0.83)
			v.tapped.connect(_tap_consumable)
			v.held.connect(_tap_consumable)
			rail.add_child(v)
			cons_views.append(v)
	_place_rail()


## Aktive Systemanomalien oben neben dem Ziel. Antippen erklärt sie.
func _chips() -> void:
	var ids: Array = run.sys.get("ids", [])
	if chips.get_meta("ids", []) == ids: return
	chips.set_meta("ids", ids.duplicate())
	for c in chips.get_children(): c.queue_free()
	for id in ids:
		var b := Button.new()
		b.flat = true
		b.focus_mode = FOCUS_NONE
		b.custom_minimum_size = Vector2(52, 52)
		var i := Ui.icon("sys_" + id, Vector2(48, 48))
		i.position = Vector2(2, 2)
		i.size = Vector2(48, 48)
		b.add_child(i)
		b.pressed.connect(func(): EndlessPanel.popup(main, run, id))
		chips.add_child(b)


## Meldungen, die an einem neuen Zustand hängen: Endlosphase und legendäres Angebot.
func _signals() -> void:
	if run.new_phase != "":
		var p := Endless.phase(run)
		banner.tell(T.t("sig_phase"), "%s  ·  %s" % [T.n(p), T.pick(p.info)], Color(p.color), "phase")
		if Meta.discover("phases", run.new_phase): Sound.buzz(60)
		run.new_phase = ""
		main.save_run()
	for id in run.sys.get("ids", []): Meta.discover("systems", id)
	if run.phase == "shop":
		for it in run.shop_items:
			if it.get("legend", false) and not it.sold and not it.get("seen", false):
				it["seen"] = true
				banner.tell(T.t("sig_legend"), T.n(Content.anomalies[it.id]), Color(Content.anomalies[it.id].col), "lg_" + it.id)


func _top() -> void:
	l_sector.text = "%s %d%s\n%s" % [T.t("sector"), run.sector, "" if run.endless else " / 8", T.n(run.diff())]
	l_sector.add_theme_color_override("font_color", Color(run.diff().color).lerp(Color.WHITE, 0.4))
	shown_score = BigNumber.from_array(run.score)
	var in_round := run.phase == "round"
	for c in [l_score, l_target, beam]: c.visible = in_round
	_show_score(shown_score)
	_layers()
	_money(run.money)
	b_play.text = "%s\n%d %s" % [T.t("play"), run.hands_left, T.t("hands")]
	b_disc.text = "%s\n%d %s" % [T.t("discard"), run.discards_left, T.t("discards")]
	b_deck.text = "%s %d / %d" % [T.t("deck"), run.draw.size(), run.cards.size()]
	boss_box.visible = in_round and run.stage == 2
	if boss_box.visible:
		var b := run.boss_def()
		boss_icon.texture = Ui.tex("boss_" + b.id)
		boss_text.add_theme_font_size_override("normal_font_size", 16 if run.bosses.rules.size() > 2 or run.has_rule("cap") else 18)
		boss_text.text = "[b]%s[/b]\n%s" % [T.n(b), T.t("rule_off") if run.boss_null else T.boss_desc(b, run)]


func _money(n: int) -> void:
	lumen_box.get_child(1).text = str(n)


func _show_score(b: BigNumber) -> void:
	var t := BigNumber.from_array(run.target)
	l_score.text = T.big(b)
	l_target.text = "%s %s" % [T.t("target"), T.big(t)]
	beam.goal = 0.0 if t.m == 0 else clampf(b.copy().mul(BigNumber.parts(1.0 / t.m, -t.e)).to_float(), 0.0, 1.0)


func _readout() -> void:
	var can := not busy and run.phase == "round"
	b_play.disabled = not can or sel.is_empty() or run.hands_left <= 0
	b_disc.disabled = not can or sel.is_empty() or run.discards_left <= 0
	b_an.visible = Meta.settings.analysis and not main.last_log.is_empty()
	b_an.disabled = busy
	if busy or run.phase != "round":
		_clear_tip()
		return
	_ask_tip()
	l_prev.text = ""
	if sel.is_empty():
		l_hand.text = T.t("pick_cards")
		l_hand.modulate = Color(1, 1, 1, 0.55)
		row_pm.visible = false
		return
	l_hand.modulate = Color.WHITE
	row_pm.visible = true
	var ids := order.filter(func(i): return i in sel)
	if ids.any(func(i): return i in run.hidden):
		l_hand.text = T.t("hidden")
		l_p.text = "?"
		l_m.text = "?"
		return
	var e := Poker.evaluate(ids.map(func(i): return run.cards[i]))
	var h: Dictionary = Content.hand[e.id]
	var l: int = run.levels[e.id]
	l_hand.text = "%s  ·  %s %d" % [T.n(h), T.t("level"), l]
	var base := Scoring.base_of(run, e.id)
	_pm(base[0], base[1])
	if Meta.settings.preview:
		var r := Scoring.preview(run, ids)
		if r.ok:
			l_prev.text = T.t("no_points") if r.blocked else "%s: %s%s" % [T.t("preview"), T.t("atleast") + " " if r.uncertain else "", T.big(r.total)]
			l_prev.add_theme_color_override("font_color", Ui.CORAL if r.blocked else Ui.AMBER)


# ---------------------------------------------------------------- Poker-Assistent

## Nach jeder Änderung von Hand, Auswahl oder Regeln. Der Assistent selbst entscheidet, ob neu gerechnet wird.
func _ask_tip() -> void:
	if Meta.settings.assist <= 0:
		_clear_tip()
		return
	run.assist_used = maxi(run.assist_used, Meta.settings.assist)
	if asst.update(run):
		combo = ""
		variant = 0
		_clear_tip(false)
	else: _show_tip()
	if dock: _marks()


func _clear_tip(all := true) -> void:
	tip = {}
	l_tip.text = ""
	if all: asst_panel.visible = false
	for v in hand_views.values(): v.hint = false
	for v in played_views:
		if is_instance_valid(v): v.hint = false


func _show_tip() -> void:
	var best := asst.best(sel)
	tip = best
	var full: bool = Meta.settings.assist >= 2
	if full:
		var hs := asst.hands(sel)
		if not combo in hs: combo = best.get("hand", hs[-1] if not hs.is_empty() else "")
		var l := asst.variants(combo, sel)
		variant = posmod(variant, maxi(1, l.size()))
		tip = l[variant] if not l.is_empty() else {}
		asst_panel.visible = true
		asst_panel.show_state(run, asst, hs, tip, variant, l.size(), best.get("hand", ""))
	else:
		asst_panel.visible = false
	for id in hand_views: hand_views[id].hint = dock == null and id in tip.get("ids", []) and not tip.get("blocked", false)
	l_tip.add_theme_font_size_override("font_size", 25 if Meta.settings.big_help else 20)
	if not tip.is_empty(): l_tip.text = "" if full else "%s: %s" % [T.t("as_tip"), T.n(Content.hand[tip.hand])]
	elif sel.is_empty() and not asst.by_hand.is_empty() and not full: l_tip.text = T.t("as_zero")
	else: l_tip.text = ""


## Übernimmt nur die Auswahl. Ausspielen bleibt Sache des Spielers.
func _apply_tip() -> void:
	if busy or tip.is_empty(): return
	sel = tip.ids.duplicate()
	for id in hand_views: hand_views[id].selected = id in sel
	Sound.play("select")
	_place_hand()
	_readout()


func _pm(p: BigNumber, m: BigNumber) -> void:
	l_p.text = T.big(p)
	l_m.text = T.big(m, 2)
	for l in [l_p, l_m]:
		l.add_theme_font_size_override("font_size", 34 if l.text.length() < 9 else 25)


# ---------------------------------------------------------------- Eingaben: Hand

func _tap_card(v: CardView) -> void:
	if busy:
		skip = true
		return
	if v.selected:
		sel.erase(v.id)
		Sound.play("deselect")
	elif sel.size() >= int(Content.balance.play_max):
		Sound.play("error", 1.3, 0.5)
		return
	else:
		sel.append(v.id)
		Sound.play("select", 0.92 + sel.size() * 0.07)
		Sound.buzz(8)
	v.selected = v.id in sel
	_place_hand()
	_readout()
	# Zielwahl bei offener Verbrauchskarte: Knopf und Hinweis mitziehen
	if dock and dock.kind == "consumable" and is_instance_valid(_open_cons):
		var c := _open_cons
		main.close(dock.pop)
		_tap_consumable(c)


var _open_cons: ItemView


func _drag_card(v: CardView, pos: Vector2) -> void:
	if busy: return
	var i := order.find(v.id)
	var gap := 1e9
	var j := i
	for k in order.size():
		var d := absf(hand_views[order[k]].home.x - pos.x)
		if d < gap:
			gap = d
			j = k
	if j != i:
		order.remove_at(i)
		order.insert(j, v.id)
		_place_hand()
		Sound.play("click", 1.4, 0.5)


func _drop_card(_v: CardView) -> void:
	if busy: return
	run.reorder_hand(order)
	main.save_run()
	_place_hand()
	_readout()


func _sort(mode: String) -> void:
	if busy: return
	run.set_sort(mode)
	main.save_run()
	order = run.hand.duplicate()
	Sound.play("reroll", 1.2, 0.5)
	_place_hand()


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and busy:
		skip = true


func _on_play() -> void:
	if busy or sel.is_empty(): return
	var ids := order.filter(func(i): return i in sel)
	var scoring: Array = Poker.evaluate(ids.map(func(i): return run.cards[i])).idx
	var old_best := BigNumber.from_array(Meta.stats.best_hand)
	var ctx := Analysis.context(run)
	var res := run.play(ids)
	if not res.ok:
		main.error("invalid")
		return
	main.save_run()
	main.last_log = Analysis.build(res, ctx)
	busy = true
	skip = false
	sel = []
	l_prev.text = ""
	_readout()
	b_play.text = "%s\n%d %s" % [T.t("play"), run.hands_left, T.t("hands")]
	Sound.play("play")
	Sound.buzz(18)
	played_views = []
	var n := ids.size()
	for i in n:
		var v: CardView = hand_views[ids[i]]
		hand_views.erase(ids[i])
		order.erase(ids[i])
		played_views.append(v)
		v.draggable = false
		v.selected = false
		v.home = Vector2(size.x / 2 + (i - (n - 1) / 2.0) * 112 - 60, 326 - (9 if i in scoring else -9))
		v.home_rot = 0.0
		v.home_scale = 0.88
		v.delay = i * 0.04
		table.move_child(v, -1)
	_place_hand()
	await _wait(0.42)
	await _events(res.events)
	if not is_inside_tree(): return
	await _finish_score(res)
	if not is_inside_tree(): return
	if res.total.cmp(old_best) > 0 and old_best.m > 0.0 and res.total.e >= 4:
		# Der Bestwert wird sonst erst am Ende verbucht; so erscheint die Meldung je Rekord nur einmal
		Meta.stats.best_hand = res.total.to_array()
		banner.tell(T.t("sig_record"), T.big(res.total), Color("ffe04d"), "record")
	for l in run.seen_resonances:
		if l != "" and not l in Meta.stats.resonances:
			Meta.stats.resonances.append(l)
			banner.tell(T.t("sig_reso"), T.n(Content.resonance[l]), Ui.CYAN)
	for v in played_views:
		if is_instance_valid(v):
			v.home = Vector2(size.x + 160, 180)
			v.home_rot = 0.9
	Sound.play("discard", 1.1, 0.6)
	await _wait(0.22)
	if not is_inside_tree(): return
	for v in played_views:
		if is_instance_valid(v): v.queue_free()
	played_views = []
	busy = false
	_after_change()


func _after_change() -> void:
	if run.phase in ["won", "lost"]:
		Meta.record_end(run)
	if run.phase == "reward" and run.reward.boss and not Meta.stats.boss_seen:
		Meta.stats.boss_seen = true
		Meta.save()
		main.toast("Jukebox freigeschaltet" if T.de() else "Jukebox unlocked")
	main.celebrate.call_deferred(Meta.check_challenges(run))
	if run.phase == "lost": Sound.play("lose")
	elif run.phase == "reward":
		Sound.play("win")
		Sound.buzz(40)
		if run.reward.has("secret"):
			Meta.discover("secrets", run.bosses.id)
			main.toast(T.t("sb_won"))
		elif run.reward.boss and Content.bosses[run.bosses.id].get("endless", false):
			banner.tell(T.t("sig_limit"), T.n(Content.bosses[run.bosses.id]), Ui.CORAL)
		if run.reward.has("directive"): main.toast("%s: %s" % [T.t("directive_ok"), Ui.plain(EndlessPanel.reward_text(run.reward.directive))])
	sync()
	_show_evolved()


func _on_discard() -> void:
	if busy or sel.is_empty(): return
	var ids := order.filter(func(i): return i in sel)
	var res := run.discard(ids)
	if not res.ok:
		main.error("invalid")
		return
	main.save_run()
	busy = true
	skip = false
	sel = []
	_readout()
	Sound.play("discard")
	var gone := []
	for i in ids.size():
		var v: CardView = hand_views[ids[i]]
		hand_views.erase(ids[i])
		order.erase(ids[i])
		v.selected = false
		v.delay = i * 0.03
		v.home = Vector2(-220, size.y - 260)
		v.home_rot = -1.0
		gone.append(v)
	played_views = gone
	_place_hand()
	await _wait(0.24)
	await _events(res.events)
	if not is_inside_tree(): return
	for v in gone:
		if is_instance_valid(v): v.queue_free()
	played_views = []
	busy = false
	_after_change()


# ---------------------------------------------------------------- Wertung abspielen

func _wait(t: float) -> void:
	var sp: float = Meta.settings.speed
	if sp <= 0.0 or skip: return
	var left := t / sp
	while left > 0.0 and not skip and is_inside_tree():
		await get_tree().process_frame
		if not is_inside_tree(): return
		left -= get_process_delta_time()


func _source_pos(e: Dictionary) -> Vector2:
	var s: String = e.get("src", "")
	if s.begins_with("a:"):
		var v: ItemView = anom_views.get(int(s.substr(2)))
		if v:
			v.punch(0.8)
			return rail.position + v.home + Vector2(60, 150)
	elif s.begins_with("r:"):
		var i := int(s.substr(2))
		if i < link_views.size():
			link_views[i].flash = 1.0
			return rail.position + link_views[i].position + Vector2(link_views[i].size.x / 2, 120)
	elif s.begins_with("b:"):
		var m: ItemView = anom_views.get(int(s.substr(2)))
		if m: return rail.position + m.home + Vector2(60, 168)
	elif s == "boss":
		return boss_box.position + Vector2(boss_box.size.x / 2, 20)
	var c := _find_card(e.get("card", -1))
	if c:
		c.punch(0.8)
		return c.home + Vector2(60, (90 if e.k == "again" else 172) if c in played_views else -6)
	return Vector2(size.x / 2, 300)


func _find_card(id: int) -> CardView:
	for v in played_views:
		if is_instance_valid(v) and v.id == id: return v
	return hand_views.get(id)


func _events(ev: Array) -> void:
	pitch = 0
	var n := 0
	for e in ev:
		if not is_inside_tree(): return
		n += 1
		var step := 0.30 * maxf(0.12, 1.0 - n * 0.022)
		var quiet: bool = skip or Meta.settings.speed <= 0.0
		var v: float = e.v if (e.v is float or e.v is int) else 0.0
		if not quiet: _legend_fx(e)
		match e.k:
			"base":
				row_pm.visible = true
				l_hand.modulate = Color.WHITE
				l_hand.text = "%s  ·  %s %d" % [T.n(Content.hand[e.hand]), T.t("level"), e.lvl]
				_pm_ev(e)
			"points", "card_bonus": _hit(e, "+" + T.num(v), Ui.CYAN, "points", quiet)
			"xpoints": _hit(e, "×" + T.num(v), Ui.CYAN, "xmult", quiet)
			"mult": _hit(e, ("+" if v >= 0 else "") + T.num(v), Ui.ORANGE, "mult", quiet)
			"xmult": _hit(e, "×" + T.num(v), Ui.VIOLET, "xmult", quiet)
			"money":
				_hit(e, "%s%d" % ["+" if v > 0 else "", int(v)], Ui.GOLD, "money", quiet)
				lumen_box.get_child(1).text = str(maxi(0, int(lumen_box.get_child(1).text) + int(v)))
			"again":
				_hit(e, T.t("again"), Ui.MINT, "again", quiet)
			"level":
				_hit(e, "%s +1" % T.t("level"), Ui.MINT, "rare", quiet)
			"debuffed":
				_hit(e, "–", Ui.DIM, "deselect", quiet)
			"blocked":
				_pm_ev(e)
				_hit(e, T.t("no_points"), Ui.CORAL, "error", quiet)
				main.shake(6)
				step = 0.8
			"tax": _hit(e, "-1 " + T.t("discard"), Ui.CORAL, "deselect", quiet)
			"grow": _hit(e, "+" + T.num(v) if v > 0 else "+", Ui.MINT, "anomaly", quiet)
			"glitch":
				_hit(e, "+%d" % int(Content.decks[run.deck_id].get("glitch_points", 0)), Ui.CYAN, "glitch", quiet)
				var gc := _find_card(e.card)
				if gc: gc.jolt()
			"overload": _hit(e, "+%d" % int(v), Ui.GOLD, "warn", quiet)
			"learn": _hit(e, T.n(Content.hand[e.hand]), Ui.MINT, "anomaly", quiet)
			"discharged": _hit(e, T.t("discharged"), Ui.DIM, "deselect", quiet)
			"cursed":
				if not quiet: Sound.play("rare", 0.7, 0.7)
				main.toast("%s: %s" % [T.t("cursed"), T.n(Content.anomalies[e.id])])
			"capped": _hit(e, T.t("capped") % roundi(v * 100), Ui.CORAL, "error", quiet)
			"reset": _hit(e, T.t("reset"), Ui.CORAL, "deselect", quiet)
			"lose_hand": _float(T.t("hand_lost"), Vector2(size.x / 2, 330), Ui.CORAL, 40)
			"synergy":
				if Meta.discover("synergies", e.id): _secret(e.id)
				else: _float(T.n(Content.synergy[e.id]), Vector2(size.x / 2, 200), Color("c9a2ff"), 26)
			"evolve": _evolved.append(e)
			"rewind": _float(T.t("rewound"), Vector2(size.x / 2, 330), Ui.MINT, 40)
			"destroy":
				var c := _find_card(e.card)
				if c and not quiet: _burst(c.position + Vector2(60, 80), Ui.CORAL, 26)
				if c: c.visible = false
				if not quiet: Sound.play("destroy")
			"decay":
				if not quiet: Sound.play("destroy")
				main.toast("%s: %s" % [T.n(Content.anomalies[e.id]), "zerfallen" if T.de() else "decayed"])
			"copy", "mutate":
				if not quiet: Sound.play("rare", 1.2, 0.6)
			"consumable":
				_hit(e, T.n(Content.consumables[e.id]), Ui.MINT, "anomaly", quiet)
			"total", "newcard": continue
		if not quiet: await _wait(step)


var _fx_at := {}


## Legendäre Anomalien haben einen eigenen Klang und einen Ring in ihrer Farbe, höchstens einmal je halbe Sekunde.
func _legend_fx(e: Dictionary) -> void:
	var s: String = e.get("src", "")
	if not s.begins_with("a:") or e.k in ["grow", "reset"] and e.v is int: return
	var v: ItemView = anom_views.get(int(s.substr(2)))
	if v == null or Content.anomalies[v.id].get("cat", "") != "legend": return
	var now := Time.get_ticks_msec()
	if now - int(_fx_at.get(v.id, -9999)) < 500: return
	_fx_at[v.id] = now
	v.activate()
	Sound.play("lg_" + v.id, 1.0, 0.55)


func _pm_ev(e: Dictionary) -> void:
	_pm(BigNumber.from_array(e.P), BigNumber.from_array(e.M))


func _hit(e: Dictionary, t: String, col: Color, snd: String, quiet: bool) -> void:
	if e.has("P") and e.k in ["points", "card_bonus", "xpoints", "mult", "xmult", "level"]:
		_pm_ev(e)
	if quiet: return
	var p := _source_pos(e)
	_float(t, p, col, 40 if e.k in ["xmult", "xpoints"] else 31)
	if e.k in ["points", "card_bonus", "xpoints"]: _pulse(box_p)
	elif e.k in ["mult", "xmult"]: _pulse(box_m)
	if e.k in ["xmult", "xpoints"]:
		_burst(p + Vector2(0, 10), col, 10)
		main.shake(2.5)
	pitch += 1
	if e.k in ["points", "card_bonus", "mult", "again"]: Sound.note(snd, pitch / 2)
	elif e.k in ["xmult", "xpoints"]:
		Sound.play(snd, pow(2.0, (Sound.TRACKS.get(Sound.me.track, {"key": 0}).key + mini(pitch / 4, 4) * 2 - 4) / 12.0))
		Sound.surge(float(e.v) * 0.12)
	else: Sound.play(snd)


var _evolved := []


## Dezente Meldung für eine neu entdeckte Synergie.
func _secret(id: String) -> void:
	Sound.play("resonance", 0.75)
	Sound.buzz(30)
	var p := Ui.panel(Color("b06bff"), Color(0.07, 0.02, 0.15, 0.96), 14)
	p.mouse_filter = MOUSE_FILTER_IGNORE
	var v := Ui.vbox(4)
	p.add_child(v)
	v.add_child(Ui.label(T.t("syn_title"), 24, Color("c9a2ff"), WorkshopPanel.term))
	v.add_child(Ui.rich("[b]%s[/b]  %s" % [T.n(Content.synergy[id]), T.desc(Content.synergy[id])], 20, 520))
	fx.add_child(p)
	p.reset_size()
	p.position = Vector2((size.x - p.size.x) / 2, 226)
	p.modulate.a = 0.0
	var tw := p.create_tween()
	tw.tween_property(p, "modulate:a", 1.0, 0.4)
	tw.tween_interval(3.2)
	tw.tween_property(p, "modulate:a", 0.0, 0.6)
	tw.tween_callback(p.queue_free)


## Zeigt nach dem Rundensieg, was sich weiterentwickelt hat.
func _show_evolved() -> void:
	for e in _evolved:
		Meta.discover("evolved", e.id)
		if anom_views.has(e.uid):
			anom_views[e.uid].queue_free()
			anom_views.erase(e.uid)
		var p := Ui.panel(Ui.MINT)
		var v := Ui.vbox(12)
		p.add_child(v)
		v.add_child(Ui.label(T.t("evolved_to"), 32, Ui.MINT, Ui.pixel))
		var h := Ui.hbox(18)
		v.add_child(h)
		for id in [e.from, e.id]:
			var o := Control.new()
			o.custom_minimum_size = ItemView.SIZE
			var i := ItemView.make("anomaly", id)
			i.mouse_filter = MOUSE_FILTER_IGNORE
			i.modulate.a = 0.5 if id == e.from else 1.0
			o.add_child(i)
			h.add_child(o)
			if id == e.from: h.add_child(Ui.label(">", 40, Ui.MINT, Ui.pixel))
		h.add_child(Ui.rich("[b]%s[/b]\n%s" % [T.n(Content.anomalies[e.id]), T.desc(Content.anomalies[e.id])], 21, 380))
		var b := Ui.button(T.t("next"), Ui.MINT)
		v.add_child(b)
		var pop := main.popup(p)
		b.pressed.connect(func(): main.close(pop))
		Sound.play("rare")
	_evolved = []


func _pulse(c: Control) -> void:
	c.pivot_offset = c.size / 2
	c.scale = Vector2(1.14, 1.14)
	create_tween().tween_property(c, "scale", Vector2.ONE, 0.16)


func _float(t: String, p: Vector2, col: Color, fs: int) -> void:
	var l := Ui.label(t, fs, col.lightened(0.2), Ui.pixel if t.length() < 2 or t[1].is_valid_int() or t[0].is_valid_int() else Ui.bold)
	l.add_theme_color_override("font_outline_color", Ui.BG)
	l.add_theme_constant_override("outline_size", 12)
	fx.add_child(l)
	l.reset_size()
	l.position = Vector2(clampf(p.x - l.size.x / 2, 0, size.x - l.size.x), p.y - 24)
	l.pivot_offset = l.size / 2
	l.scale = Vector2(0.5, 0.5)
	var tw := create_tween()
	tw.tween_property(l, "scale", Vector2(1.1, 1.1), 0.09)
	tw.tween_property(l, "position:y", l.position.y - 34, 0.5).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.5).set_ease(Tween.EASE_IN)
	tw.tween_callback(l.queue_free)


func _burst(p: Vector2, col: Color, n: int) -> void:
	if Meta.settings.reduced: return
	var c := CPUParticles2D.new()
	c.position = p
	c.amount = n
	c.one_shot = true
	c.explosiveness = 1.0
	c.lifetime = 0.7
	c.spread = 180
	c.initial_velocity_min = 90
	c.initial_velocity_max = 340
	c.gravity = Vector2(0, 260)
	c.scale_amount_min = 3
	c.scale_amount_max = 8
	c.color = col
	var g := Gradient.new()
	g.set_color(0, Color.WHITE)
	g.set_color(1, Color(1, 1, 1, 0))
	c.color_ramp = g
	c.emitting = true
	fx.add_child(c)
	get_tree().create_timer(1.2).timeout.connect(c.queue_free)


func _finish_score(res: Dictionary) -> void:
	var total: BigNumber = res.total
	var from := shown_score.copy()
	var to := from.copy().add(total)
	if total.m <= 0.0:
		await _wait(0.4)
		return
	var tg := BigNumber.from_array(run.target)
	var ratio := total.copy().mul(BigNumber.parts(1.0 / maxf(tg.m, 0.001), -tg.e)).to_float()
	if Meta.settings.speed > 0:
		_float(T.big(total), Vector2(size.x / 2, 316), Ui.AMBER, 60)
		if ratio >= 0.5:
			Sound.big_hit(ratio)
			Sound.buzz(60)
			Sound.surge(0.5)
			main.shake(clampf(4.0 + 5.0 * log(1.0 + ratio), 4, 18))
			for i in clampi(int(ratio * 3), 1, 6):
				_burst(Vector2(size.x * randf_range(0.25, 0.75), randf_range(260, 420)), [Ui.AMBER, Ui.CYAN, Ui.CORAL, Ui.MINT][i % 4], 24)
			beam.hot = 1.0
	var t := 0.0
	while t < 1.0 and not skip and Meta.settings.speed > 0 and is_inside_tree():
		t += get_process_delta_time() * 2.2 * Meta.settings.speed
		var k := 1.0 - pow(1.0 - clampf(t, 0, 1), 3)
		_show_score(from.copy().add(total.copy().mulf(k)).floored())
		await get_tree().process_frame
	if not is_inside_tree(): return
	shown_score = to
	_show_score(to)
	await _wait(0.35)


# ---------------------------------------------------------------- Anomalien und Verbrauchskarten

func _tap_anomaly(v: ItemView) -> void:
	if busy:
		skip = true
		return
	Sound.play("select")
	if dock:
		if dock.explain(v.uid): return _marks()
		var same: bool = dock.inst.get("uid", -1) == v.uid
		main.close(dock.pop)
		if same: return
	var a: Dictionary = run.anomalies[run.anomaly_index(v.uid)]
	details("anomaly", a.id, [["%s  +%d" % [T.t("sell"), run.sell_value(a)] if run.can_sell(a) else T.t("bound"), Ui.CORAL, func():
		var r := Shop.sell_anomaly(run, v.uid)
		if r.ok:
			Sound.play("sell")
			_commit(), run.can_sell(a)]], a)


func _tap_link(l: LinkView) -> void:
	var r: Dictionary = Content.resonance[l.reso]
	var p := Ui.panel(Color(Content.shop.classes[r.pair[0]].color))
	var v := Ui.vbox(12)
	p.add_child(v)
	v.add_child(Ui.label(T.n(r), 32, Ui.BONE, Ui.bold))
	v.add_child(Ui.label("%s + %s" % [T.n(Content.shop.classes[r.pair[0]]), T.n(Content.shop.classes[r.pair[1]])], 20, Color(Content.shop.classes[r.pair[1]].color)))
	v.add_child(Ui.rich(T.desc(r, run.passive("luck")), 22, 480))
	main.popup(p)


func _drag_anomaly(v: ItemView, pos: Vector2) -> void:
	if busy: return
	if dock: main.close(dock.pop)
	var i := run.anomaly_index(v.uid)
	var j := clampi(roundi((pos.x + 10) / float(rail.get_meta("gap"))), 0, run.anomalies.size() - 1)
	if i < 0 or drag == [i, j]: return
	if drag.is_empty() and i == j: return
	drag = [i, j]
	Sound.play("click", 1.3, 0.5)
	_place_rail()
	_drag_preview()


## Beim Ziehen gezeigte Reihenfolge. Der Durchlauf selbst ändert sich erst beim Loslassen.
var drag := []
var strip: PanelContainer


func rail_order() -> Array:
	return run.anomalies if drag.is_empty() else Interplay.moved(run, drag[0], drag[1])


## Zeigt, welche Verbindungen an der neuen Stelle entstünden oder verloren gingen.
func _drag_preview() -> void:
	if is_instance_valid(strip): strip.queue_free()
	strip = null
	var line := rail_order()
	var show_: bool = Meta.settings.syn > 0 and Meta.settings.syn_move
	var now := {}
	var lay := Interplay.layout(run, line)
	for k in lay: if lay[k].k == "reso" and not lay[k].has("via"): now[lay[k].i] = lay[k].id
	var old := Resonance.links(run)
	var d := Interplay.diff(run, line)
	for i in link_views.size():
		link_views[i].reso = now.get(i, "")
		link_views[i].mark = ""
		if show_ and now.has(i) and d.gain.any(func(q): return q.k == "reso" and q.i == i): link_views[i].mark = "new"
		elif show_ and not now.has(i) and old[i] != "": link_views[i].mark = "lost"
		link_views[i].queue_redraw()
	if not show_ or drag[0] == drag[1]: return
	var o: Array = d.gain.map(func(q): return SynText.change(q, true)) + d.lose.map(func(q): return SynText.change(q, false))
	strip = Ui.panel(Ui.LINE, Color(0.05, 0.02, 0.11, 0.96), 10)
	strip.mouse_filter = MOUSE_FILTER_IGNORE
	strip.add_child(Ui.rich("[center]%s[/center]" % ("   ".join(o) if not o.is_empty() else "[color=#a294c8]%s[/color]" % T.t("syn_same")), 19, minf(860.0, size.x - 60)))
	fx.add_child(strip)
	strip.reset_size()
	strip.position = Vector2((size.x - strip.size.x) / 2, 224)


func _drop_anomaly(_v: ItemView) -> void:
	var d := drag
	drag = []
	if is_instance_valid(strip): strip.queue_free()
	strip = null
	for l in link_views: l.mark = ""
	if not busy and not d.is_empty() and d[0] != d[1]:
		run.move_anomaly(d[0], d[1])
		main.save_run()
	_sync_rail()
	if not busy: _readout()


# ---------------------------------------------------------------- Synergie-Assistent

var dock: Dock


## Öffnet Details. Mit Synergie-Assistent unter der Leiste, sonst wie bisher als Fenster.
func details(kind: String, id: String, buttons: Array, inst := {}, extra: Control = null) -> void:
	if Meta.settings.syn <= 0 or not kind in ["anomaly", "consumable", "module"]:
		Screens.item_popup(main, kind, id, buttons, run, inst, extra)
		return
	if dock: main.close(dock.pop)
	dock = Dock.open(self, kind, id, buttons, inst, extra)
	_marks()


## Setzt alle Markierungen passend zur offenen Detailkarte. Solange sie offen ist, ruht die Empfehlung des
## Poker-Assistenten: je Karte leuchtet immer nur ein Hinweis.
func _marks() -> void:
	var a: Dictionary = dock.rel if dock else {}
	for u in anom_views:
		var v: ItemView = anom_views[u]
		var on: bool = dock != null and dock.inst.get("uid", -1) == u
		if v.picked != on:
			v.picked = on
			v.queue_redraw()
		if a.has(u): SynMark.put(v, Interplay.lead(a[u]), Interplay.way(a[u]) if Dock.full() else "")
		else: SynMark.clear(v)
		var m := SynMark.of(v)
		if m: 
			m.lit = dock != null and dock.picked == u
			m.queue_redraw()
	for id in hand_views:
		var c: CardView = hand_views[id]
		if dock and id in dock.aims: SynMark.target(c, true)
		elif dock and id in dock.cards: SynMark.put(c, {"k": "boost", "s": 1, "st": "if"})
		else: SynMark.clear(c)
		if dock: c.hint = false
	if dock and dock.lines: dock.lines.queue_redraw()


func unfocus(d: Dock) -> void:
	if dock != d: return
	dock = null
	if not is_inside_tree(): return
	_marks()
	if not busy and run.phase == "round": _readout()


func _tap_consumable(v: ItemView) -> void:
	if busy:
		skip = true
		return
	var i := cons_views.find(v)
	if i < 0: return
	Sound.play("select")
	var d: Dictionary = Content.consumables[v.id]
	var n: int = d.get("targets", 0)
	var buttons := []
	var extra: Control = null
	var picks := sel.duplicate() if run.phase == "round" else []
	var good := Interplay.targets(run, v.id) if Meta.settings.syn > 0 else []
	_open_cons = v
	if run.phase in ["round", "shop"]:
		if n > 0:
			var box := Ui.vbox(8)
			extra = box
			box.add_child(Ui.label(T.t("targets_n") % n, 19, Ui.AMBER))
			if run.phase == "round":
				if Items.can_use(run, i, picks) != "":
					box.add_child(Ui.label(T.t("targets_round"), 19, Ui.DIM))
			else:
				var row := Control.new()
				row.custom_minimum_size = Vector2(470, 122)
				box.add_child(row)
				for k in run.probe.size():
					var c := CardView.make(run.cards[run.probe[k]])
					c.home = Vector2(k * 57 - 22, -20)
					c.home_scale = 0.66
					c.snap()
					c.tapped.connect(func(x):
						if x.id in picks: picks.erase(x.id)
						elif picks.size() < n: picks.append(x.id)
						x.selected = x.id in picks
						x.home.y = -30 if x.selected else -20
						Sound.play("select"))
					c.held.connect(func(x): Screens.card_popup(main, x.card))
					if run.probe[k] in good: SynMark.target(c, true, true)
					row.add_child(c)
		var live := n == 0 or run.phase == "shop" or Items.can_use(run, i, picks) == ""
		buttons.append([T.t("use"), Ui.MINT, func(): _use(i, picks), live])
	buttons.append(["%s  +%d" % [T.t("sell"), maxi(1, int(d.price) / 2)], Ui.CORAL, func():
		if Shop.sell_consumable(run, i).ok:
			Sound.play("sell")
			_commit()])
	details("consumable", v.id, buttons, {}, extra)


func _use(i: int, picks: Array) -> void:
	var r := Items.use(run, i, picks)
	if not r.ok:
		main.error(r.err)
		return
	Sound.play("anomaly")
	Sound.play("rare" if Content.consumables[r.id].kind in ["paradox", "event"] else "buy")
	sel = []
	_commit()
	for id in r.changed:
		if hand_views.has(id):
			hand_views[id].punch(1.0)
			_burst(hand_views[id].home + Vector2(60, 80), Ui.MINT, 14)
	var d: Dictionary = Content.consumables[r.id]
	if d.op == "level":
		main.toast("%s: %s %d" % [T.n(Content.hand[d.v]), T.t("level"), run.levels[d.v]])
	elif run.phase == "shop" and not r.changed.is_empty() and d.op != "destroy":
		_show_cards(r.changed, T.n(d))


func _show_cards(ids: Array, title: String) -> void:
	var p := Ui.panel(Ui.MINT)
	var v := Ui.vbox(14)
	p.add_child(v)
	v.add_child(Ui.label(title, 28, Ui.BONE, Ui.pixel))
	var h := Ui.hbox(8)
	v.add_child(h)
	var s := minf(1.0, 900.0 / (ids.size() * 124))
	for id in ids:
		if not run.cards.has(id): continue
		var o := Control.new()
		o.custom_minimum_size = CardView.SIZE * s
		var c := CardView.make(run.cards[id])
		c.pivot_offset = Vector2.ZERO
		c.home_scale = s
		c.scale = Vector2(s, s)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		o.add_child(c)
		h.add_child(o)
	main.popup(p)


func _commit() -> void:
	main.save_run()
	sync()


# ---------------------------------------------------------------- Übersichten

func pause() -> void:
	skip = true
	var p := Ui.panel(Ui.AMBER)
	var h := Ui.hbox(30)
	p.add_child(h)
	var v := Ui.vbox(10)
	h.add_child(v)
	v.add_child(Ui.label(T.t("paused"), 34, Ui.AMBER, Ui.pixel))
	var hold := [null]
	var add := func(k: String, col: Color, cb: Callable) -> void:
		var b := Ui.button(T.t(k), col, 22, Vector2(250, 60))
		b.pressed.connect(func():
			main.close(hold[0])
			cb.call())
		v.add_child(b)
	add.call("resume", Ui.AMBER, func(): pass)
	add.call("hand_table", Ui.CYAN, func():
		var q := Ui.panel()
		q.add_child(Screens.lexicon(main, run, Vector2(minf(1080, size.x - 90), size.y - 90)))
		main.popup(q))
	add.call("help", Ui.CYAN, _help)
	add.call("report", Ui.CYAN, func(): ReportPanel.open(main, run))
	add.call("learn", Ui.CYAN, func(): main.go("learn"))
	add.call("giveup", Ui.CORAL, func(): main.confirm(T.t("giveup_q"), func():
		run.give_up()
		main.save_run()
		busy = false
		_after_change()))
	add.call("menu", Ui.MINT, func(): main.go("menu"))
	v.add_child(Ui.label("Seed " + run.seed_text, 18, Ui.DIM))
	var right := Ui.vbox(12)
	h.add_child(right)
	var fill := [Callable()]
	fill[0] = func():
		for c in right.get_children(): c.queue_free()
		right.add_child(SettingsScreen.tabs(fill[0]))
		var sc := Ui.scroll(SettingsScreen.rows(main, fill[0]))
		sc.custom_minimum_size = Vector2(880, minf(470, size.y - 190))
		right.add_child(sc)
	fill[0].call()
	hold[0] = main.popup(p, true, func():
		if is_inside_tree() and not busy:
			sync())


func deck_view() -> void:
	if busy: return
	var p := Ui.panel()
	var v := Ui.vbox(10)
	p.add_child(v)
	var w := minf(1120.0, size.x - 80)
	var views := {}
	var head := Ui.hbox(14)
	v.add_child(head)
	head.add_child(Ui.label(T.t("drawn") % [run.draw.size(), run.cards.size()], 24, Ui.BONE, Ui.bold))
	var own: Array = run.anomalies.filter(func(a): return Interplay.picky(a.id)) if Meta.settings.syn > 0 else []
	if not own.is_empty(): _deck_filter(head, own, views)
	var area := Control.new()
	var y := 0.0
	for s in 4:
		var ids: Array = run.cards.keys().filter(func(i): return run.cards[i].s == s)
		ids.sort_custom(func(a, b): return run.cards[a].r > run.cards[b].r)
		var gap := minf(82.0, (w - 80) / maxf(1, ids.size() - 1))
		for k in ids.size():
			var c := CardView.make(run.cards[ids[k]])
			c.pivot_offset = Vector2.ZERO
			c.home = Vector2(k * gap, y)
			c.home_scale = 0.66 if own.is_empty() else 0.62
			views[ids[k]] = c
			c.dim = run.phase == "round" and not ids[k] in run.draw
			c.snap()
			c.tapped.connect(func(x): Screens.card_popup(main, x.card))
			area.add_child(c)
		y += 122 if own.is_empty() else 114
	area.custom_minimum_size = Vector2(w, y)
	v.add_child(area)
	main.popup(p)


## Kleine Leiste über der Deckübersicht: Anomalie antippen, passende Karten leuchten.
func _deck_filter(head: Control, own: Array, views: Dictionary) -> void:
	var note := Ui.rich("[color=#a294c8]%s[/color]" % T.t("syn_deck"), 18)
	note.size_flags_horizontal = SIZE_EXPAND_FILL
	note.size_flags_vertical = SIZE_SHRINK_CENTER
	var on := [-1]
	var minis := []
	for a in own:
		var o := Control.new()
		o.custom_minimum_size = ItemView.SIZE * 0.42
		var i := ItemView.make("anomaly", a.id)
		i.pivot_offset = Vector2.ZERO
		i.home_scale = 0.42
		i.snap()
		minis.append(i)
		var tap := func(_v):
			on[0] = -1 if on[0] == a.uid else a.uid
			var hit: Array = Interplay.matching(run, a.id, run.cards.keys()) if on[0] >= 0 else []
			for id in views:
				if id in hit: SynMark.put(views[id], {"k": "boost", "s": 1, "st": "on"})
				else: SynMark.clear(views[id])
			for m in minis:
				m.picked = m == i and on[0] >= 0
				m.queue_redraw()
			note.text = "[color=#a294c8]%s[/color]" % T.t("syn_deck") if on[0] < 0 else "[b]%s[/b]  %s" % [T.n(Content.anomalies[a.id]), SynText.context([1, "reach", [hit.size(), run.cards.size()]])]
			Sound.play("select")
		i.tapped.connect(tap)
		o.add_child(i)
		head.add_child(o)
	head.add_child(note)


# ---------------------------------------------------------------- Blatt am unteren Rand: Lagebericht, Belohnung, Shop, Kapsel, Ende

func _close_sheet() -> void:
	if sheet_phase == "": return
	sheet_phase = ""
	if sheet_tween: sheet_tween.kill()
	sheet_tween = create_tween()
	sheet_tween.tween_property(sheet, "position:y", size.y + 40, 0.2).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	sheet_tween.tween_callback(func(): sheet.visible = false)


func _open_sheet(phase: String, animate: bool) -> void:
	sheet_phase = phase
	for c in sheet.get_children():
		sheet.remove_child(c)
		c.queue_free()
	sheet_views = []
	sheet.visible = true
	match phase:
		"briefing": _sheet_briefing()
		"reward": _sheet_reward()
		"shop": _sheet_shop()
		"event": _sheet_event()
		"pack": _sheet_pack(animate)
		"won", "lost": _sheet_end()
	sheet.size = Vector2(size.x, size.y - 228)
	if animate:
		if sheet_tween: sheet_tween.kill()
		sheet.position.y = size.y + 40
		sheet_tween = create_tween()
		sheet_tween.tween_property(sheet, "position:y", 226.0, 0.34).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)


func _sheet_briefing() -> void:
	var h := Ui.hbox(16)
	if Endless.on(run):
		var outer := Ui.vbox(8)
		sheet.add_child(outer)
		outer.add_child(EndlessPanel.bar(main, run, _commit))
		h.size_flags_vertical = SIZE_EXPAND_FILL
		outer.add_child(h)
	else: sheet.add_child(h)
	for st in 3:
		var now := st == run.stage
		var col: Color = [Ui.CYAN, Ui.AMBER, Ui.CORAL][st]
		var p := Ui.panel(col if now else col.lerp(Ui.BG, 0.6), Ui.PANEL2 if now else Ui.PANEL, 14)
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.size_flags_stretch_ratio = (2.3 if Endless.on(run) else 1.45) if st == 2 else 1.0
		p.modulate.a = 0.45 if st < run.stage else 1.0
		h.add_child(p)
		var v := Ui.vbox(8)
		p.add_child(v)
		var head := Ui.hbox(28)
		v.add_child(head)
		head.add_child(Ui.label(T.t("stage%d" % st), 28, col.lightened(0.15), Ui.pixel))
		if st == 2:
			var b := run.boss_def()
			var r := Ui.hbox(14)
			r.add_child(Ui.icon("boss_" + b.id, Vector2(84, 84)))
			var tv := Ui.vbox(4)
			tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			tv.add_child(Ui.label(T.n(b), 23, Ui.BONE, Ui.bold))
			var rule := T.t("rule_off") if run.boss_null else T.boss_desc(b, run)
			tv.add_child(Ui.rich(rule, 16 if Endless.on(run) and Ui.plain(rule).length() > 150 else 18))
			r.add_child(tv)
			v.add_child(r)
		var g := Ui.vbox(0)
		g.add_child(Ui.label(T.t("target"), 18, Ui.DIM))
		g.add_child(Ui.label(T.big(run.target_for(run.sector, st)), 34, Ui.BONE, Ui.pixel))
		# Beim Boss Ziel und Belohnung nebeneinander: lange Regeltexte brauchen die Höhe
		var row: Container = v
		if st == 2 and Endless.on(run): row = head
		elif st == 2:
			row = Ui.hbox(28)
			v.add_child(row)
		row.add_child(g)
		var rw: BoxContainer = Ui.vbox(4) if st == 2 else Ui.hbox(8)
		rw.add_child(Ui.label(T.t("reward"), 18, Ui.DIM))
		rw.add_child(Ui.lumen(int(Content.balance.rewards[st]) + int(run.diff().reward) + (mini(run.sector / 3, 3) if st == 2 else 0), 24))
		row.add_child(rw)
		var sp := Control.new()
		sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
		sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(sp)
		if now:
			if Endless.has_directive(run): v.add_child(Ui.rich("[color=#ffd84d]%s:[/color] %s  >  %s" % [T.t("directive"), T.rich(T.n(Endless.directive(run.directive.id))), EndlessPanel.reward_text(run.directive.rew)], 17))
			_routes(v)
			_secret_boss(v)
			var b := Ui.button(T.t("start"), col, 28, Vector2(150, 76))
			b.pressed.connect(func():
				if not run.start_round().ok: return
				if run.stage == 2:
					var special: bool = run.boss_def().get("endless", false)
					Sound.play("bs_" + run.bosses.id if special else "boss")
					main.shake(10)
					if special: banner.tell(T.n(run.boss_def()), "", Ui.CORAL)
				main.save_run()
				sync())
			v.add_child(b)
	var side := Ui.vbox(10)
	h.add_child(side)
	var d := Ui.button("%s\n%d" % [T.t("deck"), run.cards.size()], Ui.LINE.lightened(0.35), 20, Vector2(140, 80))
	d.pressed.connect(deck_view)
	side.add_child(d)
	var t := Ui.button(T.t("hand_table"), Ui.LINE.lightened(0.35), 17, Vector2(140, 80))
	t.pressed.connect(func():
		var q := Ui.panel()
		q.add_child(Screens.lexicon(main, run, Vector2(minf(1080, size.x - 90), size.y - 90)))
		main.popup(q))
	side.add_child(t)


## Wegewahl: nur wenn dieser Sektor eine bietet. Standard ist vorausgewählt.
func _routes(v: Control) -> void:
	var o := Routes.offered(run)
	if o.is_empty(): return
	var h := Ui.hbox(5)
	for id in o:
		var b := Ui.button(T.t("route_" + id), {"std": Ui.CYAN, "risk": Ui.CORAL, "eco": Ui.AMBER, "unknown": Color("b06bff")}[id] if id == run.route else Ui.LINE.lightened(0.15), 14, Vector2(60, 46))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func():
			Routes.choose(run, id)
			_commit())
		h.add_child(b)
	v.add_child(h)
	var d := T.t("route_%s_d" % run.route)
	if run.route == "unknown": d = d % T.t("risk%d" % Content.event[run.route_offer.event].risk)
	v.add_child(Ui.rich(T.rich(d), 16))


func _secret_boss(v: Control) -> void:
	var id := SecretBoss.available(run)
	if id == "" and run.boss_alt.is_empty(): return
	if id != "": v.add_child(Ui.rich(T.t("sb_ask"), 15))
	var b := Ui.button(T.t("sb_go") % T.n(Content.bosses[id]) if id != "" else T.t("sb_back"), Color("b06bff"), 16, Vector2(100, 46))
	b.pressed.connect(func():
		if id != "": Sound.play("boss", 0.8, 0.7)
		if (SecretBoss.challenge(run) if id != "" else SecretBoss.back_out(run)).ok: _commit())
	v.add_child(b)


func _sheet_event() -> void:
	var e: Dictionary = Content.event[run.event.id]
	Meta.discover("events", e.id)
	var h := Ui.hbox(24)
	sheet.add_child(h)
	var left := Ui.vbox(8)
	left.custom_minimum_size.x = minf(380, size.x * 0.3)
	h.add_child(left)
	left.add_child(Ui.icon("ev_" + e.id, Vector2(150, 150)))
	var nm := Ui.label(T.n(e), 26, Color("c9a2ff"), Ui.pixel)
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left.add_child(nm)
	left.add_child(Ui.rich("[center]%s[/center]" % T.desc(e), 20))
	left.add_child(Ui.rich("[center][color=#a294c8]%s: %s[/color][/center]" % [T.t("risk"), T.t("risk%d" % e.risk)], 17))
	var right := Ui.vbox(10)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(right)
	if run.event.done:
		right.alignment = BoxContainer.ALIGNMENT_CENTER
		right.add_child(Ui.label(T.n(e.opts[run.event.pick]), 28, Ui.BONE, Ui.bold))
		var t := event_log()
		right.add_child(Ui.scroll(Ui.rich(t, 23)))
		var b := Ui.button(T.t("next"), Ui.AMBER, 26, Vector2(260, 76))
		b.pressed.connect(func():
			if Events.leave(run).ok: _commit())
		right.add_child(b)
		return
	for i in e.opts.size():
		var o: Dictionary = e.opts[i]
		var why := Events.blocked(run, o)
		var last: bool = i == e.opts.size() - 1
		var b := Ui.button("", Ui.LINE.lightened(0.35) if last else Color("b06bff"), 20, Vector2(200, 58 if last else 84))
		b.size_flags_vertical = Control.SIZE_FILL if last else Control.SIZE_EXPAND_FILL
		b.disabled = why != ""
		var t := Ui.rich(("[b]%s[/b]%s   [color=#a294c8]%s[/color]" if last else "[b]%s[/b]%s\n%s") % [T.n(o), "   [color=#ff6aa8]%s[/color]" % T.t("err_" + why) if why != "" else "", T.desc(o)], 20)
		t.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 12)
		t.offset_left = 22
		t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		t.fit_content = false
		if why != "": t.modulate.a = 0.5
		b.add_child(t)
		b.pressed.connect(func():
			var r := Events.choose(run, i)
			if not r.ok:
				main.error(r.err)
				return
			_unlocks(r.log)
			Sound.play("back" if last else "anomaly")
			_commit())
		right.add_child(b)


## Dauerhafte Funde liegen außerhalb des Durchlaufs. Wer sie schon hat, bekommt den genannten Ersatz.
func _unlocks(l: Array) -> void:
	for x in l:
		if x[0] != "unlock": continue
		if Unlocks.has(x[1]):
			run.earn(x[2])
			x.assign(["money", x[2]])
		else:
			Meta.discover("unlocks", x[1])
			Sound.play("unlock")


func event_log() -> String:
	var o := []
	for x in run.event.log:
		match x[0]:
			"money": o.append(T.rich("<l>%s%d Lumen</>" % ["+" if x[1] >= 0 else "", x[1]]))
			"got": o.append("%s: [b]%s[/b]\n%s" % [T.t("ev_got"), T.n(Content.anomalies[x[1]]), T.full(Content.anomalies[x[1]])])
			"lost": o.append("%s: [b]%s[/b]" % [T.t("ev_lost"), T.n(Content.anomalies[x[1]])])
			"cons": o.append("%s: [b]%s[/b]" % [T.t("ev_got"), T.n(Content.consumables[x[1]])])
			"card":
				if run.cards.has(x[1]):
					var c: Dictionary = run.cards[x[1]]
					var m := []
					for k in [["material", c.mat], ["trait", c.trait], ["seal", c.seal]]:
						if k[1] != "": m.append(T.n(Content.mods[k[0]][k[1]]))
					o.append("%s: [b]%s %s[/b]%s" % [T.t("ev_card"), T.suit(c.s), T.rank(c.r), " (%s)" % ", ".join(m) if not m.is_empty() else ""])
			"gone": o.append("%s: [b]%s %s[/b]" % [T.t("ev_lost"), T.suit(x[2]), T.rank(x[1])])
			"level": o.append("[b]%s[/b]: %s %d" % [T.n(Content.hand[x[1]]), T.t("level"), x[2]])
			"evolve": o.append("%s: [b]%s[/b]" % [T.t("ev_todo"), T.n(Content.anomalies[x[1]])])
			"full": o.append("[color=#ff6aa8]%s[/color]" % T.t("ev_full"))
			"global": o.append(T.rich("%s: <x>×%s</>" % [T.t("ev_global"), T.num(x[1])]))
			"unlock": o.append("%s: [b]%s[/b]" % [T.t("ev_unlock"), T.reward(x[1])])
	if o.is_empty(): o.append(T.t("ev_nothing") if run.event.pick == Content.event[run.event.id].opts.size() - 1 or Content.event[run.event.id].opts[run.event.pick].ops.any(func(q): return q[0] == "if") else T.desc(Content.event[run.event.id].opts[run.event.pick]))
	return "\n".join(o)


func _workshop() -> void:
	_in_workshop = true
	_music(_mood)
	WorkshopPanel.open(main, run, func():
		main.save_run()
		_sync_rail()
		_top())
	main.popups[-1].set_meta("on_close", func():
		_in_workshop = false
		if is_inside_tree(): sync())


func _sheet_reward() -> void:
	var c := CenterContainer.new()
	sheet.add_child(c)
	var v := Ui.vbox(12)
	c.add_child(v)
	var t := Ui.label(T.t("won_round"), 42, Ui.MINT, Ui.pixel)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var r := run.reward
	for k in [["rew_base", r.base], ["rew_hands", r.hands], ["rew_interest", r.interest], ["rew_gold", r.gold], ["rew_secret", r.get("secret", 0)], ["rew_route", r.get("route", 0)], ["rew_system", r.get("system", 0)], ["rew_upkeep", -r.get("upkeep", 0)]] + run.news.filter(func(n): return n[1] is int).map(func(n): return ["news_" + n[0], n[1]]):
		if k[1] == 0 and not k[0] in ["rew_interest", "news_futures"]: continue
		var h := Ui.hbox(20)
		var l := Ui.label(T.t(k[0]), 24)
		l.custom_minimum_size.x = 380
		h.add_child(l)
		var lm := Ui.lumen(k[1], 28)
		if k[1] < 0: lm.modulate = Color(1.0, 0.45, 0.5)
		h.add_child(lm)
		v.add_child(h)
	var b := Ui.button("%s  %s%d" % [T.t("collect"), "+" if run.reward_total() >= 0 else "", run.reward_total()], Ui.AMBER, 30, Vector2(460, 84))
	var late: Button = null
	if Meta.settings.analysis and not main.last_log.is_empty():
		var ab := Ui.button(T.t("analysis"), Ui.CYAN, 20, Vector2(460, 52))
		ab.pressed.connect(func(): AnalysisPanel.open(main, main.last_log))
		late = ab
	b.pressed.connect(func():
		if run.collect_reward().ok:
			Sound.play("money")
			if run.phase == "won":
				Meta.record_end(run)
				Sound.play("rare")
			for n in run.news:
				if n[0] == "gift": main.toast("%s: %s" % [T.t("gift"), T.n(Content.consumables[n[1]])])
				if n[0] == "seized": main.toast("%s: %s" % [T.t("seized"), T.n(Content.anomalies[n[1]])])
			_commit()
			main.celebrate(Meta.check_challenges(run)))
	v.add_child(b)
	if late: v.add_child(late)


func _offer(it: Dictionary, i: int) -> Control:
	var k := clampf((size.x - 330.0) / (run.shop_items.size() * 134.0), 0.8, 1.3)
	var w := Control.new()
	w.custom_minimum_size = Vector2(130 * k, 172 * k + 46)
	var iv := ItemView.make(it.kind, it.id)
	iv.home = Vector2(65 * k - 60, 84 * k - 84)
	iv.home_scale = k
	iv.sold = it.sold
	iv.snap()
	iv.float_amp = 0.0 if it.sold else 2.0
	w.add_child(iv)
	var pr: Control = Ui.lumen(it.price, 26) if not it.sold else Ui.label(T.t("sold"), 18, Ui.DIM)
	pr.position = Vector2(0, 172 * k + 6)
	pr.size = Vector2(130 * k, 34)
	if it.sold: pr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	elif run.money < it.price: pr.modulate = Color(1, 1, 1, 0.45)
	w.add_child(pr)
	if it.get("sale", false) and not it.sold:
		var tag := Ui.label(T.t("sale"), 17, Ui.BG, Ui.bold)
		var tb := PanelContainer.new()
		tb.add_theme_stylebox_override("panel", Ui.box(Color("ffe04d"), Color.TRANSPARENT, 0, 4, 4))
		tb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tb.add_child(tag)
		tb.position = Vector2(2, -4)
		tb.rotation = -0.12
		w.add_child(tb)
	if not it.sold:
		var open := func(_v):
			Sound.play("select")
			var extra: Control = null
			if Shop.can_buy(run, i) == "slots" and (it.kind == "anomaly" or it.id == "blackbox"):
				extra = Ui.label(T.t("slots_full"), 18, Ui.CORAL)
			details(it.kind, it.id, [["%s  -%d" % [T.t("open") if it.kind == "pack" else T.t("buy"), it.price], Ui.AMBER, func():
				var r := Shop.buy(run, i)
				if not r.ok:
					main.error(r.err)
					return
				Sound.play("buy")
				if it.kind == "invest":
					var got: String = r.get("result", "")
					if it.id == "blackbox": main.toast(T.t("box_empty") if got == "empty" else "%s: %s" % [T.t("box_got"), T.n(Content.anomalies[got])])
					else: main.toast(T.t("contract_ok"))
					if it.id == "blackbox": Sound.play("error" if got == "empty" else "rare")
				if it.kind == "anomaly" and Content.anomalies[it.id].r >= 3: Sound.play("rare")
				_commit(), run.money >= it.price]], {}, extra)
		iv.tapped.connect(open)
		iv.held.connect(open)
	if not it.sold and Dock.full() and Meta.settings.syn_count and it.kind in ["anomaly", "consumable", "module"]:
		var n := Interplay.partners(Dock.wanted(Interplay.scan(run, it.id) if it.kind == "anomaly" else Interplay.scan_offer(run, it.kind, it.id)))
		if n > 0:
			var b := Ui.label("+%d" % n, 17, SynText.color("green"), Ui.bold)
			Ui.outline(b)
			b.position = Vector2(130 * k - 34, 2)
			w.add_child(b)
	sheet_views.append(iv)
	return w


func _sheet_shop() -> void:
	var v := Ui.vbox(6)
	sheet.add_child(v)
	v.add_child(Ui.label(T.t("shop"), 28, Ui.MINT, Ui.pixel))
	var h := Ui.hbox(8)
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(h)
	var side := Ui.vbox(12)
	h.add_child(side)
	var nx := Ui.button(T.t("next"), Ui.AMBER, 26, Vector2(190, 90))
	nx.pressed.connect(func():
		if run.leave_shop().ok: _commit())
	side.add_child(nx)
	var c := run.reroll_cost()
	var rr := Ui.button("%s\n%s" % [T.t("reroll"), T.t("free") if c == 0 else "%d Lumen" % c], Ui.CYAN, 21, Vector2(190, 84))
	rr.disabled = run.money < c
	rr.pressed.connect(func():
		var r := Shop.reroll(run)
		if not r.ok:
			main.error(r.err)
			return
		Sound.play("reroll")
		_commit()
		for i in sheet_views.size():
			sheet_views[i].scale = Vector2(0.1, sheet_views[i].home_scale))
	side.add_child(rr)
	var dk := Ui.button("%s %d" % [T.t("deck"), run.cards.size()], Ui.LINE.lightened(0.35), 20, Vector2(190, 62))
	dk.pressed.connect(deck_view)
	side.add_child(dk)
	if run.workshop.get("open", false):
		var ws := Ui.button(T.t("workshop"), WorkshopPanel.GREEN, 21, Vector2(190, 66))
		ws.pressed.connect(_workshop)
		side.add_child(ws)
	var goods := Ui.panel(Ui.LINE, Ui.PANEL, 10)
	goods.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(goods)
	var gh := Ui.hbox(4)
	gh.alignment = BoxContainer.ALIGNMENT_CENTER
	goods.add_child(gh)
	var packs := Ui.panel(Ui.AMBER.lerp(Ui.BG, 0.5), Ui.PANEL, 10)
	h.add_child(packs)
	var ph := Ui.hbox(4)
	ph.alignment = BoxContainer.ALIGNMENT_CENTER
	packs.add_child(ph)
	for i in run.shop_items.size():
		var it: Dictionary = run.shop_items[i]
		var o := _offer(it, i)
		o.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		(ph if it.kind in ["pack", "module", "invest"] else gh).add_child(o)


func _sheet_pack(animate: bool) -> void:
	var v := Ui.vbox(6)
	sheet.add_child(v)
	var pd: Dictionary = Content.packs[run.pack.id]
	var top := Ui.hbox(20)
	v.add_child(top)
	top.add_child(Ui.label(T.n(pd), 28, Ui.AMBER, Ui.pixel))
	var ds := Ui.rich(T.desc(pd), 20)
	ds.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ds.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(ds)
	var sk := Ui.button(T.t("skip"), Ui.LINE.lightened(0.35), 20, Vector2(170, 56))
	sk.pressed.connect(func():
		if Shop.skip_pack(run).ok: _commit())
	top.add_child(sk)
	var area := Control.new()
	area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(area)
	var n: int = run.pack.options.size()
	var cx := (size.x - 32) / 2
	for i in n:
		var o: Dictionary = run.pack.options[i]
		var x: Touch = CardView.make(o.card) if o.kind == "card" else ItemView.make(o.kind, o.id)
		x.home = Vector2(cx + (i - (n - 1) / 2.0) * 200 - 60, 78)
		x.home_scale = 1.3
		x.float_amp = 4.0
		if animate and Meta.settings.speed > 0:
			x.position = Vector2(cx - 60, 80)
			x.scale = Vector2(0.05, 0.05)
			x.delay = 0.95 + i * 0.12
		else:
			x.snap()
		var pick := func(_x):
			Sound.play("select")
			var take := func():
				var before: int = run.levels.values().reduce(func(a, b): return a + b, 0)
				var r := Shop.pick(run, i)
				if not r.ok:
					main.error(r.err)
					return
				Sound.play("buy")
				_commit()
				if run.levels.values().reduce(func(a, b): return a + b, 0) > before:
					var hd: String = Content.consumables[o.id].v
					main.toast("%s: %s %d" % [T.n(Content.hand[hd]), T.t("level"), run.levels[hd]])
			if o.kind == "card":
				_card_offer(o.card, take)
			else:
				details(o.kind, o.id, [[T.t("take"), Ui.AMBER, take]])
		x.tapped.connect(pick)
		x.held.connect(pick)
		area.add_child(x)
	if animate and Meta.settings.speed > 0:
		Sound.play("pack")
		var cap := Ui.icon("pack_" + run.pack.id, Vector2(180, 252))
		cap.size = Vector2(180, 252)
		cap.position = Vector2(cx - 90, 20)
		cap.pivot_offset = Vector2(90, 126)
		area.add_child(cap)
		var tw := cap.create_tween()
		for i in 7:
			tw.tween_property(cap, "rotation", 0.05 * (i + 1) * (1 if i % 2 else -1) * 0.7, 0.07)
		tw.tween_property(cap, "scale", Vector2(1.25, 1.25), 0.12)
		tw.tween_callback(func():
			main.shake(6)
			var col := {"anomaly": Color("c77dff"), "evolution": Ui.MINT, "transmutation": Ui.CYAN, "cards": Ui.BONE, "paradox": Ui.CORAL, "legend": Ui.GOLD}[run.pack.get("id", "cards")] as Color
			_burst(sheet.position + Vector2(cx + 16, 230), col, 46))
		tw.tween_property(cap, "scale", Vector2(2.2, 2.2), 0.18)
		tw.parallel().tween_property(cap, "modulate:a", 0.0, 0.18)
		tw.tween_callback(cap.queue_free)


func _card_offer(c: Dictionary, take: Callable) -> void:
	Screens.card_popup(main, c)
	var pop: Control = main.popups[-1]
	var holder: Control = pop.get_child(1).get_child(0).get_child(0).get_child(1)
	var b := Ui.button(T.t("take"), Ui.AMBER, 24, Vector2(200, 62))
	b.pressed.connect(func():
		main.close(pop)
		take.call())
	if run.sealed(): holder.add_child(Ui.label(T.t("dissolves"), 18, Ui.CORAL))
	holder.add_child(b)


func _sheet_end() -> void:
	var won := run.phase == "won"
	var h := Ui.hbox(40)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	sheet.add_child(h)
	var v := Ui.vbox(10)
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(v)
	v.add_child(Ui.label(T.t("victory" if won else "defeat"), 46, Ui.MINT if won else Ui.CORAL, Ui.pixel))
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 40)
	g.add_theme_constant_override("v_separation", 6)
	v.add_child(g)
	var rows := [[T.t("reached"), "%s %d · %s" % [T.t("sector"), run.sector, T.t("stage%d" % run.stage)], Ui.BONE]]
	if Endless.on(run): rows.append([T.t("phase"), T.n(Endless.phase(run)), Color(Endless.phase(run).color)])
	if not won:
		rows.append(["%s / %s" % [T.t("stage%d" % run.stage), T.t("target")], "%s / %s" % [T.big_a(run.score), T.big_a(run.target)], Ui.AMBER])
	rows.push_front([T.t("difficulty"), T.n(run.diff()), Color(run.diff().color)])
	rows.append_array([[T.t("best_hand"), T.big_a(run.best_hand), Ui.CYAN], [T.t("best_mult"), T.big_a(run.best_mult, 1), Ui.ORANGE],
		[T.t("s_fav"), T.n(Content.hand[run.most_played()]) if run.most_played() != "" else "–", Ui.BONE], ["Seed", run.seed_text, Ui.DIM]])
	for r in rows:
		g.add_child(Ui.label(r[0], 22, Ui.DIM))
		g.add_child(Ui.label(r[1], 25, r[2], Ui.pixel))
	var b := Ui.vbox(12)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(b)
	if won:
		var e := Ui.button(T.t("endless"), Ui.AMBER, 24, Vector2(330, 74))
		e.pressed.connect(func():
			if run.continue_endless().ok: _commit())
		b.add_child(e)
	var n := Ui.button(T.t("new"), Ui.MINT if won else Ui.AMBER, 26, Vector2(330, 74))
	n.pressed.connect(func(): _leave("deck"))
	b.add_child(n)
	var at := Scores.rank(run)
	if at >= 0:
		var s := Ui.button(T.t("sc_enter") % (at + 1), Color("ffe04d"), 22, Vector2(330, 70))
		s.pressed.connect(func(): ScoreScreen.ask_name(main, run, func(): _open_sheet(run.phase, false)))
		b.add_child(s)
		b.move_child(s, 0)
	if Meta.settings.analysis and not main.last_log.is_empty():
		var ab := Ui.button(T.t("analysis"), Ui.CYAN, 20, Vector2(330, 56))
		ab.pressed.connect(func(): AnalysisPanel.open(main, main.last_log))
		b.add_child(ab)
	var rp := Ui.button(T.t("report"), Ui.CYAN, 20, Vector2(330, 56))
	rp.pressed.connect(func(): ReportPanel.open(main, run))
	b.add_child(rp)
	var m := Ui.button(T.t("menu"), Ui.CYAN, 24, Vector2(330, 66))
	m.pressed.connect(func(): _leave("menu"))
	b.add_child(m)


## Beendeten Durchlauf ablegen. Ein Sieg bleibt gespeichert, damit Endlos später noch möglich ist.
func _leave(where: String) -> void:
	if run.phase == "lost":
		main.run = null
		SaveStore.remove(Meta.RUN_FILE)
	main.go(where)
