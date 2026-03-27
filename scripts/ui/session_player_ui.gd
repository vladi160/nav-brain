class_name SessionPlayerUI
extends Control

## Fullscreen session playback — effects layer + minimal HUD overlay.
## Tap/click or press Space to toggle the control overlay.

signal session_exited

var _effect_container: Control = null
var _hud: Control = null
var _progress_bar: ProgressBar = null
var _time_label: Label = null
var _step_label: Label = null
var _title_label: Label = null
var _pause_btn: Button = null
var _stop_btn: Button = null
var _hud_visible: bool = true
var _hud_tween: Tween = null
var _auto_hide_timer: float = 0.0

# Effect instances
var _effects: Dictionary = {} # EffectType -> BaseEffect
var _active_effect: BaseEffect = null
var _transition_tween: Tween = null
var _session_active: bool = false


func _ready() -> void:
  process_mode = Node.PROCESS_MODE_ALWAYS
  _build_layout()
  _create_effects()
  visible = false
  SessionManager.step_changed.connect(_on_step_changed)
  SessionManager.progress_updated.connect(_on_progress_updated)
  SessionManager.session_completed.connect(_on_session_completed)
  SessionManager.session_paused.connect(_on_session_paused)
  SessionManager.session_resumed.connect(_on_session_resumed)


func _process(delta: float) -> void:
  if SessionManager.get_state() == Globals.SessionState.PAUSED:
    _toggle_hud(true) # Always keep visible when paused
    return
    
  if _hud_visible and _auto_hide_timer > 0.0:
    _auto_hide_timer -= delta
    if _auto_hide_timer <= 0.0:
      _toggle_hud(false)


func _input(event: InputEvent) -> void:
  if not _session_active:
    return
  
  if event is InputEventKey and event.keycode == KEY_SPACE and event.pressed and not event.echo:
    _on_pause_pressed()
    accept_event()
    return

  if event.is_action_pressed("ui_accept"):
    _on_pause_pressed()
    accept_event()
    return
    
  if event.is_action_pressed("toggle_ui"):
    _toggle_hud(!_hud_visible)
    accept_event()


func _gui_input(event: InputEvent) -> void:
  if not _session_active:
    return
  if event is InputEventMouseButton:
    var mb: InputEventMouseButton = event as InputEventMouseButton
    if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
      _toggle_hud(!_hud_visible)
      accept_event()
  elif event is InputEventScreenTouch:
    var st: InputEventScreenTouch = event as InputEventScreenTouch
    if st.pressed:
      _toggle_hud(!_hud_visible)
      accept_event()


func _build_layout() -> void:
  mouse_filter = Control.MOUSE_FILTER_PASS

  var bg: ColorRect = ColorRect.new()
  bg.color = Color.BLACK
  bg.set_anchors_preset(Control.PRESET_FULL_RECT)
  bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
  add_child(bg)

  _effect_container = ColorRect.new()
  _effect_container.color = Color(0,0,0,0)
  _effect_container.set_anchors_preset(Control.PRESET_FULL_RECT)
  _effect_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
  # Ensure the container stops processing its children when tree is paused
  _effect_container.process_mode = Node.PROCESS_MODE_PAUSABLE
  add_child(_effect_container)

  _hud = Control.new()
  _hud.set_anchors_preset(Control.PRESET_FULL_RECT)
  _hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
  add_child(_hud)

  var hud_bg: ColorRect = ColorRect.new()
  hud_bg.color = Color(0, 0, 0, 0.4)
  hud_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
  hud_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
  _hud.add_child(hud_bg)

  var top_bar: MarginContainer = MarginContainer.new()
  top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
  top_bar.add_theme_constant_override("margin_left", 24)
  top_bar.add_theme_constant_override("margin_right", 24)
  top_bar.add_theme_constant_override("margin_top", 16)
  _hud.add_child(top_bar)

  var top_hbox: HBoxContainer = HBoxContainer.new()
  top_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
  top_hbox.add_theme_constant_override("separation", 16)
  top_bar.add_child(top_hbox)

  var back_btn: Button = Button.new()
  back_btn.text = "< Back"
  back_btn.pressed.connect(_on_stop_pressed)
  top_hbox.add_child(back_btn)

  _title_label = Label.new()
  _title_label.text = "Session"
  _title_label.add_theme_font_size_override("font_size", 20)
  _title_label.add_theme_color_override("font_color", Globals.COL_TEXT)
  _title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
  top_hbox.add_child(_title_label)
  
  _time_label = Label.new()
  _time_label.text = "0:00"
  _time_label.add_theme_font_size_override("font_size", 16)
  _time_label.add_theme_color_override("font_color", Globals.COL_TEXT)
  top_hbox.add_child(_time_label)

  _step_label = Label.new()
  _step_label.text = "Step 1/1"
  _step_label.add_theme_font_size_override("font_size", 14)
  _step_label.add_theme_color_override("font_color", Globals.COL_TEXT_DIM)
  top_hbox.add_child(_step_label)

  _pause_btn = Button.new()
  _pause_btn.text = "|| Pause"
  _pause_btn.pressed.connect(_on_pause_pressed)
  top_hbox.add_child(_pause_btn)

  var bottom_bar: MarginContainer = MarginContainer.new()
  bottom_bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
  bottom_bar.add_theme_constant_override("margin_left", 24)
  bottom_bar.add_theme_constant_override("margin_right", 24)
  bottom_bar.add_theme_constant_override("margin_bottom", 24)
  bottom_bar.add_theme_constant_override("margin_top", 8)
  _hud.add_child(bottom_bar)

  _progress_bar = ProgressBar.new()
  _progress_bar.custom_minimum_size.y = 6
  _progress_bar.show_percentage = false
  _progress_bar.max_value = 1.0
  _progress_bar.value = 0.0
  var pb_bg: StyleBoxFlat = StyleBoxFlat.new()
  pb_bg.bg_color = Color(1, 1, 1, 0.15)
  pb_bg.corner_radius_top_left = 3
  pb_bg.corner_radius_top_right = 3
  pb_bg.corner_radius_bottom_left = 3
  pb_bg.corner_radius_bottom_right = 3
  var pb_fill: StyleBoxFlat = pb_bg.duplicate() as StyleBoxFlat
  pb_fill.bg_color = Globals.COL_PRIMARY
  _progress_bar.add_theme_stylebox_override("background", pb_bg)
  _progress_bar.add_theme_stylebox_override("fill", pb_fill)
  bottom_bar.add_child(_progress_bar)


