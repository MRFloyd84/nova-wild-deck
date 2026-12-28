class_name Ui
extends RefCounted
## Farben, Schriften und Bausteine der Oberfläche.

const BG := Color("071014")
const PANEL := Color("0d1d24")
const PANEL2 := Color("142b34")
const LINE := Color("34616e")
const TEXT := Color("d5dcd6")
const DIM := Color("8fa9ac")
const BONE := Color("efe6cf")
const CYAN := Color("6cc3ff")
const CORAL := Color("ff6f61")
const AMBER := Color("ffb454")
const MINT := Color("63d2a4")

## Eigene, gut unterscheidbare Ziffern; Buchstaben kommen aus der Pixelschrift dahinter.
static var pixel: Font = _digits()
static var text: Font = preload("res://assets/fonts/text.ttf")
static var bold: Font = preload("res://assets/fonts/bold.ttf")
static var _tex := {}


static var ranks: Font = preload("res://assets/fonts/ranks.ttf")


static func _digits() -> Font:
	var f: FontFile = load("res://assets/fonts/digits.ttf")
	f.fallbacks = [load("res://assets/fonts/pixel.ttf")]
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


static func paint(b: Button, col: Color) -> void:
	var dark := col.lerp(BG, 0.78)
	b.add_theme_stylebox_override("normal", box(dark, col, 2, 10, 8))
	b.add_theme_stylebox_override("hover", box(dark, col, 2, 10, 8))
	b.add_theme_stylebox_override("pressed", box(col, col, 2, 10, 8))
	b.add_theme_stylebox_override("disabled", box(Color("0c171c"), Color("2a3f46"), 2, 10, 8))
	b.add_theme_color_override("font_color", col.lerp(Color.WHITE, 0.35))
	b.add_theme_color_override("font_hover_color", col.lerp(Color.WHITE, 0.35))
	b.add_theme_color_override("font_pressed_color", BG)
	b.add_theme_color_override("font_disabled_color", Color("5b7278"))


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
	h.add_child(label(str(n), size, AMBER, pixel))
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
