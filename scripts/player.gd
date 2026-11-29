extends CharacterBody3D
## Third-person player (placeholder capsule model, no animations yet).

const WALK := 5.0
const RUN := 9.0
const JUMP_V := 6.5
const GRAVITY := 20.0

var yaw: float = 0.0
var pitch: float = -0.3
var pivot: Node3D
var visual: Node3D

func _ready() -> void:
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.8
	col.shape = cap
	col.position.y = 0.9
	add_child(col)

	visual = Node3D.new()
	add_child(visual)
	var body := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.35
	cm.height = 1.4
	body.mesh = cm
	body.position.y = 0.75
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.2, 0.45, 0.9)
	body.material_override = m
	visual.add_child(body)
	var head := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.25
	sm.height = 0.5
	head.mesh = sm
	head.position.y = 1.65
	var hm := StandardMaterial3D.new()
	hm.albedo_color = Color(0.95, 0.8, 0.65)
	head.material_override = hm
	visual.add_child(head)
	var nose := MeshInstance3D.new()
	var nb := BoxMesh.new()
	nb.size = Vector3(0.12, 0.12, 0.2)
	nose.mesh = nb
	nose.position = Vector3(0, 1.65, -0.28)
	visual.add_child(nose)  # marks the facing direction (-Z)

	pivot = Node3D.new()
	pivot.top_level = true
	add_child(pivot)
	var arm := SpringArm3D.new()
	arm.spring_length = 5.5
	arm.margin = 0.3
	arm.add_excluded_object(get_rid())
	pivot.add_child(arm)
	var cam := Camera3D.new()
	cam.far = 400.0
	cam.current = true
	arm.add_child(cam)

func _physics_process(delta: float) -> void:
	var cs: float = Game.settings["cam_sens"]
	var cd := Game.consume_cam()
	yaw -= cd.x * 0.005 * cs
	pitch = clampf(pitch - cd.y * 0.005 * cs, -1.2, 0.2)
	pivot.global_position = global_position + Vector3(0, 1.5, 0)
	pivot.rotation = Vector3(pitch, yaw, 0)

	var v := Game.move_vec
	# keyboard fallback for desktop testing
	if Input.is_key_pressed(KEY_W): v.y -= 1.0
	if Input.is_key_pressed(KEY_S): v.y += 1.0
	if Input.is_key_pressed(KEY_A): v.x -= 1.0
	if Input.is_key_pressed(KEY_D): v.x += 1.0
	v = v.limit_length(1.0)
	var run: bool = Game.sprint or Input.is_key_pressed(KEY_SHIFT)
	var speed: float = RUN if run else WALK
	var dir := Basis(Vector3.UP, yaw) * Vector3(v.x, 0, v.y)

	velocity.x = move_toward(velocity.x, dir.x * speed, 40.0 * delta)
	velocity.z = move_toward(velocity.z, dir.z * speed, 40.0 * delta)
	if is_on_floor():
		if Game.consume_jump() or Input.is_key_pressed(KEY_SPACE):
			velocity.y = JUMP_V
	else:
		velocity.y -= GRAVITY * delta
		Game.jump_req = false
	move_and_slide()

	if dir.length() > 0.1:
		var target := atan2(-dir.x, -dir.z)
		visual.rotation.y = lerp_angle(visual.rotation.y, target, 12.0 * delta)
