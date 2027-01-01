extends Area3D
class_name Checkpoint

signal player_passed
signal ai_passed(ai: AICar)

func _ready() -> void:
	monitoring = true
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if body is PlayerCar:
		player_passed.emit()
	elif body is AICar:
		ai_passed.emit(body as AICar)
