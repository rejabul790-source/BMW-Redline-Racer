extends Node3D

const CAR_SCRIPT = preload("res://Scripts/player_car.gd")
const GOLD := Color(0.86, 0.68, 0.34)
const RED := Color(0.86, 0.035, 0.065)
const DARK := Color(0.018, 0.024, 0.035)
const EVENTS_PER_SEASON := 20
const TOTAL_EVENTS := 70

var player: CharacterBody3D
var ui: CanvasLayer
var screen: Control
var hud: Control
var speed_label: Label
var lap_label: Label
var timer_label: Label
var position_label: Label
var event_label: Label
var race_time := 0.0
var race_active := false
var race_done := false
var passed := 0
var selected_event := 1
var selected_season := 1
var credits := 500
var best_time := 0.0
var ai_cars: Array[Node3D] = []

func _ready() -> void:
    _build_world()
    _build_track()
    _build_player()
    _build_ai()
    _build_ui()
    player.set_physics_process(false)
    _show_home()

func _process(delta: float) -> void:
    if race_active and not race_done:
        race_time += delta
    if player and speed_label:
        speed_label.text = "%03d" % int(absf(player.speed) * 3.6)
    if timer_label:
        timer_label.text = _time_string(race_time)
    if race_active and not race_done:
        for i in range(ai_cars.size()):
            ai_cars[i].position.z -= (18.0 + float(i) * 3.0) * delta
            if ai_cars[i].position.z < -285.0:
                ai_cars[i].position.z = 8.0 + float(i) * 3.0
    if lap_label:
        lap_label.text = "CHECKPOINT  %02d / 08" % mini(passed, 8)
    if race_active and passed >= 8 and not race_done:
        _finish_race()

func _build_world() -> void:
    var env_node := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.018, 0.028, 0.055)
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.32, 0.38, 0.52)
    env.ambient_light_energy = 0.75
    env_node.environment = env
    add_child(env_node)
    var moon := DirectionalLight3D.new()
    moon.rotation_degrees = Vector3(-48, -25, 0)
    moon.light_color = Color(0.55, 0.66, 0.9)
    moon.light_energy = 0.65
    add_child(moon)
    var ground := MeshInstance3D.new()
    var ground_mesh := PlaneMesh.new()
    ground_mesh.size = Vector2(240, 260)
    ground.mesh = ground_mesh
    ground.position = Vector3(0, -0.48, -100)
    var ground_mat := StandardMaterial3D.new()
    ground_mat.albedo_color = Color(0.025, 0.075, 0.065)
    ground.material_override = ground_mat
    add_child(ground)
    var floor_body := StaticBody3D.new()
    floor_body.position = Vector3(0, -0.5, -100)
    var floor_collision := CollisionShape3D.new()
    var floor_shape := BoxShape3D.new()
    floor_shape.size = Vector3(240, 1.0, 260)
    floor_collision.shape = floor_shape
    floor_body.add_child(floor_collision)
    add_child(floor_body)
    for i in range(22):
        var h := randf_range(8.0, 28.0)
        var w := randf_range(5.0, 12.0)
        var building := MeshInstance3D.new()
        var box := BoxMesh.new()
        box.size = Vector3(w, h, randf_range(5.0, 10.0))
        building.mesh = box
        var side := -1.0 if i % 2 == 0 else 1.0
        building.position = Vector3(side * randf_range(22.0, 48.0), h * 0.5 - 0.3, -i * 12.0 - 12.0)
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color(0.025, 0.045, 0.075)
        mat.metallic = 0.35
        building.material_override = mat
        add_child(building)
        for row in range(3):
            var window := MeshInstance3D.new()
            var pane := BoxMesh.new()
            pane.size = Vector3(0.12, 0.45, 0.08)
            window.mesh = pane
            window.position = building.position + Vector3(-w * 0.25 + float(row) * w * 0.25, h * 0.15, box.size.z * 0.51)
            var glow := StandardMaterial3D.new()
            glow.albedo_color = GOLD
            glow.emission_enabled = true
            glow.emission = GOLD * 0.65
            window.material_override = glow
            add_child(window)

