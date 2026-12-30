extends CharacterBody3D

@export var acceleration: float = 22.0
@export var brake_power: float = 30.0
@export var max_speed: float = 78.0
@export var steering_speed: float = 1.65
@export var drag: float = 5.5
@export var gravity: float = 24.0

var speed: float = 0.0
var steer: float = 0.0

func _physics_process(delta: float) -> void:
    var throttle := Input.get_action_strength("accelerate")
    var braking := Input.get_action_strength("brake")
    var left := Input.get_action_strength("steer_left")
    var right := Input.get_action_strength("steer_right")
    if throttle > 0.0:
        speed = move_toward(speed, max_speed, acceleration * throttle * delta)
    elif braking > 0.0:
        speed = move_toward(speed, 0.0, brake_power * braking * delta)
    else:
        speed = move_toward(speed, 0.0, drag * delta)
    steer = move_toward(steer, right - left, 4.8 * delta)
    var steering_factor := clampf(absf(speed) / 12.0, 0.0, 1.0)
    rotate_y(-steer * steering_speed * steering_factor * delta)
    var forward := -global_transform.basis.z
    velocity.x = forward.x * speed
    velocity.z = forward.z * speed
    velocity.y = -gravity * delta if not is_on_floor() else 0.0
    move_and_slide()
