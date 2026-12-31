class_name Meta
extends RefCounted
## Einstellungen, Statistik und Historie über alle Durchläufe hinweg.

const RUN_FILE := "run.sav"
const META_FILE := "meta.sav"

static var settings := {"lang": "de", "music": 0.7, "sfx": 0.8, "haptics": true, "speed": 1.0, "preview": true,
	"shake": true, "sci": false, "tutorial": false, "master": 1.0, "ambient": 0.4, "dynamic": true, "shuffle": false,
	"repeat_track": false, "audio_filter": false, "show_title": true, "profile": "classic", "fx": {}, "bg_anim": 2, "bg_pick": "auto",
	"fps": 60, "quality": 1, "eco": false, "boot": true, "back": "std", "menu_track": "power_on", "difficulty": "arcade", "seen_update": 0,
	"soundtrack": "dark",
	# Poker-Assistent: 0 aus, 1 dezent, 2 erweitert, -1 noch nicht gefragt
	"assist": 1, "hint_power": 1.0, "hint_pulse": true, "hint_mark": false, "hint_color": "violet", "hint_symbol": true, "reduced": false, "big_help": false, "initials": "AAA",
	"tips": true, "hints": true, "analysis": true,
	# Synergie-Assistent: 0 aus, 1 dezent, 2 erweitert
	"syn": 1, "syn_power": 1.0, "syn_pulse": true, "syn_static": false, "syn_neg": true, "syn_move": true, "syn_count": true, "syn_fuse": true}
## Erreichte Herausforderungen
static var done := []
static var stats := {"started": 0, "won": 0, "lost": 0, "best_hand": [0.0, 0], "best_mult": [0.0, 0], "best_sector": 0,
	"cards_played": 0, "destroyed": 0, "earned": 0, "bosses": 0, "playtime": 0, "plays": {}, "decks": {},
	"anomalies": {}, "resonances": [], "boss_seen": false, "diff_wins": {}, "diff_runs": {}}
static var history := []
## Entdeckungen für die Sammlung
static var found := {"fusions": [], "evolved": [], "cursed": [], "synergies": [], "events": [], "secrets": [], "unlocks": [], "legends": [], "systems": [], "phases": []}
## Abgeschlossene Lektionen
static var learned := []
## Bereits gezeigte Einmal-Hinweise
static var hints := []
static var scores := {}


static func load_all() -> void:
	SaveStore.keep_old([META_FILE, RUN_FILE])
	_absorb(SaveStore.read(META_FILE))
	Synergy.known = found.synergies
	Content.load_all()
	RunState.legend_filter = Unlocks.legends()


static func _absorb(d: Dictionary) -> void:
	for k in d.get("settings", {}):
		if settings.has(k) and typeof(settings[k]) == typeof(d.settings[k]):
			settings[k] = d.settings[k]
	for k in d.get("stats", {}):
		if stats.has(k) and typeof(stats[k]) == typeof(d.stats[k]):
			stats[k] = d.stats[k]
	if d.get("done") is Array:
		done = d.done
	if d.get("history") is Array:
		history = d.history
	if d.get("found") is Dictionary:
		for k in found:
			if d.found.get(k) is Array: found[k] = d.found[k]
	Synergy.known = found.synergies
	if d.get("learned") is Array: learned = d.learned
	if d.get("hints") is Array: hints = d.hints
	if d.get("scores") is Dictionary: scores = d.scores


static func save() -> void:
	SaveStore.write(META_FILE, {"settings": settings, "stats": stats, "history": history, "done": done, "found": found, "learned": learned, "hints": hints, "scores": scores})


static func save_run(run: RunState) -> bool:
	return SaveStore.write(RUN_FILE, run.to_dict())


static func load_run() -> RunState:
	var d := SaveStore.read(RUN_FILE)
	return null if d.is_empty() else RunState.from_dict(d)


## Verbucht das Ende genau einmal, auch nach einem Abbruch zwischen beiden Speichervorgängen.
static func record_end(run: RunState) -> void:
	if not run.phase in ["won", "lost"]:
		return
	stats.best_sector = maxi(stats.best_sector, run.sector)
	for k in ["best_hand", "best_mult"]:
		if BigNumber.from_array(run.get(k)).cmp(BigNumber.from_array(stats[k])) > 0:
			stats[k] = run.get(k).duplicate()
	for h in history:
		if h.get("start", 0) == run.started_at and h.seed == run.seed_text:
			run.recorded = true
	if run.recorded:
		save()
		return
	run.recorded = true
	var won := run.phase == "won"
	stats["won" if won else "lost"] += 1
	var dk := "diff_wins" if won else "diff_runs"
	stats[dk][run.difficulty] = stats[dk].get(run.difficulty, 0) + 1
	stats.cards_played += run.stats.cards_played
	stats.destroyed += run.stats.destroyed
	stats.earned += run.stats.earned
	stats.bosses += run.bosses_beaten
	stats.boss_seen = stats.boss_seen or run.bosses_beaten > 0
	for h in run.plays:
		stats.plays[h] = stats.plays.get(h, 0) + run.plays[h]
	if won:
		stats.decks[run.deck_id] = stats.decks.get(run.deck_id, 0) + 1
	for a in run.anomalies:
		stats.anomalies[a.id] = stats.anomalies.get(a.id, 0) + 1
	for r in run.seen_resonances:
		if r != "" and not r in stats.resonances:
			stats.resonances.append(r)
	history.push_front({"seed": run.seed_text, "deck": run.deck_id, "diff": run.difficulty, "won": won, "sector": run.sector, "stage": run.stage,
		"best": run.best_hand.duplicate(), "start": run.started_at, "time": int(Time.get_unix_time_from_system())})
	history = history.slice(0, 50)
	save()
	save_run(run)


## Merkt eine Entdeckung dauerhaft. Liefert true beim ersten Mal.
static func discover(kind: String, id: String) -> bool:
	if id in found[kind]: return false
	found[kind].append(id)
	save()
	return true


## Vergibt neu erreichte Herausforderungen und liefert ihre Kennungen.
static func check_challenges(run: RunState) -> Array:
	var f := Challenges.fresh(run, done)
	if not f.is_empty():
		done.append_array(f)
		RunState.legend_filter = Unlocks.legends()
		save()
	return f
