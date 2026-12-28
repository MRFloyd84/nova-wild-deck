class_name Touch
extends Control
## Basis für antippbare und verschiebbare Karten: tippen, lange drücken, ziehen.
## Bewegt sich gedämpft zur Zielposition; dadurch kann jede Animation jederzeit unterbrochen werden.

signal tapped(view)
signal held(view)
signal drag_begin(view)
signal drag_move(view, pos: Vector2)
signal drag_end(view)

var home := Vector2.ZERO
var home_rot := 0.0
var home_scale := 1.0
var delay := 0.0
var speed := 13.0
var float_amp := 0.0
var draggable := false
var pressing := false
var dragging := false
var kick := 0.0
var _down_at := Vector2.ZERO
var _grab := Vector2.ZERO
var _time := 0.0
var _hold_done := false
var _t := randf() * 10.0


func _process(dt: float) -> void:
	_t += dt
	if pressing and not dragging and not _hold_done:
		_time += dt
		if _time > 0.42:
			_hold_done = true
			Sound.buzz(12)
			held.emit(self)
	if delay > 0.0:
		delay -= dt * Meta.settings.speed if Meta.settings.speed > 0 else 9.0
		return
	kick = move_toward(kick, 0.0, dt * 4.0)
	if dragging:
		rotation = lerpf(rotation, 0.0, 1.0 - exp(-dt * 12.0))
		return
	var k := 1.0 - exp(-dt * speed)
	var goal := home + Vector2(0, sin(_t * 2.4) * float_amp)
	position = position.lerp(goal, k)
	rotation = lerpf(rotation, home_rot + sin(kick * 18.0) * kick * 0.12, k)
	var s := home_scale * (1.0 + kick * 0.16)
	scale = scale.lerp(Vector2(s, s), 1.0 - exp(-dt * 18.0))


func snap() -> void:
	position = home
	rotation = home_rot
	scale = Vector2(home_scale, home_scale)


func punch(v := 1.0) -> void:
	kick = maxf(kick, v)


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			pressing = true
			_hold_done = false
			_time = 0.0
			_down_at = e.global_position
			_grab = position - get_parent().get_global_transform().affine_inverse() * e.global_position
		elif pressing:
			pressing = false
			if dragging:
				dragging = false
				z_index = 0
				drag_end.emit(self)
			elif not _hold_done:
				tapped.emit(self)
		accept_event()
	elif e is InputEventMouseMotion and pressing:
		if not dragging and draggable and e.global_position.distance_to(_down_at) > 16.0:
			dragging = true
			z_index = 50
			drag_begin.emit(self)
		if dragging:
			position = get_parent().get_global_transform().affine_inverse() * e.global_position + _grab
			drag_move.emit(self, position)
		accept_event()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		if dragging:
			dragging = false
			z_index = 0
			drag_end.emit(self)
		pressing = false
