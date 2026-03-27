shader_type canvas_item;

// Peripheral drift illusion — static patterns that appear to rotate
// in peripheral vision but freeze when directly fixated. Based on the
// "Rotating Snakes" principle: asymmetric luminance steps create
// direction-selective motion signals in retinal periphery.
// Engages visual system without demanding focal attention.

uniform float scale : hint_range(2.0, 24.0) = 10.0;
uniform float intensity : hint_range(0.0, 1.0) = 0.85;
uniform float rotation_offset : hint_range(0.0, 6.28) = 0.0;
uniform float cell_size_variation : hint_range(0.0, 1.0) = 0.3;
uniform vec4 color_black : source_color = vec4(0.0, 0.0, 0.02, 1.0);
uniform vec4 color_dark : source_color = vec4(0.22, 0.18, 0.28, 1.0);
uniform vec4 color_light : source_color = vec4(0.65, 0.58, 0.75, 1.0);
uniform vec4 color_white : source_color = vec4(0.95, 0.92, 0.98, 1.0);
uniform float center_fade : hint_range(0.0, 0.5) = 0.15;

// Hash function for per-cell randomness
float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

uniform float shader_time = 0.0;
void fragment() {
	vec2 uv = UV * scale;

	// Grid cells
	vec2 cell_id = floor(uv);
	vec2 local = fract(uv) - 0.5; // centered [-0.5, 0.5]

	// Per-cell direction: alternating CW/CCW based on checkerboard
	float cell_dir = mod(cell_id.x + cell_id.y, 2.0) * 2.0 - 1.0;

	// Per-cell random rotation offset
	float cell_hash = hash21(cell_id);
	float base_angle = cell_hash * TAU + rotation_offset;

	// Polar coordinates within cell
	float r = length(local);
	float theta = atan(local.y, local.x) + base_angle;

	// The asymmetric luminance sequence: black → dark → white → light
	// This specific asymmetry (large jump dark→white, small jump white→light→black)
	// creates directional motion signal in peripheral retinal processing.
	float sector = mod(theta * cell_dir / TAU + 1.0, 1.0);
	float phase = sector * 4.0;

	vec4 col;
	if (phase < 1.0) {
		col = mix(color_black, color_dark, smoothstep(0.0, 1.0, phase));
	} else if (phase < 2.0) {
		col = mix(color_dark, color_white, smoothstep(0.0, 1.0, phase - 1.0));
	} else if (phase < 3.0) {
		col = mix(color_white, color_light, smoothstep(0.0, 1.0, phase - 2.0));
	} else {
		col = mix(color_light, color_black, smoothstep(0.0, 1.0, phase - 3.0));
	}

	// Circular mask per cell — clean disc shape
	float disc = smoothstep(0.48, 0.42, r);

	// Ring structure for extra visual complexity
	float ring = smoothstep(0.15, 0.18, r) * smoothstep(0.42, 0.38, r);

	col.rgb *= ring * intensity;
	col.a = disc;

	// Fade out center of screen so foveal vision sees less motion
	// (peripheral drift only works in peripheral vision)
	vec2 screen_uv = UV - 0.5;
	float center_dist = length(screen_uv);
	float center_mask = smoothstep(center_fade, center_fade + 0.2, center_dist);
	col.rgb *= mix(0.3, 1.0, center_mask);

	COLOR = col;
}
