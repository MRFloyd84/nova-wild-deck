extends SceneTree
## Misst Gewinnquoten je Schwierigkeitsgrad mit dem kompetenten Bot.
## Aufruf: godot --headless --path . -s sim/difficulty.gd -- <Stufe|alt> <Anzahl> <Startnummer> <Ausgabe.json> [Deck]

func _init() -> void:
	Content.load_all()
	Expert.without = OS.get_environment("OHNE").split(",", false)
	if "evo" in Expert.without: Content.evolution_from = {}
	Expert.classic = OS.has_environment("KLASSISCH")
	Expert.secrets = OS.has_environment("GEHEIM")
	var a := OS.get_cmdline_user_args()
	var d: String = a[0]
	var n := int(a[1])
	var start := int(a[2])
	var out := {"diff": d, "runs": []}
	var decks: Array = Content.decks.keys() if a.size() < 5 else [a[4]]
	var t0 := Time.get_ticks_msec()
	for i in range(start, start + n):
		var st: String = ["balanced", "economy", "mult", "resonance", "deck"][i % 5]
		var r := Expert.run_one(st, decks[(i / 5) % decks.size()], "D%s%d" % [d.left(3).to_upper(), i], 24, d)
		out.runs.append({"st": st, "deck": r.deck_id, "won": r.phase == "won", "sec": r.sector, "stage": r.stage, "boss": r.bosses.id,
			"rules": r.get("bosses").get("mods", []), "beat": r.stats.bosses, "earn": r.stats.earned, "money": r.money, "best": BigNumber.from_array(r.best_hand).log10v(),
			"mult": BigNumber.from_array(r.best_mult).log10v(), "an": r.anomalies.map(func(x): return x.id), "log": r.stats.get("log", []), "tally": r.stats.get("tally", {})})
	out["ms"] = Time.get_ticks_msec() - t0
	FileAccess.open(a[3], FileAccess.WRITE).store_string(JSON.stringify(out))
	quit()
