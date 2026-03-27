class_name MotionAftereffect
extends BaseEffect

## Static noise pattern for the motion aftereffect (MAE) phase.
## After prolonged viewing of inward tunnel, this static pattern
## appears to expand outward. The brain's motion detectors have
## been recalibrated — a measurable visual cortex reweighting.


func _init() -> void:
	super()
	_shader_path = "res://shaders/static_noise.gdshader"


func _ready() -> void:
	super._ready()


func setup_now() -> void:
	super.setup_now()
	# Randomize seed so each MAE phase looks fresh
	set_param("seed_offset", randf() * 1000.0)


func apply_step(step: SessionStep) -> void:
	set_param("intensity", step.effect_intensity)
	set_param("grain_scale", step.effect_params.get("grain_scale", 800.0))
	set_param("radial_gradient", step.effect_params.get("radial_gradient", 0.3))
	# Regenerate static pattern each time
	set_param("seed_offset", randf() * 1000.0)
