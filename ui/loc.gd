class_name T
extends RefCounted
## Oberflächentexte und Formatierung. Inhalte (Karten, Bosse ...) bringen ihre Texte in data/*.json mit.

const S := {
	"new": ["Neues Spiel", "New Run"], "continue": ["Fortsetzen", "Continue"], "codex": ["Kodex", "Codex"],
	"stats": ["Statistik", "Statistics"], "settings": ["Einstellungen", "Settings"], "quit": ["Spiel verlassen", "Quit"],
	"back": ["Zurück", "Back"], "close": ["Schließen", "Close"], "start": ["Starten", "Start"], "seed": ["Seed (leer = zufällig)", "Seed (empty = random)"],
	"choose_deck": ["Wähle dein Startdeck", "Choose your deck"], "overwrite": ["Dein laufender Durchlauf geht dabei verloren.", "Your current run will be lost."],
	"play": ["Ausspielen", "Play"], "discard": ["Abwerfen", "Discard"], "rank": ["Wert", "Rank"], "suit": ["Farbe", "Suit"],
	"target": ["Ziel", "Target"], "sector": ["Sektor", "Sector"], "stage0": ["Kontakt", "Contact"], "stage1": ["Verwerfung", "Rift"], "stage2": ["Boss", "Boss"],
	"hands": ["Hände", "Hands"], "discards": ["Abwürfe", "Discards"], "deck": ["Deck", "Deck"], "level": ["Stufe", "Level"],
	"pick_cards": ["Wähle bis zu 5 Karten", "Select up to 5 cards"], "preview": ["Vorschau", "Preview"], "atleast": ["mindestens", "at least"],
	"no_points": ["Keine Punkte", "No points"], "again": ["Nochmal", "Again"], "shop": ["Umschlagplatz", "Trading Post"], "next": ["Weiter", "Continue"],
	"reroll": ["Auswürfeln", "Reroll"], "free": ["gratis", "free"], "buy": ["Kaufen", "Buy"], "sell": ["Verkaufen", "Sell"], "use": ["Einsetzen", "Use"], "take": ["Nehmen", "Take"],
	"apply": ["Anwenden", "Apply"], "skip": ["Überspringen", "Skip"], "open": ["Öffnen", "Open"], "sold": ["Verkauft", "Sold"],
	"err_money": ["Nicht genug Lumen", "Not enough lumen"], "err_slots": ["Kein freier Platz", "No free slot"], "err_targets": ["Wähle zuerst passende Karten", "Select suitable cards first"],
	"err_invalid": ["Das geht gerade nicht", "Not possible right now"], "err_no_anomaly": ["Du besitzt keine Anomalie", "You own no anomaly"], "err_no_hand": ["Du hast noch keine Hand gespielt", "You have not played a hand yet"],
	"err_no_boss": ["Die Regel ist schon aufgehoben", "The rule is already gone"], "err_too_late": ["Bei diesem Boss nur vor der Runde möglich", "For this boss only before the round"], "err_deck_small": ["Dein Deck wäre zu klein", "Your deck would be too small"],
	"targets_n": ["Ziel: bis zu %d Karten", "Target: up to %d cards"], "targets_round": ["Markiere die Zielkarten in deiner Hand.", "Mark the target cards in your hand."],
	"rew_base": ["Herausforderung geschafft", "Challenge cleared"], "rew_hands": ["Übrige Hände", "Hands left"], "rew_interest": ["Sparbonus", "Interest"], "rew_gold": ["Goldkarten", "Gold cards"],
	"collect": ["Einsammeln", "Collect"], "won_round": ["Geschafft", "Cleared"], "victory": ["Durchlauf gewonnen", "Run won"], "defeat": ["Durchlauf beendet", "Run over"],
	"endless": ["Endlos weiterspielen", "Continue endless"], "menu": ["Hauptmenü", "Main Menu"], "best_hand": ["Beste Hand", "Best hand"], "best_mult": ["Höchster Mult", "Highest mult"],
	"reached": ["Erreicht", "Reached"], "current": ["Aktuell", "Current"], "wear": ["Hält noch %d Wertungen", "Lasts %d more scorings"], "bonus": ["Dauerbonus", "Permanent bonus"],
	"paused": ["Pause", "Paused"], "resume": ["Weiterspielen", "Resume"], "giveup": ["Aufgeben", "Give up"], "giveup_q": ["Durchlauf wirklich aufgeben?", "Really give up this run?"], "yes": ["Ja", "Yes"], "no": ["Nein", "No"],
	"hand_table": ["Kombinationen", "Poker Hands"], "played": ["gespielt", "played"], "anomalies": ["Anomalien", "Anomalies"], "resonances": ["Resonanzen", "Resonances"], "bosses": ["Bosse", "Bosses"], "consumables": ["Verbrauchskarten", "Consumables"], "materials": ["Modifikationen", "Modifications"], "help": ["Spielregeln", "How to Play"],
	"all": ["Alle", "All"], "module": ["Modul für den Durchlauf", "Module for this run"], "lang": ["Sprache", "Language"], "music": ["Musik", "Music"], "sfx": ["Effekte", "Effects"], "haptics": ["Vibration", "Vibration"],
	"speed": ["Wertungstempo", "Scoring speed"], "instant": ["Sofort", "Instant"], "preview_opt": ["Punktevorschau", "Score preview"], "crt": ["Bildröhre", "CRT effect"], "shake": ["Bildschirmzittern", "Screen shake"], "sci": ["Wissenschaftliche Zahlen", "Scientific numbers"], "on": ["An", "On"], "off": ["Aus", "Off"],
	"backup_out": ["Sicherung kopieren", "Copy backup"], "backup_in": ["Sicherung einfügen", "Paste backup"], "backup_ok": ["Sicherung liegt in der Zwischenablage", "Backup copied to clipboard"], "backup_done": ["Sicherung geladen", "Backup loaded"], "backup_bad": ["In der Zwischenablage liegt keine gültige Sicherung", "The clipboard holds no valid backup"], "backup_q": ["Dein jetziger Stand wird durch die Sicherung ersetzt.", "Your current progress will be replaced by the backup."],
	"save_bad": ["Speichern fehlgeschlagen. Ist der Speicher voll?", "Saving failed. Is the storage full?"],
	"s_runs": ["Durchläufe", "Runs"], "s_won": ["Gewonnen", "Won"], "s_lost": ["Verloren", "Lost"], "s_rate": ["Gewinnquote", "Win rate"], "s_sector": ["Höchster Sektor", "Highest sector"], "s_cards": ["Karten ausgespielt", "Cards played"], "s_destroyed": ["Karten zerstört", "Cards destroyed"], "s_earned": ["Lumen verdient", "Lumen earned"], "s_bosses": ["Bosse besiegt", "Bosses beaten"], "s_time": ["Spielzeit", "Play time"], "s_fav": ["Häufigste Kombination", "Most played hand"], "s_reso": ["Resonanzen entdeckt", "Resonances found"], "history": ["Letzte Durchläufe", "Recent runs"], "no_history": ["Noch kein Durchlauf beendet.", "No finished run yet."],
	"challenges": ["Herausforderungen", "Challenges"], "jukebox": ["Jukebox", "Jukebox"], "jukebox_locked": ["Die Jukebox öffnet sich nach deinem ersten besiegten Boss", "The jukebox opens after your first defeated boss"],
	"locked": ["Gesperrt", "Locked"], "unlocked": ["Herausforderung geschafft", "Challenge complete"], "goals": ["Ziele", "Goals"], "card_back": ["Kartenrückseite", "Card Back"], "now": ["Es läuft", "Now playing"], "invest": ["Riskantes Geschäft", "Risky Deal"],
	"prev": ["Zurück", "Previous"], "next_t": ["Vor", "Next"], "shuffle": ["Zufall", "Shuffle"], "repeat_track": ["Wiederholen", "Repeat"], "sale": ["Angebot", "Sale"], "difficulty": ["Schwierigkeit", "Difficulty"],
	"tab_play": ["Spiel", "Game"], "tab_image": ["Bild", "Display"], "tab_effects": ["Röhre & Band", "CRT & Tape"], "tab_audio": ["Ton", "Audio"], "boot_opt": ["Startsequenz", "Boot sequence"],
	"bg_pick": ["Hintergrund", "Background"], "bg_auto": ["Passend zum Spiel", "Match the game"], "bg_highway": ["Neon Highway", "Neon Highway"], "bg_city": ["Midnight City", "Midnight City"], "bg_void": ["Digital Void", "Digital Void"], "bg_room": ["Arcade Room", "Arcade Room"], "bg_cosmic": ["Cosmic Drive", "Cosmic Drive"],
	"bg_anim": ["Bewegung", "Motion"], "bg_full": ["Animiert", "Animated"], "bg_still": ["Standbild", "Still"], "fps": ["Bilder pro Sekunde", "Frames per second"], "quality": ["Grafikqualität", "Graphics quality"], "q_low": ["Niedrig", "Low"], "q_high": ["Hoch", "High"], "eco": ["Energiesparmodus", "Power saving"],
	"profile": ["Bildprofil", "Picture profile"], "weak": ["Schwach", "Low"], "mid": ["Mittel", "Medium"], "strong": ["Stark", "High"],
	"fx_scan": ["Zeilenraster", "Scanlines"], "fx_curve": ["Bildschirmwölbung", "Screen curvature"], "fx_ca": ["Farbsäume", "Chromatic aberration"], "fx_phos": ["Phosphormaske", "Phosphor mask"], "fx_bloom": ["Überstrahlen", "Bloom"], "fx_noise": ["Bildrauschen", "Analog noise"], "fx_vhs": ["Bandstörungen", "VHS tracking"], "fx_glitch": ["Aussetzer", "Glitches"], "fx_shift": ["Farbverschiebung", "Color shift"], "fx_pixel": ["Pixelierung", "Pixelation"],
	"soundtrack": ["Soundtrack", "Soundtrack"],
	"master": ["Gesamtlautstärke", "Master volume"], "ambient": ["Umgebung", "Ambience"], "dynamic": ["Dynamische Musik", "Dynamic music"], "shuffle_opt": ["Zufällige Musikauswahl", "Random music"], "repeat_opt": ["Musikstück wiederholen", "Repeat track"], "audio_filter": ["Retro-Audiofilter", "Retro audio filter"], "show_title": ["Musiktitel anzeigen", "Show track title"], "menu_track": ["Musik im Hauptmenü", "Main menu music"],
	"rew_upkeep": ["Unterhalt für Anomalien", "Anomaly upkeep"], "news_futures": ["Termingeschäft", "Futures"], "news_loan": ["Kreditrückzahlung", "Loan repayment"], "seized": ["Gepfändet", "Seized"], "box_empty": ["Die Black Box ist leer", "The black box is empty"], "box_got": ["In der Black Box", "Inside the black box"], "contract_ok": ["Vertrag läuft", "Contract active"], "rewound": ["Zurückgespult", "Rewound"], "reset": ["Zurückgesetzt", "Reset"], "hidden": ["Verdeckte Karten", "Hidden cards"], "ghosts": ["Hier spuken", "Haunting"], "none_yet": ["noch niemand", "nobody yet"],
	"disabled": ["Ausgefallen", "Disabled"], "debuffed": ["Zählt gegen diesen Boss nicht", "Does not score against this boss"], "rule_off": ["Regel aufgehoben", "Rule cancelled"], "reward": ["Belohnung", "Reward"], "secret": ["Noch nicht gespielt", "Not played yet"], "copy_ok": ["Kopiert Nachbarn", "Copying neighbour"], "copy_no": ["Nichts zu kopieren", "Nothing to copy"], "drawn": ["%d von %d im Nachziehstapel", "%d of %d left to draw"], "need_card": ["Diese Karte", "This card"], "slots_full": ["Alle Slots belegt. Verkaufe zuerst eine Anomalie.", "All slots are full. Sell an anomaly first."],
}

