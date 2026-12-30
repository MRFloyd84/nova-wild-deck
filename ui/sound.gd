class_name Sound
extends Node
## Mischpult: Effekte, Umgebung und adaptive Musik.
##
## Stücke für Spielrunden bestehen aus fünf (Retrowave) oder acht Ebenen (Dark Signal), die taktgenau
## zusammen laufen. Der Spielverlauf blendet sie auf dem Taktschlag ein und aus.

const STEMS := ["pads", "bass", "drums", "arp", "lead"]
const STEMS_DARK := ["sub", "bass", "drums", "arp", "lead", "ambient", "industrial", "pads"]
## key: Transposition der Effekte in Halbtönen, damit sie zur Tonart passen (Effekte stehen in A)
## bpm: für Übergänge auf dem Taktschlag; dark: gehört zu DARK SIGNAL; round: läuft in normalen Runden
const TRACKS := {
	"infinite_signal": {"title": "Infinite Signal", "key": 2, "bpm": 96, "dark": true, "stems": true},
	"system_corruption": {"title": "System Corruption", "key": 5, "bpm": 126, "dark": true, "stems": true},
	"the_abyss": {"title": "The Abyss", "key": 3, "bpm": 58, "dark": true},
	"dead_frequency": {"title": "Dead Frequency", "key": 3, "bpm": 88, "dark": true},
	"neon_abyss": {"title": "Neon Abyss", "key": -3, "bpm": 108, "dark": true, "stems": true, "round": true},
	"black_circuit": {"title": "Black Circuit", "key": -5, "bpm": 120, "dark": true, "stems": true, "round": true},
	"underground": {"title": "Underground Terminal", "key": 0, "bpm": 82, "dark": true},
	"dominion": {"title": "Machine Dominion", "key": -4, "bpm": 132, "dark": true, "stems": true},
	"final_protocol": {"title": "Final Protocol", "key": 4, "bpm": 138, "dark": true, "stems": true},
	"beyond_machine": {"title": "Beyond the Machine", "key": 5, "bpm": 100, "dark": true},
	"silence": {"title": "Terminal Silence", "key": 1, "bpm": 60, "dark": true, "once": true},
	"infinite": {"title": "Infinite Darkness", "key": -2, "bpm": 102, "dark": true, "stems": true, "round": true},
	"dead_future": {"title": "Memories of a Dead Future", "key": -6, "bpm": 76, "dark": true},
	"workshop": {"title": "The Workshop", "key": -5, "bpm": 96, "dark": true},
	"transmission": {"title": "Unknown Transmission", "key": 0, "bpm": 64, "dark": true},
	"market": {"title": "The Black Market", "key": 5, "bpm": 74, "dark": true},
	"ghost": {"title": "Ghost Protocol", "key": -1, "bpm": 126, "dark": true, "stems": true},
	"beyond_system": {"title": "Beyond the System", "key": -4, "bpm": 84, "dark": true},
	"power_on": {"title": "Power On", "key": 5, "bpm": 80}, "highway": {"title": "Neon Highway", "key": 0, "bpm": 100, "stems": true, "round": true},
	"midnight": {"title": "Midnight Protocol", "key": -5, "bpm": 104, "stems": true, "round": true}, "coin": {"title": "Insert Coin", "key": 0, "bpm": 92},
	"overload": {"title": "System Overload", "key": 5, "bpm": 118, "stems": true}, "final": {"title": "Final Transmission", "key": 5, "bpm": 122, "stems": true},
	"high_score": {"title": "High Score", "key": 2, "bpm": 108}, "signal_lost": {"title": "Signal Lost", "key": 2, "bpm": 66, "once": true},
	"beyond": {"title": "Beyond Infinity", "key": -3, "bpm": 96, "stems": true, "round": true}, "memories": {"title": "Memories of 1984", "key": -5, "bpm": 72}}
const ORDER := ["dead_frequency", "neon_abyss", "black_circuit", "underground", "dominion", "final_protocol", "beyond_machine", "silence", "infinite", "dead_future",
	"workshop", "transmission", "market", "ghost", "beyond_system", "infinite_signal", "system_corruption", "the_abyss",
	"power_on", "highway", "midnight", "coin", "overload", "final", "high_score", "signal_lost", "beyond", "memories"]
