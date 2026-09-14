class_name PlayerDriver extends Node

@export var vehicle: Vehicle

func _ready() -> void:
	process_physics_priority = -100
	if vehicle == null:
		vehicle = get_parent() as Vehicle

func _physics_process(_delta: float) -> void:
	vehicle.set_control_input(
		Input.get_axis("left", "right"),
		Input.get_axis("back", "forward")
	)
