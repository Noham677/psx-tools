shader_type sky;
// Day, dusk and night panoramas of one place, blended. "phase": 0 = day, 1 = dusk, 2 = night.
// The script day_night_sky.gd drives it; you can also set "phase" yourself.

uniform sampler2D day_sky : source_color, filter_linear, repeat_disable;
uniform sampler2D dusk_sky : source_color, filter_linear, repeat_disable;
uniform sampler2D night_sky : source_color, filter_linear, repeat_disable;
uniform float phase : hint_range(0.0, 2.0) = 0.0;
uniform bool dither_fade = false;   // true: old-school pixel dissolve, false: smooth fade
uniform float brightness : hint_range(0.0, 4.0) = 1.0;

float bayer(ivec2 p) {   // 4x4 ordered dither, 0..1
	int x = p.x & 3, y = p.y & 3;
	int a = x ^ y;
	return (float(((a & 1) << 3) | ((y & 1) << 2) | (a & 2) | ((y & 2) >> 1)) + 0.5) / 16.0;
}

void sky() {
	vec2 uv = SKY_COORDS;
	vec2 size = vec2(textureSize(day_sky, 0));
	vec2 cell = floor(uv * size);
	if (size.x <= 1024.0) uv = (cell + 0.5) / size;   // small (PSX) panoramas: hard pixels. 4K ones: smooth
	vec3 a = phase < 1.0 ? texture(day_sky, uv).rgb : texture(dusk_sky, uv).rgb;
	vec3 b = phase < 1.0 ? texture(dusk_sky, uv).rgb : texture(night_sky, uv).rgb;
	float k = phase < 1.0 ? phase : phase - 1.0;
	if (dither_fade) {
		k = step(bayer(ivec2(cell)), k);   // one threshold per sky pixel
	}
	COLOR = mix(a, b, k) * brightness;
}
