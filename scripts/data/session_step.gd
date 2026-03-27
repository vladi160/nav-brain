class_name SessionStep
extends Resource

## One step in a stimulation session — defines what effect, audio, and timing to use.

@export var effect_type: Globals.EffectType = Globals.EffectType.VECTION_TUNNEL
@export var audio_type: Globals.AudioType = Globals.AudioType.BINAURAL_BEAT
@export var transition_in: Globals.TransitionType = Globals.TransitionType.CROSSFADE
@export var duration_sec: float = 60.0
@export var transition_duration: float = 2.0

# Visual parameters
@export_group("Visual")
@export var effect_speed: float = 1.0
@export var effect_intensity: float = 1.0
@export var effect_color_a: Color = Color(0.1, 0.2, 0.5)
@export var effect_color_b: Color = Color(0.8, 0.9, 1.0)
@export var effect_params: Dictionary = {}

# Audio parameters
@export_group("Audio")
@export var base_frequency: float = 200.0
@export var beat_frequency: float = 10.0
@export var audio_volume_db: float = -6.0
@export var audio_fade_in: float = 1.0
@export var audio_fade_out: float = 1.0


static func create(
	p_effect: Globals.EffectType,
	p_audio: Globals.AudioType,
	p_duration: float,
	p_speed: float = 1.0,
	p_intensity: float = 1.0,
	p_base_freq: float = 200.0,
	p_beat_freq: float = 10.0,
	p_transition: Globals.TransitionType = Globals.TransitionType.CROSSFADE,
	p_transition_dur: float = 2.0,
) -> SessionStep:
	var step: SessionStep = SessionStep.new()
	step.effect_type = p_effect
	step.audio_type = p_audio
	step.duration_sec = p_duration
	step.effect_speed = p_speed
	step.effect_intensity = p_intensity
	step.base_frequency = p_base_freq
	step.beat_frequency = p_beat_freq
	step.transition_in = p_transition
	step.transition_duration = p_transition_dur
	return step

