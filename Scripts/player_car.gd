extends CharacterBody3D

@export var acceleration := 22.0
@export var reverse_power := 12.0
@export var max_speed := 48.0
@export var steering_speed := 1.8
@export var drag := 8.0

var speed := 0.0
var steer := 0.0

func _physics_process(delta: float) -> void:
    var throttle := Input.get_action_strength("accelerate")
    var brake_input := Input.get_action_strength("brake")
    var left := Input.get_action_strength("steer_left")
    var right := Input.get_action_strength("steer_right")

    if throttle > 0.0:
        speed = move_toward(speed, max_speed, acceleration * throttle * delta)
    elif brake_input > 0.0:
        speed = move_toward(speed, -max_speed * 0.25, reverse_power * brake_input * delta)
    else:
        speed = move_toward(speed, 0.0, drag * delta)

    steer = move_toward(steer, right - left, steering_speed * delta)
    var steering_factor := clamp(abs(speed) / 10.0, 0.0, 1.0)
    rotate_y(-steer * steering_speed * steering_factor * delta)
    var forward := -global_transform.basis.z
    velocity.x = forward.x * speed
    velocity.z = forward.z * speed
    velocity.y -= 24.0 * delta
    move_and_slide()
