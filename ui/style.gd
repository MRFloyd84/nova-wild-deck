class_name Ui
extends RefCounted
## Farben, Schriften und Bausteine der Oberfläche.

const BG := Color("07040f")
const PANEL := Color("130926")
const PANEL2 := Color("1f0f3f")
const LINE := Color("5b2f9e")
const TEXT := Color("e4daf8")
const DIM := Color("a294c8")
const BONE := Color("f6ecff")
const CYAN := Color("2fe6ff")
const CORAL := Color("ff3f8e")
const AMBER := Color("ff9f43")
const MINT := Color("5cf5c0")
const RED := Color("ff3b4e")
## Feste Bedeutung in Wertung und Beschreibungen
const ORANGE := Color("ff9a3c")
const VIOLET := Color("c77dff")
const GOLD := Color("ffd84d")

## Eigene, gut unterscheidbare Ziffern; Buchstaben kommen aus Audiowide dahinter.
static var pixel: Font = _digits()
static var text: Font = preload("res://assets/fonts/text.ttf")
static var bold: Font = preload("res://assets/fonts/bold.ttf")
static var _tex := {}


static var ranks: Font = preload("res://assets/fonts/ranks.ttf")


static func _digits() -> Font:
	var f: FontFile = load("res://assets/fonts/digits.ttf")
	f.fallbacks = [load("res://assets/fonts/head.ttf")]
	return f


static func tex(name: String) -> Texture2D:
	if not _tex.has(name):
		_tex[name] = load("res://assets/art/%s.png" % name)
	return _tex[name]


## Abgeschrägte Ecken: corner_detail 1 macht aus Rundungen gerade Schnitte.
static func box(fill: Color, line := Color.TRANSPARENT, w := 2, cut := 10, pad := 14) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = line
	s.set_border_width_all(w if line.a > 0 else 0)
	s.set_corner_radius_all(cut)
	s.corner_detail = 1
	s.set_content_margin_all(pad)
	s.anti_aliasing = false
	return s


static func label(t: String, size := 20, col := TEXT, font: Font = null) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", font if font else text)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func rich(t: String, size := 20, width := 0.0) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	t = t.replace(" %", "\u00a0%")
	r.fit_content = true
	r.scroll_active = false
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_theme_font_override("normal_font", text)
	r.add_theme_font_override("bold_font", bold)
	r.add_theme_font_size_override("normal_font_size", size)
	r.add_theme_font_size_override("bold_font_size", size)
	r.add_theme_color_override("default_color", TEXT)
	if width > 0:
		r.custom_minimum_size.x = width
	r.text = t
	return r


static func button(t: String, col := AMBER, size := 24, min_size := Vector2(150, 60)) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = min_size
	b.add_theme_font_override("font", bold)
	b.add_theme_font_size_override("font_size", size)
	paint(b, col)
	b.pressed.connect(func(): Sound.play("click"))
	return b


## Schräge Tasten wie auf einem Automaten von 1984.
static func paint(b: Button, col: Color) -> void:
	var dark := col.lerp(BG, 0.80)
	var mk := func(fill: Color, line: Color, glow: float) -> StyleBoxFlat:
		var s := box(fill, line, 2, 4, 8)
		s.skew = Vector2(0.10, 0.0)
		s.content_margin_left = 14
		s.content_margin_right = 14
		s.border_width_bottom = 5
		if glow > 0.0:
			s.shadow_color = Color(col, glow)
			s.shadow_size = 7
		return s
	b.add_theme_stylebox_override("normal", mk.call(dark, col, 0.16))
	b.add_theme_stylebox_override("hover", mk.call(dark, col, 0.16))
	b.add_theme_stylebox_override("pressed", mk.call(col, col, 0.45))
	b.add_theme_stylebox_override("disabled", mk.call(Color("0f081d"), Color("35214f"), 0.0))
	b.add_theme_color_override("font_color", col.lerp(Color.WHITE, 0.5))
	b.add_theme_color_override("font_hover_color", col.lerp(Color.WHITE, 0.5))
	b.add_theme_color_override("font_pressed_color", BG)
	b.add_theme_color_override("font_disabled_color", Color("6d5a92"))


static func panel(line := LINE, fill := PANEL, pad := 18) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(fill, line, 2, 14, pad))
	return p


static func vbox(sep := 10) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v


static func hbox(sep := 10) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h


static func icon(name: String, px: Vector2) -> TextureRect:
	var i := TextureRect.new()
	i.texture = tex(name)
	i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	i.custom_minimum_size = px
	i.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return i


static func lumen(n: int, size := 26) -> HBoxContainer:
	var h := hbox(6)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(icon("lumen", Vector2(size, size)))
	h.add_child(label(str(n), size, GOLD, pixel))
	return h


## Scrollbereich, der auf dem Handy per Wischen funktioniert.
static func scroll(child: Control) -> ScrollContainer:
	var s := ScrollContainer.new()
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	child.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.add_child(child)
	return s


## Dunkle Kontur für Texte, die frei auf dem Hintergrundbild stehen.
static func outline(l: Label) -> void:
	l.add_theme_color_override("font_outline_color", Color("0a0314"))
	l.add_theme_constant_override("outline_size", 8)


## Text ohne Auszeichnung, für einfache Beschriftungen
static func plain(t: String) -> String:
	return RegEx.create_from_string("\\[img[^\\]]*\\][^\\[]*\\[/img\\] ?|\\[/?[a-z]+[^\\]]*\\]").sub(t, "", true)
