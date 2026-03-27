extends Node

## Procedural audio engine for entrainment tones, noise, and spatial audio simulation.
## Generates binaural beats, isochronal tones, and colored noise in real-time.

signal audio_started
signal audio_stopped

var _player: AudioStreamPlayer = AudioStreamPlayer.new()
var _generator: AudioStreamGenerator = AudioStreamGenerator.new()
var _playback: AudioStreamGeneratorPlayback = null

var _active: bool = false
var _audio_type: Globals.AudioType = Globals.AudioType.SILENCE
var _base_freq: float = 200.0
var _beat_freq: float = 10.0
var _volume: float = 0.5
var _target_volume: float = 0.5
var _fade_speed: float = 1.0
var _mix_rate: float = Globals.SAMPLE_RATE

# Phase accumulators for sine generation
var _phase_left: float = 0.0
var _phase_right: float = 0.0

# Isochronal modulation
var _iso_phase: float = 0.0

# Pink noise state (Voss-McCartney)
var _pink_rows: Array[float] = []
var _pink_running_sum: float = 0.0
var _pink_index: int = 0
const PINK_OCTAVES: int = 12

# Brown noise state
var _brown_value: float = 0.0

# Distance simulation
var _distance: float = 0.0
var _target_distance: float = 0.0
var _distance_speed: float = 0.1

# Waterfall cut state
var _cutting: bool = false


func _ready() -> void:
	_generator.mix_rate = _mix_rate
	_generator.buffer_length = Globals.AUDIO_BUFFER_LENGTH
	_player.stream = _generator
	_player.bus = &"Master"
	add_child(_player)
	_init_pink_noise()


func _process(delta: float) -> void:
	if not _active:
		return

	# Volume fading
	if not is_equal_approx(_volume, _target_volume):
		_volume = move_toward(_volume, _target_volume, _fade_speed * delta)
		if _volume <= 0.001 and _target_volume <= 0.001:
			_stop_internal()
			return

	# Distance interpolation
	if not is_equal_approx(_distance, _target_distance):
		_distance = move_toward(_distance, _target_distance, _distance_speed * delta)

	_fill_buffer()


func _fill_buffer() -> void:
	if _playback == null:
		return

	var frames_available: int = _playback.get_frames_available()
	if frames_available <= 0:
		return

	var inv_rate: float = 1.0 / _mix_rate

	for i: int in range(frames_available):
		var frame: Vector2 = _generate_frame(inv_rate)
		_playback.push_frame(frame)


func _generate_frame(inv_rate: float) -> Vector2:
	match _audio_type:
		Globals.AudioType.BINAURAL_BEAT:
			return _gen_binaural(inv_rate)
		Globals.AudioType.ISOCHRONAL_TONE:
			return _gen_isochronal(inv_rate)
		Globals.AudioType.PINK_NOISE:
			return _gen_pink_noise()
		Globals.AudioType.BROWN_NOISE:
			return _gen_brown_noise()
		Globals.AudioType.SILENCE:
			return Vector2.ZERO
	return Vector2.ZERO


func _gen_binaural(inv_rate: float) -> Vector2:
	var left: float = sin(_phase_left * TAU) * _volume
	var right: float = sin(_phase_right * TAU) * _volume

	_phase_left += _base_freq * inv_rate
	_phase_right += (_base_freq + _beat_freq) * inv_rate

	if _phase_left >= 1.0:
		_phase_left -= 1.0
	if _phase_right >= 1.0:
		_phase_right -= 1.0

	# Apply distance effect (high-freq rolloff simulation via simple smoothing)
	if _distance > 0.01:
		var wet: float = clampf(_distance, 0.0, 1.0)
		left = lerpf(left, left * 0.7, wet)
		right = lerpf(right, right * 0.7, wet)

	return Vector2(left, right)


func _gen_isochronal(inv_rate: float) -> Vector2:
	var tone: float = sin(_phase_left * TAU)

	_phase_left += _base_freq * inv_rate
	if _phase_left >= 1.0:
		_phase_left -= 1.0

	# Amplitude modulation at beat frequency
	_iso_phase += _beat_freq * inv_rate
	if _iso_phase >= 1.0:
		_iso_phase -= 1.0
	var envelope: float = maxf(0.0, sin(_iso_phase * TAU))
	var sample: float = tone * envelope * _volume

	return Vector2(sample, sample)


func _gen_pink_noise() -> Vector2:
	_pink_index = (_pink_index + 1) % (1 << PINK_OCTAVES)
	var new_random: float = randf() * 2.0 - 1.0

	# Determine which rows to update
	var changed_bits: int = _pink_index ^ (_pink_index - 1) if _pink_index > 0 else (1 << PINK_OCTAVES) - 1
	for j: int in range(PINK_OCTAVES):
		if changed_bits & (1 << j):
			_pink_running_sum -= _pink_rows[j]
			_pink_rows[j] = (randf() * 2.0 - 1.0) / float(PINK_OCTAVES)
			_pink_running_sum += _pink_rows[j]

	var sample: float = (_pink_running_sum + new_random / float(PINK_OCTAVES)) * _volume
	sample = clampf(sample, -1.0, 1.0)
	return Vector2(sample, sample)


func _gen_brown_noise() -> Vector2:
	_brown_value += (randf() * 2.0 - 1.0) * 0.02
	_brown_value = clampf(_brown_value, -1.0, 1.0)
	var sample: float = _brown_value * _volume
	return Vector2(sample, sample)


func _init_pink_noise() -> void:
	_pink_rows.clear()
	_pink_running_sum = 0.0
	_pink_index = 0
	for i: int in range(PINK_OCTAVES):
		_pink_rows.append(0.0)


func _stop_internal() -> void:
	_active = false
	_player.stop()
	_playback = null
	audio_stopped.emit()


# --- Public API ---

func start(audio_type: Globals.AudioType, base_freq: float = 200.0, beat_freq: float = 10.0, volume_db: float = -6.0, fade_in: float = 0.0) -> void:
	_audio_type = audio_type
	_base_freq = base_freq
	_beat_freq = beat_freq
	_target_volume = db_to_linear(volume_db)
	_phase_left = 0.0
	_phase_right = 0.0
	_iso_phase = 0.0
	_brown_value = 0.0
	_cutting = false
	_distance = 0.0
	_target_distance = 0.0

	if fade_in > 0.0:
		_volume = 0.0
		_fade_speed = _target_volume / fade_in
	else:
		_volume = _target_volume
		_fade_speed = 1.0

	if not _player.playing:
		_player.play()
	_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback
	_active = true
	audio_started.emit()


func stop(fade_out: float = 0.0) -> void:
	if not _active:
		return
	if fade_out > 0.0:
		_fade_speed = _volume / maxf(fade_out, 0.01)
		_target_volume = 0.0
	else:
		_stop_internal()


func set_volume_db(db: float, fade_time: float = 0.0) -> void:
	_target_volume = db_to_linear(db)
	if fade_time > 0.0:
		_fade_speed = absf(_target_volume - _volume) / fade_time
	else:
		_volume = _target_volume


func set_beat_frequency(freq: float) -> void:
	_beat_freq = freq


func set_base_frequency(freq: float) -> void:
	_base_freq = freq


func set_distance(dist: float, speed: float = 0.1) -> void:
	_target_distance = clampf(dist, 0.0, 1.0)
	_distance_speed = speed


func waterfall_cut() -> void:
	## Instant silence cut — triggers the brain's fill-in response.
	_volume = 0.0
	_target_volume = 0.0
	_cutting = true
	_stop_internal()


func is_active() -> bool:
	return _active
