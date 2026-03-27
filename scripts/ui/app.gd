extends Control

## Root application controller — manages screen navigation and session lifecycle.

enum Screen {
  MAIN_MENU,
  SESSION_BROWSER,
  SESSION_PLAYER,
  SETTINGS,
}

var _current_screen: Screen = Screen.MAIN_MENU
var _main_menu: MainMenu = null
var _session_browser: SessionBrowser = null
var _session_player: SessionPlayerUI = null
var _settings_screen: SettingsScreen = null
var _fade_rect: ColorRect = null
var _sessions: Array[SessionData] = []


func _ready() -> void:
  # Apply theme
  theme = ThemeBuilder.build()

  # Build UI layers
  _build_ui()
  _load_sessions()
  _show_screen(Screen.MAIN_MENU)
  NavLog.info("App ready. %d sessions loaded." % _sessions.size())

  # Responsive layout
  get_viewport().size_changed.connect(_on_viewport_resized)


func _build_ui() -> void:
  # Background fill
  var bg: ColorRect = ColorRect.new()
  bg.color = Globals.COL_BG
  bg.set_anchors_preset(Control.PRESET_FULL_RECT)
  bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
  add_child(bg)

  # Main Menu
  _main_menu = MainMenu.new()
  _main_menu.set_anchors_preset(Control.PRESET_FULL_RECT)
  _main_menu.navigate_to_sessions.connect(func() -> void: _transition_to(Screen.SESSION_BROWSER))
  _main_menu.navigate_to_settings.connect(func() -> void: _transition_to(Screen.SETTINGS))
  add_child(_main_menu)

  # Session Browser
  _session_browser = SessionBrowser.new()
  _session_browser.set_anchors_preset(Control.PRESET_FULL_RECT)
  _session_browser.session_selected.connect(_on_session_selected)
  _session_browser.back_pressed.connect(func() -> void: _transition_to(Screen.MAIN_MENU))
  add_child(_session_browser)

  # Session Player (fullscreen)
  _session_player = SessionPlayerUI.new()
  _session_player.set_anchors_preset(Control.PRESET_FULL_RECT)
  _session_player.session_exited.connect(func() -> void: _transition_to(Screen.SESSION_BROWSER))
  add_child(_session_player)

  # Settings
  _settings_screen = SettingsScreen.new()
  _settings_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
  _settings_screen.back_pressed.connect(func() -> void: _transition_to(Screen.MAIN_MENU))
  add_child(_settings_screen)

  # Transition overlay
  _fade_rect = ColorRect.new()
  _fade_rect.color = Color(0, 0, 0, 0)
  _fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
  _fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
  add_child(_fade_rect)


func _load_sessions() -> void:
  _sessions = PresetSessions.get_all()
  _session_browser.set_sessions(_sessions)


func _show_screen(screen: Screen) -> void:
  _main_menu.visible = screen == Screen.MAIN_MENU
  _session_browser.visible = screen == Screen.SESSION_BROWSER
  _session_player.visible = screen == Screen.SESSION_PLAYER
  _settings_screen.visible = screen == Screen.SETTINGS
  _current_screen = screen


func _transition_to(screen: Screen) -> void:
  NavLog.info("Transition -> Screen:" + str(screen))
  _fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
  var tween: Tween = create_tween()
  tween.tween_property(_fade_rect, "color:a", 1.0, 0.25).set_ease(Tween.EASE_IN)
  tween.tween_callback(_show_screen.bind(screen))
  tween.tween_property(_fade_rect, "color:a", 0.0, 0.25).set_ease(Tween.EASE_OUT)
  tween.tween_callback(func() -> void: _fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE)


func _on_session_selected(session: SessionData) -> void:
  _transition_to(Screen.SESSION_PLAYER)
  # Small delay so fade completes before session starts
  await get_tree().create_timer(0.3).timeout
  _session_player.start_session(session)
  SessionManager.start_session(session)


func _on_viewport_resized() -> void:
  _session_browser.update_columns()

  pass
