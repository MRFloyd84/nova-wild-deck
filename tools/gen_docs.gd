extends SceneTree
## Schreibt docs/NEU-0.5.0.md aus den Spieldaten. Aufruf: godot --headless --path . -s tools/gen_docs.gd

func plain(t: String) -> String:
	for p in ["\\[img[^\\]]*\\][^\\[]*\\[/img\\] ?", "\\[/?[a-z]+[^\\]]*\\]", "</?[a-z]?>"]:
		var r := RegEx.create_from_string(p)
		t = r.sub(t, "", true)
	return t.replace("\n", " ").replace("|", "/").strip_edges()


func _init() -> void:
	Content.load_all()
	var o := ["# Neue Inhalte in 0.5.0", "", "Aus den Spieldaten erzeugt mit `tools/gen_docs.gd`. Enthält alle Geheimnisse des Updates.", ""]
	var an := func(id): return T.n(Content.anomalies[id])
	o.append_array(["## Fusionen (%d)" % Content.fusions.size(), "", "Nur in der Werkstatt, eine je Besuch, erst nach Tippen auf „Fusionieren“. Beide Zutaten werden verbraucht. Entwickelte Formen zählen als Zutat.", "", "| Zutaten | Ergebnis | Lumen | Wirkung | Nachteil |", "|---|---|---|---|---|"])
	for f in Content.fusions: o.append("| %s + %s | **%s** | %d | %s | %s |" % [an.call(f.a), an.call(f.b), an.call(f.id), f.cost, plain(T.desc(Content.anomalies[f.id])), f.de])
	o.append_array(["", "Die Werkstattpreise steigen wie alle Preise mit den Sektoren.", "", "## Entwicklungen (%d)" % Content.evolutions.size(), "", "Verwandelt wird beim Gewinn einer Herausforderung, jede Anomalie höchstens einmal.", "", "| Anomalie | Bedingung | Wird zu | Wirkung |", "|---|---|---|---|"])
	for e in Content.evolutions: o.append("| %s | %s | **%s** | %s |" % [an.call(e.base), plain(e.de), an.call(e.id), plain(T.desc(Content.anomalies[e.id]))])
	o.append_array(["", "## Verfluchte Anomalien (%d)" % Content.special.cursed.size(), "", "Ab Sektor 2 gelegentlich im Shop, außerdem durch Ereignisse. Der Nachteil steht immer auf der Karte, alle sind verkäuflich.", "", "| Name | Wirkung und Nachteil |", "|---|---|"])
	for id in Content.special.cursed: o.append("| **%s** | %s |" % [an.call(id), plain(T.full(Content.anomalies[id]))])
	o.append_array(["", "## Geheime Synergien (%d)" % Content.synergies.size(), "", "Wirken, sobald beide Anomalien aktiv sind. Die Reihenfolge ist egal.", "", "| Name | Anomalien | Wirkung |", "|---|---|---|"])
	for s in Content.synergies: o.append("| **%s** | %s | %s |" % [T.n(s), " + ".join(s.need.map(an)), plain(T.desc(s))])
	o.append_array(["", "## Geheime Bosse (%d)" % Content.secret_bosses.size(), "", "Erscheinen als Wahlmöglichkeit vor einem Bosskampf. Belohnung +%d Lumen." % SecretBoss.REWARD, "", "| Boss | Auslöser | Regel (Boss-Stufe Arcade) |", "|---|---|---|"])
	for b in Content.secret_bosses:
		var r := RunState.create("standard", "DOC")
		r.bosses = {"id": b, "suit": 1, "hand": "pair", "uid": -1, "group": "even"}
		r.bosses["rules"] = r._boss_rules(Content.bosses[b])
		o.append("| **%s** | %s | %s |" % [T.n(Content.bosses[b]), T.pick(Content.bosses[b].hint), plain(T.boss_desc(Content.bosses[b], r))])
	o.append_array(["", "## Wege", "", "In rund einem Drittel der Sektoren steht bei einer der ersten beiden Herausforderungen eine Wegewahl. Standard ist vorausgewählt.", "", "| Weg | Bedeutung |", "|---|---|"])
	for w in ["std", "risk", "eco", "unknown"]: o.append("| **%s** | %s |" % [T.t("route_" + w), plain(T.t("route_%s_d" % w)).replace("%s", "wird angezeigt")])
	o.append_array(["", "## Ereignisse (%d)" % Content.events.size(), "", "Chance %d %% nach jeder Herausforderung, dazu über den unbekannten Weg. Die letzte Option ist immer folgenlos." % roundi(Events.CHANCE * 100), "", "| Ereignis | ab Sektor | Optionen |", "|---|---|---|"])
	for e in Content.events: o.append("| **%s** | %d | %s |" % [T.n(e), e.min, "<br>".join(e.opts.map(func(q): return "%s: %s" % [T.n(q), plain(T.desc(q))]))])
	o.append_array(["", "## Werkstatt", "", "Chance 40 % nach einem Boss, sonst 12 %. Drei Arbeiten und eine Fusion je Besuch.", "", "| Arbeit | Grundpreis |", "|---|---|", "| Anomalie verbessern | %d |" % Workshop.COST.boost, "| Modifikation umbauen | %d |" % Workshop.COST.remod, "| Karte bereinigen | %d |" % Workshop.COST.cleanse, "| Seltene Modifikation einbauen | %d bis %d |" % [Workshop.RARE.map(func(x): return x[2]).min(), Workshop.RARE.map(func(x): return x[2]).max()], ""])
	var f := FileAccess.open("res://docs/NEU-0.5.0.md", FileAccess.WRITE)
	f.store_string("\n".join(o))
	quit()
