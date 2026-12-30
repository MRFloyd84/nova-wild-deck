class_name Challenges
extends RefCounted
## Langfristige Ziele. Geprüft wird nach jeder Runde und am Ende eines Durchlaufs.

const RETRO := ["sys_failure", "corrupted", "overheat", "leak", "black_screen", "virus", "blue_screen"]


static func met(run: RunState, id: String) -> bool:
	match id:
		"million": return BigNumber.from_array(run.best_hand).gte(BigNumber.of(1e6))
		"net5":
			if not run.phase in ["reward", "shop", "won"]: return false
			var l := Resonance.links(run)
			return l.size() - l.count("") + Resonance.bridges(run).size() >= 4
		"hidden_one": return not run.secrets.is_empty()
		"kilomult": return BigNumber.from_array(run.best_mult).gte(BigNumber.of(1000))
		"phase2": return run.endless and run.era >= 6 and run.sector >= 13
		"phase3": return run.endless and run.era >= 6 and run.sector >= 17
		"endless12": return run.endless and run.sector >= 12
	if run.phase != "won":
		return false
	var o: int = run.diff().order
	match id:
		"first_win": return o >= 1
		"no_rare": return run.track.max_r < 2
		"thin_deck": return run.cards.size() <= 30
		"no_reroll": return run.track.rerolls == 0
		"low_cards": return run.track.scored > 0 and run.track.low >= run.track.scored * 0.6
		"combos":
			var n := 0
			for h in run.plays: n += 1 if run.plays[h] > 0 else 0
			return n >= 8
		"few_discards": return run.track.discards <= 20
		"one_class": return run.track.classes.size() <= 4
		"boss_hunter": return "final_protocol" in run.stats.bosses and run.stats.bosses.filter(func(b): return b in RETRO).size() >= 2
		"pact": return run.anomalies.any(func(a): return Content.anomalies[a.id].get("cat", "") == "cursed")
		"chaos_win": return run.deck_id == "chaos"
		"clean_room": return run.destroyed >= 10
		"overdrive": return o >= 3
		"nightmare": return o >= 4
		"failure": return o >= 7
	return false


## Neu erreichte Herausforderungen.
static func fresh(run: RunState, done: Array) -> Array:
	var out := []
	for c in Content.challenges:
		if not c.id in done and met(run, c.id):
			out.append(c.id)
	return out