func _create_effects() -> void:
  var tunnel: VectionTunnel = VectionTunnel.new()
  _effect_container.add_child(tunnel)
  tunnel.setup_now()
  tunnel.visible = false
  _effects[Globals.EffectType.VECTION_TUNNEL] = tunnel

  var mae: MotionAftereffect = MotionAftereffect.new()
  _effect_container.add_child(mae)
  mae.setup_now()
  mae.visible = false
  _effects[Globals.EffectType.MOTION_AFTEREFFECT] = mae

  var drift: PeripheralDrift = PeripheralDrift.new()
  _effect_container.add_child(drift)
  drift.setup_now()
  drift.visible = false
  _effects[Globals.EffectType.PERIPHERAL_DRIFT] = drift

  var rivalry: BinocularRivalry = BinocularRivalry.new()
  _effect_container.add_child(rivalry)
  rivalry.setup_now()
  rivalry.visible = false
  _effects[Globals.EffectType.BINOCULAR_RIVALRY] = rivalry


func start_session(session: SessionData) -> void:
  _session_active = true
  mouse_filter = Control.MOUSE_FILTER_STOP
  visible = true
  _title_label.text = session.title
  _auto_hide_timer = 3.0
  _toggle_hud(true)


func _on_step_changed(step_index: int, step: SessionStep) -> void:
  var session: SessionData = SessionManager.get_current_session()
  if session == null:
    return

  _step_label.text = "Step %d/%d" % [step_index + 1, session.steps.size()]
  var new_effect: BaseEffect = _effects.get(step.effect_type) as BaseEffect
  if new_effect == null:
    return

  if _active_effect != null and _active_effect != new_effect:
    if step.transition_in == Globals.TransitionType.CUT:
      _active_effect.deactivate()
      new_effect.apply_step(step)
      new_effect.modulate.a = 1.0
      new_effect.activate()
    else:
      if _transition_tween and _transition_tween.is_valid():
        _transition_tween.kill()
      var old: BaseEffect = _active_effect
      new_effect.apply_step(step)
      new_effect.modulate.a = 0.0
      new_effect.activate()
      _transition_tween = create_tween()
      _transition_tween.set_parallel(true)
      _transition_tween.tween_property(old, "modulate:a", 0.0, step.transition_duration)
      _transition_tween.tween_property(new_effect, "modulate:a", 1.0, step.transition_duration)
      _transition_tween.set_parallel(false)
      _transition_tween.tween_callback(old.deactivate)
  else:
    new_effect.apply_step(step)
    new_effect.modulate.a = 1.0
    new_effect.activate()

  _active_effect = new_effect


func _on_progress_updated(progress: float, _step_progress: float, elapsed: float) -> void:
  _progress_bar.value = progress
  var session: SessionData = SessionManager.get_current_session()
  if session != null:
    var remain: float = max(0.0, session.get_total_duration() - elapsed)
    var mins: int = int(remain) / 60
    var secs: int = int(remain) % 60
    _time_label.text = "-%d:%02d" % [mins, secs]


func _on_session_completed() -> void:
  _toggle_hud(true)
  _pause_btn.text = "Done"
  _pause_btn.disabled = true
  await get_tree().create_timer(3.0).timeout
  _exit_session()


func _on_session_paused() -> void:
  _pause_btn.text = "|> Resume"
  get_tree().paused = true


func _on_session_resumed() -> void:
  _pause_btn.text = "|| Pause"
  _auto_hide_timer = 3.0
  get_tree().paused = false


func _on_pause_pressed() -> void:
  SessionManager.toggle_pause()


func _on_stop_pressed() -> void:
  _exit_session()


func _exit_session() -> void:
  get_tree().paused = false
  _session_active = false
  mouse_filter = Control.MOUSE_FILTER_PASS
  SessionManager.stop_session()
  for effect: Variant in _effects.values():
    (effect as BaseEffect).deactivate()
  _active_effect = null
  visible = false
  _pause_btn.text = "|| Pause"
  _pause_btn.disabled = false
  session_exited.emit()


func _toggle_hud(show: bool) -> void:
  _hud_visible = show
  if _hud_tween and _hud_tween.is_valid():
    _hud_tween.kill()
  _hud_tween = create_tween()
  _hud_tween.tween_property(_hud, "modulate:a", 1.0 if show else 0.0, 0.3)
  if show:
    _auto_hide_timer = 5.0
