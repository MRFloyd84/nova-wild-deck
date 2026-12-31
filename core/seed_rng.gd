class_name SeedRng
extends RefCounted
## Deterministischer Zufall (SplitMix64) mit getrennten Strömen.
## Eigene Implementierung, damit Ergebnisse nicht von der Godot-Version abhängen.

const STREAMS := ["deck", "shop", "pack", "boss", "effect", "challenge", "cards", "event", "route", "workshop", "legend", "glitch", "endless"]
const ALPHABET := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"

var state := {}


static func random_seed() -> String:
	var r := RandomNumberGenerator.new()
	r.randomize()
	var s := ""
	for i in 8:
		s += ALPHABET[r.randi() % ALPHABET.length()]
	return s


static func clean_seed(t: String) -> String:
	var s := ""
	for c in t.strip_edges().to_upper():
		if (c >= "A" and c <= "Z") or (c >= "0" and c <= "9"):
			s += c
	return s.left(12)


static func hash64(t: String) -> int:
	var h := -3750763034362895579
	for b in t.to_utf8_buffer():
		h = (h ^ b) * 1099511628211
	return h


func setup(seed_text: String) -> void:
	state = {}
	for s in STREAMS:
		state[s] = hash64(seed_text + "/" + s)


static func _shr(x: int, n: int) -> int:
	return (x >> n) & ((1 << (64 - n)) - 1)


func next(stream: String) -> int:
	assert(state.has(stream))
	var z: int = state[stream] - 7046029254386353131
	state[stream] = z
	z = (z ^ _shr(z, 30)) * -4658895280553007687
	z = (z ^ _shr(z, 27)) * -7723592293110705685
	return z ^ _shr(z, 31)


func below(stream: String, n: int) -> int:
	return 0 if n <= 1 else _shr(next(stream), 1) % n


func unit(stream: String) -> float:
	return float(_shr(next(stream), 11)) / 9007199254740992.0


func pick(stream: String, a: Array):
	return a[below(stream, a.size())]


func shuffle(stream: String, a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := below(stream, i + 1)
		var t = a[i]
		a[i] = a[j]
		a[j] = t


func weighted(stream: String, weights: Array) -> int:
	var total := 0.0
	for w in weights:
		total += w
	var r := unit(stream) * total
	for i in weights.size():
		r -= weights[i]
		if r < 0.0:
			return i
	return weights.size() - 1
