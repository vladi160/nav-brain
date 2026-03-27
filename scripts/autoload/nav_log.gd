extends Node

const LOG_FILE_PATH = "user://nav_brain.log"
var _file: FileAccess

func _ready() -> void:
	_file = FileAccess.open(LOG_FILE_PATH, FileAccess.WRITE)
	if not _file:
		push_error("Failed to open log file: " + LOG_FILE_PATH)
	info("Application started.")

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		info("Application closed.")

func info(message: String) -> void:
	_log("INFO", message)

func warn(message: String) -> void:
	_log("WARN", message)

func err(message: String) -> void:
	_log("ERR", message)
	
func _log(level: String, message: String) -> void:
	var time = Time.get_time_dict_from_system()
	var time_str = "%02d:%02d:%02d" % [time.hour, time.minute, time.second]
	var log_line = "[%s] [%s] %s" % [time_str, level, message]
	
	print(log_line)
	if _file:
		_file.store_line(log_line)
		_file.flush()
