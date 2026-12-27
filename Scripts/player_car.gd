extends CharacterBody3D

@export var acceleration: float = 18.0
@export var reverse_power: float = 10.0
@export var max_speed: float = 42.0
@export var steering_speed: float = 1.65
@export var drag: float = 7.0
@export var gravity: float = 24.0

var speed: float = 0.0
var steer: float = 0.0

func _physics_process(delta: float) -> void:
    var throttle := Input.get_action_strength("accelerate")
    var brake_input := Input.get_action_strength("brake")
    var left := Input.get_action_strength("steer_left")
    var right := Input.get_action_strength("steer_right")

    if throttle > 0.0:
        speed = move_toward(speed, max_speed, acceleration * throttle * delta)
    elif brake_input > 0.0:
        if speed > 0.5:
            speed = move_toward(speed, 0.0, reverse_power * 2.0 * brake_input * delta)
        else:
            speed = move_toward(speed, -max_speed * 0.2, reverse_power * brake_input * delta)
    else:
        speed = move_toward(speed, 0.0, drag * delta)

    steer = move_toward(steer, right - left, steering_speed * 3.0 * delta)
    var steering_factor := clampf(absf(speed) / 8.0, 0.0, 1.0)
    rotate_y(-steer * steering_speed * steering_factor * delta)
    var forward := -global_transform.basis.z
    velocity.x = forward.x * speed
    velocity.z = forward.z * speed
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0
    move_and_slide()