func _build_track() -> void:
    var asphalt := _material(Color(0.055, 0.065, 0.078), 0.15, 0.82)
    var edge_mat := _material(GOLD, 0.45, 0.35, true)
    var dash_mat := _material(Color(0.82, 0.84, 0.85))
    for i in range(16):
        var z := -float(i) * 18.0
        _box(Vector3(0, -0.12, z), Vector3(14, 0.22, 18.2), asphalt)
        _box(Vector3(-6.72, 0.015, z), Vector3(0.12, 0.035, 18.0), edge_mat)
        _box(Vector3(6.72, 0.015, z), Vector3(0.12, 0.035, 18.0), edge_mat)
        _box(Vector3(0, 0.015, z), Vector3(0.16, 0.035, 5.2), dash_mat)
        if i % 2 == 0:
            _box(Vector3(-7.2, 0.18, z), Vector3(0.55, 0.45, 17.8), _material(RED))
            _box(Vector3(7.2, 0.18, z), Vector3(0.55, 0.45, 17.8), _material(RED))
    for i in range(8):
        var gate_z := -14.0 - float(i) * 31.0
        _box(Vector3(-6.4, 2.1, gate_z), Vector3(0.16, 4.2, 0.16), edge_mat)
        _box(Vector3(6.4, 2.1, gate_z), Vector3(0.16, 4.2, 0.16), edge_mat)
        _box(Vector3(0, 4.15, gate_z), Vector3(12.8, 0.16, 0.16), edge_mat)
        var area := Area3D.new()
        area.position = Vector3(0, 1.6, gate_z)
        var shape_node := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = Vector3(12.0, 3.2, 1.0)
        shape_node.shape = shape
        area.add_child(shape_node)
        area.body_entered.connect(_checkpoint.bind(i))
        add_child(area)

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.name = "RedlinePlayer"
    player.set_script(CAR_SCRIPT)
    player.position = Vector3(0, 0.55, 7)
    add_child(player)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(1.9, 0.9, 3.9)
    collision.shape = shape
    player.add_child(collision)
    _build_car_model(player, RED)
    var camera := Camera3D.new()
    camera.position = Vector3(0, 4.8, 9.2)
    camera.rotation_degrees = Vector3(-19, 0, 0)
    camera.fov = 72
    camera.current = true
    player.add_child(camera)

func _build_car_model(parent: Node3D, paint: Color) -> void:
    var body_mat := _material(paint, 0.72, 0.24)
    var black := _material(Color(0.012, 0.016, 0.022), 0.25, 0.35)
    var glass := _material(Color(0.025, 0.10, 0.16), 0.55, 0.18)
    _box(Vector3(0, 0.18, 0), Vector3(1.95, 0.55, 3.9), body_mat, parent)
    _box(Vector3(0, 0.62, -0.28), Vector3(1.55, 0.58, 1.8), glass, parent)
    _box(Vector3(0, 0.95, -0.35), Vector3(1.35, 0.08, 1.45), black, parent)
    _box(Vector3(0, -0.12, -2.0), Vector3(2.05, 0.12, 0.22), black, parent)
    _box(Vector3(0, 0.58, 1.85), Vector3(2.15, 0.10, 0.18), black, parent)
    for x in [-1.0, 1.0]:
        for z in [-1.25, 1.25]:
            var wheel := MeshInstance3D.new()
            var cylinder := CylinderMesh.new()
            cylinder.top_radius = 0.39
            cylinder.bottom_radius = 0.39
            cylinder.height = 0.24
            wheel.mesh = cylinder
            wheel.rotation_degrees.z = 90
            wheel.position = Vector3(x, -0.12, z)
            wheel.material_override = black
            parent.add_child(wheel)
            var hub := MeshInstance3D.new()
            var hub_mesh := CylinderMesh.new()
            hub_mesh.top_radius = 0.19
            hub_mesh.bottom_radius = 0.19
            hub_mesh.height = 0.255
            hub.mesh = hub_mesh
            hub.rotation_degrees.z = 90
            hub.position = Vector3(x * 1.02, -0.12, z)
            hub.material_override = _material(GOLD, 0.8, 0.2)
            parent.add_child(hub)
    for x in [-0.68, 0.68]:
        _box(Vector3(x, 0.25, -1.99), Vector3(0.35, 0.18, 0.06), _material(Color(0.9, 0.95, 1.0), 0.1, 0.2, true), parent)
        _box(Vector3(x, 0.25, 1.99), Vector3(0.34, 0.16, 0.06), _material(RED, 0.1, 0.2, true), parent)

