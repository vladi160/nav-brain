class_name VectionTunnel
extends BaseEffect

## Radial optical-flow tunnel generating vection (illusory self-motion).
## Drives calming at slow speeds, alerting at fast, attention reset on reversal.


func _init() -> void:
	super()
	_shader_path = "res://shaders/vection_tunnel.gdshader"


func apply_step(step: SessionStep) -> void:
	super.apply_step(step)
	set_param("speed", step.effect_speed)
	set_param("contrast", 1.3)
	if step.beat_frequency > 0.0:
		set_param("pulse_amount", 0.12)
		set_param("pulse_freq", step.beat_frequency)
	else:
		set_param("pulse_amount", 0.0)


func set_speed(value: float) -> void:
	set_param("speed", value)


func set_spiral(value: float) -> void:
	set_param("spiral", value)


func set_ring_density(value: float) -> void:
	set_param("ring_density", value)


func reverse_direction() -> void:
	var current_speed: Variant = get_param("speed")
	if current_speed is float:
		set_param("speed", -(current_speed as float))
