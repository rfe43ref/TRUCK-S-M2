extends Node3D

const ROAD_LENGTH: float = 1200.0
const MAX_SPEED: float = 52.0

var speed: float = 0.0
var steering: float = 0.0
var steer_left: bool = false
var steer_right: bool = false
var accelerating: bool = false
var braking: bool = false
var truck: Node3D
var camera: Camera3D
var speed_label: Label
var distance_label: Label
var distance: float = 0.0
var traffic: Array[Node3D] = []
func _ready() -> void:
	_build_world()
	_build_road()
	_build_truck()
	_build_traffic()
	_build_camera()
	_build_ui()

func _build_world() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.20, 0.42, 0.68)
	sky_mat.sky_horizon_color = Color(0.72, 0.82, 0.91)
	sky_mat.ground_bottom_color = Color(0.18, 0.25, 0.19)
	sky_mat.ground_horizon_color = Color(0.52, 0.58, 0.48)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = env
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)
	add_child(_box(Vector3(220.0, 0.2, ROAD_LENGTH), Vector3(0.0, -0.22, -ROAD_LENGTH * 0.42), Color(0.20, 0.34, 0.19)))

func _build_road() -> void:
	add_child(_box(Vector3(15.0, 0.18, ROAD_LENGTH), Vector3(0.0, -0.08, -ROAD_LENGTH * 0.42), Color(0.12, 0.13, 0.15)))
	for side in [-1.0, 1.0]:
		add_child(_box(Vector3(0.22, 0.025, ROAD_LENGTH), Vector3(side * 7.0, 0.025, -ROAD_LENGTH * 0.42), Color(0.92, 0.91, 0.78)))
	for i in range(90):
		add_child(_box(Vector3(0.18, 0.03, 5.0), Vector3(0.0, 0.035, -float(i) * 13.0), Color(0.95, 0.88, 0.55)))
	for i in range(34):
		var z := -float(i) * 35.0 - 15.0
		for side in [-1.0, 1.0]:
			add_child(_box(Vector3(0.7, 4.0, 0.7), Vector3(side * 13.0, 1.8, z), Color(0.28, 0.18, 0.10)))
			var crown := MeshInstance3D.new()
			var cone := CylinderMesh.new()
			cone.top_radius = 0.0
			cone.bottom_radius = 2.8
			cone.height = 6.0
			crown.mesh = cone
			crown.position = Vector3(side * 13.0, 6.0, z)
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.10, 0.30, 0.16)
			crown.material_override = mat
			add_child(crown)

func _build_truck() -> void:
	truck = Node3D.new()
	add_child(truck)
	_add_box_to(truck, Vector3(2.8, 0.65, 4.0), Vector3(0.0, 1.0, 0.0), Color(0.78, 0.08, 0.045))
	_add_box_to(truck, Vector3(2.65, 1.65, 1.75), Vector3(0.0, 2.0, -1.0), Color(0.82, 0.10, 0.055))
	_add_box_to(truck, Vector3(2.35, 0.95, 0.08), Vector3(0.0, 2.25, -1.9), Color(0.12, 0.24, 0.32))
	_add_box_to(truck, Vector3(2.55, 0.18, 0.12), Vector3(0.0, 1.35, -1.92), Color(0.12, 0.12, 0.13))
	_add_box_to(truck, Vector3(2.65, 0.12, 0.12), Vector3(0.0, 2.85, -1.0), Color(0.9, 0.68, 0.16))
	_add_box_to(truck, Vector3(2.6, 2.5, 7.8), Vector3(0.0, 2.0, 5.8), Color(0.88, 0.88, 0.84))
	_add_box_to(truck, Vector3(2.62, 0.16, 7.82), Vector3(0.0, 3.28, 5.8), Color(0.72, 0.74, 0.72))
	for z in [-1.35, 1.45, 5.0, 7.2, 8.0]:
		for side in [-1.0, 1.0]:
			var wheel := MeshInstance3D.new()
			var cyl := CylinderMesh.new()
			cyl.top_radius = 0.62
			cyl.bottom_radius = 0.62
			cyl.height = 0.34
			wheel.mesh = cyl
			wheel.rotation_degrees.z = 90.0
			wheel.position = Vector3(side * 1.48, 0.62, z)
			var wm := StandardMaterial3D.new()
			wm.albedo_color = Color(0.035, 0.04, 0.045)
			wheel.material_override = wm
			truck.add_child(wheel)
	_add_box_to(truck, Vector3(0.5, 0.16, 0.12), Vector3(-0.9, 1.15, -2.02), Color(1.0, 0.88, 0.55))
	_add_box_to(truck, Vector3(0.5, 0.16, 0.12), Vector3(0.9, 1.15, -2.02), Color(1.0, 0.88, 0.55))

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.position = Vector3(0.0, 7.0, 13.5)
	camera.fov = 70.0
	add_child(camera)
	camera.current = true
	camera.look_at(Vector3(0.0, 1.5, -4.0), Vector3.UP)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := ColorRect.new()
	panel.color = Color(0.025, 0.04, 0.06, 0.72)
	panel.position = Vector2(24.0, 22.0)
	panel.size = Vector2(280.0, 88.0)
	layer.add_child(panel)
	speed_label = Label.new()
	speed_label.position = Vector2(42.0, 28.0)
	speed_label.add_theme_font_size_override("font_size", 36)
	speed_label.text = "0 km/h"
	layer.add_child(speed_label)
	distance_label = Label.new()
	distance_label.position = Vector2(44.0, 72.0)
	distance_label.add_theme_font_size_override("font_size", 18)
	distance_label.text = "MESAFE  0.0 km"
	layer.add_child(distance_label)
	_make_button(layer, "◀", Vector2(36.0, 548.0), Vector2(112.0, 112.0), "left")
	_make_button(layer, "▶", Vector2(160.0, 548.0), Vector2(112.0, 112.0), "right")
	_make_button(layer, "FREN", Vector2(930.0, 570.0), Vector2(132.0, 90.0), "brake")
	_make_button(layer, "GAZ", Vector2(1080.0, 520.0), Vector2(160.0, 140.0), "gas")
	_make_button(layer, "↻", Vector2(1160.0, 24.0), Vector2(82.0, 64.0), "reset")

