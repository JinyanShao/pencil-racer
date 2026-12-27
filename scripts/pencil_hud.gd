class_name PencilHud extends Control

const INK := Color("314a79")
const PAPER_LINE := Color(0.35, 0.48, 0.70, 0.18)
const MAX_BAR_KMH := 100.0
var track_points: Array[Vector3] = []
var vehicle: Vehicle

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var font = ThemeDB.fallback_font
	var size = get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, size), Color(1.0, 0.96, 0.82, 0.035))
	for y in range(48, int(size.y), 42):
		draw_line(Vector2(0, y), Vector2(size.x, y), PAPER_LINE, 1.0)
	draw_line(Vector2(88, 0), Vector2(88, size.y), Color(0.70, 0.30, 0.34, 0.30), 1.0)
	draw_rect(Rect2(0, 0, size.x, 8), Color("314a79"), true)

	var map_rect := Rect2(108, size.y - 178, 86, 72)
	var track: PackedVector2Array = minimap_polyline(map_rect)
	draw_polyline(track, INK, 3.0, true)
	if track.size() > 0:
		var marker_pos: Vector2 = track[0]
		if vehicle != null:
			marker_pos = project_to_minimap(vehicle.get_vehicle_position(), map_rect)
		draw_circle(marker_pos, 4.5, INK)

	var speed_kmh := 0.0
	if vehicle != null:
		speed_kmh = vehicle.linear_velocity.length() * 3.6
	var speed_x = size.x - 170
	draw_string(font, Vector2(speed_x, size.y - 98), "%d" % roundi(speed_kmh), HORIZONTAL_ALIGNMENT_LEFT, -1, 46, INK)
	draw_string(font, Vector2(speed_x + 76, size.y - 98), "KM/H", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, INK)
	draw_line(Vector2(speed_x - 8, size.y - 65), Vector2(speed_x + 170, size.y - 65), Color(INK, 0.25), 2.0)
	var bar_ratio := clampf(speed_kmh / MAX_BAR_KMH, 0.0, 1.0)
	draw_line(Vector2(speed_x + 4, size.y - 65), Vector2(speed_x + 4 + 148.0 * bar_ratio, size.y - 65), INK, 10.0)
	draw_string(font, Vector2(speed_x - 36, size.y - 57), "ϟ", HORIZONTAL_ALIGNMENT_LEFT, -1, 25, INK)

func _track_bounds() -> Dictionary:
	var min_x := INF
	var max_x := -INF
	var min_z := INF
	var max_z := -INF
	for point in track_points:
		min_x = minf(min_x, point.x)
		max_x = maxf(max_x, point.x)
		min_z = minf(min_z, point.z)
		max_z = maxf(max_z, point.z)
	return {"min_x": min_x, "max_x": max_x, "min_z": min_z, "max_z": max_z}

func project_to_minimap(world_pos: Vector3, map_rect: Rect2) -> Vector2:
	var b := _track_bounds()
	var x := clampf(remap(world_pos.x, b.min_x, b.max_x, map_rect.position.x, map_rect.end.x), map_rect.position.x, map_rect.end.x)
	var y := clampf(remap(world_pos.z, b.min_z, b.max_z, map_rect.end.y, map_rect.position.y), map_rect.position.y, map_rect.end.y)
	return Vector2(x, y)

func minimap_polyline(map_rect: Rect2) -> PackedVector2Array:
	var result := PackedVector2Array()
	if track_points.is_empty():
		return result
	var b := _track_bounds()
	for point in track_points:
		var x = remap(point.x, b.min_x, b.max_x, map_rect.position.x, map_rect.end.x)
		var y = remap(point.z, b.min_z, b.max_z, map_rect.end.y, map_rect.position.y)
		result.append(Vector2(x, y))
	result.append(result[0])
	return result
