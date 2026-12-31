extends SceneTree
## Schreibt docs/NEU-0.6.0.md aus den Spieldaten. Aufruf: godot --headless --path . -s tools/gen_docs_060.gd

func plain(t: String) -> String:
	for p in ["\\[img[^\\]]*\\][^\\[]*\\[/img\\] ?", "\\[/?[a-z]+[^\\]]*\\]", "</?[a-z]?>"]:
		t = RegEx.create_from_string(p).sub(t, "", true)
	return t.replace("\n", " ").replace("|", "/").strip_edges()


func _init() -> void:
	Content.load_all()
	var o := ["# Neue Inhalte in 0.6.0", "", "Aus den Spieldaten erzeugt mit `tools/gen_docs_060.gd`. Enthält alle Geheimnisse des Updates.", ""]
	var need := {}
	for c in Content.challenges:
		if c.reward.begins_with("legend:"): need[c.reward.get_slice(":", 1)] = plain(T.desc(c))
	o.append_array(["## Legendäre Anomalien (%d)" % Content.special.legend.size(), "", "Im normalen Durchlauf ab Sektor %d mit %d %% Chance je Shop, im Endlosmodus %d %%. Dazu eine Kapsel mit drei Legendären zu Beginn jeder Endlosphase." % [Content.endless.legend_from, roundi(Content.endless.legend_chance * 100), roundi(Content.endless.legend_endless * 100)], "", "| Name | Klassen | Wirkung | Schwäche | Tipp | Freischaltung |", "|---|---|---|---|---|---|"])
	for id in Content.special.legend:
		var d: Dictionary = Content.anomalies[id]
		o.append("| **%s** | %s | %s | %s | %s | %s |" % [T.n(d), ", ".join(d.cls.map(func(k): return T.n(Content.shop.classes[k]))), plain(T.desc(d)), plain(T.fill(T.pick(d.bad), d)) if d.has("bad") else "–", plain(T.pick(d.tip)), need.get(id, "von Beginn an")])
	o.append_array(["", "Schwarze Sonne, Bauplan und die übrigen Kopier- und Verstärkerregeln stehen in `docs/ARCHITEKTUR.md`.", "", "## Startdecks", "", "| Deck | Regeln | Nachteil | Freischaltung |", "|---|---|---|---|"])
	for id in ["cursed", "glitch", "zero_sector"]:
		var d: Dictionary = Content.decks[id]
		var c: Dictionary = Content.challenges.filter(func(x): return x.id == d.unlock)[0]
		o.append("| **%s** | %s | %s | %s |" % [T.n(d), plain(T.desc(d)), plain(T.pick(d.bad)), plain(T.desc(c))])
	o.append_array(["", "## Endlosmodus", "", "Der Sieg nach Sektor 8 bleibt gewertet, egal was danach passiert.", "", "| Phase | ab Sektor | Regel |", "|---|---|---|"])
	for p in Content.endless.phases: o.append("| **%s** | %d | %s |" % [T.n(p), p.from, T.pick(p.info)])
	o.append_array(["", "### Systemanomalien (%d)" % Content.endless.systems.size(), "", "Gelten einen Sektor lang und stehen vor der ersten Herausforderung fest. Es liegen immer zwei Angebote bereit.", "", "| Name | Wirkung | Gegenmittel | ab Phase |", "|---|---|---|---|"])
	for s in Content.endless.systems: o.append("| **%s** | %s | %s | %d |" % [T.n(s), plain(EndlessPanel.desc(null, s.id)), T.pick(s.tip), s.pool])
	o.append_array(["", "### Direktiven", "", "Freiwilliges Ziel in der zweiten Herausforderung jedes Endlossektors. Verfehlen kostet nichts.", "", "| Aufgabe |", "|---|"])
	for d in Content.endless.directives: o.append("| %s |" % plain(T.n(d)))
	o.append_array(["", "Belohnungen: " + " · ".join(Content.endless.rewards.map(func(r): return plain(EndlessPanel.reward_text(r.id)))), "", "### Bosse des Endlosmodus", "", "Alle vier Sektoren einer davon, sonst die bekannten.", "", "| Boss | ab Sektor | Regel (Boss-Stufe Arcade) |", "|---|---|---|"])
	for id in ["observer", "archivist", "reflection", "broken_system", "abyss"]:
		var r := RunState.create("standard", "DOC")
		r.endless = true
		r.sector = 20
		r.bosses = {"id": id, "suit": 1, "hand": "pair", "uid": -1, "group": "even"}
		r.bosses["rules"] = r._boss_rules(Content.bosses[id])
		o.append("| **%s** | %d | %s |" % [T.n(Content.bosses[id]), Content.bosses[id].min, plain(T.boss_desc(Content.bosses[id], r))])
	o.append_array(["", "## Neue Synergien", "", "| Name | Anomalien | Wirkung |", "|---|---|---|"])
	for s in Content.synergies: if int(s.get("era", 0)) >= 6: o.append("| **%s** | %s | %s |" % [T.n(s), " + ".join(s.need.map(func(id): return T.n(Content.anomalies[id]))), plain(T.desc(s))])
	o.append_array(["", "## Neue Herausforderungen", "", "| Name | Aufgabe |", "|---|---|"])
	for c in Content.challenges:
		if c.reward.begins_with("legend:") or c.reward in ["deck:cursed", "deck:glitch", "deck:zero_sector", "back:abyss"] : o.append("| **%s** | %s |" % [T.n(c), plain(T.desc(c))])
	FileAccess.open("res://docs/NEU-0.6.0.md", FileAccess.WRITE).store_string("\n".join(o) + "\n")
	quit()
