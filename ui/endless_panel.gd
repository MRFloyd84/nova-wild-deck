class_name EndlessPanel
extends RefCounted
## Anzeige des Endlosmodus: Phasenleiste im Lagebericht und Erklärung der Systemanomalien.


static func desc(run: RunState, id: String, cls := "") -> String:
	var d := Endless.system(id)
	var c: String = cls if cls != "" else (run.sys.get("cls", "") if run else "")
	if c == "":
		# Im Kodex steht die Klasse noch nicht fest
		d = d.duplicate(true)
		d.de[1] = d.de[1].replace("der Klasse <c>{class}</>", "<c>einer angekündigten Klasse</>")
		d.en[1] = d.en[1].replace("of the <c>{class}</> class", "of an <c>announced class</>")
		return T.desc(d)
	return T.desc(d).replace("{class}", T.n(Content.shop.classes[c]))


static func reward_text(id: String) -> String:
	var r := Endless.reward_def(id)
	return T.icons(T.rich(T.n(r).replace("{v}", T.num(float(r.v)))), 15)


## Leiste über den drei Herausforderungen. Vor der ersten lässt sich die Systemanomalie noch wechseln.
static func bar(_main: Main, run: RunState, done: Callable) -> Control:
	var p := Endless.phase(run)
	var h := Ui.hbox(10)
	var t := Ui.vbox(0)
	t.custom_minimum_size.x = 210
	t.alignment = BoxContainer.ALIGNMENT_CENTER
	t.add_child(Ui.label(T.n(p), 21, Color(p.color).lightened(0.15), Ui.bold))
	var open := Endless.offered(run)
	var hint := Ui.label(T.t("choose_system" if not open.is_empty() else "active_system"), 14, Ui.DIM)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.add_child(hint)
	h.add_child(t)
	var l: Array = open if not open.is_empty() else [run.sys]
	for i in l.size():
		var s: Dictionary = l[i]
		if s.is_empty(): continue
		var on: bool = s.ids == run.sys.get("ids", [])
		var b := Ui.button("", Color(p.color) if on else Ui.LINE.lightened(0.15), 16, Vector2(200, 92 if s.ids.size() == 1 else 112))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var row := Ui.hbox(8)
		row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 7)
		row.offset_left = 14
		row.offset_right = -10
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(row)
		for id in s.ids:
			var ic := Ui.icon("sys_" + id, Vector2(40, 40))
			ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			row.add_child(ic)
			var tx := Ui.rich("[b]%s[/b]  %s" % [T.n(Endless.system(id)), desc(run, id, s.get("cls", ""))], 15 if s.ids.size() == 1 else 13)
			tx.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			tx.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			row.add_child(tx)
		if on and not open.is_empty(): b.set_meta("on", true)
		b.pressed.connect(func():
			if open.is_empty():
				popup(_main, run, s.ids[0])
				return
			if Endless.choose(run, i):
				Sound.play("select")
				done.call())
		h.add_child(b)
	return h


static func popup(main: Main, run: RunState, id: String) -> void:
	var d := Endless.system(id)
	var p := Ui.panel(Ui.CYAN)
	var h := Ui.hbox(20)
	p.add_child(h)
	h.add_child(Ui.icon("sys_" + id, Vector2(120, 120)))
	var v := Ui.vbox(10)
	h.add_child(v)
	v.add_child(Ui.label(T.n(d), 30, Ui.BONE, Ui.bold))
	v.add_child(Ui.rich("[color=#a294c8]%s[/color]" % (("Systemanomalie, gilt für alle drei Herausforderungen des Sektors." if T.de() else "System anomaly, active for all three challenges of the sector.")), 17, 520))
	v.add_child(Ui.rich(T.icons(desc(run, id)), 21, 520))
	v.add_child(Ui.rich("%s[color=#fff3b0]%s:[/color] %s" % [T.sym("tip"), T.t("counter"), T.pick(d.tip)], 18, 520))
	var b := Ui.button(T.t("close"), Ui.LINE.lightened(0.3), 22, Vector2(150, 58))
	v.add_child(b)
	var pop := main.popup(p)
	b.pressed.connect(func(): main.close(pop))
