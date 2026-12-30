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
		elif s == "settings":
			for t in ["play", "image", "effects", "audio"]:
				SettingsScreen.tab = t
				main.screen._build()
				await pause_(0.2)
				await shot("einstellungen_" + t)
			SettingsScreen.tab = "play"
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
	Meta.settings.speed = 1.0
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
	print("UI-Durchlauf: %d Schritte, Ende in Sektor %d (%s)" % [steps, run.sector, run.phase])
	SaveStore.remove(Meta.RUN_FILE)
	SaveStore.remove(Meta.META_FILE)
	print("UI-Prüfungen fehlgeschlagen: %d" % bad)
	quit(1 if bad else 0)


class SeedRngHelper:
	static func make() -> SeedRng:
		var r := SeedRng.new()
		r.setup("ui")
		return r
