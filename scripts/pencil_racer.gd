extends Node3D

const VehicleScene = preload("res://scenes/vehicle.tscn")
const FollowCameraScript = preload("res://scripts/pencil_follow_camera.gd")
const HudScript = preload("res://scripts/pencil_hud.gd")

const PAPER := Color("fff8df")
const ROAD := Color("e4ddc8")
const STRUCTURE := Color("e3dfd2")
const ROAD_WIDTH := 20.0

var vehicle: Vehicle
var track := TrackCenterline.new()
var loop_points: Array[Vector3] = []
var left_boundary: Array[Vector3] = []
var right_boundary: Array[Vector3] = []

func _ready() -> void:
	build_environment()
	build_road()
	build_distant_structures()
	build_vehicle()
	build_camera()
	build_hud()

func make_material(color: Color) -> StandardMaterial3D:
	var material = StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.0
	material.roughness = 1.0
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return material

func add_box(position: Vector3, size: Vector3, color: Color, collision := false, outline := true) -> MeshInstance3D:
	var instance = MeshInstance3D.new()
	var mesh = BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.material_override = make_material(color)
	instance.position = position
	add_child(instance)
	if outline:
		add_silhouette_outline(instance)
	if collision:
		var body = StaticBody3D.new()
		var shape = CollisionShape3D.new()
		var box = BoxShape3D.new()
		box.size = size
		shape.shape = box
		body.add_child(shape)
		body.position = position
		add_child(body)
	return instance

func add_silhouette_outline(instance: MeshInstance3D) -> void:
	if instance.mesh is QuadMesh:
		return
	var outline = MeshInstance3D.new()
	outline.mesh = instance.mesh
	outline.scale = Vector3(1.018, 1.018, 1.018)
	var material = make_material(Color("304a79"))
	material.cull_mode = BaseMaterial3D.CULL_FRONT
	outline.material_override = material
	instance.add_child(outline)

func build_environment() -> void:
	var environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = PAPER
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("fff8e9")
	environment.ambient_light_energy = 0.72
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var world = WorldEnvironment.new()
	world.environment = environment
	add_child(world)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_color = Color("fff4d6")
	sun.light_energy = 0.45
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 45.0
	add_child(sun)

func build_road() -> void:
	add_box(Vector3(0, -0.40, 20), Vector3(140, 0.35, 165), PAPER, true, false)
	loop_points = track.points
	left_boundary = build_boundary_points(-1.0)
	right_boundary = build_boundary_points(1.0)
	for index in range(loop_points.size()):
		var start = loop_points[index]
		var end = loop_points[(index + 1) % loop_points.size()]
		var delta = end - start
		var length = Vector2(delta.x, delta.z).length()
		var yaw = atan2(delta.x, delta.z)
		var center = (start + end) * 0.5
		add_rotated_box(center, Vector3(ROAD_WIDTH, 0.08, length + 0.5), yaw, ROAD, true, false)
		add_boundary_segment(left_boundary[index], left_boundary[(index + 1) % left_boundary.size()])
		add_boundary_segment(right_boundary[index], right_boundary[(index + 1) % right_boundary.size()])
		if index % 2 == 0:
			add_rotated_box(center + Vector3(0, 0.10, 0), Vector3(0.12, 0.035, 1.25), yaw, Color("8090a8"), false, false)
			var outer = right_boundary[index] if index < loop_points.size() / 2 else left_boundary[index]
			add_rotated_box(outer + Vector3(0, 0.45, 0), Vector3(0.55, 0.85, 3.0), yaw, STRUCTURE, true)
	build_start_finish_line()

func build_boundary_points(side: float) -> Array[Vector3]:
	var boundary: Array[Vector3] = []
	for index in range(loop_points.size()):
		var previous = loop_points[(index - 1 + loop_points.size()) % loop_points.size()]
		var current = loop_points[index]
		var following = loop_points[(index + 1) % loop_points.size()]
		var tangent = ((current - previous).normalized() + (following - current).normalized()).normalized()
		var right = Vector3(tangent.z, 0.0, -tangent.x)
		boundary.append(current + right * side * (ROAD_WIDTH * 0.5 - 0.25))
	return boundary

func add_boundary_segment(start: Vector3, end: Vector3) -> void:
	var delta = end - start
	add_rotated_box((start + end) * 0.5 + Vector3(0, 0.04, 0), Vector3(0.16, 0.24, Vector2(delta.x, delta.z).length() + 0.2), atan2(delta.x, delta.z), Color("405987"), true, false)

