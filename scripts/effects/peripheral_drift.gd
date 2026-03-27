class_name PeripheralDrift
extends BaseEffect

## Rotating-snakes-type illusion — asymmetric luminance gradients
## that appear to rotate in peripheral vision but freeze on direct
## fixation. Keeps the visual system engaged without demanding
## focused attention. Ideal for background induction phases.


func _init() -> void:
	super()
	_shader_path = "res://shaders/peripheral_drift.gdshader"


func apply_step(step: SessionStep) -> void:
	super.apply_step(step)
	set_param("scale", step.effect_params.get("scale", 10.0))
	set_param("center_fade", step.effect_params.get("center_fade", 0.15))
