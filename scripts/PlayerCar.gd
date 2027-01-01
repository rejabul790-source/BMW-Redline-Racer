extends VehicleBody3D
class_name PlayerCar

@export var max_engine_force: float = 3500.0
@export var max_brake: float = 60.0
@export var max_steer_angle: float = 0.52
@export var max_speed_kmh: float = 260.0
@export var reverse_force: float = 1400.0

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
	var speed_ms := horizontal.length()
	var max_ms := max_speed_kmh / 3.6
	if speed_ms > max_ms:
		horizontal = horizontal.normalized() * max_ms
		linear_velocity.x = horizontal.x
		linear_velocity.z = horizontal.z
	speed_kmh = horizontal.length() * 3.6
	if not controls_enabled:
		engine_force = 0.0
		brake = 8.0
		return
	_read_inputs()
	var ratio := clampf(speed_kmh / max_speed_kmh, 0.0, 1.0)
	steering = move_toward(steering, steer_input * max_steer_angle * (1.0 - ratio * 0.65), 2.8 * delta)
	var forward := -global_transform.basis.z
	var moving_forward := horizontal.dot(forward) > 1.0
	if handbrake_input > 0.5:
		engine_force = 0.0
		brake = max_brake * 1.2
	elif touch_reverse:
		if speed_kmh > 5.0:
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
		if moving_forward:
			engine_force = 0.0
			brake = brake_input * max_brake
		else:
			engine_force = -brake_input * reverse_force * 0.7
			brake = 0.0
			is_reversing = true
	else:
		engine_force = 0.0
		brake = 4.0
		is_reversing = false
	_update_gears(delta)

func _read_inputs() -> void:
	steer_input = clampf(Input.get_axis("steer_left", "steer_right") + touch_steer, -1.0, 1.0)
	throttle_input = maxf(Input.get_action_strength("accelerate"), touch_throttle)
	brake_input = maxf(Input.get_action_strength("brake"), touch_brake)
	handbrake_input = 1.0 if touch_handbrake else 0.0

func _update_gears(delta: float) -> void:
	var thresholds := [0.0, 40.0, 85.0, 135.0, 190.0, 240.0]
	var gear := 1
	for i in range(thresholds.size()):
		if speed_kmh >= thresholds[i]:
			gear = i + 1
	current_gear = mini(gear, 6)
	var target_rpm := 900.0 + fmod(speed_kmh, 50.0) * 65.0
	if throttle_input > 0.1 and speed_kmh < 20.0:
		target_rpm = 2500.0
	rpm = lerpf(rpm, target_rpm, clampf(delta * 5.0, 0.0, 1.0))

func apply_reset(new_transform: Transform3D) -> void:
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	global_transform = new_transform
	engine_force = 0.0
	brake = 10.0
