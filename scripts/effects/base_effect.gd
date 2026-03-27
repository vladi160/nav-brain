class_name BaseEffect
extends ColorRect

## Base class for all visual stimulation effects.
## Each effect owns a shader material and exposes parameters.

var _material: ShaderMaterial = null
var _shader_path: String = ""
var _active: bool = false
var _shader_time: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	if _active:
		_shader_time += delta
		set_param("shader_time", _shader_time)


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = 0
	offset_top = 0
	offset_right = 0
	offset_bottom = 0
	# _shader_path is set by subclass _init before _ready fires,
	# but call setup here as a fallback if not yet done.
	if _material == null and not _shader_path.is_empty():
		_setup_shader()


func setup_now() -> void:
	## Call after add_child() to guarantee shader is ready before any set_param calls.
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = 0
	offset_top = 0
	offset_right = 0
	offset_bottom = 0
	_setup_shader()


func _setup_shader() -> void:
	if _shader_path.is_empty():
		return
	print("Loading shader: ", _shader_path)
	var shader: Shader = load(_shader_path) as Shader
	if shader == null:
		push_error("BaseEffect: Failed to load shader: " + _shader_path)
		return
	_material = ShaderMaterial.new()
	_material.shader = shader
	material = _material


func set_param(param_name: String, value: Variant) -> void:
	if _material:
		_material.set_shader_parameter(param_name, value)


func get_param(param_name: String) -> Variant:
	if _material:
		return _material.get_shader_parameter(param_name)
	return null


func apply_step(step: SessionStep) -> void:
	## Apply session step parameters to this effect. Override in subclasses.
	set_param("intensity", step.effect_intensity)
	set_param("speed", step.effect_speed)
	if step.effect_color_a != Color.BLACK:
		set_param("color_a", step.effect_color_a)
	if step.effect_color_b != Color.BLACK:
		set_param("color_b", step.effect_color_b)
	for key: String in step.effect_params:
		set_param(key, step.effect_params[key])


func activate() -> void:
	_active = true
	visible = true


func deactivate() -> void:
	_active = false
	visible = false


func is_active() -> bool:
	return _active


func fade_in(duration: float = 1.0) -> Tween:
	modulate.a = 0.0
	visible = true
	_active = true
	var tween: Tween = create_tween()
	tween.tween_property(self, "modulate:a", 1.0, duration).set_ease(Tween.EASE_IN_OUT)
	return tween


func fade_out(duration: float = 1.0) -> Tween:
	var tween: Tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, duration).set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(deactivate)
	return tween
