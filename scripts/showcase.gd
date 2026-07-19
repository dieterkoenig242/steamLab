@tool
extends Node3D
## Studio showcase — three clean views of the blank vape device on a dark
## backdrop with a soft three-point light rig, matching the product-render brief.
## Purely for previewing the template; delete it if you only need the model.

const BACKDROP := Color("1a1e23")

@export var rebuild := false:
	set(v):
		if v:
			_build()

func _ready() -> void:
	_build()

func _build() -> void:
	for c in get_children():
		c.queue_free()

	_add_environment()
	_add_ground()
	_add_lights()
	_add_camera()

	# Three arranged views: front, true side profile, three-quarter hero.
	_add_view(Vector3(-6.5, 0, 0), Vector3(0, 0, 0), 0.85)          # front
	_add_view(Vector3(-1.0, 0, 0), Vector3(0, PI * 0.5, 0), 0.85)   # side
	_add_view(Vector3(5.5, 0, 1.5), Vector3(0, -PI * 0.22, 0), 1.1) # hero

func _add_view(pos: Vector3, rot: Vector3, s: float) -> void:
	var v := VapeDevice.new()
	v.position = pos
	v.rotation = rot
	v.scale = Vector3.ONE * s
	add_child(v)

func _add_environment() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = BACKDROP
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.6, 0.66)
	env.ambient_light_energy = 0.45
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 6.0
	env.ssao_enabled = true
	env.ssr_enabled = true
	env.ssr_max_steps = 32
	we.environment = env
	add_child(we)

func _add_ground() -> void:
	var ground := MeshInstance3D.new()
	ground.name = "ReflectionPlane"
	var plane := PlaneMesh.new()
	plane.size = Vector2(60, 60)
	ground.mesh = plane
	var m := StandardMaterial3D.new()
	m.albedo_color = BACKDROP.darkened(0.25)
	m.roughness = 0.12
	m.metallic = 0.35
	ground.material_override = m
	ground.position = Vector3(0, -4.4, 0)
	add_child(ground)

func _add_lights() -> void:
	# Key light
	var key := DirectionalLight3D.new()
	key.rotation = Vector3(deg_to_rad(-45), deg_to_rad(-35), 0)
	key.light_energy = 1.4
	key.shadow_enabled = true
	key.light_color = Color(1.0, 0.98, 0.95)
	add_child(key)

	# Fill light (softer, opposite side)
	var fill := DirectionalLight3D.new()
	fill.rotation = Vector3(deg_to_rad(-20), deg_to_rad(55), 0)
	fill.light_energy = 0.5
	fill.light_color = Color(0.85, 0.9, 1.0)
	add_child(fill)

	# Rim / back light to separate the silhouette from the backdrop
	var rim := DirectionalLight3D.new()
	rim.rotation = Vector3(deg_to_rad(20), deg_to_rad(160), 0)
	rim.light_energy = 1.1
	rim.light_color = Color(0.9, 0.95, 1.0)
	add_child(rim)

func _add_camera() -> void:
	var cam := Camera3D.new()
	cam.position = Vector3(0, 1.0, 17)
	cam.look_at_from_position(cam.position, Vector3(0, 0, 0), Vector3.UP)
	cam.fov = 32
	add_child(cam)
	cam.current = true
