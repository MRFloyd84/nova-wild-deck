class_name SecretBoss
extends RefCounted
## Geheime Bosse ersetzen auf Wunsch den Boss eines Sektors. Ohne Zustimmung bleibt alles beim Alten.

const REWARD := 8


static func met(run: RunState, cond: Array) -> bool:
	match cond[0]:
		"resonances":
			var l := Resonance.links(run)
			return l.size() - l.count("") >= cond[1]
		"lost": return run.lost_anoms >= cond[1]
		"modified": return modified(run) >= cond[1]
		"destroyed": return run.destroyed >= cond[1]
		"secrets": return run.secrets.size() >= cond[1]
	return false


static func modified(run: RunState) -> int:
	return run.cards.values().filter(func(c): return c.mat != "" or c.seal != "" or not c.trait in ["", "burned"]).size()


## Kennung des Bosses, der sich gerade herausfordern ließe, sonst "".
static func available(run: RunState) -> String:
	if run.era < 5 or run.phase != "briefing" or run.stage != 2 or run.endless or run.boss_null or run.bosses.get("secret", false): return ""
	for id in Content.secret_bosses:
		var b: Dictionary = Content.bosses[id]
		if id in run.secrets or (run.sector == int(Content.balance.sectors)) != (id == "machine"): continue
		if run.sector >= b.min and met(run, b.cond): return id
	return ""


static func challenge(run: RunState) -> Dictionary:
	var id := available(run)
	if id == "": return RunState.fail()
	run.boss_alt = run.bosses
	run.bosses = {"id": id, "suit": run.bosses.suit, "hand": run.bosses.hand, "uid": -1, "group": run.bosses.group, "secret": true}
	run.bosses["rules"] = run._boss_rules(Content.bosses[id])
	return {"ok": true, "events": []}


## Vor Rundenbeginn darf man es sich anders überlegen.
static func back_out(run: RunState) -> Dictionary:
	if run.phase != "briefing" or run.boss_alt.is_empty(): return RunState.fail()
	run.bosses = run.boss_alt
	run.boss_alt = {}
	return {"ok": true, "events": []}