const HELP := ["""[b]Ziel.[/b] Erreiche in jeder Herausforderung die Zielpunktzahl, bevor dir die Hände ausgehen. Acht Sektoren mit je drei Herausforderungen ergeben einen Durchlauf, die dritte ist immer ein Boss.

[b]Eine Hand.[/b] Tippe bis zu fünf Karten an und spiele sie aus. Deine Pokerkombination liefert <p>Punkte</> und <m>Mult</>, jede gewertete Karte legt Punkte dazu. Ergebnis: <p>Punkte</> × <m>Mult</>.

[b]Abwerfen[/b] tauscht markierte Karten gegen neue und kostet keine Hand.

[b]Reihenfolge zählt.[/b] Karten und Anomalien werden von links nach rechts gewertet. Verschiebe beide mit dem Finger. Ein <x>×</>-Effekt lohnt sich meist weit rechts.

[b]Resonanz.[/b] Manche Anomalien reagieren mit ihrem direkten Nachbarn. Dann leuchtet die Verbindung zwischen ihnen und wirkt zusätzlich.

[b]Lumen.[/b] Für je 5 gesparte Lumen gibt es nach der Runde 1 Lumen extra, höchstens 4. Preise steigen von Sektor zu Sektor, Auswürfeln wird jedes Mal teurer. Riskante Geschäfte können sich lohnen oder dich ruinieren.

[b]Details.[/b] Halte eine Karte gedrückt oder tippe eine Anomalie an, um alles über sie zu lesen.""", """[b]Goal.[/b] Reach the target score in each challenge before you run out of hands. Eight sectors with three challenges each make a run, and the third is always a boss.

[b]A hand.[/b] Tap up to five cards and play them. Your poker hand gives <p>points</> and <m>mult</>, and each scored card adds points. Result: <p>points</> × <m>mult</>.

[b]Discarding[/b] swaps marked cards for new ones and does not cost a hand.

[b]Order matters.[/b] Cards and anomalies score from left to right. Move both with your finger. <x>×</> effects usually belong on the far right.

[b]Resonance.[/b] Some anomalies react with their direct neighbour. The link between them lights up and adds an effect.

[b]Lumen.[/b] Every 5 lumen you save earn 1 extra lumen after the round, up to 4. Prices climb from sector to sector and each reroll costs more. Risky deals can pay off or ruin you.

[b]Details.[/b] Hold a card or tap an anomaly to read all about it."""]