## Soundtrack-Profile (Einstellung „soundtrack“)
const PROFILES := {"retro": "RETROWAVE", "dark": "DARK SIGNAL", "hybrid": "HYBRID", "random": "RANDOM"}
## Rolle im Spiel -> [Retrowave, Dark Signal]
const ROLES := {"menu": ["power_on", "dead_frequency"], "menu2": ["memories", "dead_future"], "calm": ["highway", "neon_abyss"],
	"deep": ["midnight", "black_circuit"], "shop": ["coin", "underground"], "boss": ["overload", "dominion"], "final": ["final", "final_protocol"],
	"won": ["high_score", "beyond_machine"], "lost": ["signal_lost", "silence"], "endless": ["beyond", "infinite"], "endless1": ["beyond", "infinite_signal"], "endless2": ["overload", "system_corruption"], "endless4": ["beyond", "the_abyss"],
	"workshop": ["coin", "workshop"], "event": ["power_on", "transmission"], "market": ["midnight", "market"], "secret": ["overload", "ghost"]}
## HYBRID: feste Seite je Rolle (0 Retrowave, 1 Dark Signal); fehlende Rollen wechseln von Sektor zu Sektor
const HYBRID := {"menu": 1, "menu2": 1, "deep": 1, "final": 1, "won": 0, "lost": 1, "workshop": 1, "event": 1, "market": 1, "secret": 1, "endless1": 1, "endless2": 1, "endless4": 1}
## Effekte, die es nur in der dunklen Fassung gibt
const DARK_ONLY := ["huge", "deep"]
const SCALE := [0, 3, 5, 7, 10, 12, 15, 17, 19, 22, 24]

static var me: Sound

signal track_changed(title: String)

var pool := []
var next := 0
var decks := []
var active := -1
var track := ""
var amb: AudioStreamPlayer
var layers := {"pads": 1.0, "bass": 1.0, "drums": 1.0, "arp": 1.0, "lead": 1.0, "sub": 1.0, "ambient": 1.0, "industrial": 1.0}
## Ebenenziele, wie sie beim letzten Taktschlag galten
var latched := layers
var now := {}
var jukebox := false
var duck := 1.0
var boost := 0.0
var _last := {}
var _note_at := 0
var _paused := false
var _pending := ""
var _loading := {}
var _beat := -1
var _picks := {}
var _fade_in := 0.55


func _ready() -> void:
	me = self
	process_mode = Node.PROCESS_MODE_ALWAYS
	for b in ["Music", "SFX", "Ambient"]:
		AudioServer.add_bus()
		var i := AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, b)
		AudioServer.set_bus_send(i, "Master")
	var lim := AudioEffectHardLimiter.new()
	lim.ceiling_db = -0.8
	AudioServer.add_bus_effect(0, lim)
	var mb := AudioServer.get_bus_index("Music")
	var hp := AudioEffectHighPassFilter.new()
	hp.cutoff_hz = 210
	var lp := AudioEffectLowPassFilter.new()
	lp.cutoff_hz = 3600
	AudioServer.add_bus_effect(mb, hp)
	AudioServer.add_bus_effect(mb, lp)
	for i in 16:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		pool.append(p)
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.bus = "Music"
		p.volume_linear = 0.0
		p.finished.connect(_finished.bind(i))
		add_child(p)
		decks.append(p)
	amb = AudioStreamPlayer.new()
	amb.bus = "Ambient"
	add_child(amb)
	apply()


## Übernimmt Lautstärken und Filter aus den Einstellungen.
func apply() -> void:
	var st := Meta.settings
	AudioServer.set_bus_volume_linear(0, st.master)
	AudioServer.set_bus_mute(0, st.master <= 0.0 or _paused)
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("SFX"), st.sfx)
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Ambient"), st.ambient * 0.8)
	var mb := AudioServer.get_bus_index("Music")
	for i in 2: AudioServer.set_bus_effect_enabled(mb, i, st.audio_filter)
	# Spielhalle für Retrowave, Maschinenraum für alle Profile mit dunkler Musik
	var path := "res://assets/audio/ambience%s.ogg" % ("" if st.soundtrack == "retro" else "_dark")
	if amb.stream == null or amb.stream.resource_path != path:
		var s: AudioStreamOggVorbis = load(path)
		s.loop = true
		amb.stream = s
	if st.ambient > 0.0 and not amb.playing: amb.play()
	elif st.ambient <= 0.0: amb.stop()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED: _hush(true)
		NOTIFICATION_APPLICATION_RESUMED: _hush(false)


