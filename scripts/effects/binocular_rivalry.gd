class_name BinocularRivalry
extends BaseEffect

## Overlapping oriented gratings in opponent colors. Without VR,
## uses spatial frequency + chromatic conflict between foveal and
## peripheral zones. The brain cannot fuse the conflicting input
## and alternates dominance — forcing hemispheric alternation.


func _init() -> void:
	super()
	_shader_path = "res://shaders/binocular_rivalry.gdshader"


func apply_step(step: SessionStep) -> void:
	super.apply_step(step)
	set_param("frequency_a", step.effect_params.get("frequency_a", 8.0))
	set_param("frequency_b", step.effect_params.get("frequency_b", 12.0))
	set_param("center_dominance", step.effect_params.get("center_dominance", 0.6))
	set_param("chromatic_strength", step.effect_params.get("chromatic_strength", 0.7))
	if step.beat_frequency > 0.0:
		set_param("flicker_rate", step.beat_frequency)
	set_param("time_shift", step.effect_params.get("time_shift", 0.3))
