shader_type canvas_item;

// Binocular rivalry approximation without VR. Overlays two oriented
// gratings in complementary colors at different spatial frequencies.
// The brain cannot fuse the conflicting patterns and alternates
// dominance between them, forcing hemispheric alternation.
// Uses chromatic channels (warm vs cool) to maximize rivalry.

uniform float frequency_a : hint_range(2.0, 30.0) = 8.0;
uniform float frequency_b : hint_range(2.0, 30.0) = 12.0;
uniform float angle_a : hint_range(0.0, 3.14159) = 0.785; // 45 degrees
uniform float angle_b : hint_range(0.0, 3.14159) = 2.356; // 135 degrees
uniform float intensity : hint_range(0.0, 1.0) = 0.8;
uniform float blend : hint_range(0.0, 1.0) = 0.5;
uniform float flicker_rate : hint_range(0.0, 10.0) = 0.0;
uniform float chromatic_strength : hint_range(0.0, 1.0) = 0.7;
uniform vec4 color_warm : source_color = vec4(0.85, 0.25, 0.15, 1.0);
uniform vec4 color_cool : source_color = vec4(0.15, 0.35, 0.85, 1.0);
uniform float center_dominance : hint_range(0.0, 1.0) = 0.6;
uniform float shader_time_shift : hint_range(0.0, 2.0) = 0.3;

uniform float shader_time = 0.0;
void fragment() {
	vec2 uv = (UV - 0.5) * 2.0;

	// Grating A â€” oriented lines
	float cos_a = cos(angle_a);
	float sin_a = sin(angle_a);
	float coord_a = uv.x * cos_a + uv.y * sin_a;
	float grating_a = sin(coord_a * frequency_a * TAU) * 0.5 + 0.5;

	// Grating B â€” orthogonal-ish lines at different frequency
	float cos_b = cos(angle_b);
	float sin_b = sin(angle_b);
	float coord_b = uv.x * cos_b + uv.y * sin_b;
	float grating_b = sin(coord_b * frequency_b * TAU) * 0.5 + 0.5;

	// Slow temporal modulation to bias dominance shifts
	float temporal = 0.5;
	if (shader_time_shift > 0.0) {
		temporal = sin(shader_time * shader_time_shift) * 0.3 + 0.5;
	}

	// Flicker for entrainment coupling
	float flicker = 1.0;
	if (flicker_rate > 0.0) {
		flicker = 0.75 + 0.25 * sin(shader_time * flicker_rate * TAU);
	}

	// Spatial dominance: center favors grating A, periphery favors B
	float dist = length(uv);
	float spatial_mix = smoothstep(0.0, center_dominance, dist);

	// Mix factor between the two rivalry patterns
	float rivalry_mix = mix(blend, spatial_mix, 0.6) + (temporal - 0.5) * 0.3;
	rivalry_mix = clamp(rivalry_mix, 0.0, 1.0);

	// Color each grating with opponent colors for maximum rivalry
	vec3 col_a = mix(vec3(grating_a), color_warm.rgb * grating_a, chromatic_strength);
	vec3 col_b = mix(vec3(grating_b), color_cool.rgb * grating_b, chromatic_strength);

	// Blend â€” NOT averaging, but overlapping (additive-ish) for rivalry
	vec3 col = mix(col_a, col_b, rivalry_mix) * intensity * flicker;

	// Subtle vignette
	float vig = 1.0 - smoothstep(0.7, 1.0, dist);
	col *= vig;

	COLOR = vec4(col, 1.0);
}
