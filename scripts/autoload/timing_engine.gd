extends Node

## Precision timing engine for synchronized audiovisual stimulation.
## Uses microsecond timestamps for phase-coherent entrainment.

signal beat_tick(beat_index: int, phase: float)
signal step_elapsed(step_index: int)
signal session_elapsed

var _running: bool = false
var _start_usec: int = 0
var _elapsed_usec: int = 0
var _beat_freq: float = 0.0
var _beat_phase: float = 0.0
var _last_beat_index: int = -1
var _step_durations: PackedFloat64Array = PackedFloat64Array()
var _current_step: int = 0
var _step_start_usec: int = 0


func _process(_delta: float) -> void:
	if not _running:
		return

	_elapsed_usec = Time.get_ticks_usec() - _start_usec
	var elapsed_sec: float = float(_elapsed_usec) / 1_000_000.0

	# Beat tracking for entrainment sync
	if _beat_freq > 0.0:
		_beat_phase = fmod(elapsed_sec * _beat_freq, 1.0)
		var beat_index: int = int(elapsed_sec * _beat_freq)
		if beat_index != _last_beat_index:
			_last_beat_index = beat_index
			beat_tick.emit(beat_index, _beat_phase)

	# Step tracking
	if _step_durations.size() > 0 and _current_step < _step_durations.size():
		var step_elapsed_sec: float = float(Time.get_ticks_usec() - _step_start_usec) / 1_000_000.0
		if step_elapsed_sec >= _step_durations[_current_step]:
			step_elapsed.emit(_current_step)
			_current_step += 1
			_step_start_usec = Time.get_ticks_usec()
			if _current_step >= _step_durations.size():
				session_elapsed.emit()


func start_session(step_durations: PackedFloat64Array, beat_frequency: float = 0.0) -> void:
	_step_durations = step_durations
	_beat_freq = beat_frequency
	_current_step = 0
	_last_beat_index = -1
	_beat_phase = 0.0
	_start_usec = Time.get_ticks_usec()
	_step_start_usec = _start_usec
	_running = true


func stop() -> void:
	_running = false
	_elapsed_usec = 0
	_current_step = 0
	_beat_phase = 0.0


func pause() -> void:
	_running = false


func resume() -> void:
	var paused_duration: int = Time.get_ticks_usec() - (_start_usec + _elapsed_usec)
	_start_usec += paused_duration
	_step_start_usec += paused_duration
	_running = true


func set_beat_frequency(freq: float) -> void:
	_beat_freq = freq


func get_elapsed_seconds() -> float:
	return float(_elapsed_usec) / 1_000_000.0


func get_beat_phase() -> float:
	return _beat_phase


func get_current_step() -> int:
	return _current_step


func is_running() -> bool:
	return _running


func get_step_progress() -> float:
	if _step_durations.size() == 0 or _current_step >= _step_durations.size():
		return 1.0
	var step_elapsed_sec: float = float(Time.get_ticks_usec() - _step_start_usec) / 1_000_000.0
	return clampf(step_elapsed_sec / _step_durations[_current_step], 0.0, 1.0)


func get_total_duration() -> float:
	var total: float = 0.0
	for d: float in _step_durations:
		total += d
	return total


func get_session_progress() -> float:
	var total: float = get_total_duration()
	if total <= 0.0:
		return 0.0
	return clampf(get_elapsed_seconds() / total, 0.0, 1.0)
