extends SceneTree
## Balancing-Simulation.
## Aufruf: godot --headless --path . -s sim/simulate.gd -- [Durchläufe je Kombination] [Deck|alle] [Ausgabedatei]

func _init() -> void:
	Content.load_all()
	var a := OS.get_cmdline_user_args()
	var n := int(a[0]) if a.size() > 0 else 20
	var decks: Array = Content.decks.keys() if a.size() > 1 and a[1] == "alle" else [a[1] if a.size() > 1 else "standard"]
	var out := []
	var an := {}
	var boss := {}
	var t0 := Time.get_ticks_msec()
	out.append("| Strategie | Deck | Siege | Ø Sektor | Tod in Sektor 1–8 | Ø beste Hand (10^x) | Ø Lumen |")
	out.append("|---|---|---|---|---|---|---|")
	for d in decks:
		for st in ["random", "score", "economy", "mult", "resonance"]:
			var win := 0
			var sec := 0.0
			var lum := 0.0
			var lg := 0.0
			var hist := [0, 0, 0, 0, 0, 0, 0, 0]
			for i in n:
				var r := Bot.run_one(st, d, "SIM%s%d" % [st.left(1).to_upper(), i])
				var won := r.phase == "won"
				win += 1 if won else 0
				sec += r.sector
				lum += r.stats.earned
				lg += maxf(0, BigNumber.from_array(r.best_hand).log10v())
				if not won: hist[mini(r.sector, 8) - 1] += 1
				if st != "random":
					for x in r.anomalies:
						var e: Array = an.get(x.id, [0, 0.0])
						an[x.id] = [e[0] + 1, e[1] + r.sector + (2 if won else 0)]
					for b in r.stats.bosses:
						boss[b] = boss.get(b, [0, 0])
						boss[b][0] += 1
					if not won and r.stage == 2:
						boss[r.bosses.id] = boss.get(r.bosses.id, [0, 0])
						boss[r.bosses.id][1] += 1
			out.append("| %s | %s | %d %% | %.1f | %s | %.1f | %d |" % [st, d, 100 * win / n, sec / n, " ".join(hist.map(func(v): return str(v))), lg / n, lum / n])
			print(out[-1])
	out.append("\n**Anomalien** (Besitz am Ende, Ø erreichter Sektor; 10 = Sieg)\n")
	var ids := an.keys()
	ids.sort_custom(func(p, q): return an[p][1] / an[p][0] > an[q][1] / an[q][0])
	for id in ids:
		out.append("- %s: %d×, %.1f" % [Content.anomalies[id].de[0], an[id][0], an[id][1] / an[id][0]])
	out.append("\n**Bosse** (besiegt / daran gescheitert)\n")
	for b in boss:
		var q: float = 100.0 * boss[b][1] / maxi(1, boss[b][0] + boss[b][1])
		out.append("- %s: %d / %d (%.0f %% Niederlagen)%s" % [Content.bosses[b].de[0], boss[b][0], boss[b][1], q, " – auffällig hart" if q > 45 and boss[b][0] + boss[b][1] > 8 else ""])
	out.append("\nDauer: %.0f s, %d Durchläufe" % [(Time.get_ticks_msec() - t0) / 1000.0, n * decks.size() * 5])
	print("\n".join(out.slice(out.find("\n**Anomalien** (Besitz am Ende, Ø erreichter Sektor; 10 = Sieg)\n"))))
	if a.size() > 2:
		FileAccess.open(a[2], FileAccess.WRITE).store_string("\n".join(out) + "\n")
	quit()
