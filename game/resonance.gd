class_name Resonance
extends RefCounted
## Resonanzen entstehen zwischen direkt benachbarten Anomalien. Pro Paar höchstens eine.


static func between(a_id: String, b_id: String) -> String:
	var ca: Array = Content.anomalies[a_id].cls
	var cb: Array = Content.anomalies[b_id].cls
	for r in Content.resonances:
		if (r.pair[0] in ca and r.pair[1] in cb) or (r.pair[1] in ca and r.pair[0] in cb):
			return r.id
	return ""


## Array gleicher Länge wie anomalies-1; "" = keine Resonanz.
static func links(run: RunState) -> Array:
	var out := []
	var none: bool = run.phase == "round" and run.has_rule("no_reso")
	var cut: bool = run.phase == "round" and run.has_rule("blue_screen")
	var cut2: bool = run.phase == "round" and run.sys_on("interference")
	for i in range(run.anomalies.size() - 1):
		var a: Dictionary = run.anomalies[i]
		var b: Dictionary = run.anomalies[i + 1]
		out.append("" if none or (cut2 and i % 2 == 1) or (cut and i % 2 == 0) or run.is_disabled(a) or run.is_disabled(b) else between(a.id, b.id))
	return out


## Bauplan verbindet seine beiden Nachbarn: [{i: Platz des Bauplans, id: Resonanz}]
static func bridges(run: RunState) -> Array:
	var out := []
	if run.era < 6 or (run.phase == "round" and run.has_rule("no_reso")): return out
	for i in range(1, run.anomalies.size() - 1):
		if not Content.anomalies[run.anomalies[i].id].get("bridge", false) or run.is_disabled(run.anomalies[i]): continue
		var a: Dictionary = run.anomalies[i - 1]
		var b: Dictionary = run.anomalies[i + 1]
		if run.is_disabled(a) or run.is_disabled(b): continue
		var r := between(a.id, b.id)
		if r != "": out.append({"i": i, "id": r})
	return out
