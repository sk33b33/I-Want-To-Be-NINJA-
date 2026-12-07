// Ominous dusk sky: bruised purple-teal gradient, slow storm clouds, a hidden moon glow and
// `flash` (0..1) driven by Atmosphere for distant lightning.
shader_type sky;

uniform sampler2D cloud_noise : hint_default_white, repeat_enable, filter_linear_mipmap;
uniform vec3 zenith : source_color = vec3(0.04, 0.05, 0.08);
uniform vec3 horizon : source_color = vec3(0.2, 0.23, 0.26);
uniform vec3 glow_tint : source_color = vec3(0.32, 0.2, 0.25);
uniform vec3 ground : source_color = vec3(0.02, 0.025, 0.02);
uniform vec3 moon_dir = vec3(0.4, 0.35, -0.85);
uniform vec3 flash_color : source_color = vec3(0.55, 0.6, 0.85);
uniform float flash = 0.0;
uniform float cloud_speed = 0.006;
uniform float stars = 0.7;  // 0 = none

void sky() {
	vec3 d = EYEDIR;
	float up = clamp(d.y, 0.0, 1.0);
	vec3 col = mix(horizon, zenith, pow(up, 0.55));
	// Sickly glow near the horizon.
	col += glow_tint * pow(1.0 - up, 6.0) * 0.5;
	// Clouds projected onto a dome.
	vec2 cuv = d.xz / (d.y + 0.25) * 0.35;
	float c1 = texture(cloud_noise, cuv + vec2(TIME * cloud_speed, 0.0)).r;
	float c2 = texture(cloud_noise, cuv * 2.1 - vec2(0.0, TIME * cloud_speed * 1.4)).r;
	float clouds = smoothstep(0.35, 0.8, c1 * 0.7 + c2 * 0.4) * smoothstep(-0.05, 0.25, d.y);
	vec3 m = normalize(moon_dir);
	// Stars: sparse hashed cells on the upper dome, hidden behind cloud and the moon's glare.
	if (stars > 0.0 && d.y > 0.02) {
		vec2 sp = d.xz / (d.y + 0.6) * 60.0;
		vec2 cell = floor(sp);
		float h = fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453);
		vec2 off = vec2(fract(h * 7.31), fract(h * 3.77)) - 0.5;
		float star = smoothstep(0.16, 0.0, length(fract(sp) - 0.5 - off * 0.6)) * step(0.93, h);
		star *= 0.6 + 0.4 * sin(TIME * (1.0 + h * 3.0) + h * 40.0);
		col += vec3(0.8, 0.88, 1.0) * star * stars * (1.0 - clouds) * smoothstep(0.02, 0.3, d.y);
	}
	float moon = pow(max(dot(d, m), 0.0), 900.0) * 3.0;
	float halo = pow(max(dot(d, m), 0.0), 18.0) * 0.25;
	col += vec3(0.65, 0.7, 0.8) * (moon * (1.0 - clouds) + halo);
	col = mix(col, horizon * 0.55 + glow_tint * 0.08, clouds * 0.85);
	// Moon-lit cloud edges: brightest where the cloud is thin and faces the moon.
	float edge = clouds * (1.0 - smoothstep(0.0, 0.6, clouds)) ;
	col += vec3(0.5, 0.58, 0.7) * edge * (0.25 + pow(max(dot(d, m), 0.0), 3.0) * 1.2);
	col += flash_color * flash * (0.4 + clouds * 1.6) * smoothstep(-0.1, 0.3, d.y);
	if (d.y < 0.0) {
		col = mix(col, ground, smoothstep(0.0, -0.15, d.y));
	}
	COLOR = col;
}