## Im Hintergrund bleibt die App stumm und dekodiert nichts.
func _hush(on: bool) -> void:
	_paused = on
	AudioServer.set_bus_mute(0, on or Meta.settings.master <= 0.0)
	for p in decks: p.stream_paused = on
	if on:
		for p in pool: p.stop()
	amb.stream_paused = on


# ---------------------------------------------------------------- Musik

static func stems_of(id: String) -> Array:
	if not TRACKS[id].has("stems"): return []
	return STEMS_DARK if TRACKS[id].has("dark") else STEMS


static func files(id: String) -> Array:
	var st := stems_of(id)
	if st.is_empty(): return ["res://assets/audio/music/%s.ogg" % id]
	return st.map(func(k): return "res://assets/audio/music/%s_%s.ogg" % [id, k])


static func _load(id: String) -> AudioStream:
	var loop: bool = not TRACKS[id].has("once")
	var f := files(id)
	var got := f.map(func(p):
		var s: AudioStreamOggVorbis = ResourceLoader.load_threaded_get(p) if me and me._loading.has(p) else load(p)
		if me: me._loading.erase(p)
		if s == null: s = load(p)
		s.loop = loop
		return s)
	if got.size() == 1: return got[0]
	var sync := AudioStreamSynchronized.new()
	sync.stream_count = got.size()
	for i in got.size(): sync.set_sync_stream(i, got[i])
	return sync


## Stück für eine Rolle nach gewähltem Profil. variant: Sektor, damit die Wahl innerhalb eines Sektors stabil bleibt.
static func pick(role: String, variant := 0) -> String:
	var pair: Array = ROLES[role]
	match Meta.settings.soundtrack:
		"retro": return pair[0]
		"hybrid": return pair[HYBRID[role] if HYBRID.has(role) else (variant + (1 if role in ["shop", "endless"] else 0)) % 2]
		"random":
			if me == null: return pair[1]
			if not me._picks.has(role) or me._picks[role][0] != variant:
				var pool: Array = pair.duplicate()
				if role in ["calm", "deep", "endless"]: pool = round_tracks()
				elif role in ["menu", "menu2"]: pool = (ROLES.menu + ROLES.menu2).filter(func(x): return is_open(x))
				if me._picks.has(role) and pool.size() > 2: pool.erase(me._picks[role][1])
				me._picks[role] = [variant, pool.pick_random()]
			return me._picks[role][1]
	return pair[1]


static func is_open(id: String) -> bool:
	return not id in ["memories", "beyond_system"] or Unlocks.has("track:" + id)


## Stücke für normale Runden, die zum gewählten Profil gehören.
static func round_tracks() -> Array:
	var p: String = Meta.settings.soundtrack
	return ORDER.filter(func(x): return TRACKS[x].has("round") and (p in ["hybrid", "random"] or TRACKS[x].has("dark") == (p == "dark")))


## Nach einem Profilwechsel wird neu gewürfelt.
static func forget_picks() -> void:
	if me: me._picks.clear()


static func is_dark() -> bool:
	return me != null and TRACKS.get(me.track, {}).has("dark")


static func music(id: String) -> void:
	if me and not me.jukebox:
		me._start(id)


## Merkt ein Stück vor. Es lädt im Hintergrund und beginnt auf dem nächsten halben Takt des laufenden Stücks.
func _start(id: String, restart := false) -> void:
	if id == track and not restart and (_pending != "" or (active >= 0 and decks[active].playing)):
		return
	# Doch wieder das laufende Stück, bevor der Wechsel vollzogen ist
	if not restart and _pending != "" and active >= 0 and decks[active].playing and decks[active].get_meta("id", "") == id:
		track = id
		_pending = ""
		return
	track = id
	_pending = id
	for p in files(id):
		if not _loading.has(p) and not ResourceLoader.has_cached(p) and ResourceLoader.load_threaded_request(p) == OK: _loading[p] = true
	_try_launch(-1)


