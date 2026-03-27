class_name Globals
extends RefCounted

## Global constants, enums, and shared configuration for NavBrain.

enum EffectType {
	VECTION_TUNNEL,
	MOTION_AFTEREFFECT,
	PERIPHERAL_DRIFT,
	BINOCULAR_RIVALRY,
}

enum AudioType {
	BINAURAL_BEAT,
	ISOCHRONAL_TONE,
	PINK_NOISE,
	BROWN_NOISE,
	SILENCE,
}

enum SessionState {
	IDLE,
	PLAYING,
	PAUSED,
	TRANSITIONING,
	COMPLETED,
}

enum TransitionType {
	CUT,
	CROSSFADE,
	FADE_BLACK,
}

# Entrainment frequency bands (Hz)
const DELTA_LOW: float = 0.5
const DELTA_HIGH: float = 4.0
const THETA_LOW: float = 4.0
const THETA_HIGH: float = 8.0
const ALPHA_LOW: float = 8.0
const ALPHA_HIGH: float = 13.0
const BETA_LOW: float = 13.0
const BETA_HIGH: float = 30.0
const GAMMA_LOW: float = 30.0
const GAMMA_HIGH: float = 100.0

# Audio defaults
const SAMPLE_RATE: float = 44100.0
const AUDIO_BUFFER_LENGTH: float = 0.25

# UI colors
const COL_BG: Color = Color("0D0D1A")
const COL_SURFACE: Color = Color("1A1A2E")
const COL_SURFACE_LIGHT: Color = Color("252542")
const COL_PRIMARY: Color = Color("6C63FF")
const COL_PRIMARY_DIM: Color = Color("4A42CC")
const COL_SECONDARY: Color = Color("00D2FF")
const COL_ACCENT: Color = Color("FF6B9D")
const COL_TEXT: Color = Color("E8E8F0")
const COL_TEXT_DIM: Color = Color("8888AA")
const COL_SUCCESS: Color = Color("4ADE80")
const COL_WARNING: Color = Color("FBBF24")

# Responsive breakpoints
const MOBILE_WIDTH: int = 600
const TABLET_WIDTH: int = 1024
