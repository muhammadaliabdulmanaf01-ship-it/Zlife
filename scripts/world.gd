class_name World
extends RefCounted
## Procedural low-poly Zeein City (Milestone 1: blocks, roads, park, houses, landmarks).

const PITCH := 52.0
const BLOCK := 40.0

static var _mats: Dictionary = {}

static func _mat(c: Color) -> StandardMaterial3D:
	if not _mats.has(c):
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 1.0
		_mats[c] = m
	return _mats[c]

static func _box(parent: Node, pos: Vector3, size: Vector3, color: Color, collide := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = _mat(color)
	mi.position = pos
	parent.add_child(mi)
	if collide:
		var sb := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = size
		cs.shape = sh
		sb.add_child(cs)
		mi.add_child(sb)
	return mi

static func _label(parent: Node, text: String, pos: Vector3) -> void:
	var l := Label3D.new()
	l.text = text
	l.position = pos
	l.pixel_size = 0.05
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = false
	parent.add_child(l)

static func _tree(parent: Node, pos: Vector3) -> void:
	var trunk := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.3
	cm.bottom_radius = 0.4
	cm.height = 3.0
	trunk.mesh = cm
	trunk.material_override = _mat(Color(0.4, 0.27, 0.15))
	trunk.position = pos + Vector3(0, 1.5, 0)
	parent.add_child(trunk)
	var crown := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 2.0
	sm.height = 4.0
	sm.radial_segments = 8
	sm.rings = 4
	crown.mesh = sm
	crown.material_override = _mat(Color(0.18, 0.5, 0.22))
	crown.position = pos + Vector3(0, 4.2, 0)
	parent.add_child(crown)

static func build(parent: Node3D) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = 466
	var city := Node3D.new()
	city.name = "ZeeinCity"
	parent.add_child(city)

	# ground (collision) + roads
	_box(city, Vector3(0, -0.5, 0), Vector3(700, 1, 700), Color(0.30, 0.55, 0.30))
	var road_len := 7.0 * PITCH + 12.0
	for i in range(-4, 4):
		var c := i * PITCH + PITCH / 2.0
		_box(city, Vector3(c, 0.05, 0), Vector3(12, 0.1, road_len), Color(0.15, 0.15, 0.17), false)
		_box(city, Vector3(0, 0.06, c), Vector3(road_len, 0.1, 12), Color(0.15, 0.15, 0.17), false)

	var palette := [Color(0.75, 0.72, 0.68), Color(0.55, 0.62, 0.75), Color(0.8, 0.55, 0.45),
		Color(0.6, 0.75, 0.65), Color(0.85, 0.8, 0.55), Color(0.5, 0.5, 0.58)]

	for bi in range(-3, 4):
		for bj in range(-3, 4):
			var cx := bi * PITCH
			var cz := bj * PITCH
			var outer: bool = max(abs(bi), abs(bj)) >= 2
			if bi == 0 and bj == 0:
				_park(city, Vector3(cx, 0, cz), rng)
			elif bi == 1 and bj == 0:
				_box(city, Vector3(cx, 3, cz), Vector3(20, 6, 16), Color(0.45, 0.28, 0.2))
				_label(city, "Kafe Catur", Vector3(cx, 8, cz))
			elif bi == -2 and bj == 1:
				_box(city, Vector3(cx, 0.15, cz), Vector3(30, 0.3, 30), Color(0.35, 0.35, 0.38), false)
				_box(city, Vector3(cx, 2.5, cz - 8), Vector3(8, 5, 6), Color(0.8, 0.2, 0.2))
				_box(city, Vector3(cx, 4.5, cz + 4), Vector3(14, 0.6, 8), Color(0.9, 0.9, 0.9))
				_label(city, "SPBU", Vector3(cx, 8, cz))
			elif outer:
				for hx in range(3):
					for hz in range(3):
						var p := Vector3(cx + (hx - 1) * 13.0, 0, cz + (hz - 1) * 13.0)
						var h := rng.randf_range(3.5, 5.5)
						_box(city, p + Vector3(0, h / 2.0, 0), Vector3(8, h, 8), palette[rng.randi() % palette.size()])
						_box(city, p + Vector3(0, h + 0.75, 0), Vector3(9, 1.5, 9), Color(0.55, 0.2, 0.18), false)
			else:
				for hx in range(2):
					for hz in range(2):
						var p := Vector3(cx + (hx - 0.5) * 20.0, 0, cz + (hz - 0.5) * 20.0)
						var h := rng.randf_range(12.0, 38.0)
						_box(city, p + Vector3(0, h / 2.0, 0), Vector3(15, h, 15), palette[rng.randi() % palette.size()])

	_label(city, "Zeein City", Vector3(0, 14, 26))

	# lighting + sky
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-60, 30, 0)
	sun.shadow_enabled = int(Game.settings["quality"]) >= 2
	sun.directional_shadow_max_distance = 80.0
	parent.add_child(sun)

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.fog_enabled = true
	env.fog_density = 0.002
	var we := WorldEnvironment.new()
	we.environment = env
	parent.add_child(we)

	return {"sun": sun, "env": env}

static func _park(parent: Node, c: Vector3, rng: RandomNumberGenerator) -> void:
	_box(parent, c + Vector3(0, 0.1, 0), Vector3(40, 0.2, 40), Color(0.25, 0.62, 0.28), false)
	_box(parent, c + Vector3(0, 0.15, 0), Vector3(4, 0.3, 40), Color(0.7, 0.65, 0.55), false)
	_box(parent, c + Vector3(0, 0.16, 0), Vector3(40, 0.3, 4), Color(0.7, 0.65, 0.55), false)
	for i in range(14):
		var p := Vector3(rng.randf_range(-18, 18), 0, rng.randf_range(-18, 18))
		if abs(p.x) > 4.0 and abs(p.z) > 4.0:
			_tree(parent, c + p)
	_label(parent, "Taman Kota", c + Vector3(0, 9, 0))
