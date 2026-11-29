extends Control
## Cinematic splash: black hole shader + text pulled into the hole.

var mat: ShaderMaterial
var label: Label
var done := false
var elapsed := 0.0

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	mat = ShaderMaterial.new()
	mat.shader = load("res://shaders/blackhole.gdshader")
	bg.material = mat
	add_child(bg)

	label = Label.new()
	label.text = "FADHIL LUQMAN ZEIN"
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 54)
	label.modulate.a = 0.0
	add_child(label)

	resized.connect(_update_aspect)
	_update_aspect()
	await get_tree().process_frame
	label.pivot_offset = label.size / 2.0
	_play()

func _update_aspect() -> void:
	if mat and size.y > 0.0:
		mat.set_shader_parameter("aspect", size.x / size.y)

func _process(delta: float) -> void:
	elapsed += delta

func _play() -> void:
	var tw := create_tween()
	tw.tween_method(func(v: float): mat.set_shader_parameter("hole", v), 0.0, 1.0, 1.2)
	tw.tween_property(label, "modulate:a", 1.0, 1.0)
	tw.tween_interval(0.8)
	# text is pulled into the hole: spin, squeeze, fade
	tw.set_parallel(true)
	tw.tween_property(label, "scale", Vector2(0.0, 0.0), 1.8).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	tw.tween_property(label, "rotation", TAU * 2.0, 1.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(label, "modulate:a", 0.0, 1.8).set_delay(1.0)
	tw.set_parallel(false)
	tw.tween_method(func(v: float): mat.set_shader_parameter("hole", v), 1.0, 0.0, 0.8)
	tw.tween_callback(_finish)

func _input(event: InputEvent) -> void:
	if elapsed > 1.0 and (event is InputEventScreenTouch or event is InputEventKey) and event.is_pressed():
		_finish()

func _finish() -> void:
	if done:
		return
	done = true
	get_tree().change_scene_to_file("res://scenes/menu.tscn")
