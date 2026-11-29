extends Control
## Multi-touch controls: left joystick, right-side camera drag, jump + sprint buttons.

const JOY_R := 90.0
var fingers: Dictionary = {}
var joy_origin: Vector2 = Vector2.ZERO
var joy_pos: Vector2 = Vector2.ZERO
var joy_active := false

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _size_v() -> Vector2:
	return get_viewport_rect().size

func _jump_c() -> Vector2:
	return _size_v() - Vector2(120, 130)

func _sprint_c() -> Vector2:
	return _size_v() - Vector2(265, 80)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_press(event.index, event.position)
		else:
			_release(event.index)
	elif event is InputEventScreenDrag:
		_drag(event.index, event.position, event.relative)

func _press(i: int, p: Vector2) -> void:
	var s := _size_v()
	if p.x > s.x - 200.0 and p.y < 90.0:
		return  # HUD menu button zone
	if p.distance_to(_jump_c()) < 66.0:
		fingers[i] = "jump"
		Game.jump_req = true
	elif p.distance_to(_sprint_c()) < 54.0:
		fingers[i] = "sprint"
		Game.sprint = true
	elif p.x < s.x * 0.45:
		fingers[i] = "joy"
		joy_origin = p
		joy_pos = p
		joy_active = true
	else:
		fingers[i] = "cam"
	queue_redraw()

func _drag(i: int, p: Vector2, rel: Vector2) -> void:
	var role: String = fingers.get(i, "")
	if role == "joy":
		var d := (p - joy_origin).limit_length(JOY_R)
		joy_pos = joy_origin + d
		var sens: float = Game.settings["ctrl_sens"]
		Game.move_vec = ((d / JOY_R) * sens).limit_length(1.0)
		queue_redraw()
	elif role == "cam":
		Game.cam_delta += rel

func _release(i: int) -> void:
	var role: String = fingers.get(i, "")
	fingers.erase(i)
	if role == "joy":
		Game.move_vec = Vector2.ZERO
		joy_active = false
	elif role == "sprint":
		Game.sprint = false
	queue_redraw()

func _draw() -> void:
	var s := _size_v()
	var base := joy_origin if joy_active else Vector2(170, s.y - 140)
	var knob := joy_pos if joy_active else base
	draw_circle(base, JOY_R, Color(1, 1, 1, 0.12))
	draw_circle(knob, 38.0, Color(1, 1, 1, 0.35))
	draw_circle(_jump_c(), 56.0, Color(1, 1, 1, 0.25))
	draw_circle(_sprint_c(), 46.0, Color(1, 1, 1, 0.45 if Game.sprint else 0.25))
	var f := ThemeDB.fallback_font
	draw_string(f, _jump_c() + Vector2(-40, 8), "JUMP", HORIZONTAL_ALIGNMENT_CENTER, 80, 20)
	draw_string(f, _sprint_c() + Vector2(-40, 8), "SPRINT", HORIZONTAL_ALIGNMENT_CENTER, 80, 18)
