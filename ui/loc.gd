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
	"endless": ["Endlos weiterspielen", "Continue endless"], "menu": ["Hauptmenü", "Main Menu"], "best_hand": ["Beste Hand", "Best hand"], "best_mult": ["Höchster Multiplikator", "Highest multiplier"],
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
	"trigger": ["Auslöser", "Trigger"], "tip": ["Tipp", "Tip"], "example": ["Beispiel", "Example"], "synergy": ["Synergie mit", "Synergy with"], "tips": ["Tipps auf Karten", "Tips on cards"],
	"hints": ["Einmalige Hinweise", "One-time hints"], "hints_reset": ["Hinweise erneut zeigen", "Show hints again"], "hints_done": ["Alle Hinweise erscheinen wieder", "All hints will appear again"], "reset_btn": ["Zurücksetzen", "Reset"], "got_it": ["Verstanden", "Got it"],
	"analysis": ["Analyse", "Analysis"], "analysis_opt": ["Knopf für Wertungsanalyse", "Scoring analysis button"], "an_title": ["Letzte Hand", "Last hand"], "an_sum": ["Beiträge", "Contributions"], "an_steps": ["Reihenfolge", "Step by step"], "result": ["Ergebnis", "Result"], "card_values": ["Karten und ihre Modifikationen", "Cards and their modifications"],
	"perm": ["Dauerhafter Bonus", "Permanent bonus"], "an_again": ["%d-mal erneut ausgelöst", "triggered %d more times"], "an_deb": ["wird nicht gewertet", "does not score"], "an_grow": ["wächst", "grows"], "an_none": ["Diese Hand brachte keine Punkte.", "This hand scored nothing."],
	"training": ["Training", "Training"], "tr_title": ["Nova Training Protocol", "Nova Training Protocol"], "tr_sub": ["Zwölf kurze Module zum Mitmachen. Wähle frei, alles ist wiederholbar.", "Twelve short hands-on modules. Pick any, repeat any."], "module_done": ["Modul abgeschlossen", "Module complete"], "modules": ["Module", "Modules"], "step": ["Aufgabe", "Task"],
	"lab": ["Anomalie-Labor", "Anomaly Lab"], "lab_sub": ["Hier zählt nichts für Spielstand, Statistik oder Rangliste.", "Nothing here counts for saves, statistics or high scores."], "lab_add": ["Anomalie", "Anomaly"], "lab_empty": ["Füge eine Anomalie hinzu und spiele eine Hand aus.", "Add an anomaly and play a hand."], "lab_pick": ["Welche Anomalie testen?", "Which anomaly to test?"], "lab_without": ["Ohne Anomalien", "Without anomalies"], "lab_with": ["Mit Anomalien", "With anomalies"], "lab_reset": ["Neu aufbauen", "Reset"], "lab_hand": ["Hand der Runde", "Hand of the round"], "lab_first": ["Erste", "First"], "lab_mid": ["Zweite", "Second"], "lab_last": ["Letzte", "Final"], "lab_destroyed": ["Zerstörte Karten", "Destroyed cards"], "lab_mat": ["Material", "Material"], "lab_none": ["Ohne", "None"], "remove": ["Entfernen", "Remove"],
	"tab_assist": ["Hilfe", "Help"],
	"assist": ["Poker-Assistent", "Poker assistant"],
	"as_off": ["Aus", "Off"],
	"as_soft": ["Dezent", "Subtle"],
	"as_full": ["Erweitert", "Extended"],
	"hint_power": ["Leuchtkraft", "Glow strength"],
	"tab_syn": ["Synergien", "Synergies"], "syn": ["Synergie-Assistent", "Synergy assistant"], "syn_power": ["Leuchtintensität", "Glow intensity"], "syn_pulse": ["Pulsieren", "Pulse"],
	"syn_static": ["Statische Markierung", "Static markers"], "syn_neg": ["Konflikte anzeigen", "Show conflicts"], "syn_move": ["Positionsvorschau", "Position preview"],
	"syn_count": ["Anzahl im Umschlagplatz", "Count in the trading post"], "syn_fuse": ["Mögliche Fusionen", "Possible fusions"],
	"syn_tap": ["Tippe eine leuchtende Karte an, um den Grund zu sehen.", "Tap a glowing card to see why."], "syn_aims": ["Gültige Ziele: %d. Eckige Klammern markieren sie.", "Valid targets: %d, marked with brackets."],
	"syn_noaim": ["Keine Karte auf deiner Hand würde sich dadurch ändern.", "No card in your hand would change."], "syn_react": ["Spricht an", "Triggers"], "syn_same": ["Keine Verbindung ändert sich", "No connection changes"],
	"syn_deck": ["Tippe eine Anomalie an, um ihre Karten zu sehen.", "Tap an anomaly to see its cards."], "syn_fuse_eff": ["Neue Wechselwirkungen: %s. Verlorene: %s.", "New interactions: %s. Lost: %s."], "syn_part": ["Davon profitiert: %s", "Benefits: %s"], "syn_none": ["keine", "none"],
	"syn_codex": ["%s wirkt mit %d Karten in diesem Reiter zusammen. Tippe eine leuchtende Karte an.", "%s interacts with %d cards in this tab. Tap a glowing card."], "syn_off": ["Auswahl aufheben", "Clear selection"],
	"resonance": ["Resonanz", "Resonance"], "syn_links": ["Wechselwirkungen", "Interactions"], "syn_who": ["Welche Karten passen zu", "Which cards match"],
	"hint_pulse": ["Pulsieren", "Pulsing"],
	"hint_mark": ["Feste Markierung", "Static marker"],
	"hint_color": ["Markierungsfarbe", "Marker colour"],
	"hint_symbol": ["Zusätzliches Symbol", "Extra symbol"],
	"reduced": ["Reduzierte Animationen", "Reduced motion"],
	"big_help": ["Größere Hilfetexte", "Larger help text"],
	"violet": ["Violett", "Violet"],
	"cyan": ["Cyan", "Cyan"],
	"green": ["Grün", "Green"],
	"white": ["Weiß", "White"],
	"as_tip": ["Assistent", "Assistant"],
	"as_none": ["Mit dieser Auswahl entsteht keine Kombination.", "No hand type can be made with this selection."],
	"as_zero": ["Diese Hand bringt nach den aktuellen Regeln keine Punkte.", "Under the current rules this hand scores nothing."],
	"as_random": ["Zufällige oder verdeckte Effekte können den Wert noch erhöhen.", "Random or hidden effects may still raise this."],
	"as_apply": ["Karten auswählen", "Select cards"],
	"as_ask": ["Neu: der Poker-Assistent", "New: the poker assistant"],
	"as_ask_d": ["Er zeigt dir, welche Kombinationen in deiner Hand stecken, und lässt passende Karten sanft leuchten. Er spielt nie für dich und sperrt keine Freischaltungen. Du kannst ihn jederzeit unter Einstellungen > Hilfe ändern.", "It shows which hands are hiding in your cards and lets matching cards glow softly. It never plays for you and blocks no unlocks. You can change it any time under Settings > Help."],
	"learn": ["Training", "Training"],
	"learn_d": ["Zwölf kurze Module zum Mitmachen. Du kannst jedes überspringen und später wiederholen.", "Twelve short hands-on modules. Skip any of them and come back later."],
	"show_me": ["Zeig es mir", "Show me"],
	"right": ["Richtig", "Correct"],
	"learn_done": ["Alle Module geschafft. Viel Glück da draußen.", "All modules done. Good luck out there."],
	"check": ["Prüfen", "Check"],
	"route_std": ["Standard", "Standard"],
	"route_risk": ["Risiko", "Risk"],
	"route_eco": ["Ökonomie", "Economy"],
	"route_unknown": ["Unbekannt", "Unknown"],
	"route_std_d": ["Bekannte Regeln, reguläre Belohnung.", "Known rules, regular reward."],
	"route_risk_d": ["Ziel <c>+80 %</>, <c>1 Abwurf weniger</>. Belohnung <l>+4</> und <c>1 Verbrauchskarte</>.", "Target <c>+80%</>, <c>1 fewer discard</>. Reward <l>+4</> and <c>1 consumable</>."],
	"route_eco_d": ["Ziel <c>+30 %</>, Belohnung <l>-3</>. Nächster Shop <c>15 % billiger</> mit <c>1 Anomalie mehr</>.", "Target <c>+30%</>, reward <l>-3</>. Next shop <c>15% cheaper</> with <c>1 extra anomaly</>."],
	"route_unknown_d": ["Ziel <c>+30 %</>. Danach ein Ereignis, Risiko: <c>%s</>.", "Target <c>+30%</>. Then an event, risk: <c>%s</>."],
	"risk0": ["gering", "low"],
	"risk1": ["mittel", "medium"],
	"risk2": ["hoch", "high"],
	"risk": ["Risiko", "Risk"],
	"sb_go": ["Verborgenes Signal: %s", "Hidden signal: %s"],
	"sb_back": ["Doch der reguläre Boss", "Back to the regular boss"],
	"sb_ask": ["Optionaler Geheimboss, einmal je Durchlauf. Belohnung +8 Lumen.", "Optional secret boss, once per run. Reward +8 lumen."],
	"sb_won": ["Geheimer Boss besiegt", "Secret boss defeated"],
	"rew_secret": ["Geheimer Boss", "Secret boss"],
	"rew_route": ["Gewählter Weg", "Chosen route"],
	"news_debt": ["System Debt", "System Debt"],
	"gift": ["Fundstück", "Find"],
	"workshop": ["Werkstatt", "Workshop"],
	"ws_left": ["Arbeiten frei: %d", "Jobs left: %d"],
	"ws_fuse": ["Fusion", "Fusion"],
	"ws_boost": ["Anomalien", "Anomalies"],
	"ws_cards": ["Karten", "Cards"],
	"ws_parts": ["Seltene Teile", "Rare parts"],
	"ws_fused": ["In diesem Besuch wurde bereits fusioniert.", "You already fused during this visit."],
	"ws_nofuse": ["Du besitzt gerade kein passendes Paar. Rezepte findest du im Kodex unter Fusionen: Beide Zutaten müssen gleichzeitig in deinen Slots liegen.", "You own no matching pair right now. Recipes are in the codex under Fusions: both parts must be in your slots at the same time."],
	"ws_keep": ["Übernommenes Wachstum", "Growth carried over"],
	"ws_reso": ["Resonanzen: %d vorher, %d danach.", "Resonances: %d before, %d after."],
	"drawback": ["Nachteil", "Drawback"],
	"ws_dofuse": ["Fusionieren", "Fuse"],
	"ws_ask": ["%s und %s endgültig zu %s verschmelzen?", "Fuse %s and %s into %s for good?"],
	"ws_made": ["Entstanden", "Created"],
	"ws_boost_d": ["Bringt eine Anomalie ein Drittel näher an ihre Entwicklung oder lässt eine wachsende um zwei Schritte wachsen.", "Moves an anomaly a third closer to its evolution, or grows a growing one by two steps."],
	"ws_doboost": ["Verbessern", "Improve"],
	"ws_noboost": ["Hier gibt es nichts zu verbessern.", "Nothing to improve here."],
	"ws_cards_d": ["<c>Umbauen</> (%d) tauscht jede Modifikation gegen eine zufällige andere derselben Art. <c>Bereinigen</> (%d) entfernt Verbrennung und Risse, sonst alle Modifikationen.", "<c>Rebuild</> (%d) swaps every modification for a random other of its kind. <c>Clean</> (%d) removes burns and cracks, otherwise all modifications."],
	"ws_remod": ["Umbauen", "Rebuild"],
	"ws_cleanse": ["Bereinigen", "Clean"],
	"ws_parts_d": ["Baue eine seltene Modifikation gezielt in eine Karte ein.", "Install a rare modification in a card of your choice."],
	"ws_pickpart": ["Einbauen", "Install"],
	"ws_where": ["WELCHE KARTE?", "WHICH CARD?"],
	"evolution": ["Entwicklung", "Evolution"],
	"evolved_to": ["Weiterentwickelt", "Evolved"],
	"cat_fused": ["Fusion", "Fusion"],
	"cat_evolved": ["Entwickelt", "Evolved"],
	"cat_cursed": ["Verflucht", "Cursed"],
	"cat_legend": ["Infinite Collection", "Infinite Collection"],
	"legends": ["Legendäre", "Legendaries"], "systems": ["Endlosmodus", "Endless mode"],
	"report": ["Bericht", "Report"], "phase": ["Phase", "Phase"], "directive": ["Direktive", "Directive"], "directive_ok": ["Direktive erfüllt", "Directive complete"],
	"rew_system": ["Übrige Abwürfe", "Discards left"], "bound": ["Gebunden", "Bound"], "err_bound": ["Verfluchte Anomalien sind an dieses Deck gebunden", "Cursed anomalies are bound to this deck"],
	"err_sealed": ["Dieses Deck nimmt keine neuen Karten auf", "This deck accepts no new cards"], "discharged": ["Entladen", "Discharged"], "capped": ["Höchstens %d %%", "%d%% at most"],
	"sig_phase": ["INFINITE PHASE REACHED", "INFINITE PHASE REACHED"], "sig_legend": ["LEGENDARY SIGNAL DETECTED", "LEGENDARY SIGNAL DETECTED"], "sig_record": ["NEW PERSONAL RECORD", "NEW PERSONAL RECORD"],
	"legal": ["Lizenzen und Datenschutz", "Licenses and privacy"],
	"privacy": ["Datenschutz\n\nDas Spiel sammelt keine Daten, enthält keine Werbung und braucht kein Internet. Spielstand und Statistik liegen nur auf deinem Gerät. Ist die Android-Sicherung eingeschaltet, kann dein Gerät sie zusätzlich in deinem Google-Konto sichern. Einzige Berechtigung: Vibration.", "Privacy\n\nThe game collects no data, contains no ads and needs no internet. Your progress is stored on your device only. If Android backup is on, your device may also save it to your Google account. Only permission: vibration."],
	"legal_own": ["Spiel, Grafik, Musik und Klang: eigene Werke für NOVA – Wild Deck.", "Game, art, music and sound: original works for NOVA – Wild Deck."],
	"sig_limit": ["SYSTEM LIMIT EXCEEDED", "SYSTEM LIMIT EXCEEDED"], "sig_reso": ["RESONANCE ESTABLISHED", "RESONANCE ESTABLISHED"],
	"choose_system": ["Wähle die Systemanomalie dieses Sektors", "Choose this sector's system anomaly"], "active_system": ["Aktiv in diesem Sektor", "Active this sector"], "counter": ["Gegenmittel", "Counter"],
	"dissolves": ["Löst sich in 3 Lumen auf", "Dissolves into 3 lumen"], "becomes": ["Wird nach deiner nächsten Aktion zu %s %s", "Becomes %s %s after your next action"],
	"rp_top": ["Stärkste Anomalien", "Strongest anomalies"], "rp_none": ["Noch keine Wertung gemessen.", "Nothing measured yet."], "rp_line": ["hat den Zwischenstand im Schnitt <x>×%s</> verstärkt. Hände: %d", "raised the running score by <x>×%s</> on average. Hands: %d"],
	"rp_how": ["Gemessen in der tatsächlichen Reihenfolge jeder Hand. Was eine Karte bei anderen auslöst, ist nicht enthalten.", "Measured in the actual order of each hand. What a card enables in others is not included."],
	"rp_mix": ["Wechselwirkungen, nicht einzeln zurechenbar", "Interactions, not attributable to one card"], "rp_again": ["Karten %d-mal erneut ausgelöst", "Cards triggered again %d times"],
	"rp_type": ["Ertragreichste Kombination", "Best-scoring hand type"], "rp_hands": ["Gespielte Hände", "Hands played"],
	"syn_title": ["SECRET RESONANCE DETECTED", "SECRET RESONANCE DETECTED"],
	"fusions": ["Fusionen", "Fusions"],
	"evolved": ["Entwicklungen", "Evolutions"],
	"cursed": ["Verflucht", "Cursed"],
	"synergies": ["Synergien", "Synergies"],
	"events": ["Ereignisse", "Events"],
	"secrets": ["Geheime Bosse", "Secret Bosses"],
	"records": ["Rekorde", "Records"],
	"undiscovered": ["Noch nicht entdeckt", "Not discovered yet"],
	"search": ["Suchen", "Search"],
	"scores": ["Rangliste", "High scores"],
	"m_classic": ["Klassisch", "Classic"],
	"m_endless": ["Endlos", "Endless"],
	"m_seed": ["Eigener Seed", "Custom seed"],
	"sc_enter": ["Neuer Rekord: Platz %d", "New record: rank %d"],
	"sc_name": ["Deine Initialen", "Your initials"],
	"sc_save": ["Eintragen", "Enter"],
	"sc_none": ["Noch kein Eintrag.", "No entry yet."],
	"sc_points": ["Punkte", "Points"],
	"sc_help": ["Hilfe", "Help"],
	"err_no_grave": ["Keine zerstörten Karten", "No destroyed cards"],
	"err_no_evolve": ["Keine Anomalie kann sich entwickeln", "No anomaly can evolve"],
	"err_no_damage": ["Keine beschädigte Karte", "No damaged card"],
	"err_no_mod": ["Diese Karte hat keine Modifikation", "This card has no modification"],
	"err_no_anomaly2": ["", ""],
	"ev_got": ["Erhalten", "Received"],
	"ev_lost": ["Verloren", "Lost"],
	"ev_card": ["Verändert", "Changed"],
	"ev_full": ["Kein Platz, geht verloren", "No room, lost"],
	"ev_nothing": ["Es bleibt still.", "All stays quiet."],
	"ev_unlock": ["Dauerhaft freigeschaltet", "Permanently unlocked"],
	"ev_global": ["Dauerhafter Faktor", "Permanent factor"],
	"ev_todo": ["Fortschritt", "Progress"],
	"req": ["Voraussetzung", "Needs"],
	"special_rule": ["Sonderregel", "Special rule"],
	"lexicon": ["Poker-Nachschlagewerk", "Poker reference"],
	"recipe": ["Rezept", "Recipe"],
	"hand_lost": ["-1 Hand", "-1 Hand"],
	"master": ["Gesamtlautstärke", "Master volume"], "ambient": ["Umgebung", "Ambience"], "dynamic": ["Dynamische Musik", "Dynamic music"], "shuffle_opt": ["Zufällige Musikauswahl", "Random music"], "repeat_opt": ["Musikstück wiederholen", "Repeat track"], "audio_filter": ["Retro-Audiofilter", "Retro audio filter"], "show_title": ["Musiktitel anzeigen", "Show track title"], "menu_track": ["Musik im Hauptmenü", "Main menu music"],
	"rew_upkeep": ["Unterhalt für Anomalien", "Anomaly upkeep"], "news_futures": ["Termingeschäft", "Futures"], "news_loan": ["Kreditrückzahlung", "Loan repayment"], "seized": ["Gepfändet", "Seized"], "box_empty": ["Die Black Box ist leer", "The black box is empty"], "box_got": ["In der Black Box", "Inside the black box"], "contract_ok": ["Vertrag läuft", "Contract active"], "rewound": ["Zurückgespult", "Rewound"], "reset": ["Zurückgesetzt", "Reset"], "hidden": ["Verdeckte Karten", "Hidden cards"], "ghosts": ["Hier spuken", "Haunting"], "none_yet": ["noch niemand", "nobody yet"],
	"disabled": ["Ausgefallen", "Disabled"], "debuffed": ["Zählt gegen diesen Boss nicht", "Does not score against this boss"], "rule_off": ["Regel aufgehoben", "Rule cancelled"], "reward": ["Belohnung", "Reward"], "secret": ["Noch nicht gespielt", "Not played yet"], "copy_ok": ["Kopiert Nachbarn", "Copying neighbour"], "copy_no": ["Nichts zu kopieren", "Nothing to copy"], "drawn": ["%d von %d im Nachziehstapel", "%d of %d left to draw"], "need_card": ["Diese Karte", "This card"], "slots_full": ["Alle Slots belegt. Verkaufe zuerst eine Anomalie.", "All slots are full. Sell an anomaly first."],
}