func _make_button(layer: CanvasLayer, caption: String, pos: Vector2, button_size: Vector2, action: String) -> void:
	var button := Button.new()
	button.text = caption
	button.position = pos
	button.size = button_size
	button.add_theme_font_size_override("font_size", 26)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", _button_style(Color(0.08, 0.16, 0.23, 0.88)))
	button.add_theme_stylebox_override("pressed", _button_style(Color(0.15, 0.42, 0.58, 0.95)))
	layer.add_child(button)
	if action == "reset":
		button.pressed.connect(_reset_truck)
	else:
		button.button_down.connect(_set_control.bind(action, true))
		button.button_up.connect(_set_control.bind(action, false))

func _button_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 18
	style.corner_radius_top_right = 18
	style.corner_radius_bottom_left = 18
	style.corner_radius_bottom_right = 18
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.65, 0.78, 0.86, 0.8)
	return style

func _set_control(action: String, value: bool) -> void:
	match action:
		"left": steer_left = value
		"right": steer_right = value
		"gas": accelerating = value
		"brake": braking = value

func _physics_process(delta: float) -> void:
	if accelerating:
		speed = minf(speed + 12.0 * delta, MAX_SPEED)
	elif braking:
		speed = maxf(speed - 24.0 * delta, 0.0)
	else:
		speed = maxf(speed - 2.2 * delta, 0.0)
	var target_steer := 0.0
	if steer_left:
		target_steer = 1.0
	if steer_right:
		target_steer = -1.0
	steering = move_toward(steering, target_steer, delta * 2.4)	truck.rotation.y = lerpf(truck.rotation.y, steering * 0.24, delta * 2.0)
	truck.position.x = clampf(truck.position.x + steering * speed * delta * 0.12, -5.0, 5.0)
	truck.position.z -= speed * delta * 0.42
	for i in range(traffic.size()):
	var car := traffic[i]

	car.position.z += (18.0 + speed * 0.42) * delta

	if car.position.z > truck.position.z + 35.0:
		car.position.z = truck.position.z - 180.0 - float(i) * 75.0
	distance += speed * delta / 3600.0
	camera.position = camera.position.lerp(truck.position + Vector3(0.0, 7.0, 13.5), delta * 3.0)
	camera.look_at(truck.position + Vector3(0.0, 1.4, -4.0), Vector3.UP)
	speed_label.text = str(int(speed * 2.8)) + " km/h"
	distance_label.text = "MESAFE  " + str(snappedf(distance, 0.1)) + " km"

func _reset_truck() -> void:
	speed = 0.0
	steering = 0.0
	truck.position = Vector3.ZERO
	truck.rotation = Vector3.ZERO
	distance = 0.0

func _box(dimensions: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	mesh.mesh = box
	mesh.position = at
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.82
	mesh.material_override = mat
	return mesh

func _add_box_to(parent: Node3D, dimensions: Vector3, at: Vector3, color: Color) -> void:
	parent.add_child(_box(dimensions, at, color))
func _build_traffic() -> void:
	var colors := [
		Color.BLUE,
		Color.YELLOW,
		Color.GREEN,
		Color.RED,
		Color.GRAY
	]

	for i in range(5):
		var car := Node3D.new()
		add_child(car)

		_add_box_to(
			car,
			Vector3(2.0, 0.8, 3.8),
			Vector3(0, 0.75, 0),
			colors[i]
		)

		_add_box_to(
			car,
			Vector3(1.65, 0.65, 1.7),
			Vector3(0, 1.35, -0.25),
			Color(0.12, 0.20, 0.27)
		)

		car.position = Vector3(
			-3.6, 0, -90.0 - float(i) * 95.0
		)

		traffic.append(car)
