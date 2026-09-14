class_name TrackCenterline extends RefCounted

# The sole ordered source for the playable loop, used by geometry, HUD and AI.
const POINTS: Array[Vector3] = [
	Vector3(-46, -0.18, 36), Vector3(-44, -0.18, 55), Vector3(-38, -0.18, 72),
	Vector3(-20, -0.18, 84), Vector3(2, -0.18, 83), Vector3(17, -0.18, 64),
	Vector3(28, -0.18, 43), Vector3(31, -0.18, 22), Vector3(29, -0.18, 8),
	Vector3(24, -0.18, -12), Vector3(15, -0.18, -38), Vector3(-10, -0.18, -54),
	Vector3(-28, -0.18, -62), Vector3(-47, -0.18, -45), Vector3(-55, -0.18, -25),
	Vector3(-50, -0.18, 0), Vector3(-44, -0.18, 20)
]

var points: Array[Vector3] = POINTS.duplicate()
var length := 0.0
var cumulative_lengths: Array[float] = []

func _init() -> void:
	for index in range(points.size()):
		length += points[index].distance_to(points[(index + 1) % points.size()])
		cumulative_lengths.append(length)

func project(position: Vector3) -> Dictionary:
	var best_distance := INF
	var best_progress := 0.0
	var best_point := points[0]
	var best_tangent := Vector3.FORWARD
	var traveled_before := 0.0
	for index in range(points.size()):
		var start = points[index]
		var end = points[(index + 1) % points.size()]
		var segment = end - start
		var flat_segment = Vector2(segment.x, segment.z)
		var point_offset = Vector2(position.x - start.x, position.z - start.z)
		var t = clampf(point_offset.dot(flat_segment) / flat_segment.length_squared(), 0.0, 1.0)
		var projected = start.lerp(end, t)
		var distance = Vector2(position.x - projected.x, position.z - projected.z).length()
		if distance < best_distance:
			best_distance = distance
			best_progress = (traveled_before + start.distance_to(end) * t) / length
			best_point = projected
			best_tangent = segment.normalized()
		traveled_before += start.distance_to(end)
	return {"progress": best_progress, "distance": best_distance, "point": best_point, "tangent": best_tangent}

func sample_ahead(progress: float, distance: float) -> Vector3:
	var target_distance = fposmod(progress * length + distance, length)
	var previous_cumulative := 0.0
	for index in range(points.size()):
		var current_cumulative = cumulative_lengths[index]
		if target_distance <= current_cumulative:
			var segment_length = current_cumulative - previous_cumulative
			var t = (target_distance - previous_cumulative) / segment_length
			return points[index].lerp(points[(index + 1) % points.size()], t)
		previous_cumulative = current_cumulative
	return points[0]
