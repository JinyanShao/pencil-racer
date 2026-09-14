class_name PencilFollowCamera extends Camera3D

@export var target: Vehicle
@export var follow_height := 3.3
@export var follow_distance := 7.7
@export var look_ahead := 4.2
@export var follow_speed := 8.0

func _physics_process(delta: float) -> void:
	if target == null:
		return
	var vehicle_transform = target.vehicle_model.global_transform
	# Positive drive moves this vehicle along its visual +Z axis. Keep the camera on -Z.
	var desired = vehicle_transform.origin + vehicle_transform.basis * Vector3(0.0, follow_height, -follow_distance)
	global_position = global_position.lerp(desired, minf(delta * follow_speed, 1.0))
	look_at(vehicle_transform.origin + vehicle_transform.basis.z * look_ahead, Vector3.UP)