static func de() -> bool:
	return Meta.settings.lang == "de"


static func t(k: String) -> String:
	return S[k][0 if de() else 1] if S.has(k) else k


static func help() -> String:
	return rich(HELP[0 if de() else 1])


## Name bzw. einzelner Text aus einem Dateneintrag.
static func n(d: Dictionary) -> String:
	var v = d["de" if de() else "en"]
	return v[0] if v is Array else v


static func num(v: float) -> String:
	var s := BigNumber.num_text(v, 2)
	return s.replace(".", ",") if de() else s


static func big(b: BigNumber, dec := 0) -> String:
	return b.fmt(dec, 1 if Meta.settings.sci else 0, de())


static func big_a(a: Array, dec := 0) -> String:
	return big(BigNumber.from_array(a), dec)


static func rich(s: String) -> String:
	for k in {"p": "58b7f2", "m": "ff7a6b", "x": "ff7a6b", "l": "ffb454", "c": "fff3d6"}:
		s = s.replace("<%s>" % k, "[color=#%s]" % {"p": "2fe6ff", "m": "ff6aa8", "x": "ff6aa8", "l": "ffb35c", "c": "ffffff"}[k])
	return s.replace("</>", "[/color]")


static func suit(i: int) -> String:
	return [["Pik", "Herz", "Karo", "Kreuz"], ["Spades", "Hearts", "Diamonds", "Clubs"]][0 if de() else 1][i]


