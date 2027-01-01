extends Node
class_name SaveSystem

const SAVE_PATH := "user://redline_save.json"
const SAVE_BACKUP := "user://redline_save.bak.json"
var data := {"player_name":"RACER","level":1,"xp":0,"credits":500,"completed":{},"settings":{"difficulty":"normal","audio":true},"best_times":{}}

func _ready() -> void:
	load_game()

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		_try_backup()
		return
	var raw := f.get_as_text()
	f.close()
	var parsed = JSON.parse_string(raw)
	if not (parsed is Dictionary) or not _validate(parsed):
		_try_backup()
		return
	for key in data:
		if parsed.has(key):
			data[key] = parsed[key]

func _try_backup() -> void:
	if not FileAccess.file_exists(SAVE_BACKUP):
		return
	var f := FileAccess.open(SAVE_BACKUP, FileAccess.READ)
	if f == null:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary and _validate(parsed):
		for key in data:
			if parsed.has(key):
				data[key] = parsed[key]

func _validate(value: Dictionary) -> bool:
	return value.get("credits") is int and value.get("level") is int and value.get("completed") is Dictionary

func _backup_current() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var raw := f.get_as_text()
	f.close()
	var backup := FileAccess.open(SAVE_BACKUP, FileAccess.WRITE)
	if backup:
		backup.store_string(raw)
		backup.close()

func save_game() -> void:
	_backup_current()
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data, "  "))
		f.close()

func add_rewards(xp_amount: int, credits_amount: int) -> void:
	data.xp = int(data.xp) + xp_amount
	data.credits = int(data.credits) + credits_amount
	while int(data.xp) >= int(data.level) * 500:
		data.xp = int(data.xp) - int(data.level) * 500
		data.level = int(data.level) + 1
	save_game()

func mark_completed(event_id: int, time: float, lap: float, pos: int) -> void:
	var key := str(event_id)
	if not data.completed.has(key):
		data.completed[key] = {"time":time,"best_lap":lap,"pos":pos}
	else:
		var prev: Dictionary = data.completed[key]
		prev["time"] = minf(float(prev.get("time", time)), time)
		if lap > 0.0:
			var old_lap := float(prev.get("best_lap", 0.0))
			prev["best_lap"] = lap if old_lap <= 0.0 else minf(old_lap, lap)
		prev["pos"] = mini(int(prev.get("pos", pos)), pos)
		data.completed[key] = prev
	save_game()
