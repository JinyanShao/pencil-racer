class_name AIDriver extends Node

# Autonomous driver: reads the shared centerline and submits ordinary controls.
@export var vehicle: Vehicle
var track: TrackCenterline

@export var look_ahead_distance := 16.0
@export var steering_gain := 1.35
@export var base_throttle := 0.92
@export var corner_throttle := 0.48
@export var max_steering := 0.82

var steering := 0.0
var drive := 0.0
var progress := 0.0
var lateral_distance := 0.0

func _ready() -> void:
	process_physics_priority = -100

func _physics_process(delta: float) -> void:
	if vehicle == null or track == null:
		return
	var projection = track.project(vehicle.get_vehicle_position())
	progress = projection.progress
	lateral_distance = projection.distance
	var target = track.sample_ahead(progress, look_ahead_distance)
	var model = vehicle.vehicle_model
	var local_target = model.global_transform.affine_inverse() * target
	var target_angle = atan2(local_target.x, maxf(local_target.z, 0.5))
	var desired_steering = clampf(-target_angle * steering_gain, -max_steering, max_steering)
	steering = move_toward(steering, desired_steering, delta * 2.8)
	var corner_amount = clampf(abs(desired_steering) / max_steering, 0.0, 1.0)
	drive = lerpf(base_throttle, corner_throttle, corner_amount)
	vehicle.set_control_input(steering, drive)