static func rank(r: int) -> String:
	var f := {11: "B" if de() else "J", 12: "D" if de() else "Q", 13: "K", 14: "A"}
	return f.get(r, str(r))


static func desc(d: Dictionary, luck := 0) -> String:
	var s: String = d["de" if de() else "en"][1]
	var fx: Array = d.get("fx", [])
	if d.has("pay"): s = s.replace("{pay}", str(d.pay)).replace("{due}", str(d.get("due", 0)))
	for i in fx.size():
		var v = fx[i].v
		if v is Array:
			s = s.replace("{%db}" % i, num(v[0])).replace("{%dp}" % i, num(v[1])).replace("{%d}" % i, num(v[1]))
		else:
			s = s.replace("{%d}" % i, num(v))
		for q in fx[i].get("if", []):
			if q[0] == "chance":
				s = s.replace("{c%d}" % i, "%d:%d" % [mini(q[2], q[1] << luck), q[2]])
	var p: Dictionary = d.get("passive", {})
	s = s.replace("{hd}", str(p.get("discards", 0))).replace("{hh}", str(p.get("hands", 0))).replace("{hs}", str(p.get("hand_size", 0)))
	return rich(s)


## Boss-Regeln aus den Daten zusammengesetzt; ohne Durchlauf mit den Werten von Arcade.
static func boss_desc(b: Dictionary, run: RunState) -> String:
	var de_ := de()
	var rules: Dictionary = b.rules
	if run and run.bosses.get("id", "") == b.id: rules = run.bosses.rules
	elif b.has("combos"):
		return "Kombiniert mehrere Regeln, die du vorher siehst. Je höher die Schwierigkeit, desto mehr." if de_ else "Combines several rules shown beforehand. The higher the difficulty, the more."
	var out := []
	for k in rules:
		var v = rules[k]
		if v is Array and v.size() == 3: v = v[0]
		if (v is int or v is float) and v == 0: continue
		var s: String = Content.rules[k]["de" if de_ else "en"]
		if v is Array: s = s.replace("{a}", num(v[0])).replace("{b}", num(v[1]))
		else:
			s = s.replace("{p}", str(roundi(float(v) * 100.0))).replace("{v}", num(v) if not k in ["hands", "discards", "hand_size"] else ("+" if v > 0 else "") + num(v))
		if run and run.bosses.get("id", "") == b.id:
			var i := run.anomaly_index(run.bosses.get("uid", -1))
			s = s.replace("{suit}", suit(run.bosses.suit)).replace("{hand}", n(Content.hand[run.bosses.hand])) \
				.replace("{anomaly}", n(Content.anomalies[run.anomalies[i].id]) if i >= 0 else ("Eine zufällige Anomalie" if de_ else "A random anomaly")).replace("{group}", group(run.bosses.get("group", "")))
		else:
			s = s.replace("{suit}", "eine Farbe" if de_ else "one suit").replace("{hand}", "Deine häufigste Kombination" if de_ else "Your most played hand") \
				.replace("{anomaly}", "Eine zufällige Anomalie" if de_ else "A random anomaly").replace("{group}", "eine Kartengruppe" if de_ else "one group of cards")
		out.append(s.left(1).to_upper() + s.substr(1))
	return rich(" ".join(out))


