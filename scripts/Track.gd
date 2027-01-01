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
	_build_track_environment()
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

func _build_track_environment() -> void:
	var scenery := Node3D.new()
	scenery.name = "GeneratedScenery"
	add_child(scenery)
	var tree_mat := _material(Color(0.035, 0.19, 0.12), 0.9)
	var trunk_mat := _material(Color(0.19, 0.105, 0.065), 0.95)
	var building_mats := [
		_material(Color(0.12, 0.18, 0.27), 0.65),
		_material(Color(0.22, 0.25, 0.31), 0.55),
		_material(Color(0.08, 0.12, 0.19), 0.7)
	]
	var rng := RandomNumberGenerator.new()
	rng.seed = 45046
	for i in range(52):
		var side := -1.0 if i % 2 == 0 else 1.0
		var z := -175.0 + float(i / 2) * 7.0
		var x := side * rng.randf_range(53.0, 92.0)
		if i % 4 == 0:
			_add_box(scenery, "CityBlock_%02d" % i, Vector3(x, rng.randf_range(5.0, 13.0), z), Vector3(rng.randf_range(7.0, 13.0), rng.randf_range(10.0, 26.0), rng.randf_range(7.0, 12.0)), building_mats[i % building_mats.size()])
		else:
			_add_tree(scenery, Vector3(x, 0.0, z), trunk_mat, tree_mat, rng.randf_range(0.8, 1.5))
	for i in range(18):
		var z := -155.0 + float(i) * 12.0
		_add_light_pole(scenery, Vector3(-47.0, 0.0, z))
		_add_light_pole(scenery, Vector3(47.0, 0.0, z))
	_add_start_finish(scenery)

func _material(color: Color, rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	return m

func _add_box(parent: Node3D, node_name: String, pos: Vector3, dimensions: Vector3, mat: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh.material = mat
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.position = pos
	parent.add_child(instance)

func _add_tree(parent: Node3D, pos: Vector3, trunk_mat: Material, crown_mat: Material, scale: float) -> void:
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.22 * scale
	trunk.bottom_radius = 0.32 * scale
	trunk.height = 2.2 * scale
	trunk.material = trunk_mat
	var t := MeshInstance3D.new()
	t.mesh = trunk
	t.position = pos + Vector3(0, 1.1 * scale, 0)
	parent.add_child(t)
	var crown := SphereMesh.new()
	crown.radius = 1.25 * scale
	crown.height = 2.8 * scale
	crown.material = crown_mat
	var c := MeshInstance3D.new()
	c.mesh = crown
	c.position = pos + Vector3(0, 3.0 * scale, 0)
	parent.add_child(c)

func _add_light_pole(parent: Node3D, pos: Vector3) -> void:
	var pole := _material(Color(0.12, 0.15, 0.2), 0.4)
	_add_box(parent, "StreetLightPole", pos + Vector3(0, 3.2, 0), Vector3(0.18, 6.4, 0.18), pole)
	var lamp_mat := StandardMaterial3D.new()
	lamp_mat.albedo_color = Color(0.75, 0.88, 1.0)
	lamp_mat.emission_enabled = true
	lamp_mat.emission = Color(0.28, 0.48, 0.8)
	_add_box(parent, "StreetLightHead", pos + Vector3(0.65, 6.2, 0), Vector3(1.5, 0.18, 0.35), lamp_mat)

func _add_start_finish(parent: Node3D) -> void:
	var white := _material(Color(0.92, 0.95, 1.0), 0.7)
	for i in range(12):
		_add_box(parent, "GridMark_%02d" % i, Vector3(-8.25 + float(i) * 1.5, 0.09, 10.0), Vector3(1.35, 0.035, 1.4), white)

func _on_player_checkpoint_passed(cp: Checkpoint) -> void:
	if checkpoints.is_empty() or checkpoints.find(cp) != next_checkpoint:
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
