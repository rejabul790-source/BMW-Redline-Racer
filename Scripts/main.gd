extends Node3D

const CAR_SCRIPT = preload("res://Scripts/player_car.gd")
const CHECKPOINT_COUNT := 10
var player: CharacterBody3D
var speed_label: Label
var race_label: Label
var result_label: Label
var passed_checkpoints := 0
var race_started := false
var race_finished := false
var elapsed := 0.0

func _ready() -> void:
    _make_world()
    _make_track()
    _make_car()
    _make_checkpoints()
    _make_hud()

func _process(delta: float) -> void:
    if race_started and not race_finished:
        elapsed += delta
    if player and speed_label:
        speed_label.text = "%03d km/h" % int(player.speed * 3.6)
    if race_label:
        race_label.text = "CHECKPOINTS  %02d / %02d" % [passed_checkpoints, CHECKPOINT_COUNT]
    if race_finished and result_label:
        result_label.text = "FINISH!  TIME  %05.2f s" % elapsed

func _make_world() -> void:
    var environment := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    sky.sky_material = ProceduralSkyMaterial.new()
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.68, 0.74, 0.86)
    env.ambient_light_energy = 0.65
    environment.environment = env
    add_child(environment)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_energy = 1.2
    add_child(sun)

    var ground_body := StaticBody3D.new()
    ground_body.position = Vector3(0, -0.45, -95)
    add_child(ground_body)
    var ground_mesh := MeshInstance3D.new()
    var ground := BoxMesh.new()
    ground.size = Vector3(220, 0.5, 240)
    ground_mesh.mesh = ground
    var grass := StandardMaterial3D.new()
    grass.albedo_color = Color(0.12, 0.30, 0.14)
    ground_mesh.material_override = grass
    ground_body.add_child(ground_mesh)
    var ground_shape := CollisionShape3D.new()
    var ground_box := BoxShape3D.new()
    ground_box.size = ground.size
    ground_shape.shape = ground_box
    ground_body.add_child(ground_shape)

func _make_track() -> void:
    for i in range(12):
        var road_body := StaticBody3D.new()
        road_body.position = Vector3(0, -0.08, -i * 18.0)
        add_child(road_body)

        var road := MeshInstance3D.new()
        var road_mesh := BoxMesh.new()
        road_mesh.size = Vector3(12, 0.16, 18.1)
        road.mesh = road_mesh
        var asphalt := StandardMaterial3D.new()
        asphalt.albedo_color = Color(0.105, 0.115, 0.13)
        road.material_override = asphalt
        road_body.add_child(road)

        var collision := CollisionShape3D.new()
        var road_shape := BoxShape3D.new()
        road_shape.size = road_mesh.size
        collision.shape = road_shape
        road_body.add_child(collision)

        for side in [-1, 1]:
            var line := MeshInstance3D.new()
            var line_mesh := BoxMesh.new()
            line_mesh.size = Vector3(0.12, 0.025, 18.0)
            line.mesh = line_mesh
            var line_mat := StandardMaterial3D.new()
            line_mat.albedo_color = Color(0.92, 0.92, 0.82)
            line.material_override = line_mat
            line.position = Vector3(side * 5.65, 0.095, 0)
            road_body.add_child(line)

        var stripe := MeshInstance3D.new()
        var stripe_mesh := BoxMesh.new()
        stripe_mesh.size = Vector3(0.16, 0.03, 5.0)
        stripe.mesh = stripe_mesh
        var stripe_mat := StandardMaterial3D.new()
        stripe_mat.albedo_color = Color(1.0, 0.78, 0.12)
        stripe.material_override = stripe_mat
        stripe.position = Vector3(0, 0.10, 0)
        road_body.add_child(stripe)

