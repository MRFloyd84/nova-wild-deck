extends SceneTree
## Misst Rechenzeiten des Regelkerns und den Speicherbedarf langer Sitzungen.
## Aufruf: godot --headless --path . -s tests/perf.gd       (läuft auch mit dem Stand 0.5.1, dann ohne Endlos-Teil)

func _init() -> void:
	Content.load_all()
	SaveStore.dir = "user://perf_"
	for n in [5, 10]:
		for cards in [52, 160]: core(n, cards)
	if "endless" in Content: endless_long()
	quit()


func make(n: int, cards: int, sd: String) -> RunState:
	var r := RunState.create("standard", sd)
	r.extra["slots"] = 12
	for id in ["background_noise", "echo", "cosmic_eye", "binary_star", "regolith", "crystal_farm", "entropy", "synthesizer", "singularity", "golden_ratio"].slice(0, n): r.gain_anomaly(id)
	while r.cards.size() < cards: r.add_card(2 + r.cards.size() % 13, r.cards.size() % 4)
	r.start_round()
	r.target = [9.0, 300]
	return r


func core(n: int, cards: int) -> void:
	var r := make(n, cards, "PERF")
	var t := Time.get_ticks_usec()
	for i in 1500: Scoring.preview(r, r.hand.slice(i % 3, i % 3 + 5))
	var a := (Time.get_ticks_usec() - t) / 1500.0
	t = Time.get_ticks_usec()
	for i in 60:
		var s := PokerAssistant.new()
		s.update(r)
		s.finish()
	var b := (Time.get_ticks_usec() - t) / 60.0
	t = Time.get_ticks_usec()
	var k := 0
	for q in 60:
		var x := make(n, cards, "P%d" % q)
		while x.phase == "round":
			x.play(x.hand.slice(0, 5))
			k += 1
	var c := (Time.get_ticks_usec() - t) / float(k)
	t = Time.get_ticks_usec()
	for i in 100: SaveStore.write("perf.sav", r.to_dict())
	print("%2d Anomalien, %3d Karten: Vorschau %.0f µs | Assistent %.2f ms | Hand samt Aufbau %.0f µs | Speichern %.2f ms" % [n, cards, a, b / 1000, c, (Time.get_ticks_usec() - t) / 1e5])
	SaveStore.remove("perf.sav")


## 60 Endlossektoren am Stück mit festen Zielen: Rechenzeit und Speicher dürfen nicht wachsen
func endless_long() -> void:
	var r := RunState.create("glitch", "LANG")
	r.extra["slots"] = 12
	for id in ["collapsar", "chrono_break", "black_sun", "neural_net", "infinity", "ghost_core", "core_dump", "background_noise"]: r.gain_anomaly(id)
	r.set("endless", true)
	r.sector = 9
	r._setup_sector()
	r.phase = "briefing"
	var out := []
	var t := Time.get_ticks_usec()
	var hands := 0
	while r.sector < 129:
		match r.phase:
			"briefing": r.start_round()
			"round":
				r.target = [1.0, 0]
				r.round_target = [9.0, 9]
				r.hands_left = 4
				r.play(r.hand.slice(0, 5))
				hands += 1
			"reward": r.collect_reward()
			"event":
				Events.choose(r, Content.event[r.event.id].opts.size() - 1)
				Events.leave(r)
			"pack": Shop.skip_pack(r)
			"shop":
				r.leave_shop()
				if r.sector % 30 == 9 and r.stage == 0 and (out.is_empty() or out[-1][0] != r.sector):
					out.append([r.sector, "%.0f µs je Hand" % ((Time.get_ticks_usec() - t) / float(maxi(1, hands))), "%.1f MB" % (OS.get_static_memory_usage() / 1048576.0), "%.1f kB Spielstand" % (var_to_bytes(r.to_dict()).size() / 1024.0)])
					t = Time.get_ticks_usec()
					hands = 0
			_:
				print("Ende: ", r.phase, " in Sektor ", r.sector)
				break
	for o in out: print("Endlos Sektor ", o)
