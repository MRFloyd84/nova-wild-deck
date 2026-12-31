extends SceneTree
## Misst Gewinnquoten je Schwierigkeitsgrad mit dem kompetenten Bot.
## Aufruf: godot --headless --path . -s sim/difficulty.gd -- <Stufe|alt> <Anzahl> <Startnummer> <Ausgabe.json> [Deck]

## "alt" als Deck: nur die Startdecks aus 0.5.1, für den Vergleich beider Versionen
const NEW_DECKS := ["cursed", "glitch", "zero_sector"]


func _init() -> void:
	Content.load_all()
	# WERT="decks.cursed.price:1.2,endless.growth:0.2" ändert Werte nur für diese Messung
	for w in OS.get_environment("WERT").split(",", false):
		var p := w.get_slice(":", 0).split(".")
		var o = {"decks": Content.decks, "endless": Content.endless, "balance": Content.balance, "anomalies": Content.anomalies}[p[0]]
		for k in range(1, p.size() - 1): o = o[p[k]]
		var y := w.get_slice(":", 1)
		o[p[-1]] = float(y) if y.is_valid_float() else [y]
	Expert.without = OS.get_environment("OHNE").split(",", false)
	if "evo" in Expert.without: Content.evolution_from = {}
	Expert.classic = OS.has_environment("KLASSISCH")
	Expert.endless_to = int(OS.get_environment("ENDLOS")) if OS.has_environment("ENDLOS") else 0
	Expert.secrets = OS.has_environment("GEHEIM")
	var a := OS.get_cmdline_user_args()
	var d: String = a[0]
	var n := int(a[1])
	var start := int(a[2])
	var out := {"diff": d, "runs": []}
	var decks: Array = Content.decks.keys() if a.size() < 5 or a[4] == "-" else Content.decks.keys().filter(func(x): return not x in NEW_DECKS) if a[4] == "alt" else [a[4]]
	var t0 := Time.get_ticks_msec()
	for i in range(start, start + n):
		var styles: Array = OS.get_environment("STILE").split(",") if OS.has_environment("STILE") else ["balanced", "economy", "mult", "resonance", "deck"]
		var st: String = styles[i % styles.size()]
		var r := Expert.run_one(st, decks[(i / styles.size()) % decks.size()], "D%s%d" % [d.left(3).to_upper(), i], 24, d)
		out.runs.append({"st": st, "deck": r.deck_id, "won": r.stats.get("won", r.phase == "won"), "contrib": r.stats.get("contrib", {}), "plays": r.plays, "sys": r.sys.get("ids", []), "sec": r.sector, "stage": r.stage, "boss": r.bosses.id,
			"rules": r.get("bosses").get("mods", []), "beat": r.stats.bosses, "earn": r.stats.earned, "money": r.money, "best": BigNumber.from_array(r.best_hand).log10v(),
			"mult": BigNumber.from_array(r.best_mult).log10v(), "an": r.anomalies.map(func(x): return x.id), "log": r.stats.get("log", []), "tally": r.stats.get("tally", {})})
	out["ms"] = Time.get_ticks_msec() - t0
	FileAccess.open(a[3], FileAccess.WRITE).store_string(JSON.stringify(out))
	quit()