func _build_ai() -> void:
    for i in range(3):
        var rival := Node3D.new()
        rival.position = Vector3(-3.0 + float(i) * 3.0, 0.55, -2.0 - float(i) * 3.0)
        add_child(rival)
        _build_car_model(rival, [Color(0.08, 0.3, 0.72), Color(0.78, 0.78, 0.82), Color(0.08, 0.42, 0.25)][i])
        ai_cars.append(rival)

func _build_ui() -> void:
    ui = CanvasLayer.new()
    add_child(ui)
    hud = Control.new()
    hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    hud.visible = false
    ui.add_child(hud)
    var speed_panel := _panel(hud, Vector2(24, 20), Vector2(225, 112))
    speed_label = _label(speed_panel, "000", 44, Color.WHITE, Vector2(18, 6), Vector2(150, 56))
    _label(speed_panel, "KM/H     GEAR 1", 13, GOLD, Vector2(20, 67), Vector2(190, 24))
    lap_label = _label(hud, "CHECKPOINT 00 / 08", 18, GOLD, Vector2(28, 145), Vector2(280, 32))
    position_label = _label(hud, "POS  1 / 4", 18, Color.WHITE, Vector2(28, 180), Vector2(180, 30))
    var time_panel := _panel(hud, Vector2(1000, 20), Vector2(250, 76))
    timer_label = _label(time_panel, "00:00.0", 28, Color.WHITE, Vector2(12, 5), Vector2(220, 38))
    event_label = _label(hud, "EVENT 01 • NIGHT CIRCUIT", 15, GOLD, Vector2(960, 108), Vector2(285, 30))
    _touch_button(hud, "◀", Vector2(24, -142), Vector2(88, 88), "steer_left")
    _touch_button(hud, "▶", Vector2(120, -142), Vector2(88, 88), "steer_right")
    _touch_button(hud, "BRAKE", Vector2(-246, -132), Vector2(105, 86), "brake")
    _touch_button(hud, "GAS", Vector2(-128, -142), Vector2(110, 96), "accelerate", true)
    var pause := Button.new()
    pause.text = "Ⅱ"
    pause.position = Vector2(1180, 22)
    pause.size = Vector2(60, 54)
    _style_button(pause, false)
    pause.pressed.connect(_show_pause)
    hud.add_child(pause)

func _show_home() -> void:
    _show_screen("BMW REDLINE RACER", "CLASSIC LUXURY  •  3D NIGHT RACING")
    _screen_button("START CAREER", _show_seasons, true)
    _screen_button("QUICK RACE", _start_race, false)
    _screen_button("GARAGE", _show_garage, false)
    _screen_button("SETTINGS", _show_settings, false)
    _screen_footer("70 EVENTS   •   3 SEASONS   •   AI RIVALS   •   PREMIUM NIGHT CIRCUIT")

func _show_seasons() -> void:
    _show_screen("SELECT SEASON", "CHOOSE YOUR RACING CAMPAIGN")
    for s in range(1, 4):
        var season_names: Array[String] = ["", "CLASSIC ROADS", "NIGHT RUNS", "EXTREME SERIES"]
        var name: String = season_names[s]
        _screen_button("SEASON %d  •  %s  •  EVENTS %02d–%02d" % [s, name, (s - 1) * 20 + 1, mini(s * 20, 70)], func(): selected_season = s; _show_events(), s == 1)
    _screen_button("BACK", _show_home, false)

func _show_events() -> void:
    _show_screen("SEASON %d EVENTS" % selected_season, "SELECT EVENT  •  20 EVENTS PER SEASON")
    for n in range(1, 21):
        var id := (selected_season - 1) * 20 + n
        if id <= TOTAL_EVENTS:
            _screen_button("EVENT %02d  •  %s" % [id, "NIGHT CIRCUIT" if selected_season == 2 else ("EXTREME SPRINT" if selected_season == 3 else "CLASSIC COAST")], func(): selected_event = id; _start_race(), n == 1)
    _screen_button("BACK TO SEASONS", _show_seasons, false)

