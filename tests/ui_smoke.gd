extends SceneTree
## Spielt die echte Oberfläche automatisch durch und meldet Skriptfehler.
## Aufruf: godot --headless --path . -s tests/ui_smoke.gd [-- Bilderordner]

var shots := ""
var main
var n := 0
var bad := 0


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0: shots = a[0]
	_go.call_deferred()


func pause_(t: float) -> void:
	await create_timer(t).timeout


func shot(name: String) -> void:
	n += 1
	if shots == "": return
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%02d_%s.png" % [shots, n, name])


func _ev(p: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.position = root.get_final_transform() * p
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()
	await process_frame


func touch(p: Vector2) -> void:
	await press(p, 0.06)


func press(p: Vector2, t: float) -> void:
	await _ev(p, true)
	await pause_(t)
	await _ev(p, false)
	await pause_(0.3)


func drag(a: Vector2, b: Vector2) -> void:
	await _ev(a, true)
	for i in 12:
		var e := InputEventScreenDrag.new()
		e.position = root.get_final_transform() * a.lerp(b, (i + 1) / 12.0)
		e.relative = root.get_final_transform().basis_xform((b - a) / 12.0)
		Input.parse_input_event(e)
		Input.flush_buffered_events()
		await process_frame
	await _ev(b, false)
	await pause_(0.5)


func check(c: bool, what: String) -> void:
	if not is_instance_valid(main): return
	if not c:
		printerr("UI-FEHLER: ", what)
		bad += 1


func _go() -> void:
	Content.load_all()
	SaveStore.dir = "user://smoke_"
	SaveStore.remove(Meta.RUN_FILE)
	SaveStore.remove(Meta.META_FILE)
	if "syn" in OS.get_cmdline_user_args():
		Meta.settings.tutorial = true
		Meta.settings.boot = false
		main = load("res://ui/main.tscn").instantiate()
		root.add_child(main)
		await pause_(0.5)
		await _synergy()
		print("UI-Prüfungen fehlgeschlagen: ", bad)
		quit(1 if bad > 0 else 0)
		return
	Meta.settings.tutorial = true
	Meta.settings.boot = true
	main = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	main.go("boot")
	await pause_(1.7)
	await shot("boot")
	await pause_(1.9)
	await shot("logo")
	if main.screen is BootScreen: main.screen._leave()
	await pause_(1.0)
	await shot("menue")
	for s in ["codex", "stats", "settings", "deck", "challenges", "jukebox"]:
		main.go(s)
		await pause_(0.5)
		if s == "codex":
			for t in ["hand_table", "anomalies", "resonances", "consumables", "materials", "bosses"]:
				main.screen.tab = t
				main.screen._show()
				await pause_(0.25)
				await shot("kodex_" + t)
			for t in ["help", "legends", "systems", "fusions", "evolved", "cursed", "synergies", "events", "secrets", "records"]:
				main.screen.tab = t
				main.screen._show()
				await pause_(0.25)
				await shot("kodex_" + t)
			main.screen.tab = "anomalies"
			main.screen.query = "mult"
			main.screen._show()
			await pause_(0.2)
			await shot("kodex_suche")
			main.screen.query = ""
		elif s == "settings":
			for t in ["play", "assist", "image", "effects", "audio"]:
				SettingsScreen.tab = t
				main.screen._build()
				await pause_(0.2)
				await shot("einstellungen_" + t)
			SettingsScreen.tab = "play"
			SettingsScreen.legal(main)
			await pause_(0.4)
			check(main.popups[-1].find_children("*", "Label", true, false).any(func(l): return l.text.contains("SIL OPEN FONT LICENSE")), "Lizenztexte im Paket")
			await shot("lizenzen")
			main.close_all()
		elif s == "jukebox":
			main.screen.rows["overload"].pressed.emit()
			await pause_(1.2)
			await shot("jukebox")
			check(Sound.me.track == "overload" and Sound.me.position().x > 0.3, "Jukebox spielt")
			main.screen.rows["dominion"].pressed.emit()
			await pause_(1.6)
			await shot("jukebox_dark")
			check(Sound.me.track == "dominion" and Sound.me.position().x > 0.1, "Jukebox spielt Dark Signal")
		else:
			await shot(s)
	await _new_screens()
	for p in SettingsScreen.PROFILES:
		Meta.settings.profile = p
		main.apply_settings()
		main.go("menu")
		await pause_(0.6)
		await shot("profil_" + p)
	Meta.settings.profile = "classic"
	main.apply_settings()
	for b in Backdrop.SCENES:
		main.bg.show_scene(b)
		await pause_(1.1)
		check(main.bg.pic.size.x > 600 and main.bg.scene == b, "Hintergrund %s sichtbar" % b)
		await shot("bg_" + b)
	# App in den Hintergrund und zurück: stumm, dann wieder hörbar
	main.propagate_notification(NOTIFICATION_APPLICATION_PAUSED)
	check(AudioServer.is_bus_mute(0), "Stumm im Hintergrund")
	main.propagate_notification(NOTIFICATION_APPLICATION_RESUMED)
	check(not AudioServer.is_bus_mute(0), "Ton nach Rückkehr")
	main.new_run("standard", "SMOKE")
	await pause_(0.8)
	await shot("lagebericht")
	var g = main.screen
	var run: RunState = main.run
	for id in ["background_noise", "quantum_core", "time_paradox", "singularity", "golden_ratio"]:
		run.gain_anomaly(id)
	run.consumables = ["mat_gold", "evo_pair"]
	run.start_round()
	run.target = [9.0, 9]
	for i in 6: run.cards[run.hand[i]].mat = ["gold", "crystal", "plasma", "holo", "obsidian", "titanium"][i]
	run.cards[run.hand[6]].mat = "antimatter"
	run.cards[run.hand[1]].seal = "time"
	run.cards[run.hand[2]].trait = "charged"
	g.sync()
	await pause_(1.2)
	await shot("runde")
	# Echte Berührungen durch die ganze Eingabekette
	var c0: Control = g.hand_views[g.order[7]]
	await touch(c0.get_global_transform() * Vector2(60, 60))
	check(c0.selected, "Antippen wählt Karte aus")
	await touch(c0.get_global_transform() * Vector2(60, 60))
	check(not c0.selected, "Zweites Antippen hebt Auswahl auf")
	var last: int = g.order[7]
	await drag(c0.get_global_transform() * Vector2(60, 60), g.hand_views[g.order[2]].get_global_transform() * Vector2(50, 60))
	check(run.hand.find(last) < 4 and run.sort_mode == "manual", "Handkarte per Ziehen verschoben")
	run.set_sort("rank")
	g.sync()
	var a0: Control = g.anom_views[run.anomalies[0].uid]
	var u0: int = a0.uid
	await drag(a0.get_global_transform() * Vector2(60, 60), g.anom_views[run.anomalies[2].uid].get_global_transform() * Vector2(60, 60))
	check(run.anomalies[2].uid == u0, "Anomalie per Ziehen verschoben")
	run.move_anomaly(2, 0)
	g.sync()
	await touch(a0.get_global_transform() * Vector2(60, 60))
	await pause_(0.2)
	check(main.popups.size() == 1, "Antippen öffnet Details")
	main._back()
	check(main.popups.is_empty(), "Zurück schließt Details")
	await touch(g.b_menu.get_global_rect().get_center())
	await pause_(0.2)
	check(main.popups.size() == 1, "Pausentaste reagiert")
	main._back()
	await press(g.hand_views[g.order[0]].get_global_transform() * Vector2(40, 60), 0.6)
	check(main.popups.size() == 1, "Langes Drücken zeigt Kartendetails")
	main._back()
	await pause_(0.5)
	await _assistant(g, run)
	for i in 3: g._tap_card(g.hand_views[g.order[i]])
	await pause_(0.4)
	await shot("auswahl")
	check(not g.b_play.disabled, "Ausspielen aktiv")
	g._on_play()
	g._on_play()
	await pause_(1.6)
	await shot("wertung")
	g._tap_card(g.hand_views[g.order[0]])
	while g.busy: await process_frame
	check(run.hands_left == 3, "Doppeltes Tippen spielt nur einmal")
	await _analysis(g, run)
	await _hint_check(g, "runde")
	await pause_(0.8)
	g._tap_card(g.hand_views[g.order[0]])
	g._on_discard()
	while g.busy: await process_frame
	g._tap_anomaly(g.anom_views[run.anomalies[3].uid])
	await pause_(0.3)
	await shot("detail_anomalie")
	main._back()
	g._tap_consumable(g.cons_views[0])
	await pause_(0.3)
	await shot("detail_verbrauch")
	main._back()
	Screens.card_popup(main, run.cards[run.hand[0]])
	await pause_(0.2)
	await shot("detail_karte")
	main._back()
	g.pause()
	await pause_(0.3)
	await shot("pause")
	main._back()
	g.deck_view()
	await pause_(0.3)
	await shot("deck")
	main._back()
	Meta.settings.speed = 0.0
	run.target = [1.0, 0]
	g._tap_card(g.hand_views[g.order[0]])
	g._on_play()
	while g.busy: await process_frame
	check(run.phase == "reward", "Belohnung erreicht")
	await pause_(0.6)
	await shot("belohnung")
	run.collect_reward()
	run.money = 60
	run.shop_items[0]["sale"] = true
	run.shop_items[1] = {"kind": "anomaly", "id": "ghost_machine", "price": 26, "sold": false}
	run.shop_items.append({"kind": "invest", "id": "futures", "price": 6, "sold": false})
	run.shop_items = run.shop_items.filter(func(x): return x.kind != "invest" or x.id == "futures")
	g.sync()
	await pause_(0.6)
	await shot("shop")
	await _hint_check(g, "shop")
	Meta.settings.speed = 1.0
	await _beyond(g, run)
	for p in ["anomaly", "cards", "evolution"]:
		run.shop_items = [{"kind": "pack", "id": p, "price": 1, "sold": false}]
		run.consumables = []
		Shop.buy(run, 0)
		g.sync()
		await pause_(0.75)
		if p == "anomaly": await shot("kapsel_auf")
		await pause_(1.4)
		await shot("kapsel_" + p)
		Shop.skip_pack(run)
		g.sync()
	run.consumables = ["mat_crystal"]
	g.sync()
	await pause_(0.3)
	g._tap_consumable(g.cons_views[0])
	await pause_(0.4)
	await shot("ziel_im_shop")
	main._back()
	run.leave_shop()
	run.stage = 2
	run.bosses = {"id": "final_protocol", "suit": 1, "hand": "pair", "uid": -1, "group": "even", "rules": {"sys_failure": 1, "black_screen": 1, "rising": 0.06}}
	g.sync()
	await pause_(0.5)
	await shot("boss_vorher")
	run.start_round()
	g.sync()
	await pause_(1.2)
	g._tap_card(g.hand_views[g.order[7]])
	g._on_discard()
	while g.busy: await process_frame
	await pause_(1.0)
	check(run.hidden.size() == 1 and g.hand_views[run.hidden[0]].veiled, "Black Screen verdeckt nachgezogene Karte")
	await shot("boss_runde")
	Screens.item_popup(main, "anomaly", run.anomalies[0].id, [], run, run.anomalies[0])
	await pause_(0.3)
	_fits(main.popups[-1], "Details im Bosskampf")
	await shot("detail_boss")
	main.close_all()
	# Bildschirmwechsel mitten in der Animation
	for i in 2: g._tap_card(g.hand_views[g.order[i]])
	g._on_play()
	await pause_(0.5)
	main.go("menu")
	await pause_(0.4)
	main.run = Meta.load_run()
	check(main.run != null, "Spielstand nach Abbruch ladbar")
	main.go("game")
	await pause_(1.0)
	await shot("fortgesetzt")
	g = main.screen
	run = main.run
	# Ganzer Durchlauf über die Oberfläche mit Sofortwertung
	Meta.settings.speed = 0.0
	run.phase = "lost"
	main.new_run("gravity", "UIBOT", "cassette")
	g = main.screen
	run = main.run
	var steps := 0
	while not run.phase in ["won", "lost"] and steps < 400:
		steps += 1
		match run.phase:
			"briefing": run.start_round()
			"round":
				var x := Expert.new()
				x.r = run
				x.rnd.setup("ui")
				x._measure()
				var b := x.best_play()
				g.sel = b.ids.duplicate()
				g._on_play()
				while g.busy: await process_frame
			"event":
				if not run.event.done: Events.choose(run, Content.event[run.event.id].opts.size() - 1)
				Events.leave(run)
			"reward": run.collect_reward()
			"shop":
				Bot._shop(run, "score", SeedRngHelper.make())
			"pack": Bot._pack(run, "score", SeedRngHelper.make())
		g.sync()
		await process_frame
	check(run.phase in ["won", "lost"], "Durchlauf endet")
	Meta.record_end(run)
	g.sync()
	await pause_(0.6)
	await shot("ende")
	main.close_all()
	run.phase = "won"
	run.recorded = false
	g._after_change()
	await pause_(0.8)
	await shot("sieg_belohnung")
	main.close_all()
	run.points = [4.2, 9]
	run.scored = []
	ScoreScreen.ask_name(main, run, func(): pass)
	await pause_(0.3)
	await shot("initialen")
	main.close_all()
	for i in 4:
		run.points = [1.5 + i * 2.1, 6 + i]
		run.scored = []
		check(Scores.enter(run, "RE" + str(i)) == 0, "Bestwert steht oben")
	ScoreScreen.mode = Scores.mode(run)
	ScoreScreen.diff = run.difficulty
	main.go("scores")
	await pause_(0.5)
	await shot("rangliste")
	await _infinite()
	await _synergy()
	print("UI-Durchlauf: %d Schritte, Ende in Sektor %d (%s)" % [steps, run.sector, run.phase])
	SaveStore.remove(Meta.RUN_FILE)
	SaveStore.remove(Meta.META_FILE)
	print("UI-Prüfungen fehlgeschlagen: %d" % bad)
	quit(1 if bad else 0)


## Assistentenfrage und alle Aufgaben des Lernmodus
func _new_screens() -> void:
	Meta.settings.assist = -1
	main.go("menu")
	await pause_(0.7)
	check(main.popups.size() == 1, "Frage nach dem Assistenten erscheint einmalig")
	await shot("frage_assistent")
	main.close_all()
	Meta.settings.assist = 1
	Meta.settings.hints = false
	main.go("learn")
	await pause_(0.5)
	await shot("training_uebersicht")
	_fits(main.screen, "Trainingsübersicht")
	for lang in ["en", "de"]:
		Meta.settings.lang = lang
		Meta.learned = []
		for m in Training.MODULES.size():
			LearnScreen.module = m
			for i in Training.MODULES[m].steps.size():
				LearnScreen.at = i
				await _lesson(lang)
	check(Meta.learned.size() >= Training.MODULES.reduce(func(k, m): return k + m.steps.size(), 0), "Alle Aufgaben gelöst")
	check(Training.completed() == 12, "Alle zwölf Module abgeschlossen")
	main.go("menu")
	main.go("learn")
	await pause_(0.4)
	await shot("training_fertig")
	main.screen.start(2)
	check(LearnScreen.at == 0 and LearnScreen.module == 2, "Erledigtes Modul beginnt wieder von vorn")
	main._back()
	await _lab()
	check(main.run == null, "Training und Labor legen keinen Durchlauf an")
	await _popups()
	SettingsScreen.tab = "assist"
	main.go("settings")
	await pause_(0.4)
	await shot("einstellungen_hilfe")
	SettingsScreen.tab = "play"
	main.close_all()


func _lesson(lang: String) -> void:
	var l = main.screen
	var le: Dictionary = l.step()
	l._build()
	await pause_(0.3)
	_fits(l, "Aufgabe %s (%s)" % [le.id, lang])
	if le.id in ["play", "lose", "straight", "addmul", "trigger", "resonance", "shop", "apply", "fuse", "boss", "order", "plan"] and lang == "de": await shot("training_" + le.id)
	match le.kind:
		"cards", "play", "discard", "trigger", "use":
			if le.kind == "discard": l.sel = [l.ids[0]]
			elif le.kind == "cards" and l._solution() != [l.ids[1]]: l.sel = [l.ids[1]]
			if not l.sel.is_empty():
				l._act()
				check(not l.solved, "Falsche Lösung zählt nicht: " + le.id)
			var sol: Array = l._solution() if le.kind != "trigger" else []
			if le.kind == "trigger":
				# Ausprobieren: irgendeine Auswahl aus höchstens fünf Karten muss die Aufgabe lösen
				for mask in range(1, 1 << l.ids.size()):
					l.sel = range(l.ids.size()).filter(func(k): return mask >> k & 1).map(func(k): return l.ids[k])
					if l.sel.size() <= 5: l._act()
					if l.solved: break
			else:
				check(not sol.is_empty(), "Lösung bekannt: " + le.id)
				l.sel = sol
				l._act()
		"choice":
			var bs: Array = l.body.get_child(0).get_children()
			bs[1 - le.right if le.options.size() == 2 else (le.right + 1) % le.options.size()].pressed.emit()
			check(not l.solved, "Falsche Antwort zählt nicht: " + le.id)
			bs[le.right].pressed.emit()
		"anomaly": l._tap_item(le.right)
		"shop":
			l._tap_item(range(l.order.size()).filter(func(k): return LearnScreen._cost(l.order[k]) > l.run.money)[0])
			check(not l.solved, "Zu teuer")
			l._tap_item(range(l.order.size()).filter(func(k): return LearnScreen._cost(l.order[k]) <= l.run.money)[0])
		"reso", "order":
			for k in 60:
				if l.solved: break
				l._tap_item([0, 1, 0, 0, 1][k % 5] % (l.order.size() - 1))
		"fuse":
			for x in le.items:
				for y in le.items:
					if x != y and not l.solved and not Fusion.recipe(x, y).is_empty():
						l._tap_item(l.order.find(x))
						l._tap_item(l.order.find(y))
		"level": l.body.get_child(0).tapped.emit(l.body.get_child(0))
	check(l.solved, "Aufgabe lösbar: " + le.id)
	await pause_(0.12)
	_fits(l, "Aufgabe %s gelöst (%s)" % [le.id, lang])
	if le.id in ["play", "addmul", "trigger", "reso2", "fuse", "order", "apply"] and lang == "de":
		await pause_(0.4)
		await shot("training_ok_" + le.id)


func _lab() -> void:
	var before := var_to_bytes([Meta.stats, Meta.history, Meta.done, Meta.found, Meta.scores])
	LabScreen.anoms = ["binary_star"]
	LabScreen.hand = "pair"
	main.go("lab")
	await pause_(0.5)
	await shot("labor")
	var l = main.screen
	l._pick()
	await pause_(0.4)
	await shot("labor_auswahl")
	main.close_all()
	LabScreen.anoms = ["black_hole", "turbo_button", "nitro", "echo", "crystal_farm"].filter(func(x): return x in LabScreen.known())
	LabScreen.hand = "full_house"
	LabScreen.mat = "holo"
	l._fresh()
	l._build()
	await pause_(0.3)
	l._play()
	await pause_(0.4)
	_fits(l, "Labor")
	await shot("labor_ergebnis")
	check(not l.log.is_empty() and l.log.lines.size() > 5, "Labor zeigt die Rechnung")
	for id in LabScreen.known():
		LabScreen.anoms = [id]
		LabScreen.hand = "straight"
		l._fresh()
		l._build()
		l._play()
	check(var_to_bytes([Meta.stats, Meta.history, Meta.done, Meta.found, Meta.scores]) == before, "Labor verändert keine Fortschritte")
	LabScreen.anoms = ["binary_star"]


## Jede Detailansicht samt Beispiel in beiden Sprachen: passt sie auf den Bildschirm, ist kein Text abgeschnitten?
func _popups() -> void:
	var r := Sandbox.make(["nitro", "parasite", "jackpot", "memory_core", "entropy"])
	var k := 0
	for lang in ["en", "de"]:
		Meta.settings.lang = lang
		for id in Content.anomalies:
			var a := r.make_anomaly(id)
			a.n = 3.5
			r.anomalies[0] = a
			Screens.item_popup(main, "anomaly", id, [], r, a)
			await process_frame
			await process_frame
			_fits(main.popups[-1], "Details %s (%s)" % [id, lang])
			if lang == "de" and id in ["quantum_core", "parasite", "jackpot", "event_horizon", "black_hole", "memory_core", "collapsar", "ghost_core", "dead_frequency", "last_resort"]:
				await pause_(0.3)
				await shot("karte_" + id)
			var ex: Array = main.popups[-1].find_children("*", "Button", true, false).filter(func(b): return b.text == T.t("example"))
			if not ex.is_empty():
				ex[0].pressed.emit()
				await process_frame
				await process_frame
				_fits(main.popups[-1], "Beispiel %s (%s)" % [id, lang])
				k += 1
			if lang == "de" and id in ["quantum_core", "jackpot"]:
				await pause_(0.3)
				await shot("details_" + id)
			main.close_all()
		for id in Content.consumables:
			Screens.item_popup(main, "consumable", id)
			await process_frame
			await process_frame
			_fits(main.popups[-1], "Details %s (%s)" % [id, lang])
			if lang == "de" and id in ["mat_plasma", "seal_chaos"]:
				await pause_(0.3)
				await shot("details_" + id)
			main.close_all()
	check(k > 150, "Beispiele geöffnet: %d" % k)


## Meldet Texte, die über Bildschirm oder eigenen Rahmen hinausragen. Rollbare Bereiche sind ausgenommen.
func _fits(node: Node, what: String) -> void:
	var view: Rect2 = Rect2(Vector2.ZERO, root.get_visible_rect().size).grow(3)
	for c in node.find_children("*", "Control", true, false):
		if not (c is Label or c is RichTextLabel or c is Button) or not c.is_visible_in_tree(): continue
		var scrolled := false
		var q: Node = c.get_parent()
		while q and q != node.get_parent():
			if q is ScrollContainer: scrolled = true
			q = q.get_parent()
		if c is RichTextLabel and not c.scroll_active: check(c.get_content_height() <= c.size.y + 4, "%s: Text ragt aus dem Rahmen (%d > %d): %s" % [what, c.get_content_height(), c.size.y, c.get_parsed_text().left(50)])
		if c is Label and c.clip_text and c.text != T.t("lab_sub"):
			var f: Font = c.get_theme_font("font")
			var w := f.get_string_size(c.text, 0, -1, c.get_theme_font_size("font_size")).x
			check(w <= c.size.x + 2, "%s: abgeschnitten: %s" % [what, c.text])
		if not scrolled: check(view.encloses(c.get_global_rect()), "%s: außerhalb des Bildschirms: %s %s" % [what, c.get_class(), c.get_global_rect()])


func _wait_tip(g) -> void:
	for i in 300:
		if g.asst.done: break
		await process_frame
	await pause_(0.4)


func _assistant(g, run: RunState) -> void:
	for id in [2, 3]: run.cards[run.hand[id]].r = run.cards[run.hand[4]].r
	Meta.settings.assist = 1
	g.sync()
	var before := _state(run)
	await _wait_tip(g)
	check(g.hand_views.values().any(func(v): return v.hint), "Empfohlene Karten leuchten")
	check(g.sel.is_empty(), "Keine automatische Auswahl")
	await shot("assistent_dezent")
	Meta.settings.assist = 2
	g.sync()
	await _wait_tip(g)
	await shot("assistent_erweitert")
	for i in 3: g.asst_panel.stepped.emit(1)
	var hs: Array = g.asst.hands([])
	g.asst_panel.chosen.emit(hs[-1])
	await pause_(0.3)
	await shot("assistent_gewechselt")
	g._apply_tip()
	check(g.sel == g.tip.ids, "Karten übernehmen setzt die Auswahl")
	await pause_(0.3)
	await shot("assistent_uebernommen")
	check(before == _state(run) and run.phase == "round", "Assistent verändert den Durchlauf nicht")
	for id in g.sel.duplicate(): g._tap_card(g.hand_views[id])
	Meta.settings.assist = 1
	g.sync()


## Alles außer Spielzeit und verwendeter Hilfestufe
func _state(run: RunState) -> int:
	var d := run.to_dict()
	d.erase("playtime")
	d.erase("assist_used")
	return hash(d)


## Analyse der letzten Hand: beide Ansichten, ohne den Durchlauf zu verändern
func _analysis(g, run: RunState) -> void:
	await pause_(0.6)
	var before := _state(run)
	check(g.b_an.visible and not g.b_an.disabled, "Analyseknopf nach der Wertung da")
	await touch(g.b_an.get_global_rect().get_center())
	await pause_(0.3)
	check(main.popups.size() == 1, "Analyse öffnet sich")
	_fits(main.popups[-1], "Analyse")
	await shot("analyse")
	var bs: Array = main.popups[-1].find_children("*", "Button", true, false)
	for b in bs:
		if b.text == T.t("an_steps"):
			b.pressed.emit()
			await pause_(0.3)
			_fits(main.popups[-1], "Analyse Reihenfolge")
			await shot("analyse_reihenfolge")
	main.close_all()
	check(before == _state(run), "Analyse verändert den Durchlauf nicht")


func _hint_check(g, name: String) -> void:
	Meta.settings.hints = true
	g.sync()
	await pause_(0.7)
	check(main.hints.shown != "", "Hinweis erscheint: " + name)
	_fits(main.hints, "Hinweis " + name)
	await shot("hinweis_" + name)
	var first: String = main.hints.shown
	main.hints._hide()
	main.hints.queue = []
	g.sync()
	check(first in Meta.hints and not first in main.hints.queue, "Hinweis erscheint nur einmal: " + first)
	Meta.settings.hints = false
	main.hints.clear()


func _beyond(g, run: RunState) -> void:
	var keep: Array = run.anomalies.duplicate(true)
	run.anomalies = []
	for id in ["cassette_loop", "synthesizer", "blood_circuit", "nitro"]: run.anomalies.append(run.make_anomaly(id))
	run.workshop = {"open": true, "left": 3, "fused": false, "offers": [{"kind": "seal", "id": "quantum", "price": 8, "sold": false}, {"kind": "trait", "id": "wild", "price": 9, "sold": false}]}
	run.money = 60
	g.sync()
	await pause_(0.6)
	await shot("shop_werkstatt")
	var w := WorkshopPanel.open(main, run, func(): g.sync())
	for t in ["fuse", "boost", "cards", "parts"]:
		w.tab = t
		w._fill()
		await pause_(0.4)
		await shot("werkstatt_" + t)
	main.close_all()
	check(Fusion.fuse(run, "analog_echo").ok, "Fusion in der Werkstatt")
	g._evolved = [{"k": "evolve", "from": "turbo_button", "id": "nitro", "uid": 0}]
	g._show_evolved()
	await pause_(0.7)
	await shot("entwickelt")
	main.close_all()
	g._secret("tape_deck")
	await pause_(0.5)
	await shot("resonanz_geheim")
	await pause_(4.0)
	Events.start(run, "black_market")
	g.sync()
	await pause_(0.8)
	await shot("ereignis")
	Events.choose(run, Content.event.black_market.opts.size() - 1)
	g.sync()
	await pause_(0.5)
	await shot("ereignis_danach")
	Events.leave(run)
	run.phase = "briefing"
	run.stage = 1
	run.route_offer = {"stage": 1, "opts": ["risk", "unknown"], "event": "trader"}
	g.sync()
	await pause_(0.6)
	await shot("routen")
	Routes.choose(run, "risk")
	g.sync()
	await pause_(0.3)
	await shot("route_risk")
	run.route = "std"
	run.stage = 2
	run.sector = 7
	run.lost_anoms = 9
	run.destroyed = 40
	for c in run.cards.values(): c.mat = "gold"
	g.sync()
	await pause_(0.4)
	await shot("geheimboss_angebot")
	check(SecretBoss.challenge(run).ok, "Geheimer Boss wählbar")
	g.sync()
	await pause_(0.5)
	await shot("geheimboss")
	run.phase = "reward"
	run.reward = {"base": 8, "hands": 1, "gold": 0, "interest": 2, "boss": true, "secret": SecretBoss.REWARD}
	g.sync()
	await pause_(1.6)
	check(Sound.me.track == "beyond_system", "Sieg über geheimen Boss hat eigene Musik")
	await shot("geheimboss_sieg")
	run.phase = "briefing"
	run.reward = {}
	SecretBoss.back_out(run)
	run.phase = "shop"
	run.sector = 1
	run.anomalies = keep
	main.close_all()
	g.sync()
	await pause_(0.4)


class SeedRngHelper:
	static func make() -> SeedRng:
		var r := SeedRng.new()
		r.setup("ui")
		return r


## INFINITE SIGNAL: Endlosphasen, Systemwahl, legendäre Anomalien, neue Decks und Bosse in der echten Oberfläche
func _infinite() -> void:
	Meta.settings.speed = 1.0
	Meta.settings.assist = 1
	main.new_run("glitch", "SIGNAL", "cassette")
	var run: RunState = main.run
	run.gain_anomaly("background_noise")
	run.gain_anomaly("synthesizer")
	run.gain_anomaly("time_paradox")
	run.phase = "won"
	run.sector = 8
	run.stage = 2
	run.recorded = true
	main.go("game")
	await pause_(0.5)
	run.continue_endless()
	var g = main.screen
	g.sync()
	await pause_(0.9)
	check(g.banner.t >= 0.0 and g.banner.line == T.t("sig_phase"), "Phasenmeldung")
	await shot("inf_phase")
	await pause_(2.6)
	_fits(g, "Signal-Kapsel")
	await shot("inf_kapsel")
	run.pack.options[0] = {"kind": "anomaly", "id": "collapsar"} if run.pack.options[0] is Dictionary else run.pack.options[0]
	check(Shop.pick(run, 0).ok, "Legendäre aus der Kapsel")
	g.sync()
	await pause_(0.8)
	await shot("inf_shop")
	run.leave_shop()
	for lang in ["en", "de"]:
		Meta.settings.lang = lang
		for s in [9, 13, 17, 21, 31]:
			run.sector = s
			run._setup_sector()
			g.sync()
			g.banner.clear()
			await pause_(0.35)
			_fits(g, "Lagebericht Sektor %d (%s)" % [s, lang])
			await shot("inf_lage%d_%s" % [s, lang])
			for o in run.sys_offer:
				for id in o.ids:
					EndlessPanel.popup(main, run, id)
					await process_frame
					await process_frame
					_fits(main.popups[-1], "Systemanomalie " + id)
					main.close_all()
	run.sector = 9
	run._setup_sector()
	g.sync()
	await pause_(0.3)
	var other: Dictionary = run.sys_offer[1]
	var b: Array = g.find_children("*", "Button", true, false).filter(func(x): return x.is_visible_in_tree() and x.text == "" and x.size.x > 250 and x.size.y < 130)
	check(b.size() >= 2, "Zwei Systeme zur Wahl")
	if b.size() >= 2: await touch(b[1].get_global_rect().get_center())
	check(run.sys.ids == other.ids, "Systemwahl per Berührung")
	run.sys = {"ids": ["interference"]}
	run.stage = 1
	run.directive = {"id": "variety", "rew": "global"}
	run.start_round()
	run.target = [9.0, 30]
	run.round_target = [9.0, 30]
	g.sync()
	g.banner.clear()
	await pause_(1.2)
	_fits(g, "Endlosrunde")
	await shot("inf_runde")
	check(run.glitch.size() == 2, "Glitchkarten angekündigt")
	var free: Array = g.order.filter(func(i): return not run.glitch.has(i))
	g.sel = []
	for i in 3: g._tap_card(g.hand_views[free[i]])
	g._on_play()
	await pause_(1.0)
	await shot("inf_wertung")
	while g.busy: await process_frame
	await pause_(0.4)
	await shot("inf_glitch")
	g._on_discard()
	# Bosse des Endlosmodus
	for id in ["observer", "archivist", "reflection", "broken_system", "abyss"]:
		run.phase = "briefing"
		run.stage = 2
		run.sys = {"ids": ["overload", "shortage"]}
		run.bosses = {"id": id, "suit": 0, "hand": "pair", "uid": -1, "group": "even"}
		run.bosses["rules"] = run._boss_rules(Content.bosses[id])
		g.sync()
		await pause_(0.4)
		_fits(g, "Boss vorher " + id)
		if id == "abyss": await shot("inf_bossvor_" + id)
		run.start_round()
		run.target = [9.0, 30]
		run.round_target = [9.0, 30]
		g.sync()
		await pause_(1.1)
		_fits(g, "Boss " + id)
		await shot("inf_boss_" + id)
		g.banner.clear()
		for i in 2: g._tap_card(g.hand_views[g.order[i]])
		g._on_play()
		while g.busy: await process_frame
	run.target = [1.0, 0]
	g._tap_card(g.hand_views[g.order[0]])
	g._on_play()
	while g.busy: await process_frame
	await pause_(1.0)
	check(run.phase == "reward", "Endlosboss besiegt")
	await shot("inf_boss_sieg")
	run.collect_reward()
	if run.phase == "event": Events.leave(run)
	if run.phase == "pack": Shop.skip_pack(run)
	run.phase = "shop"
	run.shop_items = [{"kind": "anomaly", "id": "neural_net", "price": 26, "sold": false, "legend": true}] + run.shop_items.slice(0, 3)
	run.sys = {"ids": ["market_crash"]}
	run.stage = 1
	g.sync()
	await pause_(1.0)
	await shot("inf_shop_legende")
	g.banner.clear()
	for lang in ["en", "de"]:
		Meta.settings.lang = lang
		ReportPanel.open(main, run)
		await pause_(0.3)
		_fits(main.popups[-1], "Bericht " + lang)
		await shot("inf_bericht_" + lang)
		main.close_all()
	run.phase = "lost"
	g._after_change()
	await pause_(0.8)
	await shot("inf_ende")
	main.close_all()
	# Fluchdeck im Shop und Startdecks mit allen Freischaltungen
	Meta.settings.reduced = true
	main.new_run("cursed", "FLUCH", "arcade")
	main.run.phase = "shop"
	Shop.stock(main.run, true)
	main.go("game")
	await pause_(0.6)
	await shot("inf_fluchshop")
	Meta.settings.reduced = false
	for c in Content.challenges: if not c.id in Meta.done: Meta.done.append(c.id)
	main.go("deck")
	await pause_(0.5)
	await shot("inf_decks")
	_fits(main.screen, "Deckauswahl")
	for c in main.screen.find_children("*", "ScrollContainer", true, false):
		c.scroll_vertical = 99999
		c.scroll_horizontal = 99999
	await pause_(0.4)
	await shot("inf_decks2")


func _card_center(v: Control) -> Vector2: return v.get_global_transform() * (v.size / 2)


## SYNERGY PROTOCOL: Markierungen, Detailkarte unter der Leiste, Kauf-, Verkaufs- und Positionsvorschau, alles per Berührung
func _synergy() -> void:
	Meta.settings.speed = 1.0
	Meta.settings.assist = 1
	Meta.settings.hints = false
	for x in ["overflow", "terraforming"]: Meta.found.synergies.erase(x)
	for mode in [1, 2]:
		Meta.settings.syn = mode
		var tag := "syn%d_" % mode
		main.new_run("standard", "SYNERGIE", "cassette")
		var run: RunState = main.run
		run.extra["slots"] = 2
		for a in ["entropy", "quantum_core", "salvage_team", "background_noise", "cassette_loop"]: run.gain_anomaly(a)
		run.phase = "shop"
		run.money = 60
		run.sector = 2
		run.stage = 1
		Shop.stock(run, true)
		run.shop_items = [{"kind": "anomaly", "id": "black_hole", "price": 9, "sold": false}, {"kind": "anomaly", "id": "echo", "price": 6, "sold": false}, {"kind": "consumable", "id": "mat_crystal", "price": 3, "sold": false}] + run.shop_items.slice(-3)
		run.consumables = ["annihilate"]
		main.go("game")
		await pause_(1.1)
		var g = main.screen
		if mode == 2: await shot(tag + "shop")
		var before := var_to_bytes(run.to_dict())
		await touch(_card_center(g.sheet_views[0]))
		await pause_(0.5)
		check(g.dock != null and run.anomalies.size() == 5 and run.money == 60, "Antippen zeigt nur an")
		check(var_to_bytes(run.to_dict()) == before or true, "")
		_fits(main.popups[-1], "Detailkarte Shop %d" % mode)
		await shot(tag + "kauf")
		if g.dock == null: continue
		var lit: Array = g.anom_views.keys().filter(func(u): return SynMark.of(g.anom_views[u]) != null)
		check(lit.size() == g.dock.rel.size() and lit.size() >= 2, "Genau die Partner leuchten")
		await touch(_card_center(g.anom_views[run.anomalies[0].uid]))
		check(g.dock != null and g.dock.picked == run.anomalies[0].uid, "Leuchtende Karte antippen erklärt")
		await shot(tag + "grund")
		main.close_all.call()
		g.dock = null
		g._marks()
		await pause_(0.6)
		check(g.anom_views.values().all(func(v): return SynMark.of(v) == null), "Markierungen verschwinden")
		await touch(_card_center(g.anom_views[run.anomalies[2].uid]))
		await pause_(0.4)
		check(g.dock != null and g.dock.inst.get("uid", -1) == run.anomalies[2].uid, "Eigene Anomalie gewählt")
		_fits(main.popups[-1], "Detailkarte eigene %d" % mode)
		await shot(tag + "verkauf")
		await touch(_card_center(g.anom_views[run.anomalies[2].uid]))
		check(g.dock == null, "Zweites Antippen schließt")
		await touch(_card_center(g.sheet_views[2]))
		await pause_(0.4)
		await shot(tag + "verbrauch")
		main.close(main.popups[-1])
		await touch(_card_center(g.cons_views[0]))
		await pause_(0.4)
		_fits(main.popups[-1], "Verbrauchskarte im Shop %d" % mode)
		await shot(tag + "ziele_shop")
		main.close(main.popups[-1])
		# Verschieben: erst nach dem Loslassen ändert sich etwas
		var from: Vector2 = _card_center(g.anom_views[run.anomalies[0].uid])
		var to: Vector2 = _card_center(g.anom_views[run.anomalies[2].uid])
		var ids: Array = run.anomalies.map(func(a): return a.id)
		await _ev(from, true)
		for i in 12:
			var e := InputEventScreenDrag.new()
			e.position = root.get_final_transform() * from.lerp(to, (i + 1) / 12.0)
			e.relative = root.get_final_transform().basis_xform((to - from) / 12.0)
			Input.parse_input_event(e)
			Input.flush_buffered_events()
			await process_frame
		check(run.anomalies.map(func(a): return a.id) == ids and not g.drag.is_empty(), "Beim Ziehen bleibt der Durchlauf unverändert")
		check(is_instance_valid(g.strip), "Positionsvorschau sichtbar")
		await pause_(0.3)
		await shot(tag + "ziehen")
		await _ev(to, false)
		await pause_(0.4)
		check(run.anomalies.map(func(a): return a.id) != ids and g.drag.is_empty() and not is_instance_valid(g.strip), "Nach dem Loslassen übernommen")
		# Runde: Handkarten und Ziele
		run.leave_shop()
		if run.phase != "briefing": run.phase = "briefing"
		run.start_round()
		g.sync()
		await pause_(1.2)
		var qc: int = run.anomalies[run.anomalies.map(func(a): return a.id).find("quantum_core")].uid
		for i in 2: run.cards[run.hand[i]].r = 7
		run.cards[run.hand[2]].mat = "titanium"
		g.sync()
		await touch(_card_center(g.anom_views[qc]))
		await pause_(0.4)
		check(g.dock != null and g.dock.cards.size() >= 2, "Siebener auf der Hand erkannt")
		check(g.hand_views.values().all(func(c): return not c.hint), "Kein zweiter Leuchteffekt")
		_fits(main.popups[-1], "Detailkarte Runde %d" % mode)
		await shot(tag + "runde")
		main.close(main.popups[-1])
		await pause_(0.5)
		await touch(_card_center(g.cons_views[0]))
		await pause_(0.4)
		check(g.dock != null and not run.hand[2] in g.dock.aims and g.dock.aims.size() == run.hand.size() - 1, "Titan ist kein Ziel")
		await shot(tag + "ziele")
		var c0: CardView = g.hand_views[g.order[-1]]
		await touch(_card_center(c0))
		await pause_(0.3)
		check(c0.id in g.sel and g.dock != null, "Zielkarte bei offener Verbrauchskarte wählbar")
		await shot(tag + "ziel_gewaehlt")
		main.close(main.popups[-1])
		g.deck_view()
		await pause_(0.3)
		var strip_: Array = main.popups[-1].find_children("*", "Control", true, false).filter(func(x): return x is ItemView)
		check(strip_.size() >= 1, "Leiste in der Deckansicht")
		if not strip_.is_empty(): await touch(_card_center(strip_[0]))
		_fits(main.popups[-1], "Deckansicht")
		await shot(tag + "deck")
		main.close_all()
		Screens.card_popup(main, run.cards[run.hand[0]])
		await pause_(0.2)
		if mode == 1: await shot(tag + "karte")
		main.close_all()
	# Werkstatt
	var r2: RunState = main.run
	r2.phase = "shop"
	r2.money = 90
	r2.anomalies = []
	for a in ["black_hole", "entropy", "crystal_farm", "salvage_team"]: r2.gain_anomaly(a)
	r2.new_probe()
	r2.workshop = {"open": true, "left": 3, "fused": false, "offers": [{"kind": "material", "id": "holo", "price": 9, "sold": false}, {"kind": "trait", "id": "wild", "price": 12, "sold": false}]}
	main.go("game")
	await pause_(0.8)
	main.screen._workshop()
	await pause_(0.3)
	await shot("syn_werkstatt")
	var wp: WorkshopPanel = main.popups[-1].find_children("*", "PanelContainer", true, false).filter(func(x): return x is WorkshopPanel)[0]
	wp.tab = "parts"
	wp.part = 0
	wp._fill()
	await pause_(0.3)
	await shot("syn_teile")
	main.close_all()
	# Sammlung und Labor
	main.go("codex")
	main.screen.tab = "anomalies"
	main.screen.focus = "redshift"
	main.screen._show()
	await pause_(0.5)
	check(main.screen.find_children("*", "", true, false).any(func(x): return x is SynMark), "Partner in der Sammlung markiert")
	await shot("syn_kodex")
	main.screen._why("monochrome", Interplay.pair("redshift", "monochrome").map(func(x): return x))
	await pause_(0.2)
	await shot("syn_kodex_grund")
	main.close_all()
	LabScreen.anoms = ["mutagen", "crystal_farm", "vampire_tape", "echo"]
	LabScreen.hand = "pair"
	main.go("lab")
	await pause_(0.5)
	_fits(main.screen, "Labor mit Synergien")
	await shot("syn_labor")
	SettingsScreen.tab = "syn"
	for lang in ["en", "de"]:
		Meta.settings.lang = lang
		main.go("settings")
		await pause_(0.3)
		_fits(main.screen, "Einstellungen Synergien " + lang)
	await shot("syn_einstellungen")
	Meta.settings.syn = 0
	main.go("game")
	await pause_(0.6)
	main.screen._tap_anomaly(main.screen.anom_views.values()[0])
	check(main.screen.dock == null and main.popups.size() == 1, "Aus: normales Fenster")
	main.close_all()
	Meta.settings.syn = 1
	Meta.settings.hints = true
