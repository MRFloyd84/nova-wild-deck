class_name AssistPanel
extends PanelContainer
## Erweiterte Hilfe: alle Kombinationen, Varianten, Erklärung, Grundwerte und sichere Vorschau.

signal chosen(hand: String)
signal stepped(d: int)
signal applied

var box: VBoxContainer


func _init() -> void:
	add_theme_stylebox_override("panel", Ui.box(Color(0.05, 0.02, 0.11, 0.93), Color("7d4bd6"), 2, 10, 10))
	box = Ui.vbox(6)
	add_child(box)


## opts: Kombinationen; o: gezeigte Variante; at/n: Nummer und Zahl der Varianten
func show_state(run: RunState, a: PokerAssistant, hands: Array, o: Dictionary, at: int, n: int, best: String) -> void:
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()
	var big: bool = Meta.settings.big_help
	var fs := 20 if big else 16
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 5)
	flow.add_theme_constant_override("v_separation", 5)
	for h in hands:
		var v: Array = a.by_hand[h]
		var col := Color("b06bff") if h == o.get("hand", "") else (Ui.LINE.lightened(0.3) if not v[0].blocked else Color("5a4a78"))
		var b := Ui.button(T.n(Content.hand[h]) + (" *" if h == best else ""), col, 15, Vector2(60, 40))
		b.mouse_filter = MOUSE_FILTER_PASS
		b.pressed.connect(func(): chosen.emit(h))
		flow.add_child(b)
	var sc := Ui.scroll(flow)
	sc.size_flags_vertical = SIZE_FILL
	sc.custom_minimum_size.y = 88 if hands.size() > 3 else 44
	box.add_child(sc)
	if o.is_empty():
		box.add_child(_text(T.t("as_none"), fs))
		return
	var d: Dictionary = Content.hand[o.hand]
	var row := Ui.hbox(8)
	var nm := Ui.label(T.n(d), 20 if big else 18, Ui.BONE, Ui.bold)
	nm.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(nm)
	if n > 1:
		for k in [["<", -1], [">", 1]]:
			if k[1] == 1: row.add_child(Ui.label("%d/%d" % [at + 1, n], 16, Ui.DIM, Ui.bold))
			var b := Ui.button(k[0], Ui.LINE.lightened(0.35), 18, Vector2(48, 40))
			b.pressed.connect(func(): stepped.emit(k[1]))
			row.add_child(b)
	box.add_child(row)
	var tx := T.pick(d.desc)
	var base := T.base_values(run, o.hand)
	var s := "%s\n<p>%s</> × <m>%s</>  ·  " % [tx, base[0], base[1]]
	if o.blocked: s += "<c>%s</>" % T.t("no_points")
	else: s += "%s: <l>%s%s</>" % [T.t("preview"), T.t("atleast") + " " if o.uncertain else "", T.big(o.total)]
	if o.uncertain and not o.blocked: s += "\n[color=#ffd84d]%s[/color]" % T.t("as_random")
	var tc := Ui.scroll(_text(T.rich(s), fs))
	box.add_child(tc)
	var ap := Ui.button(T.t("as_apply"), Color("b06bff"), 18, Vector2(100, 46))
	ap.pressed.connect(func(): applied.emit())
	box.add_child(ap)


func _text(t: String, fs: int) -> RichTextLabel:
	var r := Ui.rich(t, fs)
	r.size_flags_horizontal = SIZE_EXPAND_FILL
	return r
