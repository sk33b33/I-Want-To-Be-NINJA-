// Dojo / menu backdrop (art pass 5D): a night jungle painted in code — gradient sky, a moon with
// a soft halo, three layers of ridge silhouettes drifting very slowly, low mist. No textures, no
// screen reads (gl_compatibility-safe, one full-screen quad, cheap enough for Low).
shader_type canvas_item;

uniform vec3 sky_top : source_color = vec3(0.01, 0.03, 0.045);
uniform vec3 sky_bottom : source_color = vec3(0.04, 0.12, 0.13);
uniform vec3 moon_colour : source_color = vec3(0.6, 0.8, 0.75);
uniform vec2 moon_pos = vec2(0.82, 0.2);
uniform float moon_size = 0.028;
uniform float drift = 0.004;

float ridge(float x, float seed, float amp) {
	return amp * (0.55 * sin(x * 3.1 + seed) + 0.3 * sin(x * 7.3 + seed * 2.1) + 0.15 * sin(x * 15.0 + seed * 3.7));
}

void fragment() {
	vec2 uv = UV;
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec3 col = mix(sky_top, sky_bottom, pow(uv.y, 1.4));
	// Moon + halo.
	vec2 d = (uv - moon_pos) * vec2(aspect, 1.0);
	float r = length(d);
	col += moon_colour * ((1.0 - smoothstep(moon_size * 0.9, moon_size, r)) * 0.9 + exp(-r * 7.0) * 0.22);
	// Three ridge layers, nearer = darker and lower.
	for (int i = 0; i < 3; i++) {
		float fi = float(i);
		float x = uv.x * (1.0 + fi * 0.35) + TIME * drift * (1.0 + fi);
		float h = 0.62 + fi * 0.13 + ridge(x, fi * 4.3, 0.07 + fi * 0.015);
		float edge = smoothstep(h, h + 0.004, uv.y);
		vec3 tone = mix(sky_bottom * 0.9, vec3(0.0, 0.01, 0.012), 0.35 + fi * 0.3);
		col = mix(col, tone, edge);
		// Mist between layers.
		col += vec3(0.03, 0.07, 0.07) * exp(-abs(uv.y - h - 0.03) * 22.0) * 0.5;
	}
	COLOR = vec4(col, 1.0);
}
