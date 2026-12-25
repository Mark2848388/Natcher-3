extends CharacterBody3D
class_name PlayerController

signal health_changed(value: float, maximum: float)
signal stamina_changed(value: float, maximum: float)
signal inventory_changed(items: Dictionary)

@export var walk_speed := 4.8
@export var sprint_speed := 7.2
@export var acceleration := 18.0
@export var jump_velocity := 4.5
@export var max_health := 100.0
@export var max_stamina := 100.0
@export var attack_damage := 24.0

var health := 100.0
var stamina := 100.0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var inventory: Dictionary = {"Сухой паёк": 2, "Лекарственная трава": 3, "Монеты": 12}
var camera_pivot: Node3D
var camera: Camera3D
var attack_cooldown := 0.0

func _ready() -> void:
	health = max_health
	stamina = max_stamina
	_build_body()
	health_changed.emit(health, max_health)
	stamina_changed.emit(stamina, max_stamina)

func _build_body() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)

	var body_mesh := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.36
	mesh.height = 1.75
	body_mesh.mesh = mesh
	body_mesh.position.y = 0.9
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.19, 0.23, 0.25)
	material.roughness = 0.9
	body_mesh.material_override = material
	add_child(body_mesh)

	camera_pivot = Node3D.new()
	camera_pivot.position.y = 1.55
	add_child(camera_pivot)
	var spring := SpringArm3D.new()
	spring.spring_length = 4.2
	spring.margin = 0.2
	camera_pivot.add_child(spring)
	camera = Camera3D.new()
	camera.position = Vector3(0, 0.15, 0)
	camera.current = true
	spring.add_child(camera)
	camera_pivot.rotation.x = deg_to_rad(-12)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		camera_pivot.rotation.y -= event.relative.x * 0.003
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x - event.relative.y * 0.002, deg_to_rad(-55), deg_to_rad(30))
	if event.is_action_pressed("attack"):
		_attack()
	if event.is_action_pressed("interact"):
		_interact()
	if event.is_action_pressed("inventory"):
		inventory_changed.emit(inventory)

func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	stamina = minf(max_stamina, stamina + (13.0 if not Input.is_action_pressed("sprint") else 4.0) * delta)
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("ui_accept"):
		velocity.y = jump_velocity

	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var basis := camera_pivot.global_transform.basis
	var direction := (basis * Vector3(input.x, 0, input.y)).normalized()
	direction.y = 0
	var speed := walk_speed
	if Input.is_action_pressed("sprint") and stamina > 1.0 and input.length() > 0.1:
		speed = sprint_speed
		stamina = maxf(0.0, stamina - 22.0 * delta)
	velocity.x = move_toward(velocity.x, direction.x * speed, acceleration * delta)
	velocity.z = move_toward(velocity.z, direction.z * speed, acceleration * delta)
	if direction.length() > 0.1:
		look_at(global_position + direction, Vector3.UP)
	move_and_slide()
	stamina_changed.emit(stamina, max_stamina)

func _attack() -> void:
	if attack_cooldown > 0.0 or stamina < 12.0:
		return
	attack_cooldown = 0.65
	stamina -= 12.0
	var from := camera.global_position
	var to := from + -camera.global_transform.basis.z * 2.5
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [self]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit and hit.collider.has_method("take_damage"):
		hit.collider.take_damage(attack_damage)

func _interact() -> void:
	var from := camera.global_position
	var to := from + -camera.global_transform.basis.z * 3.0
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [self]
	query.collide_with_areas = true
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit and hit.collider.has_method("interact"):
		hit.collider.interact(self)

func take_damage(amount: float) -> void:
	health = maxf(0.0, health - amount)
	health_changed.emit(health, max_health)
	if health <= 0.0:
		global_position = Vector3(0, 2, 0)
		health = max_health
		health_changed.emit(health, max_health)

func add_item(item_name: String, amount: int = 1) -> void:
	inventory[item_name] = int(inventory.get(item_name, 0)) + amount
	inventory_changed.emit(inventory)
