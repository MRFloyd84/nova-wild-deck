class_name SaveStore
extends RefCounted
## Atomares Speichern: erst Temp-Datei schreiben und prüfen, dann umbenennen.
## Die vorige Fassung bleibt als .bak erhalten. Inhalt ist Binärdaten ohne Objekte.

const MAGIC := "NOVA"
const VERSION := 6

static var dir := "user://"


static func pack(d: Dictionary) -> PackedByteArray:
	var body := var_to_bytes({"v": VERSION, "d": d})
	return MAGIC.to_ascii_buffer() + _digest(body) + body


static func _digest(b: PackedByteArray) -> PackedByteArray:
	var h := HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update(b)
	return h.finish()


static func unpack(b: PackedByteArray) -> Dictionary:
	if b.size() < 44 or b.slice(0, 4).get_string_from_ascii() != MAGIC:
		return {}
	var body := b.slice(36)
	if _digest(body) != b.slice(4, 36):
		return {}
	var v = bytes_to_var(body)
	if not v is Dictionary or not v.get("d") is Dictionary or not v.get("v") is int:
		return {}
	if v.v > VERSION:
		return {}
	return migrate(v.d, v.v)


## Hebt ältere Speicherstände schrittweise an.
static func migrate(d: Dictionary, from: int) -> Dictionary:
	if from < 2:
		# v1 kannte nur "gold" als Feldnamen für die Währung
		if d.has("gold"):
			d["money"] = d.gold
			d.erase("gold")
	if from < 3:
		# v2: Karten ohne Schutzzähler
		if d.get("cards") is Dictionary:
			for id in d.cards:
				if not d.cards[id].has("guard"):
					d.cards[id]["guard"] = 3 if d.cards[id].get("trait", "") == "anchored" else 0
	if from < 4 and d.has("deck_id") and not d.has("difficulty"):
		# v3 kannte keine Stufen. Laufende Durchläufe behalten ihr leichteres Niveau.
		d["difficulty"] = "cassette"
		# Der bisherige Verlauf ist unbekannt und darf keine Herausforderung erfüllen.
		d["track"] = {"max_r": 5, "rerolls": 1, "discards": 99, "low": 0, "scored": 1, "classes": Content.shop.get("classes", {}).keys()}
	if from < 5 and d.get("settings") is Dictionary and not d.settings.has("assist"):
		# v4: bestehende Spieler werden nach dem Update einmal gefragt, bis dahin bleibt der Assistent aus.
		# Laufende Durchläufe behalten era 0 und damit die Regeln, unter denen sie begonnen wurden.
		d.settings["assist"] = -1
	# v6 (0.6.0) ergänzt nur neue Felder. Fehlende Werte setzt RunState auf ihre Ruhewerte, era bleibt erhalten.
	return d


## Version einer gespeicherten Datei, 0 wenn sie fehlt oder beschädigt ist.
static func version_of(name: String) -> int:
	var b := FileAccess.get_file_as_bytes(dir + name) if FileAccess.file_exists(dir + name) else PackedByteArray()
	if unpack(b).is_empty(): return 0
	return int(bytes_to_var(b.slice(36)).v)


## Legt vor der ersten Änderung durch eine neue Version einmalig eine unveränderte Kopie an.
static func keep_old(names: Array) -> void:
	for n in names:
		var v := version_of(n)
		if v > 0 and v < VERSION and not FileAccess.file_exists("%s%s.v%d" % [dir, n, v]):
			DirAccess.copy_absolute(_abs(dir + n), _abs("%s%s.v%d" % [dir, n, v]))


static func write(name: String, d: Dictionary) -> bool:
	var path := dir + name
	var bytes := pack(d)
	var f := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if f == null:
		return false
	f.store_buffer(bytes)
	f.flush()
	f.close()
	if FileAccess.get_file_as_bytes(path + ".tmp") != bytes:
		return false
	if FileAccess.file_exists(path) and not _load(path).is_empty():
		DirAccess.rename_absolute(_abs(path), _abs(path + ".bak"))
	return DirAccess.rename_absolute(_abs(path + ".tmp"), _abs(path)) == OK


static func _abs(p: String) -> String:
	return ProjectSettings.globalize_path(p)


static func _load(path: String) -> Dictionary:
	return unpack(FileAccess.get_file_as_bytes(path)) if FileAccess.file_exists(path) else {}


## Hauptdatei, sonst vollständige Temp-Datei (Abbruch zwischen den Umbenennungen), sonst Sicherung.
static func read(name: String) -> Dictionary:
	for suffix in ["", ".tmp", ".bak"]:
		var d := _load(dir + name + suffix)
		if not d.is_empty():
			return d
	return {}


static func remove(name: String) -> void:
	for suffix in ["", ".tmp", ".bak"]:
		if FileAccess.file_exists(dir + name + suffix):
			DirAccess.remove_absolute(_abs(dir + name + suffix))


static func export_text(names: Array) -> String:
	var all := {}
	for n in names:
		all[n] = read(n)
	return "NOVA1:" + Marshalls.raw_to_base64(pack(all).compress(FileAccess.COMPRESSION_GZIP))


static func import_text(t: String) -> Dictionary:
	t = t.strip_edges()
	if not t.begins_with("NOVA1:") or t.length() > 4_000_000:
		return {}
	var raw := Marshalls.base64_to_raw(t.substr(6)).decompress_dynamic(20_000_000, FileAccess.COMPRESSION_GZIP)
	return unpack(raw)
