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
	"disabled": ["Ausgefallen", "Disabled"], "debuffed": ["Zählt gegen diesen Boss nicht", "Does not score against this boss"], "rule_off": ["Regel aufgehoben", "Rule cancelled"], "reward": ["Belohnung", "Reward"], "secret": ["Noch nicht gespielt", "Not played yet"], "copy_ok": ["Kopiert Nachbarn", "Copying neighbour"], "copy_no": ["Nichts zu kopieren", "Nothing to copy"], "drawn": ["%d von %d im Nachziehstapel", "%d of %d left to draw"], "need_card": ["Diese Karte", "This card"], "slots_full": ["Alle Slots belegt. Verkaufe zuerst eine Anomalie.", "All slots are full. Sell an anomaly first."],
}

const HELP := ["""[b]Ziel.[/b] Erreiche in jeder Herausforderung die Zielpunktzahl, bevor dir die Hände ausgehen. Acht Sektoren mit je drei Herausforderungen ergeben einen Durchlauf, die dritte ist immer ein Boss.

[b]Eine Hand.[/b] Tippe bis zu fünf Karten an und spiele sie aus. Deine Pokerkombination liefert <p>Punkte</> und <m>Mult</>, jede gewertete Karte legt Punkte dazu. Ergebnis: <p>Punkte</> × <m>Mult</>.

[b]Abwerfen[/b] tauscht markierte Karten gegen neue und kostet keine Hand.

[b]Reihenfolge zählt.[/b] Karten und Anomalien werden von links nach rechts gewertet. Verschiebe beide mit dem Finger. Ein <x>×</>-Effekt lohnt sich meist weit rechts.

[b]Resonanz.[/b] Manche Anomalien reagieren mit ihrem direkten Nachbarn. Dann leuchtet die Verbindung zwischen ihnen und wirkt zusätzlich.

[b]Lumen.[/b] Für je 5 gesparte Lumen gibt es nach der Runde 1 Lumen extra.

[b]Details.[/b] Halte eine Karte gedrückt oder tippe eine Anomalie an, um alles über sie zu lesen.""", """[b]Goal.[/b] Reach the target score in each challenge before you run out of hands. Eight sectors with three challenges each make a run, and the third is always a boss.

[b]A hand.[/b] Tap up to five cards and play them. Your poker hand gives <p>points</> and <m>mult</>, and each scored card adds points. Result: <p>points</> × <m>mult</>.

[b]Discarding[/b] swaps marked cards for new ones and does not cost a hand.

[b]Order matters.[/b] Cards and anomalies score from left to right. Move both with your finger. <x>×</> effects usually belong on the far right.

[b]Resonance.[/b] Some anomalies react with their direct neighbour. The link between them lights up and adds an effect.

[b]Lumen.[/b] Every 5 lumen you save earn 1 extra lumen after the round.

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
		s = s.replace("<%s>" % k, "[color=#%s]" % {"p": "6cc3ff", "m": "ff7a6b", "x": "ff7a6b", "l": "ffb454", "c": "fff3d6"}[k])
	return s.replace("</>", "[/color]")


static func suit(i: int) -> String:
	return [["Pik", "Herz", "Karo", "Kreuz"], ["Spades", "Hearts", "Diamonds", "Clubs"]][0 if de() else 1][i]


static func rank(r: int) -> String:
	var f := {11: "B" if de() else "J", 12: "D" if de() else "Q", 13: "K", 14: "A"}
	return f.get(r, str(r))


static func desc(d: Dictionary, luck := 0) -> String:
	var s: String = d["de" if de() else "en"][1]
	var fx: Array = d.get("fx", [])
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


static func boss_desc(b: Dictionary, run: RunState) -> String:
	var s := desc(b)
	if run:
		s = s.replace("{suit}", suit(run.bosses.suit)).replace("{hand}", n(Content.hand[run.bosses.hand]))
	else:
		s = s.replace("{suit}", "Eine Farbe" if de() else "One suit").replace("{hand}", "Deine häufigste Kombination" if de() else "Your most played hand")
	return s


## Zeile "Aktuell: ..." für Anomalien mit Zählern.
static func current(run: RunState, a: Dictionary) -> String:
	var out := []
	for fx in Content.anomalies[a.id].fx:
		if fx.v is Array and fx.v.size() > 2 and not fx.v[2] in ["scored_before", "fib_pairs"]:
			var v := Scoring.value(run, fx.v, a)
			match fx["do"]:
				"points": out.append("<p>+%s %s</>" % [num(v), "Punkte" if de() else "points"])
				"mult": out.append("<m>+%s Mult</>" % num(v))
				"xmult": out.append("<x>×%s Mult</>" % num(v))
	return "" if out.is_empty() else rich(t("current") + ": " + ", ".join(out))