func _make_car() -> void:
    player = CharacterBody3D.new()
    player.name = "PlayerCar"
    player.set_script(CAR_SCRIPT)
    player.position = Vector3(0, 0.58, 7)
    add_child(player)

    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(1.65, 0.85, 3.3)
    collision.shape = shape
    player.add_child(collision)

    var body := MeshInstance3D.new()
    var body_mesh := BoxMesh.new()
    body_mesh.size = Vector3(1.8, 0.58, 3.6)
    body.mesh = body_mesh
    body.position.y = 0.18
    var red := StandardMaterial3D.new()
    red.albedo_color = Color(0.78, 0.025, 0.025)
    red.metallic = 0.55
    red.roughness = 0.28
    body.material_override = red
    player.add_child(body)

    var cabin := MeshInstance3D.new()
    var cabin_mesh := BoxMesh.new()
    cabin_mesh.size = Vector3(1.45, 0.48, 1.55)
    cabin.mesh = cabin_mesh
    cabin.position = Vector3(0, 0.66, -0.25)
    var glass := StandardMaterial3D.new()
    glass.albedo_color = Color(0.035, 0.10, 0.15)
    glass.metallic = 0.35
    cabin.material_override = glass
    player.add_child(cabin)

    for x in [-0.94, 0.94]:
        for z in [-1.05, 1.05]:
            var wheel := MeshInstance3D.new()
            var wheel_mesh := CylinderMesh.new()
            wheel_mesh.top_radius = 0.34
            wheel_mesh.bottom_radius = 0.34
            wheel_mesh.height = 0.22
            wheel.mesh = wheel_mesh
            wheel.rotation_degrees.z = 90
            wheel.position = Vector3(x, -0.10, z)
            var tire := StandardMaterial3D.new()
            tire.albedo_color = Color(0.025, 0.025, 0.03)
            wheel.material_override = tire
            player.add_child(wheel)

    var camera := Camera3D.new()
    camera.position = Vector3(0, 4.0, 8.0)
    camera.rotation_degrees = Vector3(-19, 0, 0)
    camera.current = true
    camera.fov = 75
    player.add_child(camera)

func _make_checkpoints() -> void:
    for i in range(CHECKPOINT_COUNT):
        var gate := Area3D.new()
        gate.position = Vector3(0, 1.7, -10.0 - i * 18.0)
        gate.set_meta("checkpoint_index", i)
        gate.body_entered.connect(_on_checkpoint_entered.bind(i))
        add_child(gate)

        var area_shape := CollisionShape3D.new()
        var box := BoxShape3D.new()
        box.size = Vector3(11.0, 3.4, 1.2)
        area_shape.shape = box
        gate.add_child(area_shape)

        var beam := MeshInstance3D.new()
        var beam_mesh := BoxMesh.new()
        beam_mesh.size = Vector3(11.0, 0.16, 0.16)
        beam.mesh = beam_mesh
        var gold := StandardMaterial3D.new()
        gold.albedo_color = Color(1.0, 0.66, 0.08)
        gold.emission_enabled = true
        gold.emission = Color(0.8, 0.28, 0.02)
        beam.material_override = gold
        gate.add_child(beam)

func _on_checkpoint_entered(body: Node3D, index: int) -> void:
    if body != player or race_finished or index != passed_checkpoints:
        return
    race_started = true
    passed_checkpoints += 1
    if passed_checkpoints >= CHECKPOINT_COUNT:
        race_finished = true

func _make_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)

    speed_label = Label.new()
    speed_label.position = Vector2(24, 18)
    speed_label.add_theme_font_size_override("font_size", 30)
    layer.add_child(speed_label)

    race_label = Label.new()
    race_label.position = Vector2(24, 58)
    race_label.add_theme_font_size_override("font_size", 22)
    layer.add_child(race_label)

    result_label = Label.new()
    result_label.position = Vector2(24, 100)
    result_label.add_theme_font_size_override("font_size", 26)
    result_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.2))
    layer.add_child(result_label)

    _add_touch_button(layer, "◀", Vector2(22, -150), Vector2(105, 105), "steer_left")
    _add_touch_button(layer, "▶", Vector2(138, -150), Vector2(105, 105), "steer_right")
    _add_touch_button(layer, "BRAKE", Vector2(-255, -150), Vector2(112, 105), "brake")
    _add_touch_button(layer, "GAS", Vector2(-130, -150), Vector2(112, 105), "accelerate")

func _add_touch_button(layer: CanvasLayer, caption: String, offset: Vector2, size: Vector2, action: String) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = size
    button.add_theme_font_size_override("font_size", 23)
    button.anchor_left = 0.0 if offset.x >= 0.0 else 1.0
    button.anchor_right = button.anchor_left
    button.anchor_top = 1.0
    button.anchor_bottom = 1.0
    button.offset_left = offset.x if offset.x >= 0.0 else offset.x
    button.offset_right = button.offset_left + size.x
    button.offset_top = offset.y
    button.offset_bottom = offset.y + size.y
    layer.add_child(button)
    button.button_down.connect(_on_touch_pressed.bind(action))
    button.button_up.connect(_on_touch_released.bind(action))

func _on_touch_pressed(action: String) -> void:
    Input.action_press(action)

func _on_touch_released(action: String) -> void:
    Input.action_release(action)
