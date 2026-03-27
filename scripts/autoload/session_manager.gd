extends Node

## Manages session lifecycle: loading, sequencing, transitions between steps.   

signal session_started(session: SessionData)
signal session_stopped
signal session_paused
signal session_resumed
signal step_changed(step_index: int, step: SessionStep)
signal session_completed
signal progress_updated(progress: float, step_progress: float, elapsed: float)  

var _current_session: SessionData = null
var _state: Globals.SessionState = Globals.SessionState.IDLE
var _current_step_index: int = 0
var _transition_tween: Tween = null


func _ready() -> void:
  process_mode = Node.PROCESS_MODE_ALWAYS
  TimingEngine.step_elapsed.connect(_on_step_elapsed)
  TimingEngine.session_elapsed.connect(_on_session_elapsed)


func _process(_delta: float) -> void:
  if _state == Globals.SessionState.PLAYING:
    progress_updated.emit(
      TimingEngine.get_session_progress(),
      TimingEngine.get_step_progress(),
      TimingEngine.get_elapsed_seconds(),
    )


func start_session(session: SessionData) -> void:
  if session == null or session.steps.size() == 0:
    NavLog.warn("start_session: invalid session (null or no steps)")
    return

  stop_session()

  _current_session = session
  _current_step_index = 0
  _state = Globals.SessionState.PLAYING

  var durations: PackedFloat64Array = session.get_step_durations()
  var first_step: SessionStep = session.steps[0]
  TimingEngine.start_session(durations, first_step.beat_frequency)

  session_started.emit(session)
  NavLog.info("Session started: " + session.title + " (" + str(session.steps.size()) + " steps)")
  _apply_step(0)


func stop_session() -> void:
  if _state == Globals.SessionState.IDLE:
    return

  TimingEngine.stop()
  AudioEngine.stop(0.5)

  if _transition_tween and _transition_tween.is_valid():
    _transition_tween.kill()
    _transition_tween = null

  _state = Globals.SessionState.IDLE
  _current_session = null
  _current_step_index = 0
  session_stopped.emit()


func pause_session() -> void:
  if _state != Globals.SessionState.PLAYING:
    return
  _state = Globals.SessionState.PAUSED
  TimingEngine.pause()
  session_paused.emit()


func resume_session() -> void:
  if _state != Globals.SessionState.PAUSED:
    return
  _state = Globals.SessionState.PLAYING
  TimingEngine.resume()
  session_resumed.emit()


func toggle_pause() -> void:
  if _state == Globals.SessionState.PLAYING:
    pause_session()
  elif _state == Globals.SessionState.PAUSED:
    resume_session()


func get_state() -> Globals.SessionState:
  return _state


func get_current_session() -> SessionData:
  return _current_session


func get_current_step() -> SessionStep:
  if _current_session == null or _current_step_index >= _current_session.steps.size():
    return null
  return _current_session.steps[_current_step_index]


func get_current_step_index() -> int:
  return _current_step_index


func _apply_step(index: int) -> void:
  if _current_session == null or index >= _current_session.steps.size():        
    return

  var step: SessionStep = _current_session.steps[index]
  _current_step_index = index

  TimingEngine.set_beat_frequency(step.beat_frequency)

  AudioEngine.start(
    step.audio_type,
    step.base_frequency,
    step.beat_frequency,
    step.audio_volume_db,
    step.audio_fade_in,
  )

  step_changed.emit(index, step)


func _on_step_elapsed(step_index: int) -> void:
  var next_index: int = step_index + 1
  if _current_session == null or next_index >= _current_session.steps.size():   
    return

  var next_step: SessionStep = _current_session.steps[next_index]

  if next_step.audio_type == Globals.AudioType.SILENCE:
    AudioEngine.waterfall_cut()
  else:
    AudioEngine.stop(next_step.transition_duration * 0.5)
    var timer: SceneTreeTimer = get_tree().create_timer(next_step.transition_duration * 0.5)
    timer.timeout.connect(_apply_step.bind(next_index))
    return

  _apply_step(next_index)


func _on_session_elapsed() -> void:
  _state = Globals.SessionState.COMPLETED
  AudioEngine.stop(2.0)