static func group(g: String) -> String:
	var d := {"even": ["gerade Zahlenkarten", "even number cards"], "odd": ["ungerade Zahlenkarten", "odd number cards"], "low": ["Karten von 2 bis 5", "cards from 2 to 5"], "high": ["10, Bildkarten und Asse", "tens, faces and aces"]}
	return d[g][0 if de() else 1] if d.has(g) else ""


## Alle Regeländerungen einer Stufe gegenüber Arcade, direkt aus den Daten.
static func diff_rules(d: Dictionary) -> String:
	var o := []
	var dd := de()
	var sg := func(v) -> String: return ("+" if v > 0 else "") + str(v)
	if d.id == "arcade": return "[color=#a294c8]%s[/color]" % ("Grundwerte ohne Änderungen." if dd else "Base values, no changes.")
	var t: float = d.target
	var last: float = t * pow(d.growth, 7)
	o.append(("Ziele %d % % bis %d % %" if dd else "Targets %d % % to %d % %").replace("% %", "%%") % [roundi(t * 100), roundi(last * 100)])
	var names := {"hands": ["Hände", "hands"], "discards": ["Abwürfe", "discards"], "hand_size": ["Handkarten", "hand size"], "shop": ["Shop-Angebote", "shop offers"], "interest_cap": ["Sparbonus", "interest"], "money": ["Startlumen", "starting lumen"]}
	for k in names:
		if d.mods.has(k): o.append("%s %s" % [names[k][0 if dd else 1], sg.call(d.mods[k])])
	if d.price != 1.0: o.append(("Preise %s %%" if dd else "prices %s%%") % sg.call(roundi((d.price - 1.0) * 100)))
	if d.reward != 0: o.append(("Belohnung %s" if dd else "reward %s") % sg.call(d.reward))
	if d.rare != 1.0: o.append(("seltene Karten %s %%" if dd else "rare cards %s%%") % sg.call(roundi((d.rare - 1.0) * 100)))
	if d.has("upkeep"): o.append(("1 Lumen Unterhalt je Anomalie ab der %d." if dd else "1 lumen upkeep per anomaly beyond %d") % (d.upkeep + (1 if dd else 0)))
	if d.boss > 0: o.append(["", "schärfere Bosse", "sehr harte Bosse"][d.boss] if dd else ["", "sharper bosses", "brutal bosses"][d.boss])
	if d.protocol > 2: o.append(("Final Protocol mit %d Regeln" if dd else "Final Protocol with %d rules") % d.protocol)
	if d.get("double", false): o.append("jeder Boss hat eine Zusatzregel" if dd else "every boss has an extra rule")
	return "[color=#a294c8]%s[/color]" % " · ".join(o)


