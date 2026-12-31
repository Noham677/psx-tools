// VHS tape for Godot 4: smeared colours, wobbling lines, tape noise and a band of static.
// Put it on a full-rect ColorRect inside a CanvasLayer. By Noham677, free for any project.
shader_type canvas_item;

uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear;
/** Picture lines on the tape. */
uniform float lines : hint_range(120.0, 480.0, 1.0) = 240.0;
/** How far the colours run to the right of things. */
uniform float smear : hint_range(0.0, 1.0) = 0.5;
/** Loss of detail sideways. */
uniform float softness : hint_range(0.0, 1.0) = 0.5;
/** Lines that don't start at the same place. */
uniform float wobble : hint_range(0.0, 1.0) = 0.3;
/** Grain, stronger in the dark. */
uniform float grain : hint_range(0.0, 1.0) = 0.25;
/** White scratches and the band of static that climbs the picture. */
uniform float tracking : hint_range(0.0, 1.0) = 0.35;
/** The torn lines at the bottom, where the heads of the recorder switch. */
uniform float torn_bottom : hint_range(0.0, 1.0) = 0.5;
/** Faded blacks and colours. */
uniform float wear : hint_range(0.0, 1.0) = 0.4;

const mat3 TO_YIQ = mat3(vec3(0.299, 0.596, 0.211), vec3(0.587, -0.274, -0.523), vec3(0.114, -0.322, 0.312));
const mat3 TO_RGB = mat3(vec3(1.0, 1.0, 1.0), vec3(0.956, -0.272, -1.106), vec3(0.621, -0.647, 1.703));

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

vec3 tape(vec2 uv) {
	return TO_YIQ * textureLod(screen, clamp(uv, 0.0, 1.0), 0.0).rgb;
}

void fragment() {
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	float px = 1.0 / (lines * aspect);
	float frame = floor(mod(TIME, 60.0) * 30.0);
	float row = floor(SCREEN_UV.y * lines);
	vec2 uv = vec2(SCREEN_UV.x, (row + 0.5) / lines);

	// Every line starts a little early or late.
	float shift = (noise(vec2(row * 0.09, frame * 0.23)) - 0.5) * 3.0 + (hash(vec2(row, frame)) - 0.5) * 0.9;
	shift *= wobble;
	// The band of static climbs the screen in about 7 seconds, then waits.
	float band_y = 1.25 - fract(TIME / 9.0) * 1.6;
	float band = tracking * smoothstep(0.09, 0.0, abs(uv.y - band_y));
	shift += band * (noise(vec2(row * 0.6, frame)) - 0.3) * 26.0;
	// The last lines are pushed to the side.
	float torn = torn_bottom * smoothstep(1.0 - 9.0 / lines, 1.0, uv.y);
	shift += torn * (26.0 + 14.0 * noise(vec2(row * 0.5, frame * 0.7)));
	uv.x += shift * px;

	// Brightness keeps some detail, colour keeps almost none and arrives late.
	vec3 c = vec3(0.0);
	float total = 0.0;
	for (int i = -2; i <= 2; i++) {
		float k = exp(-0.5 * float(i * i));
		c.x += tape(uv + vec2(float(i) * softness * px, 0.0)).x * k;
		total += k;
	}
	c.x /= total;
	float sharp = tape(uv - vec2(3.0 * px, 0.0)).x;
	c.x += (c.x - sharp) * 0.25 * softness;
	total = 0.0;
	for (int i = 0; i < 12; i++) {
		float k = exp(-0.16 * float(i));
		c.yz += tape(uv - vec2((float(i) - 1.0) * 1.3 * smear * px, 0.0)).yz * k;
		total += k;
	}
	c.yz /= total;

	// Grain on the brightness, in short dashes, and slow stains on the colour.
	vec2 g = vec2(floor(SCREEN_UV.x / px * 0.6), row);
	c.x += (hash(g + frame * vec2(17.0, 31.0)) - 0.5) * 0.28 * grain * (1.15 - c.x);
	c.yz += (vec2(noise(vec2(uv.x * 30.0, row * 0.2 + frame)), noise(vec2(uv.x * 30.0 + 40.0, row * 0.2 + frame))) - 0.5) * 0.12 * grain;
	// White scratches: short, on a few lines, and everywhere in the band.
	float dash = noise(vec2(SCREEN_UV.x / px * 0.12 + hash(vec2(row, frame)) * 90.0, row * 7.0 + frame * 3.0));
	float rare = step(1.0 - 0.012 * tracking, hash(vec2(row * 1.7, frame + 9.0)));
	c.x += smoothstep(0.72, 0.95, dash) * (rare * 0.8 + band * 1.1 + torn * 0.7);
	c.yz *= 1.0 - 0.7 * band;

	c.x = mix(c.x, 0.07 + c.x * 0.86, wear);
	c.yz *= 1.0 - 0.35 * wear;
	c += vec3(0.0, 0.012, 0.006) * wear;
	COLOR = vec4(clamp(TO_RGB * c, 0.0, 1.0), 1.0);
}
