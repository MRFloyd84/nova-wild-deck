class_name Sound
extends Node
## Mischpult: Effekte, Umgebung und adaptive Musik.
##
## Stücke für Spielrunden bestehen aus fünf Ebenen (Flächen, Bass, Schlagzeug, Arpeggio, Melodie), die
## taktgenau zusammen laufen. Der Spielverlauf blendet sie ein und aus.

const STEMS := ["pads", "bass", "drums", "arp", "lead"]
## key: Transposition der Effekte in Halbtönen, damit sie zur Tonart passen (Effekte stehen in A)
const TRACKS := {
	"power_on": {"title": "Power On", "key": 5}, "highway": {"title": "Neon Highway", "key": 0, "stems": true},
	"midnight": {"title": "Midnight Protocol", "key": -5, "stems": true}, "coin": {"title": "Insert Coin", "key": 0},
	"overload": {"title": "System Overload", "key": 5, "stems": true}, "final": {"title": "Final Transmission", "key": 5, "stems": true},
	"high_score": {"title": "High Score", "key": 2}, "signal_lost": {"title": "Signal Lost", "key": 2, "once": true},
	"beyond": {"title": "Beyond Infinity", "key": -3, "stems": true}, "memories": {"title": "Memories of 1984", "key": -5}}
const ORDER := ["power_on", "highway", "midnight", "coin", "overload", "final", "high_score", "signal_lost", "beyond", "memories"]
const SCALE := [0, 3, 5, 7, 10, 12, 15, 17, 19, 22, 24]

static var me: Sound

signal track_changed(title: String)

var pool := []
var next := 0
var decks := []
var active := -1
var track := ""
var amb: AudioStreamPlayer
var layers := {"pads": 1.0, "bass": 1.0, "drums": 1.0, "arp": 1.0, "lead": 1.0}
var now := {}
var jukebox := false
var duck := 1.0
var boost := 0.0
var _last := {}
var _note_at := 0
var _paused := false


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
	var s: AudioStreamOggVorbis = load("res://assets/audio/ambience.ogg")
	s.loop = true
	amb.stream = s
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
	amb.stream_paused = on


# ---------------------------------------------------------------- Musik

static func _load(id: String) -> AudioStream:
	var d: Dictionary = TRACKS[id]
	var loop: bool = not d.has("once")
	if not d.has("stems"):
		var s: AudioStreamOggVorbis = load("res://assets/audio/music/%s.ogg" % id)
		s.loop = loop
		return s
	var sync := AudioStreamSynchronized.new()
	sync.stream_count = STEMS.size()
	for i in STEMS.size():
		var s: AudioStreamOggVorbis = load("res://assets/audio/music/%s_%s.ogg" % [id, STEMS[i]])
		s.loop = loop
		sync.set_sync_stream(i, s)
	return sync


static func music(id: String) -> void:
	if me and not me.jukebox:
		me._start(id)


func _start(id: String, restart := false) -> void:
	if id == track and not restart and active >= 0 and decks[active].playing:
		return
	track = id
	active = 1 - maxi(active, 0)
	var p: AudioStreamPlayer = decks[active]
	p.stream = _load(id)
	p.volume_linear = 0.0
	if TRACKS[id].has("stems"):
		for i in STEMS.size():
			now[STEMS[i]] = layers[STEMS[i]] if not jukebox else 1.0
			p.stream.set_sync_stream_volume(i, linear_to_db(maxf(0.0005, now[STEMS[i]])))
	p.play()
	p.stream_paused = _paused
	track_changed.emit(TRACKS[id].title)


func _finished(i: int) -> void:
	if i == active and jukebox:
		if Meta.settings.repeat_track: _start(track, true)
		else: step_track(1)


func step_track(d: int) -> void:
	var l := ORDER.filter(func(x): return x != "memories" or Unlocks.has("track:memories"))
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
		p.volume_linear = move_toward(p.volume_linear, goal, dt * (0.55 if i == active else 0.7))
		if i != active and p.playing and p.volume_linear <= 0.001: p.stop()
	if jukebox and not Meta.settings.repeat_track and active >= 0:
		var q := position()
		if q.y > 0.0 and q.x > q.y - 0.12 and decks[active].volume_linear > 0.05: step_track(1)
	if active < 0 or not decks[active].stream is AudioStreamSynchronized: return
	for i in STEMS.size():
		var k: String = STEMS[i]
		var g: float = 1.0 if jukebox or not Meta.settings.dynamic else clampf(layers[k] + (boost if k in ["lead", "arp", "drums"] else 0.0), 0.0, 1.0)
		var v: float = move_toward(now.get(k, g), g, dt * 0.42)
		if v != now.get(k, -1.0):
			now[k] = v
			decks[active].stream.set_sync_stream_volume(i, linear_to_db(maxf(0.0005, v)))


## Übersetzt den Spielverlauf in Ebenen.
## progress: Anteil am Ziel, hands: übrige Hände, first: noch keine Hand gespielt
static func round_state(progress: float, hands: int, first: bool, boss: bool, reward := false) -> void:
	if me == null: return
	var danger := hands <= 1 and progress < 0.7 and not first
	var l := {"pads": 1.0, "bass": 0.8, "drums": 0.62, "arp": 0.35, "lead": 0.0}
	if not first: l.merge({"arp": 0.85, "drums": 0.8, "bass": 1.0}, true)
	if progress > 0.35: l.merge({"lead": 0.75, "drums": 0.95}, true)
	if progress > 0.7: l.merge({"lead": 1.0, "arp": 1.0, "drums": 1.0}, true)
	if boss: l.merge({"drums": maxf(l.drums, 0.92), "bass": 1.0, "arp": maxf(l.arp, 0.7), "lead": maxf(l.lead, 0.45)}, true)
	if danger: l.merge({"drums": 0.3, "lead": 0.15, "pads": 1.0, "bass": 0.9, "arp": 1.0}, true)
	if reward: l = {"pads": 1.0, "bass": 0.6, "drums": 0.25, "arp": 0.7, "lead": 0.8}
	me.layers = l


## Kurzer Schub bei besonders hohen Multiplikatoren.
static func surge(v: float) -> void:
	if me: me.boost = maxf(me.boost, clampf(v, 0.0, 0.8))


# ---------------------------------------------------------------- Effekte

static func play(name: String, pitch := 1.0, vol := 1.0) -> void:
	if me == null or Meta.settings.sfx <= 0.0 or me._paused:
		return
	var t := Time.get_ticks_msec()
	if t - me._last.get(name, -100) < 28:
		return
	me._last[name] = t
	var p: AudioStreamPlayer = me.pool[me.next]
	me.next = (me.next + 1) % me.pool.size()
	p.stream = load("res://assets/audio/%s.wav" % name)
	p.pitch_scale = clampf(pitch, 0.4, 4.0)
	p.volume_linear = vol
	p.play()
	if name in ["win", "lose", "boss", "rare", "unlock", "logo", "big"]:
		me.duck = minf(me.duck, 0.35 if name != "big" else 0.65)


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


static func buzz(ms: int) -> void:
	if Meta.settings.haptics and OS.has_feature("mobile"):
		Input.vibrate_handheld(ms)
