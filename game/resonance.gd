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
	for i in range(run.anomalies.size() - 1):
		var a: Dictionary = run.anomalies[i]
		var b: Dictionary = run.anomalies[i + 1]
		out.append("" if none or (cut and i % 2 == 0) or run.is_disabled(a) or run.is_disabled(b) else between(a.id, b.id))
	return out
