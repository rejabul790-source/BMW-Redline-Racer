extends CharacterBody3D

@export var acceleration: float = 22.0
@export var reverse_power: float = 12.0
@export var max_speed: float = 48.0
@export var steering_speed: float = 1.8
@export var drag: float = 8.0

var speed: float = 0.0
var steer: float = 0.0

func _physics_process(delta: float) -> void:
    var throttle: float = Input.get_action_strength("accelerate")
    var brake_input: float = Input.get_action_strength("brake")
    var left: float = Input.get_action_strength("steer_left")
    var right: float = Input.get_action_strength("steer_right")

    if throttle > 0.0:
        speed = move_toward(speed, max_speed, acceleration * throttle * delta)
    elif brake_input > 0.0:
        speed = move_toward(speed, -max_speed * 0.25, reverse_power * brake_input * delta)
    else:
        speed = move_toward(speed, 0.0, drag * delta)

    steer = move_toward(steer, right - left, steering_speed * delta)
    var steering_factor: float = clampf(absf(speed) / 10.0, 0.0, 1.0)
    rotate_y(-steer * steering_speed * steering_factor * delta)
    var forward: Vector3 = -global_transform.basis.z
    velocity.x = forward.x * speed
    velocity.z = forward.z * speed
    velocity.y -= 24.0 * delta
    move_and_slide()
