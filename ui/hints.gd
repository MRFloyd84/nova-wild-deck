class_name Hints
extends Control
## Kurze Einmal-Hinweise zu neuen Mechaniken. Blockieren nichts, erscheinen nacheinander und werden gemerkt.

const TEXT := {
	"round": ["Wähle bis zu fünf Karten und spiele sie aus. Halte eine Karte gedrückt, um mehr zu erfahren.", "Select up to five cards and play them. Hold a card to learn more."],
	"analysis": ["Über „Analyse“ siehst du, woher die Punkte deiner letzten Hand kamen.", "“Analysis” shows where the points of your last hand came from."],
	"resonance": ["Resonanz aktiv: Benachbarte Anomalien reagieren miteinander. Tippe auf die Verbindung.", "Resonance active: neighbouring anomalies react. Tap the link."],
	"cursed": ["Verfluchte Anomalien haben starke Vorteile und einen Nachteil. Beides steht auf der Karte.", "Cursed anomalies have strong benefits and a drawback. Both are on the card."],
	"growth": ["Diese Anomalie wächst. Ihr aktueller Wert steht direkt auf der Karte.", "This anomaly grows. Its current value is shown on the card."],
	"evolution": ["Manche Anomalien entwickeln sich weiter. Den Fortschritt siehst du in ihrer Detailansicht.", "Some anomalies evolve. Tap them to see their progress."],
	"boss": ["Bosse haben eine Sonderregel. Lies sie, bevor du die erste Hand spielst.", "Bosses have a special rule. Read it before your first hand."],
	"last_hand": ["Das ist deine letzte Hand in dieser Runde. Reichen die Punkte nicht, endet der Durchlauf.", "This is your last hand this round. If the score falls short, the run ends."],
	"shop": ["Im Shop gibst du Lumen aus. Tippe ein Angebot an, bevor du kaufst.", "Spend lumen in the shop. Tap an offer before you buy."],
	"interest": ["Sparbonus: Für je 5 Lumen gibt es nach der Runde 1 extra.", "Interest: every 5 lumen you hold earn 1 extra after the round."],
	"workshop": ["Die Werkstatt ist offen. Hier verbesserst du Anomalien und Karten.", "The workshop is open. Improve anomalies and cards here."],
	"fusion": ["Zwei deiner Anomalien lassen sich verschmelzen. Eine Fusion verbraucht beide und erzeugt eine neue.", "Two of your anomalies can be fused. A fusion uses up both and creates a new one."],
	"consumable": ["Verbrauchskarten wirken einmal. Tippe sie an, um sie einzusetzen.", "Consumables work once. Tap one to use it."],
	"mods": ["Diese Karte ist modifiziert. Halte sie gedrückt, um ihre Wirkung zu sehen.", "This card is modified. Hold it to see what it does."],
	"invest": ["Riskante Geschäfte können sich lohnen oder Geld kosten. Lies den Nachteil.", "Risky deals can pay off or cost you. Read the drawback."],
	"route": ["Hier hast du die Wahl zwischen mehreren Wegen. Standard ändert nichts.", "You can choose between routes here. Standard changes nothing."],
	"secret_boss": ["Ein verborgenes Signal: Dieser Geheimboss ist freiwillig.", "A hidden signal: this secret boss is optional."],
	"event": ["Ein Ereignis: Wähle eine Option. „Weitergehen“ ist immer folgenlos.", "An event: pick an option. Walking on never has consequences."]}

var main: Main
var queue := []
var panel: PanelContainer
var shown := ""
var _t := 0.0


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)


## Meldet eine Mechanik. Erscheint nur beim ersten Mal und nur, wenn Hinweise an sind.
func tell(id: String) -> void:
	if not Meta.settings.hints or id in Meta.hints or id in queue or id == shown: return
	queue.append(id)


func clear() -> void:
	queue = []
	_hide()


func _process(dt: float) -> void:
	if shown != "":
		_t -= dt
		if main.screen is GameScreen and main.screen.busy:
			# Zu kurz sichtbar gewesen: später noch einmal zeigen
			if _t > 6.0:
				Meta.hints.erase(shown)
				queue.push_front(shown)
			_hide()
		elif _t <= 0.0 or not Meta.settings.hints: _hide()
		return
	if queue.is_empty() or not main.popups.is_empty(): return
	if main.screen is GameScreen and main.screen.busy: return
	_show(queue.pop_front())


func _show(id: String) -> void:
	shown = id
	_t = 9.0
	size = get_viewport_rect().size
	Meta.hints.append(id)
	Meta.save()
	panel = Ui.panel(Color("b06bff"), Color(0.07, 0.03, 0.15, 0.97), 12)
	var h := Ui.hbox(16)
	panel.add_child(h)
	var in_round: bool = main.screen is GameScreen and main.run and main.run.phase == "round"
	var w := minf(480.0 if in_round else 620.0, size.x - 260.0)
	var r := Ui.rich(T.sym("tip", 20) + T.pick(TEXT[id]), 21 if Meta.settings.big_help else 19, w)
	r.size_flags_vertical = SIZE_SHRINK_CENTER
	h.add_child(r)
	var b := Ui.button(T.t("got_it"), Color("b06bff"), 18, Vector2(130, 50))
	b.pressed.connect(_hide)
	h.add_child(b)
	add_child(panel)
	panel.reset_size()
	# In der Runde zwischen Anzeige und Hand, sonst über der leeren Kopfzeile
	panel.position = Vector2(maxf(200.0, (size.x - panel.size.x) / 2 - 60), 396) if in_round else Vector2((size.x - panel.size.x) / 2, 8)
	panel.modulate.a = 0.0
	panel.create_tween().tween_property(panel, "modulate:a", 1.0, 0.2)


func _hide() -> void:
	shown = ""
	if is_instance_valid(panel): panel.queue_free()
	panel = null
