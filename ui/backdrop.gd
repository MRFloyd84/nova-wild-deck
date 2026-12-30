class_name Backdrop
extends Control
## Animierter Hintergrund. Wird klein gerechnet (Retro-Pixel, wenig GPU-Last) und unabhängig
## von der Bildrate der Oberfläche mit 24 Bildern pro Sekunde aktualisiert.

const SCENES := ["highway", "city", "void", "room", "cosmic"]

var vp: SubViewport
var rect: ColorRect
var pic: TextureRect
var shade: ColorRect
var scene := ""
var heat := 0.0
var heat_goal := 0.0
var _t := 40.0
var _acc := 1.0
var _fade := 1.0
var _next := ""
## Abdunklung am Spieltisch: Texte stehen dort frei auf dem Bild
var dim := 1.0


func _ready() -> void:
	# Schon im Baum: Abstände mitsetzen, sonst bliebe die Größe 0
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	vp = SubViewport.new()
	vp.disable_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(vp)
	rect = ColorRect.new()
	vp.add_child(rect)
	pic = TextureRect.new()
	pic.texture = vp.get_texture()
	pic.stretch_mode = TextureRect.STRETCH_SCALE
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pic.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(pic)
	pic.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	resized.connect(_fit)
	_fit()


func _fit() -> void:
	var px := 4.0 if Meta.settings.quality <= 0 else 3.0
	var s := Vector2i(maxi(64, ceili(size.x / px)), maxi(64, ceili(size.y / px)))
	vp.size = s
	rect.size = s
	if rect.material:
		rect.material.set_shader_parameter("res", Vector2(s))
	_acc = 9.0


## Wechselt weich zur gewünschten Szene.
func show_scene(name: String) -> void:
	var pick: String = Meta.settings.bg_pick
	if pick in SCENES and Unlocks.has_bg(pick):
		name = pick
	if name == scene or name == _next:
		return
	_next = name


func _set_scene(name: String) -> void:
	scene = name
	var m := ShaderMaterial.new()
	m.shader = load("res://assets/shaders/bg_%s.gdshader" % name)
	rect.material = m
	_fit()


func _process(dt: float) -> void:
	if _next != "":
		_fade = move_toward(_fade, 0.0, dt * 4.0)
		if _fade <= 0.0 or scene == "":
			_set_scene(_next)
			_next = ""
	else:
		_fade = move_toward(_fade, 1.0, dt * 2.5)
	var mode: int = Meta.settings.bg_anim
	pic.visible = mode > 0
	pic.modulate = Color(_fade * dim, _fade * dim, _fade * dim)
	if mode == 0 or rect.material == null:
		return
	heat = lerpf(heat, heat_goal, minf(1.0, dt * 1.5))
	var slow: bool = mode == 1 or Meta.settings.eco
	if not slow:
		_t += dt
	_acc += dt
	# Reduziert: Standbild, das nur bei Szenen- oder Stimmungswechsel neu gerechnet wird
	if _acc >= (1.0 / 24.0 if not slow else 0.6):
		if slow and _acc < 5.0 and absf(heat - heat_goal) < 0.02 and _fade >= 1.0:
			return
		_acc = 0.0
		rect.material.set_shader_parameter("t", _t)
		rect.material.set_shader_parameter("heat", heat)
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
