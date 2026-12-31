// CRT screen for Godot 4: bent glass, scan lines, phosphor stripes and glow.
// Put it on a full-rect ColorRect inside a CanvasLayer. By Noham677, free for any project.
shader_type canvas_item;

uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear;
/** Picture lines on the tube. 240 for a PS1 or a SNES game. */
uniform float lines : hint_range(120.0, 480.0, 1.0) = 240.0;
/** How dark the gap between two lines gets. */
uniform float scan_lines : hint_range(0.0, 1.0) = 0.6;
/** Red, green and blue stripes, one screen pixel wide. */
uniform float phosphor : hint_range(0.0, 1.0) = 0.35;
/** Sideways blur of the beam, in pixels of the old picture. */
uniform float softness : hint_range(0.0, 1.5) = 0.5;
/** Light that spreads around bright things. */
uniform float glow : hint_range(0.0, 1.0) = 0.35;
/** Bend of the glass. 0 is a flat screen. */
uniform float curve : hint_range(0.0, 0.3) = 0.1;
/** Darker corners. */
uniform float vignette : hint_range(0.0, 1.0) = 0.35;
/** Lines and stripes eat light: this gives it back. */
uniform float brightness : hint_range(0.5, 2.5) = 1.5;

vec3 to_light(vec3 c) {
	return pow(max(c, vec3(0.0)), vec3(2.2));
}

// One line of the picture, blurred sideways only, like a beam that can't switch fast enough.
vec3 beam(float x, float row, float px) {
	vec3 sum = vec3(0.0);
	float total = 0.0;
	for (int i = -2; i <= 2; i++) {
		float k = exp(-0.7 * float(i * i));
		vec2 uv = vec2(x + float(i) * 0.6 * softness * px, (row + 0.5) / lines);
		sum += to_light(textureLod(screen, clamp(uv, 0.0, 1.0), 0.0).rgb) * k;
		total += k;
	}
	return sum / total;
}

void fragment() {
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 p = SCREEN_UV * 2.0 - 1.0;
	p *= 1.0 + curve * p.yx * p.yx;
	vec2 uv = p * 0.5 + 0.5;
	float px = 1.0 / (lines * aspect);

	// The two nearest lines. A bright line is fatter than a dark one.
	float y = uv.y * lines - 0.5;
	float row = floor(y);
	float d = y - row;
	vec3 a = beam(uv.x, row, px);
	vec3 b = beam(uv.x, row + 1.0, px);
	vec3 wide_a = mix(vec3(0.34), vec3(0.62), sqrt(min(a, vec3(1.0))));
	vec3 wide_b = mix(vec3(0.34), vec3(0.62), sqrt(min(b, vec3(1.0))));
	vec3 lit = a * exp(-pow(vec3(d) / wide_a, vec3(2.0))) + b * exp(-pow(vec3(1.0 - d) / wide_b, vec3(2.0)));
	// Under 2 screen pixels per line there is no room for a gap: fade it out instead of making a moire.
	float room = smoothstep(1.6, 2.6, 1.0 / (SCREEN_PIXEL_SIZE.y * lines));
	vec3 color = mix(mix(a, b, smoothstep(0.0, 1.0, d)), lit, scan_lines * room);

	// Glow: a ring of 12 wide samples.
	vec3 halo = vec3(0.0);
	for (int i = 0; i < 12; i++) {
		float t = float(i) * 2.39996;
		float r = 1.5 + float(i) * 0.6;
		halo += to_light(textureLod(screen, clamp(uv + vec2(cos(t) * px, sin(t) / lines) * r, 0.0, 1.0), 0.0).rgb);
	}
	color += halo / 12.0 * glow * 0.6;

	float stripe = mod(floor(FRAGCOORD.x), 3.0);
	vec3 mask = vec3(stripe < 0.5 ? 1.0 : 0.0, stripe > 0.5 && stripe < 1.5 ? 1.0 : 0.0, stripe > 1.5 ? 1.0 : 0.0);
	color *= mix(vec3(1.0), mask * 1.6 + 0.4, phosphor);

	color *= brightness * (1.0 - vignette * smoothstep(0.35, 1.9, dot(p, p)));
	vec2 edge = smoothstep(vec2(0.0), vec2(0.006), uv) * smoothstep(vec2(0.0), vec2(0.006), 1.0 - uv);
	color *= mix(1.0, edge.x * edge.y, step(0.001, curve));
	COLOR = vec4(pow(clamp(color, 0.0, 1.0), vec3(1.0 / 2.2)), 1.0);
}
