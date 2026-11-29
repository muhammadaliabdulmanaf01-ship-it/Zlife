extends Control
## Main menu over an orbiting camera above Zeein City.

var cam: Camera3D
var angle := 0.0
var settings_cc: CenterContainer
var credits_cc: CenterContainer

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	Game.apply_settings()
	var root3d := Node3D.new()
	add_child(root3d)
	World.build(root3d)
	cam = Camera3D.new()
	cam.far = 500.0
	root3d.add_child(cam)
	cam.current = true
	_build_ui()

func _process(delta: float) -> void:
	angle += delta * 0.08
	cam.position = Vector3(cos(angle) * 110.0, 45.0, sin(angle) * 110.0)
	cam.look_at(Vector3(0, 5, 0))

func _btn(parent: Control, text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(280, 58)
	b.add_theme_font_size_override("font_size", 24)
	b.pressed.connect(cb)
	parent.add_child(b)
	return b

func _build_ui() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "bottom", "right"]:
		margin.add_theme_constant_override("margin_" + side, 50)
	add_child(margin)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	margin.add_child(vb)
	var title := Label.new()
	title.text = "zLife"
	title.add_theme_font_size_override("font_size", 96)
	vb.add_child(title)
	var sub := Label.new()
	sub.text = "Zeein City"
	sub.add_theme_font_size_override("font_size", 24)
	vb.add_child(sub)
	_btn(vb, "New Game", _on_new)
	var cont := _btn(vb, "Continue", _on_continue)
	cont.disabled = not Game.has_save()
	_btn(vb, "Settings", func(): settings_cc.visible = true)
	_btn(vb, "Credits", func(): credits_cc.visible = true)
	_btn(vb, "Exit", func(): get_tree().quit())

	settings_cc = _build_settings()
	credits_cc = _build_credits()

func _panel() -> Array:
	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	cc.visible = false
	add_child(cc)
	var pc := PanelContainer.new()
	cc.add_child(pc)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	pc.add_child(vb)
	return [cc, vb]

func _build_credits() -> CenterContainer:
	var r := _panel()
	var cc: CenterContainer = r[0]
	var vb: VBoxContainer = r[1]
	var l := Label.new()
	l.text = "zLife\n\nDeveloper: FADHIL LUQMAN ZEIN\nEngine: Godot Engine (MIT License)\nAll visuals are procedural/original."
	l.add_theme_font_size_override("font_size", 22)
	vb.add_child(l)
	_btn(vb, "Close", func(): cc.visible = false)
	return cc

func _row(vb: VBoxContainer, text: String, ctrl: Control) -> void:
	var h := HBoxContainer.new()
	var l := Label.new()
	l.text = text
	l.custom_minimum_size = Vector2(220, 0)
	h.add_child(l)
	h.add_child(ctrl)
	vb.add_child(h)

func _build_settings() -> CenterContainer:
	var r := _panel()
	var cc: CenterContainer = r[0]
	var vb: VBoxContainer = r[1]

	var q := OptionButton.new()
	for n in ["Very Low", "Low", "Medium", "High"]:
		q.add_item(n)
	q.selected = clampi(int(Game.settings["quality"]), 0, 3)
	q.item_selected.connect(_on_opt.bind("quality"))
	_row(vb, "Graphics Quality", q)

	var f := OptionButton.new()
	f.add_item("30 FPS")
	f.add_item("60 FPS")
	f.selected = 1 if int(Game.settings["fps"]) == 60 else 0
	f.item_selected.connect(_on_opt.bind("fps"))
	_row(vb, "FPS Limit", f)

	_row(vb, "Music Volume", _slider("music", 0.0, 1.0, 0.05))
	_row(vb, "Sound Effects Volume", _slider("sfx", 0.0, 1.0, 0.05))
	_row(vb, "Camera Sensitivity", _slider("cam_sens", 0.2, 3.0, 0.1))
	_row(vb, "Control Sensitivity", _slider("ctrl_sens", 0.5, 1.5, 0.05))

	var lang := OptionButton.new()
	lang.add_item("Indonesia")
	lang.add_item("English")
	lang.selected = 1 if Game.settings["language"] == "en" else 0
	lang.item_selected.connect(_on_opt.bind("language"))
	_row(vb, "Language (belum diterapkan)", lang)

	var vib := CheckButton.new()
	vib.button_pressed = bool(Game.settings["vibration"])
	vib.toggled.connect(_on_vib)
	_row(vb, "Vibration", vib)

	_btn(vb, "Close", func(): cc.visible = false)
	return cc

func _slider(key: String, lo: float, hi: float, step: float) -> HSlider:
	var s := HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = step
	s.value = float(Game.settings[key])
	s.custom_minimum_size = Vector2(300, 40)
	s.value_changed.connect(_on_slider.bind(key))
	return s

func _on_slider(v: float, key: String) -> void:
	Game.settings[key] = v
	Game.save_settings()

func _on_opt(idx: int, key: String) -> void:
	match key:
		"quality": Game.settings["quality"] = idx
		"fps": Game.settings["fps"] = 60 if idx == 1 else 30
		"language": Game.settings["language"] = "en" if idx == 1 else "id"
	Game.apply_settings()
	Game.save_settings()

func _on_vib(on: bool) -> void:
	Game.settings["vibration"] = on
	Game.save_settings()

func _on_new() -> void:
	Game.new_game()
	get_tree().change_scene_to_file("res://scenes/gameplay.tscn")

func _on_continue() -> void:
	Game.load_game()
	get_tree().change_scene_to_file("res://scenes/gameplay.tscn")
