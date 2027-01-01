extends Node
class_name GameManager

@onready var track: Track = $Track
@onready var player: PlayerCar = $Track/Car
@onready var hud: HUD = $HUD
@onready var ai_container: Node3D = $Track/AICars
const AI_CAR_SCENE := preload("res://scenes/AICar.tscn")
var save_system: SaveSystem
var ai_cars: Array[AICar] = []
var race_active := false
var race_time := 0.0
var best_lap_time := 0.0
var current_lap_start := 0.0
var final_position := 1

func _ready() -> void:
	save_system = SaveSystem.new()
	add_child(save_system)
	hud.player = player
	hud.track = track
	hud.game_manager = self
	_spawn_ai_opponents()
	track.race_finished.connect(_on_race_finished)
	track.lap_completed.connect(_on_lap_completed)
	_start_countdown()

func _start_countdown() -> void:
	race_active = false
	race_time = 0.0
	player.controls_enabled = false
	for count in [3, 2, 1]:
		hud.show_toast(str(count))
		await get_tree().create_timer(0.8).timeout
	hud.show_toast("GO!")
	player.controls_enabled = true
	race_active = true
	current_lap_start = 0.0

func _spawn_ai_opponents() -> void:
	if track.ai_path_points.size() < 2:
		push_warning("AI path needs at least two waypoints.")
		return
	var difficulty := 0.9
	var settings: Dictionary = save_system.data.get("settings", {})
	match str(settings.get("difficulty", "normal")):
		"easy": difficulty = 0.78
		"hard": difficulty = 1.08
		"expert": difficulty = 1.18
		"extreme": difficulty = 1.28
	for i in range(3):
		var ai := AI_CAR_SCENE.instantiate() as AICar
		ai_container.add_child(ai)
		ai.setup_ai(track.ai_path_points, difficulty + float(i) * 0.04, (i - 1) * 2.0, track)
		ai_cars.append(ai)

func _process(delta: float) -> void:
	if not race_active or get_tree().paused:
		return
	race_time += delta
	_update_race_positions()

func _update_race_positions() -> void:
	var player_score := float(track.current_lap - 1) * 1000.0 + float(track.next_checkpoint) * 120.0
	var position := 1
	for ai in ai_cars:
		if is_instance_valid(ai) and ai.progress_score() > player_score:
			position += 1
	final_position = position
	hud.set_position(position, ai_cars.size() + 1)

func _on_lap_completed(lap: int, total: int) -> void:
	var lap_time := race_time - current_lap_start
	if best_lap_time <= 0.0 or lap_time < best_lap_time:
		best_lap_time = lap_time
	current_lap_start = race_time
	hud.show_toast("LAP %d / %d" % [lap, total])

func _on_race_finished() -> void:
	race_active = false
	player.controls_enabled = false
	for ai in ai_cars:
		if is_instance_valid(ai):
			ai.set_finished(race_time, 0)
	_update_race_positions()
	var xp := 300
	var credits := 250
	save_system.add_rewards(xp, credits)
	save_system.mark_completed(1, race_time, best_lap_time, final_position)
	hud.show_results(race_time, best_lap_time, final_position, xp, credits)

func restart_race() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func quit_to_menu() -> void:
	restart_race()
