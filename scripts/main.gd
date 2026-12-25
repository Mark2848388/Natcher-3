extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const EnemyScript = preload("res://scripts/enemy.gd")

var player
var status_label: Label
var health_bar: ProgressBar
var stamina_bar: ProgressBar
var inventory_panel: PanelContainer
var inventory_text: Label
var day_time := 8.0

func _ready() -> void:
	_build_environment()
	_build_player()
	_build_settlement()
	_build_creatures()
	_build_hud()

func _process(delta: float) -> void:
	day_time = fposmod(day_time + delta * 0.025, 24.0)
	if is_instance_valid(player) and is_instance_valid(status_label):
		var h := int(day_time)
		var m := int((day_time - h) * 60.0)
		status_label.text = "ASHEN REACH   •   %02d:%02d   •   Северная окраина" % [h, m]

func _build_environment() -> void:
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.sky.sky_material = ProceduralSkyMaterial.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.48, 0.55, 0.58)
	environment.ambient_light_energy = 0.65
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = environment
	add_child(env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -28, 0)
	sun.light_energy = 1.1
	sun.shadow_enabled = true
	add_child(sun)

	var ground := StaticBody3D.new()
	ground.name = "Ground"
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(180, 180)
	floor_mesh.mesh = plane
	var ground_mat := StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.17, 0.22, 0.18)
	ground_mat.roughness = 1.0
	floor_mesh.material_override = ground_mat
	ground.add_child(floor_mesh)
	var floor_collision := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(180, 0.5, 180)
	floor_collision.shape = box
	floor_collision.position.y = -0.25
	ground.add_child(floor_collision)
	add_child(ground)

	var rng := RandomNumberGenerator.new()
	rng.seed = 73421
	for i in range(90):
		var x := rng.randf_range(-78, 78)
		var z := rng.randf_range(-78, 78)
		if Vector2(x, z).length() < 15.0:
			continue
		_make_tree(Vector3(x, 0, z), rng.randf_range(0.8, 1.5))

func _make_tree(pos: Vector3, scale_factor: float) -> void:
	var tree := Node3D.new()
	tree.position = pos
	tree.scale = Vector3.ONE * scale_factor
	var trunk := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.16
	cylinder.bottom_radius = 0.28
	cylinder.height = 2.6
	trunk.mesh = cylinder
	trunk.position.y = 1.3
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color(0.22, 0.15, 0.11)
	trunk.material_override = bark
	tree.add_child(trunk)
	var crown := MeshInstance3D.new()
	var crown_mesh := CylinderMesh.new()
	crown_mesh.top_radius = 0.02
	crown_mesh.bottom_radius = 1.15
	crown_mesh.height = 3.8
	crown.mesh = crown_mesh
	crown.position.y = 3.6
	var leaves := StandardMaterial3D.new()
	leaves.albedo_color = Color(0.10, 0.19, 0.15)
	crown.material_override = leaves
	tree.add_child(crown)
	add_child(tree)

func _build_player() -> void:
	player = PlayerScript.new()
	player.name = "Player"
	player.position = Vector3(0, 0.1, 7)
	add_child(player)
	player.health_changed.connect(_on_health_changed)
	player.stamina_changed.connect(_on_stamina_changed)
	player.inventory_changed.connect(_on_inventory_changed)

func _build_settlement() -> void:
	_make_building(Vector3(-7, 0, -8), Vector3(5, 3.2, 4), "Сторожка")
	_make_building(Vector3(7, 0, -12), Vector3(6, 4, 5), "Дом старосты")
	_make_building(Vector3(0, 0, -20), Vector3(8, 4.5, 6), "Торговый двор")
	_make_building(Vector3(18, 0, -4), Vector3(5, 3.4, 5), "Заброшенный дом")
	var merchant := Area3D.new()
	merchant.name = "Merchant"
	merchant.position = Vector3(2, 0, -14)
	var collision := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 1.5
	collision.shape = sphere
	merchant.add_child(collision)
	merchant.set_script(load("res://scripts/merchant.gd"))
	add_child(merchant)

func _make_building(pos: Vector3, size: Vector3, label: String) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	body.name = label
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.28, 0.25, 0.21)
	mat.roughness = 0.95
	mesh_instance.material_override = mat
	mesh_instance.position.y = size.y * 0.5
	body.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	collision.position.y = size.y * 0.5
	body.add_child(collision)
	add_child(body)

func _build_creatures() -> void:
	for i in range(3):
		var enemy = EnemyScript.new()
		enemy.name = "Ashland Stalker %d" % (i + 1)
		enemy.position = Vector3(12 + i * 3, 0, 8 - i * 4)
		add_child(enemy)
		enemy.set_target(player)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)

	status_label = Label.new()
	status_label.position = Vector2(24, 18)
	status_label.add_theme_font_size_override("font_size", 17)
	status_label.add_theme_color_override("font_color", Color(0.88, 0.84, 0.73))
	root.add_child(status_label)

	var bars := VBoxContainer.new()
	bars.position = Vector2(24, 56)
	bars.custom_minimum_size = Vector2(210, 0)
	root.add_child(bars)
	health_bar = ProgressBar.new()
	health_bar.custom_minimum_size.y = 14
	health_bar.max_value = 100
	bars.add_child(health_bar)
	stamina_bar = ProgressBar.new()
	stamina_bar.custom_minimum_size.y = 10
	stamina_bar.max_value = 100
	bars.add_child(stamina_bar)

	var hint := Label.new()
	hint.text = "WASD — движение   •   Shift — бег   •   ЛКМ — удар   •   E — торговец   •   I — инвентарь"
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hint.position.y = -38
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_color", Color(0.82, 0.82, 0.78))
	hint.add_theme_font_size_override("font_size", 13)
	root.add_child(hint)

	inventory_panel = PanelContainer.new()
	inventory_panel.position = Vector2(24, 105)
	inventory_panel.custom_minimum_size = Vector2(250, 150)
	inventory_panel.visible = false
	root.add_child(inventory_panel)
	inventory_text = Label.new()
	inventory_text.text = "СУМКА"
	inventory_panel.add_child(inventory_text)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory") and is_instance_valid(inventory_panel):
		inventory_panel.visible = not inventory_panel.visible
		if inventory_panel.visible:
			_on_inventory_changed(player.inventory)
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _on_health_changed(value: float, maximum: float) -> void:
	if is_instance_valid(health_bar):
		health_bar.value = value

func _on_stamina_changed(value: float, maximum: float) -> void:
	if is_instance_valid(stamina_bar):
		stamina_bar.value = value

func _on_inventory_changed(items: Dictionary) -> void:
	if is_instance_valid(inventory_text):
		var lines := ["СУМКА"]
		for key in items:
			lines.append("%s  × %s" % [key, str(items[key])])
		inventory_text.text = "\n".join(lines)
