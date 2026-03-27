shader_type canvas_item;

// Full-screen fade/transition overlay for smooth screen transitions.

uniform vec4 fade_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float smoothness : hint_range(0.01, 1.0) = 0.3;
uniform int mode : hint_range(0, 2) = 0; // 0 = fade, 1 = radial, 2 = sweep

uniform float shader_time = 0.0;
void fragment() {
	float alpha = 0.0;

	if (mode == 0) {
		// Simple fade
		alpha = progress;
	} else if (mode == 1) {
		// Radial wipe from center
		float dist = length(UV - 0.5) * 1.414;
		alpha = smoothstep(progress - smoothness, progress, dist);
		alpha = 1.0 - alpha;
	} else {
		// Horizontal sweep
		alpha = smoothstep(progress - smoothness, progress, UV.x);
		alpha = 1.0 - alpha;
	}

	COLOR = vec4(fade_color.rgb, alpha * fade_color.a);
}