func _show_garage() -> void:
    _show_screen("THE GARAGE", "REDLINE PERFORMANCE COUPE")
    _screen_button("REDLINE SPORT COUPE  •  SELECTED", _show_garage, true)
    _screen_button("CREDITS  •  %d" % credits, _show_garage, false)
    _screen_button("PAINT FINISH  •  CRIMSON RED", _show_garage, false)
    _screen_button("BACK", _show_home, false)

func _show_settings() -> void:
    _show_screen("SETTINGS", "ANDROID LANDSCAPE  •  TOUCH RACING")
    _screen_button("CONTROLS  •  STEERING / BRAKE / GAS", _show_settings, true)
    _screen_button("GRAPHICS  •  3D PERFORMANCE", _show_settings, false)
    _screen_button("BACK", _show_home, false)

func _start_race() -> void:
    get_tree().paused = false
    race_active = true
    race_done = false
    race_time = 0.0
    passed = 0
    player.position = Vector3(0, 0.55, 7)
    player.rotation = Vector3.ZERO
    player.speed = 0.0
    player.set_physics_process(true)
    for i in range(ai_cars.size()):
        ai_cars[i].position = Vector3(-3.0 + float(i) * 3.0, 0.55, -2.0 - float(i) * 3.0)
    screen.visible = false
    hud.visible = true
    event_label.text = "EVENT %02d  •  NIGHT CIRCUIT" % selected_event
    position_label.text = "POS  1 / 4"

func _checkpoint(body: Node3D, index: int) -> void:
    if body == player and race_active and not race_done and index == passed:
        passed += 1

func _finish_race() -> void:
    race_done = true
    race_active = false
    player.set_physics_process(false)
    credits += 250
    best_time = race_time if best_time <= 0.0 else minf(best_time, race_time)
    hud.visible = false
    _show_screen("RACE COMPLETE", "EVENT %02d  •  TIME %s  •  +250 CREDITS" % [selected_event, _time_string(race_time)])
    _screen_button("NEXT EVENT", func(): selected_event = mini(selected_event + 1, TOTAL_EVENTS); _start_race(), true)
    _screen_button("RETRY", _start_race, false)
    _screen_button("MAIN MENU", _show_home, false)

func _show_pause() -> void:
    if not race_active:
        return
    get_tree().paused = true
    _show_screen("RACE PAUSED", "EVENT %02d  •  %s" % [selected_event, _time_string(race_time)])
    screen.process_mode = Node.PROCESS_MODE_ALWAYS
    _screen_button("RESUME", func(): get_tree().paused = false; screen.visible = false, true)
    _screen_button("RESTART", _start_race, false)
    _screen_button("QUIT TO MENU", func(): get_tree().paused = false; race_active = false; player.set_physics_process(false); hud.visible = false; _show_home(), false)

func _show_screen(title_text: String, subtitle: String) -> void:
    if screen:
        screen.queue_free()
    screen = Control.new()
    screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    screen.process_mode = Node.PROCESS_MODE_ALWAYS
    ui.add_child(screen)
    var backdrop := ColorRect.new()
    backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    backdrop.color = Color(0.008, 0.012, 0.022, 0.91)
    screen.add_child(backdrop)
    var panel := PanelContainer.new()
    panel.anchor_left = 0.19
    panel.anchor_right = 0.81
    panel.anchor_top = 0.08
    panel.anchor_bottom = 0.92
    panel.add_theme_stylebox_override("panel", _panel_style())
    screen.add_child(panel)
    var col := VBoxContainer.new()
    col.add_theme_constant_override("separation", 11)
    panel.add_child(col)
    var title := Label.new()
    title.text = title_text
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 38)
    title.add_theme_color_override("font_color", RED)
    col.add_child(title)
    var sub := Label.new()
    sub.text = subtitle
    sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    sub.add_theme_font_size_override("font_size", 15)
    sub.add_theme_color_override("font_color", GOLD)
    col.add_child(sub)
    var sep := HSeparator.new()
    col.add_child(sep)

