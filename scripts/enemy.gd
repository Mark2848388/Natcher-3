extends CharacterBody3D
class_name WorldEnemy

@export var max_health := 65.0
@export var damage := 9.0
@export var move_speed := 2.4
var health := 65.0
var target: Node3D
var attack_timer := 0.0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
	health = max_health
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.48
	capsule.height = 1.35
	shape.shape = capsule
	shape.position.y = 0.68
	add_child(shape)
	var visual := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.46
	mesh.height = 1.3
	visual.mesh = mesh
	visual.position.y = 0.68
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.28, 0.12, 0.10)
	visual.material_override = mat
	add_child(visual)

func _physics_process(delta: float) -> void:
	attack_timer = maxf(0.0, attack_timer - delta)
	if not is_instance_valid(target):
		velocity.x = move_toward(velocity.x, 0.0, move_speed * delta)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * delta)
	else:
		var distance := global_position.distance_to(target.global_position)
		if distance > 1.65:
			var dir := (target.global_position - global_position).normalized()
			dir.y = 0
			velocity.x = dir.x * move_speed
			velocity.z = dir.z * move_speed
			look_at(global_position + dir, Vector3.UP)
		elif attack_timer <= 0.0 and target.has_method("take_damage"):
			target.take_damage(damage)
			attack_timer = 1.5
	if not is_on_floor():
		velocity.y -= gravity * delta
	move_and_slide()

func take_damage(amount: float) -> void:
	health -= amount
	if health <= 0.0:
		queue_free()

func set_target(value: Node3D) -> void:
	target = value
