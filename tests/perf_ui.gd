extends SceneTree
## Lange Sitzung an der Oberfläche: Menüs, Details und Pause immer wieder öffnen. Objekte und Speicher dürfen nicht wachsen.
## Aufruf: godot --headless --path . -s tests/perf_ui.gd

func _init() -> void: _go.call_deferred()


func w(t: float) -> void: await create_timer(t).timeout


func _go() -> void:
	Content.load_all()
	SaveStore.dir = "user://perfui_"
	Meta.settings.assist = 2
	Meta.settings.boot = false
	Meta.settings.hints = false
	var main = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	main.new_run("glitch", "LANG", "cassette")
	var run: RunState = main.run
	run.phase = "won"
	run.sector = 8
	run.stage = 2
	run.recorded = true
	run.continue_endless()
	Shop.skip_pack(run)
	run.leave_shop()
	for id in ["collapsar", "ghost_core", "background_noise", "black_sun", "neural_net"]: run.gain_anomaly(id)
	while run.cards.size() < 150: run.add_card(2 + run.cards.size() % 13, run.cards.size() % 4)
	run.start_round()
	main.go("game")
	await w(1.0)
	for k in 6:
		for i in 15:
			main.go("codex")
			for t in ["anomalies", "legends", "systems"]:
				main.screen.tab = t
				main.screen._show()
			await process_frame
			main.go("deck")
			await process_frame
			main.go("game")
			await process_frame
			main.screen.pause()
			main.close_all()
			main.screen.deck_view()
			main.close_all()
			ReportPanel.open(main, run)
			Screens.item_popup(main, "anomaly", "collapsar", [], run, run.anomalies[0])
			main.close_all()
			await process_frame
		main.propagate_notification(NOTIFICATION_APPLICATION_PAUSED)
		main.propagate_notification(NOTIFICATION_APPLICATION_RESUMED)
		await w(0.8)
		print("nach %3d Umläufen: %d Knoten, %d Objekte, %.1f MB" % [(k + 1) * 15, Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_COUNT), OS.get_static_memory_usage() / 1048576.0])
	SaveStore.remove(Meta.RUN_FILE)
	SaveStore.remove(Meta.META_FILE)
	quit()