func _screen_button(caption: String, action: Callable, primary: bool) -> void:
    var b := Button.new()
    b.text = caption
    b.custom_minimum_size = Vector2(0, 48)
    b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    _style_button(b, primary)
    b.pressed.connect(action)
    screen.get_child(1).get_child(0).add_child(b)

func _screen_footer(caption: String) -> void:
    var l := Label.new()
    l.text = caption
    l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    l.add_theme_font_size_override("font_size", 13)
    l.add_theme_color_override("font_color", GOLD)
    screen.get_child(1).get_child(0).add_child(l)

func _panel(parent: Control, pos: Vector2, size: Vector2) -> Panel:
    var p := Panel.new()
    p.position = pos
    p.size = size
    var st := StyleBoxFlat.new()
    st.bg_color = Color(0.015, 0.022, 0.034, 0.88)
    st.border_color = GOLD
    st.set_border_width_all(1)
    st.set_corner_radius_all(9)
    p.add_theme_stylebox_override("panel", st)
    parent.add_child(p)
    return p

func _label(parent: Control, text_value: String, font_size: int, color: Color, pos: Vector2, size: Vector2) -> Label:
    var l := Label.new()
    l.text = text_value
    l.position = pos
    l.size = size
    l.add_theme_font_size_override("font_size", font_size)
    l.add_theme_color_override("font_color", color)
    parent.add_child(l)
    return l

func _touch_button(parent: Control, caption: String, offset: Vector2, size: Vector2, action: String, primary := false) -> void:
    var b := Button.new()
    b.text = caption
    b.size = size
    b.anchor_left = 0.0 if offset.x >= 0.0 else 1.0
    b.anchor_right = b.anchor_left
    b.anchor_top = 1.0
    b.anchor_bottom = 1.0
    b.offset_left = offset.x
    b.offset_right = offset.x + size.x
    b.offset_top = offset.y
    b.offset_bottom = offset.y + size.y
    _style_button(b, primary)
    parent.add_child(b)
    b.button_down.connect(func(): Input.action_press(action))
    b.button_up.connect(func(): Input.action_release(action))

func _style_button(button: Button, primary: bool) -> void:
    var st := StyleBoxFlat.new()
    st.bg_color = RED if primary else Color(0.055, 0.07, 0.09)
    st.border_color = Color(1.0, 0.24, 0.20) if primary else GOLD
    st.set_border_width_all(2)
    st.set_corner_radius_all(8)
    st.content_margin_left = 14
    st.content_margin_right = 14
    button.add_theme_stylebox_override("normal", st)
    button.add_theme_stylebox_override("hover", st)
    button.add_theme_stylebox_override("pressed", st)
    button.add_theme_color_override("font_color", Color.WHITE)
    button.add_theme_font_size_override("font_size", 19)

func _panel_style() -> StyleBoxFlat:
    var st := StyleBoxFlat.new()
    st.bg_color = Color(0.018, 0.026, 0.04, 0.98)
    st.border_color = GOLD
    st.set_border_width_all(2)
    st.set_corner_radius_all(12)
    st.content_margin_left = 22
    st.content_margin_right = 22
    st.content_margin_top = 18
    st.content_margin_bottom = 18
    return st

func _material(color: Color, metallic := 0.0, roughness := 0.65, emissive := false) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.metallic = metallic
    m.roughness = roughness
    if emissive:
        m.emission_enabled = true
        m.emission = color
    return m

func _box(pos: Vector3, dimensions: Vector3, mat: Material, parent: Node3D = null) -> MeshInstance3D:
    var mesh_node := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = dimensions
    mesh_node.mesh = box
    mesh_node.position = pos
    mesh_node.material_override = mat
    if parent:
        parent.add_child(mesh_node)
    else:
        add_child(mesh_node)
    return mesh_node

func _time_string(value: float) -> String:
    var mins := int(value / 60.0)
    var secs := fmod(value, 60.0)
    return "%02d:%04.1f" % [mins, secs]