const HELP := ["""[b]Ziel.[/b] Erreiche in jeder Herausforderung die Zielpunktzahl, bevor dir die Hände ausgehen. Acht Sektoren mit je drei Herausforderungen ergeben einen Durchlauf, die dritte ist immer ein Boss.

[b]Eine Hand.[/b] Tippe bis zu fünf Karten an und spiele sie aus. Deine Pokerkombination liefert <p>Punkte</> und <m>Multiplikator</>, jede gewertete Karte legt Punkte dazu. Ergebnis: <p>Punkte</> × <m>Multiplikator</>.

[b]Abwerfen[/b] tauscht markierte Karten gegen neue und kostet keine Hand.

[b]Reihenfolge zählt.[/b] Karten und Anomalien werden von links nach rechts gewertet. Verschiebe beide mit dem Finger. Ein <x>×</>-Effekt lohnt sich meist weit rechts.

[b]Resonanz.[/b] Manche Anomalien reagieren mit ihrem direkten Nachbarn. Dann leuchtet die Verbindung zwischen ihnen und wirkt zusätzlich.

[b]Lumen.[/b] Für je 5 gesparte Lumen gibt es nach der Runde 1 Lumen extra, höchstens 4. Aus Wertungen gibt es höchstens 10 Lumen je Runde. Preise steigen von Sektor zu Sektor, Auswürfeln wird jedes Mal teurer. Riskante Geschäfte können sich lohnen oder dich ruinieren.

[b]Details.[/b] Halte eine Karte gedrückt oder tippe eine Anomalie an, um alles über sie zu lesen.""", """[b]Goal.[/b] Reach the target score in each challenge before you run out of hands. Eight sectors with three challenges each make a run, and the third is always a boss.

[b]A hand.[/b] Tap up to five cards and play them. Your poker hand gives <p>points</> and <m>multiplier</>, and each scored card adds points. Result: <p>points</> × <m>multiplier</>.

[b]Discarding[/b] swaps marked cards for new ones and does not cost a hand.

[b]Order matters.[/b] Cards and anomalies score from left to right. Move both with your finger. <x>×</> effects usually belong on the far right.

[b]Resonance.[/b] Some anomalies react with their direct neighbour. The link between them lights up and adds an effect.

[b]Lumen.[/b] Every 5 lumen you save earn 1 extra lumen after the round, up to 4. Scoring earns at most 10 lumen per round. Prices climb from sector to sector and each reroll costs more. Risky deals can pay off or ruin you.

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


## Farbmarken der Texte. Cyan = Punkte, Orange = additiver, Violett = multiplikativer Multiplikator, Gold = Lumen,
## Grün = Vorteil, Rot = Nachteil, Grau = abgeschaltet.
const COLORS := {"p": "2fe6ff", "m": "ff9a3c", "x": "c77dff", "l": "ffd84d", "c": "ffffff", "g": "5cf5c0", "b": "ff5a6e", "o": "8f86a8"}


static func rich(s: String) -> String:
	for k in COLORS: s = s.replace("<%s>" % k, "[color=#%s]" % COLORS[k])
	return s.replace("</>", "[/color]")


## Ergänzt vor farbigen Werten das passende Symbol, damit Farbe nie die einzige Information ist.
static func icons(s: String, px := 17) -> String:
	var art := {"p": "sy_p", "m": "sy_m", "x": "sy_x", "l": "lumen"}
	for k in art:
		var c := "[color=#%s]" % COLORS[k]
		s = s.replace(c, "[img=%dx%d]res://assets/art/%s.png[/img] %s" % [px, px, art[k], c])
	return s


static func sym(name: String, px := 17) -> String:
	return "[img=%dx%d]res://assets/art/sy_%s.png[/img] " % [px, px, name]


static func suit(i: int) -> String:
	return [["Pik", "Herz", "Karo", "Kreuz"], ["Spades", "Hearts", "Diamonds", "Clubs"]][0 if de() else 1][i]


static func rank(r: int) -> String:
	var f := {11: "B" if de() else "J", 12: "D" if de() else "Q", 13: "K", 14: "A"}
	return f.get(r, str(r))


## Hauptbeschreibung. Alle Zahlen kommen aus den Regeldaten, der Text enthält nur Platzhalter.
static func desc(d: Dictionary, luck := 0) -> String:
	return rich(fill(d["de" if de() else "en"][1], d, luck))


## Nachteil oder leer
static func bad(d: Dictionary, luck := 0) -> String:
	return rich(fill(pick(d.bad), d, luck)) if d.get("bad") is Array else ""


## Haupttext mit angehängtem Nachteil, für Listen
static func full(d: Dictionary, luck := 0) -> String:
	return desc(d, luck) + ("\n%s[color=#%s]%s:[/color] %s" % [sym("bad", 14), COLORS.b, t("drawback"), bad(d, luck)] if d.get("bad") is Array else "")


## Kurzer Rat; entwickelte Formen nutzen den der Grundform.
static func advice(d: Dictionary) -> String:
	if d.has("tip"): return pick(d.tip)
	return pick(Content.anomalies[d.base].tip) if d.has("base") and Content.anomalies[d.base].has("tip") else ""


static func fill(s: String, d: Dictionary, luck := 0) -> String:
	if not "{" in s: return s
	var fx: Array = d.get("fx", [])
	for i in fx.size():
		var v = fx[i].v
		if v is Array:
			s = s.replace("{%db}" % i, num(v[0])).replace("{%dp}" % i, num(v[1])).replace("{%da}" % i, num(absf(v[1]))).replace("{%d}" % i, num(v[1]))
			if v.size() > 3: s = s.replace("{%dc}" % i, num(v[3]))
		else:
			s = s.replace("{%d}" % i, num(v)).replace("{%d%%}" % i, "%d %%" % roundi(float(v) * 100) if de() else "%d%%" % roundi(float(v) * 100))
		for q in fx[i].get("if", []):
			if q[0] == "chance": s = s.replace("{c%d}" % i, "%d:%d" % [mini(q[2], q[1] << luck), q[2]])
			elif q[-1] is int: s = s.replace("{i%d}" % i, str(q[-1]))
	var p: Dictionary = d.get("passive", {})
	s = s.replace("{hd}", str(p.get("discards", 0))).replace("{hh}", str(p.get("hands", 0))).replace("{hs}", str(p.get("hand_size", 0))).replace("{hsa}", str(absi(p.get("hand_size", 0))))
	s = s.replace("{interest}", str(p.get("interest_cap", 0))).replace("{boss_target}", str(p.get("boss_target", 0))).replace("{price}", str(p.get("price", 0))).replace("{upkeep}", str(d.get("own_upkeep", 0)))
	for k in d.get("debt", {}): s = s.replace("{debt_%s}" % k, str(d.debt[k]))
	if d.has("curse_x"): s = s.replace("{curse}", num(d.curse_x))
	if d.has("glitch_points"): s = s.replace("{gp}", str(d.glitch_points))
	for k in ["pay", "due", "money"]:
		if d.has(k): s = s.replace("{%s}" % k, str(d[k]))
	if d.get("mods", {}).has("interest_cap"):
		s = s.replace("{icap}", str(int(Content.balance.interest_cap) + int(d.mods.interest_cap))).replace("{ibase}", str(Content.balance.interest_cap))
	match d.get("op", ""):
		"level":
			var h: Dictionary = Content.hand[d.v]
			s = s.replace("{hand}", n(h)).replace("{up_p}", num(h.up[0])).replace("{up_m}", num(h.up[1]))
		"material", "seal": s = s.replace("{effect}", Content.mods[d.op][d.v]["de" if de() else "en"][1])
	if d.has("v") and not d.v is String: s = s.replace("{v}", num(d.v))
	return s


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
		if v is Array and v.size() == 3 and not v[0] is Array: v = v[0]
		if (v is int or v is float) and v == 0: continue
		var s: String = Content.rules[k]["de" if de_ else "en"]
		if k in ["rotate", "depth"]:
			var live: bool = run != null and run.phase == "round" and run.bosses.get("id", "") == b.id
			var at: int = 0 if not live else (run.turn % v.size() if k == "rotate" else run.depth())
			for i in 2:
				if k == "depth" and at + i >= v.size(): break
				var q: Array = v[(at + i) % v.size()]
				s += " [color=#ffd84d]%s:[/color] %s" % [["Jetzt", "Danach"][i] if de_ else ["Now", "Next"][i], Content.rules[q[0]]["de" if de_ else "en"].replace("{p}", str(roundi(float(q[1]) * 100.0))).replace("{v}", num(float(q[1])))]
			out.append(s)
			continue
		if v is Array: s = s.replace("{a}", num(v[0])).replace("{b}", num(v[1]))
		else:
			s = s.replace("{p}", num(snappedf(float(v) * 100.0, 0.1))).replace("{v}", num(v) if not k in ["hands", "discards", "hand_size"] else ("+" if v > 0 else "") + num(v))
		if run and run.bosses.get("id", "") == b.id:
			var i := run.anomaly_index(run.bosses.get("uid", -1))
			s = s.replace("{suit}", suit(run.bosses.suit)).replace("{hand}", n(Content.hand[run.bosses.hand])) \
				.replace("{anomaly}", n(Content.anomalies[run.anomalies[i].id]) if i >= 0 else ("Eine zufällige Anomalie" if de_ else "A random anomaly")).replace("{group}", group(run.bosses.get("group", "")))
		else:
			s = s.replace("der Farbe <c>{suit}</>", "<c>einer Farbe</>").replace("card of <c>{suit}</>", "card of <c>one suit</>")
			s = s.replace("{suit}", "eine Farbe" if de_ else "one suit").replace("{hand}", "Deine häufigste Kombination" if de_ else "Your most played hand") \
				.replace("{anomaly}", "Eine zufällige Anomalie" if de_ else "A random anomaly").replace("{group}", "eine Kartengruppe" if de_ else "one group of cards")
		out.append(s.left(1).to_upper() + s.substr(1))
	return rich(" ".join(out))


static func group(g: String) -> String:
	var d := {"even": ["gerade Zahlenkarten", "even number cards"], "odd": ["ungerade Zahlenkarten", "odd number cards"], "low": ["Karten von 2 bis 5", "cards from 2 to 5"], "high": ["10, Bildkarten und Asse", "tens, faces and aces"]}
	return d[g][0 if de() else 1] if d.has(g) else ""


## Text aus einem Paar [deutsch, englisch].
static func pick(a: Array) -> String:
	return a[0 if de() else 1]


static func classes(d: Dictionary) -> String:
	return " ".join(d.cls.map(func(k): return "[color=#%s]%s[/color]" % [Content.shop.classes[k].color, n(Content.shop.classes[k])]))


## Aktuelle Grundwerte einer Kombination mit Stufe und Boss-Einfluss: [Punkte, Mult]
static func base_values(run: RunState, hand: String) -> Array:
	var h: Dictionary = Content.hand[hand]
	if run and run.phase == "round": return Scoring.base_of(run, hand).map(func(x): return big(x, 2))
	var l: int = run.levels[hand] - 1 if run else 0
	return [num(h.p + l * h.up[0]), num(h.m + l * h.up[1])]


## Entwicklungsweg einer Anomalie, mit Fortschritt der übergebenen Instanz.
static func evo_line(a: Dictionary) -> String:
	var r := Evolution.rule(a.id)
	if r.is_empty(): return ""
	var pr := "  %s / %s" % [num(floorf(Evolution.progress(a))), num(r.n)] if a.has("uid") else ""
	return rich("<l>%s:</> %s%s" % [t("evolution"), pick([r.de, r.en]), pr])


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
		"legend": return ("Legendäre Anomalie " if de() else "Legendary anomaly ") + n(Content.anomalies[p[1]])
		"deck": return ("Startdeck " if de() else "Deck ") + n(Content.decks[p[1]])
		"bg": return ("Hintergrund wählbar: " if de() else "Background: ") + t("bg_" + p[1])
		"track": return ("Musikstück " if de() else "Track ") + Sound.TRACKS[p[1]].title
	var b := {"sunset": ["Sonnenuntergang", "Sunset"], "circuit": ["Platine", "Circuit"], "pixel": ["Pixelflotte", "Pixel Fleet"], "tape": ["Mixtape", "Mixtape"], "holo": ["Hologramm", "Hologram"], "failure": ["Systemfehler", "System Failure"], "grid": ["Tunnel", "Tunnel"], "signal": ["Frequenz", "Frequency"], "cursed": ["Siegel", "Sigil"], "glitch": ["Störung", "Glitch"], "zero": ["Nullsektor", "Zero Sector"], "abyss": ["Abgrund", "Abyss"]}
	return ("Kartenrückseite " if de() else "Card back ") + b[p[1]][0 if de() else 1]


## Aktueller Wert einer Anomalie mit Zählern, etwa "+18 Multiplikator".
static func current(run: RunState, a: Dictionary) -> String:
	var out := []
	for fx in Content.anomalies[a.id].fx:
		if fx.get("if", []).any(func(c): return (c[0] == "stack_min" and a.n < c[1]) or (c[0] == "stack_max" and a.n > c[1])): continue
		if fx.v is Array and fx.v.size() > 2 and not fx.v[2] in ["scored_before", "fib_pairs", "rank"]:
			var v := num(Scoring.value(run, fx.v, a))
			match fx["do"]:
				"points": out.append("<p>+%s %s</>" % [v, "Punkte" if de() else "points"])
				"mult": out.append("<m>+%s %s</>" % [v, mult()])
				"xmult": out.append("<x>×%s %s</>" % [v, mult()])
	return "" if out.is_empty() else rich("%s: %s" % [t("current"), ", ".join(out)])


static func mult() -> String:
	return "Multiplikator" if de() else "multiplier"
