class_name Synergy
extends RefCounted
## Geheime Synergien: bestimmte Anomalien wirken zusätzlich, wenn sie gemeinsam aktiv sind. Die Lage spielt keine Rolle.

## Dauerhaft entdeckte Synergien, von Meta gesetzt. Nur sie fließen in Vorschauen ein.
static var known := []


static func active(run: RunState) -> Array:
	var out := []
	if run.era < 5: return out
	var own := {}
	for a in run.anomalies:
		if not run.is_disabled(a): own[Fusion.base(a.id)] = true
	for s in Content.synergies:
		if s.get("era", 5) <= run.era and s.need.all(func(id): return own.has(id)): out.append(s)
	return out


static func is_known(run: RunState, id: String) -> bool:
	return id in known or id in run.seen_syn