func build_start_finish_line() -> void:
	var forward = (loop_points[1] - loop_points[0]).normalized()
	add_rotated_box(loop_points[0] + Vector3(0, -0.105, 0), Vector3(ROAD_WIDTH - 0.5, 0.025, 0.42), atan2(forward.x, forward.z), Color("405987"), false, false)

func add_rotated_box(position: Vector3, size: Vector3, yaw: float, color: Color, collision := false, outline := true) -> MeshInstance3D:
	var instance = add_box(position, size, color, false, outline)
	instance.rotation.y = yaw
	if collision:
		var body = StaticBody3D.new()
		var shape = CollisionShape3D.new()
		var box = BoxShape3D.new()
		box.size = size
		shape.shape = box
		body.add_child(shape)
		body.position = position
		body.rotation.y = yaw
		add_child(body)
	return instance

func build_distant_structures() -> void:
	var buildings = [
		[Vector3(-31, 1.2, 45), Vector3(2.2, 2.4, 2.0)], [Vector3(-28, 1.6, 48), Vector3(2.6, 3.2, 2.3)],
		[Vector3(-25, 1.0, 46), Vector3(2.0, 2.0, 2.0)], [Vector3(-30, 1.8, 52), Vector3(2.0, 3.6, 2.4)],
		[Vector3(-25, 1.3, 54), Vector3(2.4, 2.6, 2.1)], [Vector3(-21, 1.7, 51), Vector3(2.1, 3.4, 2.3)],
		[Vector3(28, 1.1, 78), Vector3(2.8, 2.2, 2.0)], [Vector3(31, 1.2, 75), Vector3(2.0, 2.4, 2.0)],
		[Vector3(33, 1.9, 81), Vector3(2.5, 3.8, 2.2)], [Vector3(27, 1.0, 83), Vector3(2.2, 2.0, 2.0)]
	]
	for spec in buildings:
		add_box(spec[0], spec[1], STRUCTURE)
	var tower = add_box(Vector3(7, 3.2, 57), Vector3(0.18, 6.4, 0.18), STRUCTURE)
	var ring = CylinderMesh.new()
	ring.top_radius = 1.25
	ring.bottom_radius = 1.25
	ring.height = 0.12
	for y in [4.2, 4.6, 5.0]:
		var layer = MeshInstance3D.new()
		layer.mesh = ring
		layer.material_override = make_material(STRUCTURE)
		layer.position = Vector3(7, y, 57)
		add_child(layer)
		add_silhouette_outline(layer)

func build_vehicle() -> void:
	vehicle = VehicleScene.instantiate()
	vehicle.name = "PlayerVehicle"
	vehicle.position = track.points[0] + Vector3(0, 0.18, 0)
	add_child(vehicle)
	apply_paper_material(vehicle)
	add_vehicle_rear_details()

func add_vehicle_rear_details() -> void:
	var details = [
		[Vector3(0, 0.53, -0.57), Vector3(0.44, 0.014, 0.018)], [Vector3(0, 0.30, -0.60), Vector3(0.56, 0.014, 0.018)],
		[Vector3(-0.20, 0.20, -0.62), Vector3(0.10, 0.045, 0.018)], [Vector3(0.20, 0.20, -0.62), Vector3(0.10, 0.045, 0.018)],
		[Vector3(0, 0.14, -0.63), Vector3(0.18, 0.06, 0.018)]
	]
	for detail in details:
		var line = MeshInstance3D.new()
		var mesh = BoxMesh.new()
		mesh.size = detail[1]
		line.mesh = mesh
		line.material_override = make_material(Color("304a79"))
		line.position = detail[0]
		vehicle.get_node("Container").add_child(line)

func apply_paper_material(node: Node) -> void:
	if node is MeshInstance3D:
		node.material_override = make_material(STRUCTURE)
		add_silhouette_outline(node)
	for child in node.get_children():
		if child is MeshInstance3D and child.get_parent() == node and child.material_override is StandardMaterial3D:
			continue
		apply_paper_material(child)

func build_camera() -> void:
	var camera = Camera3D.new()
	camera.script = FollowCameraScript
	camera.target = vehicle
	camera.follow_height = 3.1
	camera.follow_distance = 6.2
	camera.look_ahead = 7.0
	camera.fov = 43.0
	camera.current = true
	camera.position = vehicle.position + Vector3(0, 3.1, -6.2)
	add_child(camera)

func build_hud() -> void:
	var layer = CanvasLayer.new()
	var hud = Control.new()
	hud.script = HudScript
	hud.track_points = loop_points
	hud.vehicle = vehicle
	layer.add_child(hud)
	add_child(layer)