static func reward(r: String) -> String:
	var p := r.split(":")
	match p[0]:
		"deck": return ("Startdeck " if de() else "Deck ") + n(Content.decks[p[1]])
		"bg": return ("Hintergrund wählbar: " if de() else "Background: ") + t("bg_" + p[1])
		"track": return ("Musikstück " if de() else "Track ") + Sound.TRACKS[p[1]].title
	var b := {"sunset": ["Sonnenuntergang", "Sunset"], "circuit": ["Platine", "Circuit"], "pixel": ["Pixelflotte", "Pixel Fleet"], "tape": ["Mixtape", "Mixtape"], "holo": ["Hologramm", "Hologram"], "failure": ["Systemfehler", "System Failure"], "grid": ["Tunnel", "Tunnel"]}
	return ("Kartenrückseite " if de() else "Card back ") + b[p[1]][0 if de() else 1]


## Zeile "Aktuell: ..." für Anomalien mit Zählern.
static func current(run: RunState, a: Dictionary) -> String:
	var out := []
	for fx in Content.anomalies[a.id].fx:
		if fx.v is Array and fx.v.size() > 2 and not fx.v[2] in ["scored_before", "fib_pairs", "rank"]:
			var v := Scoring.value(run, fx.v, a)
			match fx["do"]:
				"points": out.append("<p>+%s %s</>" % [num(v), "Punkte" if de() else "points"])
				"mult": out.append("<m>+%s Mult</>" % num(v))
				"xmult": out.append("<x>×%s Mult</>" % num(v))
	return "" if out.is_empty() else rich(t("current") + ": " + ", ".join(out))
