extends VehicleBody3D
class_name AICar

@export var max_engine_force := 2600.0
@export var max_brake := 50.0
@export var max_steer := 0.48
var waypoint_offset := 0.0
var path_points: Array[Vector3] = []
var current_point_index := 0
var target_speed_kmh := 150.0
var difficulty_multiplier := 1.0
var current_lap := 1
var next_checkpoint := 0
var race_finished := false
var finish_time := -1.0
var finish_position := 0
var total_progress := 0.0

func setup_ai(points: Array[Vector3], diff_mult: float, lane_off := 0.0, _track: Track = null) -> void:
	path_points = points
	difficulty_multiplier = diff_mult
	waypoint_offset = lane_off
	max_engine_force = 2300.0 * difficulty_multiplier
	target_speed_kmh = 145.0 * difficulty_multiplier
	if not path_points.is_empty():
		global_position = path_points[0] + Vector3(waypoint_offset, 0.6, 0)

func _physics_process(delta: float) -> void:
	if path_points.size() < 2 or race_finished:
		engine_force = 0.0
		brake = 15.0
		return
	var target := path_points[current_point_index] + Vector3(waypoint_offset, 0.0, 0.0)
	var to_target := target - global_position
	to_target.y = 0.0
	if to_target.length() < 7.0:
		current_point_index = (current_point_index + 1) % path_points.size()
		total_progress += 1.0
		target = path_points[current_point_index] + Vector3(waypoint_offset, 0.0, 0.0)
		to_target = target - global_position
		to_target.y = 0.0
	var local_dir := global_transform.basis.inverse() * to_target
	var angle := atan2(local_dir.x, -local_dir.z)
	steering = move_toward(steering, clampf(angle, -max_steer, max_steer), 2.5 * delta)
	var kmh := Vector3(linear_velocity.x, 0.0, linear_velocity.z).length() * 3.6
	engine_force = max_engine_force if kmh < target_speed_kmh else 0.0
	brake = 0.0 if kmh < target_speed_kmh else max_brake * 0.35

func set_finished(race_time := -1.0, pos := 0) -> void:
	if race_finished:
		return
	race_finished = true
	finish_time = race_time
	finish_position = pos
	engine_force = 0.0
	brake = 30.0

func progress_score() -> float:
	return float(current_lap - 1) * 1000.0 + float(next_checkpoint) * 120.0 + total_progress * 5.0
