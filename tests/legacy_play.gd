class_name LegacyPlay
extends RefCounted
## Einfache feste Spielweise. Damit wurden die Spielstände in tests/fixtures mit Version 0.4.1 fortgeführt;
## der Test spielt sie mit der aktuellen Version genauso weiter und vergleicht das Ergebnis Feld für Feld.

const FIELDS := ["phase", "sector", "stage", "money", "cards", "draw", "hand", "discard_pile", "levels", "plays", "score", "target", "bosses", "best_hand",
	"best_mult", "shop_items", "consumables", "hands_left", "discards_left", "global_x", "destroyed", "contracts", "cards_scored", "rerolls", "probe"]


static func advance(r: RunState, steps: int) -> void:
	for i in steps:
		match r.phase:
			"briefing": r.start_round()
			"round":
				if i % 3 == 0 and r.discards_left > 0: r.discard(r.hand.slice(-3))
				else:
					var best := []
					var b := BigNumber.new()
					for a in r.hand.size():
						for c in range(a, r.hand.size()):
							var ids: Array = [r.hand[a]] if a == c else [r.hand[a], r.hand[c]]
							var t: BigNumber = Scoring.preview(r, ids).total
							if best.is_empty() or t.cmp(b) > 0:
								best = ids
								b = t
					r.play(best)
			"reward": r.collect_reward()
			"shop":
				for k in r.shop_items.size():
					if r.shop_items[k].kind == "anomaly": Shop.buy(r, k)
				Shop.reroll(r)
				r.leave_shop()
			_: return


static func digest(r: RunState) -> Dictionary:
	var d := {}
	for f in FIELDS: d[f] = r.get(f)
	d["anoms"] = r.anomalies.map(func(a): return [a.id, a.n, a.val, a.uid])
	d["rng"] = r.rng.state
	return d.duplicate(true)
