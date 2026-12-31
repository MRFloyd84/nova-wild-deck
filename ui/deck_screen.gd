class_name DeckScreen
extends Control

var main: Main
var pick := "standard"
var views := []
var info: RichTextLabel
var name_l: Label
var seed_edit: LineEdit
var panel: Control
var diff := "arcade"
var diff_row: HBoxContainer
var diff_info: RichTextLabel
var start_b: Button


func _ready() -> void:
	diff = Meta.settings.difficulty if Content.difficulties.has(Meta.settings.difficulty) else "arcade"
	var v := Ui.vbox(8)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(v)
	v.add_child(Screens.header(main, T.t("choose_deck")))
	var row := Control.new()
	row.name = "Row"
	row.custom_minimum_size.y = 208
	v.add_child(row)
	for id in Content.decks:
		var i := ItemView.make("deck", id)
		i.tapped.connect(func(x):
			pick = x.id
			Sound.play("select")
			_update())
		if not Unlocks.has_deck(id): i.modulate = Color(0.32, 0.26, 0.42)
		row.add_child(i)
		views.append(i)
	diff_row = Ui.hbox(6)
	v.add_child(diff_row)
	panel = Ui.panel()
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(panel)
	var h := Ui.hbox(30)
	panel.add_child(h)
	var left := Ui.vbox(8)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(left)
	name_l = Ui.label("", 26, Ui.AMBER, Ui.pixel)
	left.add_child(name_l)
	info = Ui.rich("", 20)
	left.add_child(info)
	diff_info = Ui.rich("", 19)
	left.add_child(diff_info)
	if main.run and not main.run.phase in ["won", "lost"]:
		left.add_child(Ui.label(T.t("overwrite"), 18, Ui.CORAL))
	var right := Ui.vbox(10)
	h.add_child(right)
	right.add_child(Ui.label(T.t("seed"), 18, Ui.DIM))
	seed_edit = LineEdit.new()
	seed_edit.max_length = 12
	seed_edit.custom_minimum_size = Vector2(300, 52)
	seed_edit.add_theme_font_override("font", Ui.pixel)
	seed_edit.add_theme_font_size_override("font_size", 28)
	seed_edit.add_theme_color_override("font_color", Ui.BONE)
	for s in ["normal", "focus"]:
		seed_edit.add_theme_stylebox_override(s, Ui.box(Ui.BG, Ui.LINE if s == "normal" else Ui.AMBER, 2, 8, 10))
	right.add_child(seed_edit)
	var b := Ui.button(T.t("start"), Ui.AMBER, 30, Vector2(300, 72))
	start_b = b
	b.pressed.connect(func():
		Meta.settings.difficulty = diff
		main.new_run(pick, seed_edit.text, diff))
	right.add_child(b)
	_update()
	layout.call_deferred()


func _update() -> void:
	var d: Dictionary = Content.decks[pick]
	name_l.text = T.n(d)
	info.text = T.icons(T.full(d))
	var open := Unlocks.has_deck(pick)
	start_b.disabled = not open
	if not open:
		var c := Unlocks.challenge_for("deck:" + pick)
		info.text += "\n[color=#ff6aa8]%s:[/color] %s" % [T.t("locked"), T.desc(c)]
	for c in diff_row.get_children(): c.queue_free()
	for id in Content.difficulties:
		var q: Dictionary = Content.difficulties[id]
		var won: bool = Meta.stats.diff_wins.get(id, 0) > 0
		var b := Ui.button(T.n(q) + (" *" if won else ""), Color(q.color) if id == diff else Color(q.color).lerp(Ui.BG, 0.45), 15, Vector2(60, 52))
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.pressed.connect(func():
			diff = id
			_update())
		diff_row.add_child(b)
	diff_info.text = "[color=#%s][b]%s[/b][/color]  %s\n%s" % [Content.difficulties[diff].color, T.n(Content.difficulties[diff]), T.desc(Content.difficulties[diff]), T.diff_rules(Content.difficulties[diff])]
	for i in views:
		i.picked = i.id == pick
		i.float_amp = 3.0 if i.picked else 0.0
		i.home_scale = 1.0 if i.picked else 0.84
		i.queue_redraw()


func layout() -> void:
	var n := views.size()
	var gap := minf(140, (size.x - 124) / (n - 1))
	for i in n:
		views[i].home = Vector2((size.x - gap * (n - 1)) / 2 + i * gap - 60, 18)
		views[i].z_index = 2 if views[i].picked else 0
