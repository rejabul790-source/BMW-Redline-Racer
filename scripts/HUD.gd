extends CanvasLayer
class_name HUD

var player: PlayerCar
var track: Track
var game_manager: GameManager
var running := true
@onready var speed_label: Label = $SpeedLabel
@onready var gear_label: Label = $GearLabel
@onready var timer_label: Label = $TimerLabel
@onready var lap_label: Label = $LapLabel
@onready var pos_label: Label = $PositionLabel
@onready var toast_label: Label = $ToastLabel
@onready var controls_root: Control = $Controls
@onready var btn_left: Button = $Controls/BtnLeft
@onready var btn_right: Button = $Controls/BtnRight
@onready var btn_gas: Button = $Controls/BtnGas
@onready var btn_brake: Button = $Controls/BtnBrake
@onready var btn_rev: Button = $Controls/BtnRev
@onready var btn_pause: Button = $Controls/BtnPause
@onready var results_panel: Panel = $ResultsPanel
@onready var results_pos: Label = $ResultsPanel/ResultPos
@onready var results_time: Label = $ResultsPanel/ResultTime
@onready var results_lap: Label = $ResultsPanel/ResultBestLap
@onready var results_xp: Label = $ResultsPanel/ResultXP
@onready var results_cr: Label = $ResultsPanel/ResultCR
@onready var btn_restart: Button = $ResultsPanel/BtnRestart
@onready var btn_mainmenu: Button = $ResultsPanel/BtnMainMenu
@onready var pause_panel: Panel = $PausePanel
@onready var btn_resume: Button = $PausePanel/BtnResume
@onready var btn_restart_pause: Button = $PausePanel/BtnRestart
@onready var btn_quit_pause: Button = $PausePanel/BtnQuit

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	btn_left.button_down.connect(func(): if player: player.touch_steer = -1.0)
	btn_left.button_up.connect(func(): if player: player.touch_steer = 0.0)
	btn_right.button_down.connect(func(): if player: player.touch_steer = 1.0)
	btn_right.button_up.connect(func(): if player: player.touch_steer = 0.0)
	btn_gas.button_down.connect(func(): if player: player.touch_throttle = 1.0)
	btn_gas.button_up.connect(func(): if player: player.touch_throttle = 0.0)
	btn_brake.button_down.connect(func(): if player: player.touch_brake = 1.0)
	btn_brake.button_up.connect(func(): if player: player.touch_brake = 0.0)
	btn_rev.button_down.connect(func(): if player: player.touch_reverse = true)
	btn_rev.button_up.connect(func(): if player: player.touch_reverse = false)
	btn_pause.pressed.connect(_on_pause_pressed)
	btn_resume.pressed.connect(_on_resume_pressed)
	btn_restart_pause.pressed.connect(_on_restart_pressed)
	btn_quit_pause.pressed.connect(_on_quit_pressed)
	btn_restart.pressed.connect(_on_restart_pressed)
	btn_mainmenu.pressed.connect(_on_quit_pressed)
	results_panel.visible = false
	pause_panel.visible = false

func _process(_delta: float) -> void:
	if not running or player == null:
		return
	speed_label.text = "%03d KM/H" % int(player.speed_kmh)
	gear_label.text = "GEAR %d" % player.current_gear
	timer_label.text = format_time(game_manager.race_time if game_manager else 0.0)
	if track:
		lap_label.text = "LAP %d / %d" % [mini(track.current_lap, track.total_laps), track.total_laps]

func set_position(pos: int, total: int) -> void:
	pos_label.text = "POS %d / %d" % [pos, total]

func show_toast(msg: String) -> void:
	toast_label.text = msg
	toast_label.modulate.a = 1.0
	var tween := create_tween()
	tween.tween_interval(0.7)
	tween.tween_property(toast_label, "modulate:a", 0.0, 0.35)

func show_results(time: float, best_lap: float, pos: int, xp: int, cr: int) -> void:
	running = false
	controls_root.visible = false
	results_panel.visible = true
	results_pos.text = "POSITION %d" % pos
	results_time.text = format_time(time)
	results_lap.text = format_time(best_lap) if best_lap > 0.0 else "--:--.-"
	results_xp.text = "+%d XP" % xp
	results_cr.text = "+%d CR" % cr

func _on_pause_pressed() -> void:
	get_tree().paused = true
	pause_panel.visible = true

func _on_resume_pressed() -> void:
	get_tree().paused = false
	pause_panel.visible = false

func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_quit_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func format_time(value: float) -> String:
	var minutes := int(value) / 60
	var seconds := int(value) % 60
	var tenths := int((value - floor(value)) * 10.0)
	return "%02d:%02d.%d" % [minutes, seconds, tenths]
