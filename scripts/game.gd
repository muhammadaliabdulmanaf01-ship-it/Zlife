extends Node
## Autoload "Game": settings, save data, shared touch-input state.

const SAVE_PATH := "user://save.json"
const SETTINGS_PATH := "user://settings.json"

var settings: Dictionary = {
	"quality": 1, "fps": 30, "music": 0.8, "sfx": 0.8,
	"cam_sens": 1.0, "ctrl_sens": 1.0, "language": "id", "vibration": true,
}
var data: Dictionary = {}

# Shared input state (written by touch_controls.gd, read by player.gd)
var move_vec: Vector2 = Vector2.ZERO
var cam_delta: Vector2 = Vector2.ZERO
var jump_req: bool = false
var sprint: bool = false

func _ready() -> void:
	_merge(settings, _read(SETTINGS_PATH))
	new_game()
	apply_settings()

func new_game() -> void:
	data = {
		"pos": [0.0, 1.5, 26.0], "money": 500, "time": 8.0,
		"vehicles": [], "quests": {}, "achievements": [], "chess": {},
	}

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func load_game() -> bool:
	var d := _read(SAVE_PATH)
	if d.is_empty():
		return false
	_merge(data, d)
	return true

func save_game() -> void:
	_write_atomic(SAVE_PATH, data)

func save_settings() -> void:
	_write_atomic(SETTINGS_PATH, settings)

func apply_settings() -> void:
	Engine.max_fps = int(settings["fps"])
	var scales := [0.6, 0.75, 0.9, 1.0]
	var q: int = clampi(int(settings["quality"]), 0, 3)
	get_tree().root.scaling_3d_scale = scales[q]

func consume_cam() -> Vector2:
	var d := cam_delta
	cam_delta = Vector2.ZERO
	return d

func consume_jump() -> bool:
	var j := jump_req
	jump_req = false
	return j

func _merge(target: Dictionary, src: Dictionary) -> void:
	for k in src:
		target[k] = src[k]

func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}

func _write_atomic(path: String, dict: Dictionary) -> void:
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_error("zLife: cannot write " + tmp)
		return
	f.store_string(JSON.stringify(dict))
	f.close()
	if DirAccess.rename_absolute(tmp, path) != OK:
		DirAccess.remove_absolute(path)
		DirAccess.rename_absolute(tmp, path)
