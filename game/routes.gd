class_name Routes
extends RefCounted
## Alternative Wege durch Kontakt und Verwerfung. Die klassische Route ist immer dabei und vorausgewählt.

const DATA := {
	"std": {"target": 1.0},
	"risk": {"target": 1.8, "discards": -1, "reward": 4, "gift": true},
	"eco": {"target": 1.3, "reward": -3, "discount": 0.85, "extra": 1},
	"unknown": {"target": 1.3, "event": true}}


## Einmal je Sektor ausgewürfelt; eigener Zufallsstrom, damit alles andere unverändert bleibt.
static func roll(run: RunState) -> void:
	run.route = "std"
	run.route_offer = {}
	if run.era < 5 or run.rng.unit("route") > 0.35: return
	var opts := ["risk", "eco", "unknown"]
	opts.remove_at(run.rng.below("route", 3))
	run.route_offer = {"stage": run.rng.below("route", 2), "opts": opts, "event": Events.roll(run, "route", true)}


static func offered(run: RunState) -> Array:
	if run.phase != "briefing" or run.route_offer.get("stage", -1) != run.stage: return []
	return ["std"] + run.route_offer.opts


static func choose(run: RunState, id: String) -> bool:
	if not id in offered(run): return false
	run.route = id
	return true


static func val(run: RunState, key: String, fallback = 0):
	return DATA[run.route].get(key, fallback)
