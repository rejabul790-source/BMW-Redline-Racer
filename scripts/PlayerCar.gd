extends VehicleBody3D
class_name PlayerCar

@export var max_engine_force: float = 5200.0
@export var max_brake: float = 95.0
@export var max_steer_angle: float = 0.58
@export var max_speed_kmh: float = 220.0
@export var reverse_force: float = 2600.0

var speed_kmh := 0.0
var rpm := 800.0
var current_gear := 1
var is_reversing := false
var steer_input := 0.0
var throttle_input := 0.0
var brake_input := 0.0
var handbrake_input := 0.0
var controls_enabled := true
var touch_steer := 0.0
var touch_throttle := 0.0
var touch_brake := 0.0
var touch_reverse := false
var touch_handbrake := false

func _physics_process(delta: float) -> void:
	var horizontal := Vector3(linear_velocity.x, 0.0, linear_velocity.z)
	speed_kmh = horizontal.length() * 3.6
	if not controls_enabled:
		engine_force = 0.0
		brake = 12.0
		steering = move_toward(steering, 0.0, 3.0 * delta)
		return

	_read_inputs()
	var ratio := clampf(speed_kmh / max_speed_kmh, 0.0, 1.0)
	steering = move_toward(steering, steer_input * max_steer_angle * (1.0 - ratio * 0.55), 3.5 * delta)

	var forward_speed := horizontal.dot(-global_transform.basis.z)
	if touch_handbrake or handbrake_input > 0.5:
		engine_force = 0.0
		brake = max_brake
	elif touch_reverse:
		if forward_speed > 2.0:
			engine_force = 0.0
			brake = max_brake
		else:
			engine_force = -reverse_force
			brake = 0.0
			is_reversing = true
	elif throttle_input > 0.05:
		is_reversing = false
		engine_force = throttle_input * max_engine_force if speed_kmh < max_speed_kmh else 0.0
		brake = 0.0
	elif brake_input > 0.05:
		if forward_speed > 1.5:
			engine_force = 0.0
			brake = brake_input * max_brake
		else:
			engine_force = -brake_input * reverse_force * 0.75
			brake = 0.0
			is_reversing = true
	else:
		engine_force = 0.0
		brake = 2.0
		is_reversing = false

	_update_gears(delta)

func _read_inputs() -> void:
	steer_input = clampf(Input.get_axis("steer_left", "steer_right") + touch_steer, -1.0, 1.0)
	throttle_input = maxf(Input.get_action_strength("accelerate"), touch_throttle)
	brake_input = maxf(Input.get_action_strength("brake"), touch_brake)
	handbrake_input = 1.0 if touch_handbrake else 0.0

func _update_gears(delta: float) -> void:
	var thresholds := [0.0, 35.0, 75.0, 120.0, 165.0, 205.0]
	var gear := 1
	for i in range(thresholds.size()):
		if speed_kmh >= thresholds[i]:
			gear = i + 1
	current_gear = mini(gear, 6)
	var target_rpm := 900.0 + fmod(speed_kmh, 45.0) * 70.0
	if throttle_input > 0.1 and speed_kmh < 20.0:
		target_rpm = 2600.0
	rpm = lerpf(rpm, target_rpm, clampf(delta * 5.0, 0.0, 1.0))

func apply_reset(new_transform: Transform3D) -> void:
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	global_transform = new_transform
	engine_force = 0.0
	brake = 10.0
