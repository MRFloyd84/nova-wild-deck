class_name StatsScreen
extends Control

var main: Main


func _ready() -> void:
	var s := Meta.stats
	var v := Ui.vbox(14)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(v)
	var hd := Screens.header(main, T.t("stats"))
	v.add_child(hd)
	var gap := Control.new()
	gap.size_flags_horizontal = SIZE_EXPAND_FILL
	hd.add_child(gap)
	var sb := Ui.button(T.t("scores"), Color("ffe04d"), 22, Vector2(200, 56))
	sb.pressed.connect(func(): main.go("scores"))
	hd.add_child(sb)
	var body := Ui.vbox(16)
	v.add_child(Ui.scroll(body))
	var done: int = s.won + s.lost
	var fav := ""
	for h in s.plays:
		if s.plays[h] > 0 and (fav == "" or s.plays[h] > s.plays[fav]): fav = h
	var g := GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 12)
	body.add_child(g)
	for r in [["s_runs", str(s.started), Ui.BONE], ["s_won", str(s.won), Ui.MINT], ["s_lost", str(s.lost), Ui.CORAL], ["s_rate", "%d %%" % (100 * s.won / done) if done else "–", Ui.AMBER],
			["best_hand", T.big_a(s.best_hand), Ui.CYAN], ["best_mult", T.big_a(s.best_mult, 1), Ui.ORANGE], ["s_sector", str(s.best_sector), Ui.BONE], ["s_bosses", str(s.bosses), Ui.CORAL],
			["s_cards", str(s.cards_played), Ui.BONE], ["s_destroyed", str(s.destroyed), Ui.BONE], ["s_earned", str(s.earned), Ui.AMBER], ["s_time", "%d h %02d min" % [s.playtime / 3600, s.playtime / 60 % 60], Ui.BONE],
			["s_fav", T.n(Content.hand[fav]) if fav != "" else "–", Ui.CYAN], ["s_reso", "%d / %d" % [s.resonances.size(), Content.resonances.size()], Ui.MINT]]:
		var p := Ui.panel(Ui.LINE, Ui.PANEL, 12)
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var q := Ui.vbox(2)
		q.add_child(Ui.label(T.t(r[0]), 17, Ui.DIM))
		q.add_child(Ui.label(r[1], 28, r[2], Ui.pixel))
		p.add_child(q)
		g.add_child(p)
	body.add_child(Ui.label(T.t("history"), 28, Ui.BONE, Ui.pixel))
	if Meta.history.is_empty():
		body.add_child(Ui.label(T.t("no_history"), 20, Ui.DIM))
	var t := GridContainer.new()
	t.columns = 6
	t.add_theme_constant_override("h_separation", 40)
	body.add_child(t)
	for h in Meta.history:
		t.add_child(Ui.label(T.t("s_won") if h.won else T.t("s_lost"), 20, Ui.MINT if h.won else Ui.CORAL))
		t.add_child(Ui.label(T.n(Content.decks.get(h.deck, {"de": h.deck, "en": h.deck})), 20))
		t.add_child(Ui.label(T.n(Content.difficulties[h.diff]) if Content.difficulties.has(h.get("diff", "")) else "0.3.0", 20, Ui.DIM))
		t.add_child(Ui.label("%s %d" % [T.t("sector"), h.sector], 20))
		t.add_child(Ui.label(T.big_a(h.best), 20, Ui.CYAN, Ui.pixel))
		t.add_child(Ui.label("Seed " + h.seed, 20, Ui.DIM))
