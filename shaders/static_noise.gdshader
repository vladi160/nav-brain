shader_type canvas_item;

// Static noise / grain shader for the motion aftereffect phase.
// After prolonged viewing of the vection tunnel, switching to this
// static pattern causes the brain to perceive illusory expansion
// (motion aftereffect / waterfall illusion). The pattern is truly
// static — the movement is purely neural.

uniform float grain_scale : hint_range(100.0, 2000.0) = 800.0;
uniform float intensity : hint_range(0.0, 1.0) = 0.6;
uniform float base_brightness : hint_range(0.0, 0.5) = 0.12;
uniform vec4 tint : source_color = vec4(0.7, 0.7, 0.8, 1.0);
uniform float radial_gradient : hint_range(0.0, 1.0) = 0.3;
uniform float seed_offset : hint_range(0.0, 1000.0) = 0.0;

// Deterministic hash — same seed always gives same pattern (truly static)
float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx + seed_offset) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

uniform float shader_time = 0.0;
void fragment() {
	// Pixelated UV for grain
	vec2 grain_uv = floor(UV * grain_scale);

	// Static noise value (does NOT change over shader_time)
	float noise = hash(grain_uv);

	// Shape noise distribution
	noise = mix(base_brightness, noise, intensity);

	// Subtle radial gradient — slightly brighter at center
	// This helps the aftereffect: brain perceives expansion from center
	float dist = length(UV - 0.5) * 2.0;
	float radial = 1.0 - dist * radial_gradient;
	noise *= radial;

	vec3 col = tint.rgb * noise;
	COLOR = vec4(col, 1.0);
}
