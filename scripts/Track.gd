extends Node3D
class_name Track

signal lap_completed(lap: int, total: int)
signal race_finished

@export var total_laps := 3
var current_lap := 1
var next_checkpoint := 0
var checkpoints: Array[Checkpoint] = []
var ai_path_points: Array[Vector3] = []

func _ready() -> void:
	for child in get_children():
		if child is Checkpoint:
			var cp := child as Checkpoint
			checkpoints.append(cp)
			cp.player_passed.connect(_on_player_checkpoint_passed.bind(cp))
			cp.ai_passed.connect(_on_ai_checkpoint_passed.bind(cp))
		elif child is Node3D and child.name == "AIPath":
			for pt in child.get_children():
				if pt is Marker3D:
					ai_path_points.append((pt as Marker3D).global_position)
	print("Track ready: %d checkpoints; %d AI waypoints" % [checkpoints.size(), ai_path_points.size()])

func _on_player_checkpoint_passed(cp: Checkpoint) -> void:
	if checkpoints.find(cp) != next_checkpoint or checkpoints.is_empty():
		return
	next_checkpoint += 1
	if next_checkpoint >= checkpoints.size():
		next_checkpoint = 0
		current_lap += 1
		if current_lap > total_laps:
			race_finished.emit()
		else:
			lap_completed.emit(current_lap, total_laps)

func _on_ai_checkpoint_passed(ai: AICar, cp: Checkpoint) -> void:
	if not is_instance_valid(ai):
		return
	var idx := checkpoints.find(cp)
	if idx != ai.next_checkpoint:
		return
	ai.next_checkpoint += 1
	if ai.next_checkpoint >= checkpoints.size():
		ai.next_checkpoint = 0
		ai.current_lap += 1
		if ai.current_lap > total_laps:
			ai.set_finished()
