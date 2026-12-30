class_name Scores
extends RefCounted
## Lokale Rangliste im Arcade-Stil, getrennt nach Spielmodus und Schwierigkeitsgrad.

const KEEP := 10
const MODES := ["classic", "endless", "seed"]


static func mode(run: RunState) -> String:
	return "endless" if run.endless else ("seed" if run.custom_seed else "classic")


static func key(m: String, diff: String) -> String:
	return m + "|" + diff


static func list(m: String, diff: String) -> Array:
	return Meta.scores.get(key(m, diff), [])


static func value(e: Dictionary) -> BigNumber:
	return BigNumber.from_array(e.points)


## Platz, den der Durchlauf erreichen würde (0 = erster), oder -1.
static func rank(run: RunState) -> int:
	var k := key(mode(run), run.difficulty)
	if k in run.scored or BigNumber.from_array(run.points).m <= 0.0: return -1
	var l := list(mode(run), run.difficulty)
	for i in l.size():
		if BigNumber.from_array(run.points).cmp(value(l[i])) > 0: return i
	return l.size() if l.size() < KEEP else -1


static func enter(run: RunState, name: String) -> int:
	var i := rank(run)
	if i < 0: return -1
	var k := key(mode(run), run.difficulty)
	var l: Array = Meta.scores.get(k, [])
	l.insert(i, {"name": clean(name), "points": run.points.duplicate(), "hand": run.best_hand.duplicate(), "mult": run.best_mult.duplicate(), "sector": run.sector,
		"deck": run.deck_id, "diff": run.difficulty, "seed": run.seed_text, "date": int(Time.get_unix_time_from_system()), "time": int(run.playtime), "assist": run.assist_used, "won": run.phase == "won" or run.endless})
	Meta.scores[k] = l.slice(0, KEEP)
	run.scored.append(k)
	Meta.settings.initials = clean(name)
	Meta.save()
	return i


static func clean(t: String) -> String:
	var s := ""
	for c in t.to_upper():
		if (c >= "A" and c <= "Z") or (c >= "0" and c <= "9"): s += c
	return (s + "AAA").left(3)
