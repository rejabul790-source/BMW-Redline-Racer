extends Node3D

const CAR_SCRIPT = preload("res://Scripts/player_car.gd")

func _ready() -> void:
    _make_world()
    _make_track()
    _make_car()
    _make_hud()

func _make_world() -> void:
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_energy = 1.2
    add_child(sun)

    var ground := MeshInstance3D.new()
    var mesh := PlaneMesh.new()
    mesh.size = Vector2(220, 220)
    ground.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.12, 0.32, 0.16)
    ground.material_override = mat
    ground.position.y = -0.12
    add_child(ground)

func _make_track() -> void:
    for i in range(12):
        var road := MeshInstance3D.new()
        var box := BoxMesh.new()
        box.size = Vector3(12, 0.15, 18)
        road.mesh = box
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color(0.12, 0.13, 0.15)
        road.material_override = mat
        road.position = Vector3(0, 0, -i * 18.0)
        add_child(road)

        var stripe := MeshInstance3D.new()
        var stripe_mesh := BoxMesh.new()
        stripe_mesh.size = Vector3(0.18, 0.04, 6)
        stripe.mesh = stripe_mesh
        var stripe_mat := StandardMaterial3D.new()
        stripe_mat.albedo_color = Color(0.95, 0.85, 0.25)
        stripe.material_override = stripe_mat
        stripe.position = Vector3(0, 0.1, -i * 18.0)
        add_child(stripe)

func _make_car() -> void:
    var car := CharacterBody3D.new()
    car.name = "PlayerCar"
    car.set_script(CAR_SCRIPT)
    car.position = Vector3(0, 0.65, 8)
    add_child(car)

    var body_mesh := MeshInstance3D.new()
    var body_box := BoxMesh.new()
    body_box.size = Vector3(1.9, 0.65, 3.8)
    body_mesh.mesh = body_box
    var body_mat := StandardMaterial3D.new()
    body_mat.albedo_color = Color(0.78, 0.035, 0.025)
    body_mesh.material_override = body_mat
    car.add_child(body_mesh)

    var camera := Camera3D.new()
    camera.position = Vector3(0, 4.2, 8.5)
    camera.rotation_degrees = Vector3(-18, 0, 0)
    camera.current = true
    car.add_child(camera)

func _make_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var label := Label.new()
    label.name = "Help"
    label.text = "REDLINE RACER  |  W/↑ Accelerate   S/↓ Brake   A/D Steer"
    label.position = Vector2(24, 22)
    label.add_theme_font_size_override("font_size", 22)
    layer.add_child(label)