## beat: gerade erreichter Taktschlag oder -1
func _try_launch(beat: int) -> void:
	for p in files(_pending):
		if _loading.has(p) and ResourceLoader.load_threaded_get_status(p) == ResourceLoader.THREAD_LOAD_IN_PROGRESS: return
	var running: bool = active >= 0 and decks[active].playing and decks[active].volume_linear > 0.02 and not _paused
	if running and not jukebox and (beat < 0 or beat % 2 != 0): return
	_fade_in = 1.8 if running and not jukebox else 0.8
	_launch(_pending)


func _launch(id: String) -> void:
	_pending = ""
	active = 1 - maxi(active, 0)
	var p: AudioStreamPlayer = decks[active]
	p.stream = _load(id)
	p.set_meta("id", id)
	p.volume_linear = 0.0
	now = {}
	latched = layers
	_beat = -1
	var st := stems_of(id)
	for i in st.size():
		now[st[i]] = _layer_goal(st[i])
		p.stream.set_sync_stream_volume(i, linear_to_db(maxf(0.0005, now[st[i]])))
	p.play()
	p.stream_paused = _paused
	track_changed.emit(TRACKS[id].title)


func _layer_goal(k: String) -> float:
	if jukebox or not Meta.settings.dynamic: return 1.0
	return clampf(latched[k] + (boost if k in ["lead", "arp", "drums", "industrial"] else 0.0), 0.0, maxf(1.0, latched[k]))


func _finished(i: int) -> void:
	if i == active and jukebox and _pending == "":
		if Meta.settings.repeat_track: _start(track, true)
		else: step_track(1)


func step_track(d: int) -> void:
	var l := ORDER.filter(is_open)
	if Meta.settings.shuffle and d > 0:
		l.erase(track)
		_start(l.pick_random())
	else:
		_start(l[posmod(l.find(track) + d, l.size())])


## Position in Sekunden und Gesamtlänge des laufenden Stücks.
func position() -> Vector2:
	if active < 0 or decks[active].stream == null: return Vector2.ZERO
	var s: AudioStream = decks[active].stream
	var n: float = s.get_sync_stream(0).get_length() if s is AudioStreamSynchronized else s.get_length()
	return Vector2(fmod(decks[active].get_playback_position(), maxf(0.1, n)), n)


func _process(dt: float) -> void:
	duck = move_toward(duck, 1.0, dt * 0.3)
	boost = move_toward(boost, 0.0, dt * 0.12)
	for i in 2:
		var p: AudioStreamPlayer = decks[i]
		var goal: float = Meta.settings.music * (duck if not jukebox else 1.0) if i == active else 0.0
		p.volume_linear = move_toward(p.volume_linear, goal, dt * (_fade_in if i == active else 0.7))
		if i != active and p.stream != null and p.volume_linear <= 0.001:
			p.stop()
			p.stream = null   # gibt den Speicher des alten Stücks frei
	var hit := -1
	if active >= 0 and decks[active].playing:
		var b := int(decks[active].get_playback_position() * TRACKS[decks[active].get_meta("id")].bpm / 60.0)
		if b != _beat:
			_beat = b
			hit = b
			latched = layers
	if _pending != "": _try_launch(hit)
	if jukebox and _pending == "" and not Meta.settings.repeat_track and active >= 0:
		var q := position()
		if q.y > 0.0 and q.x > q.y - 0.12 and decks[active].volume_linear > 0.05: step_track(1)
	if active < 0 or not decks[active].stream is AudioStreamSynchronized: return
	var st := stems_of(decks[active].get_meta("id"))
	for i in st.size():
		var k: String = st[i]
		var g := _layer_goal(k)
		var v: float = move_toward(now.get(k, g), g, dt * 0.42)
		if v != now.get(k, -1.0):
			now[k] = v
			decks[active].stream.set_sync_stream_volume(i, linear_to_db(maxf(0.0005, v)))


