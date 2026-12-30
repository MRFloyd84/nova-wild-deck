extends SceneTree
## Prüft das laufende Mischpult: spielt Szenen in Echtzeit ab, nimmt den Ausgang auf und misst ihn.
## Aufruf: godot --headless --path . -s tests/audio_check.gd   (rund drei Minuten)

var cap: AudioEffectCapture
var fails := 0
var checks := 0
var snd: Sound


func check(c: bool, t: String) -> void:
	checks += 1
	if not c: fails += 1
	print("%s  %s" % ["ok  " if c else "FAIL", t])


## Nimmt auf und liefert [Spitze, Effektivwert, größter Sprung zwischen zwei Abtastwerten, längste Stille in s]
func listen(sec: float) -> Array:
	cap.clear_buffer()
	var pk := 0.0
	var sq := 0.0
	var n := 0
	var jump := 0.0
	var last := Vector2.ZERO
	var quiet := 0
	var longest := 0
	var until := Time.get_ticks_msec() + int(sec * 1000)
	while Time.get_ticks_msec() < until:
		await process_frame
		var b := cap.get_buffer(cap.get_frames_available())
		for v in b:
			pk = maxf(pk, maxf(absf(v.x), absf(v.y)))
			sq += v.x * v.x + v.y * v.y
			if n > 0: jump = maxf(jump, maxf(absf(v.x - last.x), absf(v.y - last.y)))
			last = v
			n += 1
			quiet = quiet + 1 if absf(v.x) + absf(v.y) < 0.0005 else 0
			longest = maxi(longest, quiet)
	return [pk, sqrt(sq / maxf(1, n * 2)), jump, longest / AudioServer.get_mix_rate(), n]


