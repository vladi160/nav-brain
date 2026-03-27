shader_type canvas_item;

// Radial optical-flow tunnel that induces vection (illusory self-motion).
// Logarithmic depth + spiral produces strong motion-in-depth percept.
// Speed > 0 = inward flow (calming), < 0 = outward (alerting).
// Sudden speed reversal â†’ perceptual shock / attention reset.

uniform float speed : hint_range(-3.0, 3.0) = 1.0;
uniform float ring_density : hint_range(4.0, 50.0) = 16.0;
uniform float spiral : hint_range(0.0, 4.0) = 0.8;
uniform float intensity : hint_range(0.0, 1.5) = 1.0;
uniform float contrast : hint_range(0.3, 2.5) = 1.3;
uniform vec4 color_a : source_color = vec4(0.01, 0.01, 0.04, 1.0);
uniform vec4 color_b : source_color = vec4(0.18, 0.12, 0.30, 1.0);
uniform float pulse_amount : hint_range(0.0, 0.5) = 0.0;
uniform float pulse_freq : hint_range(0.0, 20.0) = 10.0;
uniform float vignette_inner : hint_range(0.0, 0.5) = 0.08;
uniform float vignette_outer : hint_range(0.3, 1.2) = 0.85;
uniform float shader_time_scale : hint_range(0.0, 5.0) = 1.0;

uniform float shader_time = 0.0;
void fragment() {
	vec2 uv = (UV - 0.5) * 2.0;
	float dist = length(uv);
	float angle = atan(uv.y, uv.x);

	// Logarithmic mapping gives depth illusion (center = far, edge = near)
	float log_dist = log2(max(dist, 0.001)) * 2.5;

	float t = shader_time * speed * shader_time_scale;

	// Primary concentric pattern with spiral component
	float p1 = sin(log_dist * ring_density - t * 5.0 + angle * spiral);

	// Secondary layer at different frequency for richness
	float p2 = sin(log_dist * ring_density * 0.6 - t * 3.2 + angle * spiral * 0.6) * 0.4;

	// Tertiary fine detail
	float p3 = sin(log_dist * ring_density * 2.1 - t * 8.0 - angle * spiral * 0.3) * 0.15;

	float pattern = (p1 + p2 + p3) / 1.55;

	// Apply contrast
	pattern = clamp(pattern * contrast, -1.0, 1.0);

	// Entrainment pulse â€” brightness modulation at beat frequency
	float pulse = 1.0;
	if (pulse_amount > 0.0) {
		pulse = 1.0 - pulse_amount + pulse_amount * (0.5 + 0.5 * sin(shader_time * pulse_freq * TAU));
	}

	float mix_factor = pattern * 0.5 + 0.5;
	vec4 col = mix(color_a, color_b, mix_factor) * intensity * pulse;

	// Vignette â€” immersive darkening at edges, subtle center fade
	float vig = smoothstep(vignette_inner, vignette_inner + 0.15, dist)
			  * (1.0 - smoothstep(vignette_outer - 0.1, vignette_outer, dist));
	col.rgb *= vig;
	col.a = 1.0;

	COLOR = col;
}