## Übersetzt den Spielverlauf in Ebenen.
## progress: Anteil am Ziel, hands: übrige Hände, first: noch keine Hand gespielt
static func round_state(progress: float, hands: int, first: bool, boss: bool, reward := false) -> void:
	if me == null: return
	var danger := hands <= 1 and progress < 0.7 and not first
	var l := {"pads": 1.0, "bass": 0.8, "drums": 0.62, "arp": 0.35, "lead": 0.0, "sub": 0.8, "ambient": 1.0, "industrial": 0.4}
	if not first: l.merge({"arp": 0.85, "drums": 0.8, "bass": 1.0, "sub": 1.0, "industrial": 0.6}, true)
	if progress > 0.35: l.merge({"lead": 0.75, "drums": 0.95, "industrial": 0.8}, true)
	if progress > 0.7: l.merge({"lead": 1.0, "arp": 1.0, "drums": 1.0, "industrial": 1.0}, true)
	if boss: l.merge({"drums": maxf(l.drums, 0.92), "bass": 1.0, "arp": maxf(l.arp, 0.7), "lead": maxf(l.lead, 0.45), "sub": 1.0, "industrial": 1.0}, true)
	# Letzte Hand: Schlagzeug und Melodie treten zurück, Drones und Maschinen rücken nach vorn
	if danger: l.merge({"drums": 0.3, "lead": 0.15, "pads": 1.0, "bass": 0.9, "arp": 1.0, "sub": 1.0, "ambient": 1.5, "industrial": 1.35}, true)
	if reward: l = {"pads": 1.0, "bass": 0.6, "drums": 0.25, "arp": 0.7, "lead": 0.8, "sub": 0.5, "ambient": 1.0, "industrial": 0.2}
	me.layers = l


## Kurzer Schub bei besonders hohen Multiplikatoren.
static func surge(v: float) -> void:
	if me: me.boost = maxf(me.boost, clampf(v, 0.0, 0.8))


# ---------------------------------------------------------------- Effekte

static func play(name: String, pitch := 1.0, vol := 1.0) -> void:
	if me == null or Meta.settings.sfx <= 0.0 or me._paused:
		return
	var t := Time.get_ticks_msec()
	var dark := is_dark()
	if not dark and name in DARK_ONLY: return
	if t - me._last.get(name, -100) < 28:
		return
	me._last[name] = t
	var p: AudioStreamPlayer = me.pool[me.next]
	me.next = (me.next + 1) % me.pool.size()
	var sig: bool = name.begins_with("lg_") or name.begins_with("bs_") or name in ["phase", "record", "glitch"]
	p.stream = load("res://assets/audio/%s%s.wav" % ["sig/" if sig else "dark/" if dark else "", name])
	p.pitch_scale = clampf(pitch, 0.4, 4.0)
	p.volume_linear = vol
	p.play()
	if name.begins_with("bs_") or name == "phase": me.duck = minf(me.duck, 0.4)
	if name in ["win", "lose", "boss", "rare", "unlock", "logo", "big", "huge"]:
		me.duck = minf(me.duck, 0.65 if name == "big" else (0.5 if name == "huge" else 0.35))


## Wertungston: steigt auf der Moll-Pentatonik des laufenden Stücks und hält einen Mindestabstand,
## damit schnelle Folgen wie ein Lauf klingen statt übereinanderzuliegen.
static func note(name: String, step: int, vol := 1.0) -> void:
	if me == null: return
	var t := Time.get_ticks_msec()
	if t < me._note_at: return
	me._note_at = t + 62
	var key: int = TRACKS[me.track].key if TRACKS.has(me.track) else 0
	var s: int = SCALE[step] if step < SCALE.size() else SCALE[SCALE.size() - 5 + (step % 5)]
	play(name, pow(2.0, (key + s - 5) / 12.0), vol * maxf(0.55, 1.0 - step * 0.02))
	# Lange Wertungen bekommen in der dunklen Fassung einen Unterbau, der mit jedem Schritt schwerer wird
	if step >= 3 and step % 3 == 0: play("deep", pow(2.0, (key + [0, 3, 5, 7][mini(step / 3 - 1, 3)] - 5) / 12.0), clampf(0.35 + step * 0.05, 0.4, 0.95))


## Handwertung im Verhältnis zum Rundenziel.
static func big_hit(ratio: float) -> void:
	play("huge" if is_dark() and ratio >= 1.0 else "big", 1.0, clampf(ratio, 0.5, 1.0))


static func buzz(ms: int) -> void:
	if Meta.settings.haptics and OS.has_feature("mobile"):
		Input.vibrate_handheld(ms)
