class_name Sound
extends Node
## Effekte und Musik. Die drei Stücke laufen taktgleich und werden überblendet.

static var me: Sound
var pool := []
var next := 0
var music := {}
var mood := ""
var duck := 1.0
var _last := {}


func _ready() -> void:
	me = self
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 12:
		var p := AudioStreamPlayer.new()
		add_child(p)
		pool.append(p)
	for k in ["calm", "boss", "shop"]:
		var p := AudioStreamPlayer.new()
		var s: AudioStreamOggVorbis = load("res://assets/audio/music_%s.ogg" % k)
		s.loop = true
		p.stream = s
		p.volume_linear = 0.0
		add_child(p)
		p.play()
		music[k] = p


func _process(dt: float) -> void:
	duck = move_toward(duck, 1.0, dt * 0.35)
	for k in music:
		var goal: float = (Meta.settings.music * 0.75 * duck) if k == mood else 0.0
		music[k].volume_linear = move_toward(music[k].volume_linear, goal, dt * 0.6)


static func set_mood(m: String) -> void:
	if me:
		me.mood = m


static func play(name: String, pitch := 1.0, vol := 1.0) -> void:
	if me == null or Meta.settings.sfx <= 0.0:
		return
	var now := Time.get_ticks_msec()
	if now - me._last.get(name, -100) < 22:
		return
	me._last[name] = now
	var p: AudioStreamPlayer = me.pool[me.next]
	me.next = (me.next + 1) % me.pool.size()
	p.stream = load("res://assets/audio/%s.wav" % name)
	p.pitch_scale = clampf(pitch, 0.4, 3.0)
	p.volume_linear = Meta.settings.sfx * vol
	p.play()
	if name in ["win", "lose", "boss", "rare"]:
		me.duck = 0.25


static func buzz(ms: int) -> void:
	if Meta.settings.haptics and OS.has_feature("mobile"):
		Input.vibrate_handheld(ms)
