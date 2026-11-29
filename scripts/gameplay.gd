extends Node3D
## Milestone 1 gameplay: city + player + touch controls + HUD + day/night + autosave.

const DAY_REAL_SECONDS := 1200.0  # one in-game day = 20 real minutes

var player: CharacterBody3D
var sun: DirectionalLight3D
var env: Environment
var hud: Label
var save_timer := 0.0

func _ready() -> void:
	Game.apply_settings()
	var w := World.build(self)
	sun = w["sun"]
	env = w["env"]

	player = CharacterBody3D.new()
	player.set_script(load("res://scripts/player.gd"))
	add_child(player)
	var p: Array = Game.data["pos"]
	player.position = Vector3(p[0], p[1], p[2])

	var touch_layer := CanvasLayer.new()
	touch_layer.layer = 5
	var tc := Control.new()
	tc.set_script(load("res://scripts/touch_controls.gd"))
	touch_layer.add_child(tc)
	add_child(touch_layer)

	var hud_layer := CanvasLayer.new()
	hud_layer.layer = 10
	add_child(hud_layer)
	hud = Label.new()
	hud.position = Vector2(20, 14)
	hud.add_theme_font_size_override("font_size", 22)
	hud_layer.add_child(hud)
	var b := Button.new()
	b.text = "Menu"
	b.custom_minimum_size = Vector2(120, 56)
	b.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	b.position = Vector2(-140, 14)
	b.pressed.connect(_to_menu)
	hud_layer.add_child(b)
	get_tree().set_auto_accept_quit(false)

func _process(delta: float) -> void:
	var t: float = Game.data["time"]
	t = fmod(t + delta * 24.0 / DAY_REAL_SECONDS, 24.0)
	Game.data["time"] = t
	var ang := -((t - 6.0) / 24.0) * 360.0
	sun.rotation_degrees.x = ang
	var day := maxf(0.0, -sin(deg_to_rad(ang)))
	sun.light_energy = day * 1.2
	env.ambient_light_energy = 0.25 + 0.75 * day
	hud.text = "Rp %d    %02d:%02d" % [int(Game.data["money"]), int(t), int(fmod(t, 1.0) * 60.0)]

	save_timer += delta
	if save_timer > 30.0:
		save_timer = 0.0
		_save()

func _save() -> void:
	var pos := player.global_position
	Game.data["pos"] = [pos.x, pos.y, pos.z]
	Game.save_game()

func _to_menu() -> void:
	_save()
	get_tree().change_scene_to_file("res://scenes/menu.tscn")

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		if player:
			_save()
		if what == NOTIFICATION_WM_CLOSE_REQUEST:
			get_tree().quit()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_to_menu()