func db(v: float) -> float: return linear_to_db(maxf(v, 0.00001))


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	Meta.settings.soundtrack = "dark"
	Meta.settings.ambient = 0.4
	snd = Sound.new()
	root.add_child(snd)
	await process_frame
	cap = AudioEffectCapture.new()
	cap.buffer_length = 2.0
	AudioServer.add_bus_effect(0, cap)
	print("Treiber ", AudioServer.get_driver_name(), ", ", AudioServer.get_mix_rate(), " Hz")
	# Jedes Stück startet, klingt und übersteuert nicht
	snd.jukebox = true
	for id in Sound.ORDER:
		snd._start(id, true)
		var t0 := Time.get_ticks_msec()
		while snd._pending != "": await process_frame
		var wait := Time.get_ticks_msec() - t0
		await listen(0.8)
		var len := snd.position().y
		snd.decks[snd.active].seek(len * 0.42)
		var r := await listen(3.0)
		check(r[1] > 0.01 and r[0] <= 0.92, "%s: Spitze %.1f dB, Pegel %.1f dB, Ladezeit %d ms, %d:%02d" % [id, db(r[0]), db(r[1]), wait, int(len) / 60, int(len) % 60])
		check(snd.decks[1 - snd.active].stream == null, "%s: voriges Stück freigegeben" % id)
		if not Sound.TRACKS[id].has("once"):
			var s: AudioStreamPlayer = snd.decks[snd.active]
			snd.jukebox = false     # sonst wechselt die Jukebox am Ende zum nächsten Stück
			snd.layers = snd.layers
			s.seek(len - 1.2)
			r = await listen(2.6)
			check(s.playing and snd.position().x < 3.0 and r[3] < 0.05, "%s: Schleife läuft lückenlos weiter (Stille höchstens %.0f ms, Sprung %.2f)" % [id, r[3] * 1000, r[2]])
			snd.jukebox = true
	snd.jukebox = false
	# Übergang von der Runde zum Boss auf dem Takt
	Sound.round_state(0.0, 4, true, false)
	Sound.music("neon_abyss")
	while snd._pending != "": await process_frame
	await listen(2.2)
	var old: AudioStreamPlayer = snd.decks[snd.active]
	Sound.round_state(0.0, 4, true, true)
	Sound.music("dominion")
	var at := 0.0
	while snd._pending != "":
		at = old.get_playback_position()
		await process_frame
	var beat := at * 108.0 / 60.0
	var off := absf(beat / 2.0 - roundf(beat / 2.0)) * 2.0 * 60.0 / 108.0
	check(off < 0.05, "Wechsel zum Boss auf dem halben Takt (Abweichung %.0f ms)" % (off * 1000))
	var r := await listen(2.5)
	check(r[3] < 0.05, "Kein Loch beim Übergang")
	# Schnelles Hin und Her lässt genau ein Stück übrig
	for id in ["neon_abyss", "dominion", "underground", "dominion"]: Sound.music(id)
	await listen(2.5)
	check(snd.track == "dominion" and snd.decks[snd.active].get_meta("id") == "dominion" and snd._pending == "" and snd.decks[1 - snd.active].stream == null, "Schneller Wechsel endet beim richtigen Stück")
	# Ebenen
	Sound.music("neon_abyss")
	Sound.round_state(0.5, 3, false, false)
	await listen(4.0)
	var calm: Dictionary = snd.now.duplicate()
	Sound.round_state(0.3, 1, false, false)
	await listen(3.5)
	check(snd.now.ambient > calm.ambient + 0.3 and snd.now.industrial > calm.industrial and snd.now.drums < calm.drums and snd.now.lead < calm.lead, "Letzte Hand: Drones und Maschinen vor, Schlagzeug und Melodie zurück")
	Sound.round_state(0.9, 3, false, false)
	await listen(3.0)
	check(snd.now.lead > 0.95 and snd.now.industrial > 0.95, "Hohe Punktzahl: alle Ebenen aktiv")
	var ps: AudioStreamSynchronized = snd.decks[snd.active].stream
	check(ps.stream_count == 8, "Acht Ebenen laufen gemeinsam")
	# Dichteste Lage: Bossmusik mit allen Ebenen und einem Schwall von Effekten bei voller Lautstärke
	Meta.settings.music = 1.0
	Meta.settings.sfx = 1.0
	snd.apply()
	Sound.round_state(1.0, 1, false, true)
	Sound.music("final_protocol")
	await listen(3.0)
	snd.decks[snd.active].seek(snd.position().y * 0.86)
	var m := await listen(4.0)
	var fire := func():
		for i in 16:
			Sound.note("points" if i % 2 else "mult", i)
			Sound.play("xmult")
			await create_timer(0.07).timeout
		Sound.big_hit(3.0)
	fire.call()
	r = await listen(4.0)
	check(r[0] <= 0.92, "Volle Lautstärke mit Effekten: Spitze %.1f dB (Grenze -0,8)" % db(r[0]))
	check(db(r[1]) - db(m[1]) < 6.0, "Effekte überdecken die Musik nicht: Pegel %.1f dB gegenüber %.1f dB ohne" % [db(r[1]), db(m[1])])
	Meta.settings.music = 0.7
	Meta.settings.sfx = 0.8
	snd.apply()
	# Minimieren und Zurückkehren
	var p0: float = snd.decks[snd.active].get_playback_position()
	snd.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	await listen(0.3)
	r = await listen(1.5)
	check(r[0] < 0.0001, "Minimiert: vollständig stumm")
	Sound.music("underground")
	await listen(0.6)
	r = await listen(0.5)
	check(r[0] < 0.0001, "Minimiert: auch ein Stückwechsel bleibt stumm")
	snd.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	await listen(1.5)
	r = await listen(1.5)
	check(r[1] > 0.005 and snd.track == "underground" and p0 > 0.0, "Zurück: Musik läuft weiter")
	# Profile im laufenden Betrieb
	for p in Sound.PROFILES:
		Meta.settings.soundtrack = p
		Sound.forget_picks()
		snd.apply()
		Sound.music(Sound.pick("menu"))
		await listen(2.4)
		check(snd.decks[snd.active].playing and snd._pending == "" and snd.amb.stream.resource_path.contains("dark") == (p != "retro"), "Profil %s: %s" % [Sound.PROFILES[p], Sound.TRACKS[snd.track].title])
	print("Audio-Prüfungen: %d, fehlgeschlagen: %d" % [checks, fails])
	quit(1 if fails else 0)
