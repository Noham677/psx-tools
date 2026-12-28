// ps1_dither.gdshader: 15-bit colour with the 4x4 dither of the console.
// Put it on a ColorRect that fills the screen, inside a CanvasLayer, with Mouse > Filter on Ignore.
shader_type canvas_item;

uniform sampler2D screen : hint_screen_texture, filter_nearest;
const float DITHER[16] = float[](
	-4.0, 0.0, -3.0, 1.0,
	2.0, -2.0, 3.0, -1.0,
	-3.0, 1.0, -4.0, 0.0,
	3.0, -1.0, 2.0, -2.0);

void fragment() {
	ivec2 p = ivec2(FRAGCOORD.xy) % 4;
	vec3 c = texture(screen, SCREEN_UV).rgb * 255.0 + DITHER[p.y * 4 + p.x];
	COLOR = vec4(floor(clamp(c, 0.0, 255.0) / 8.0) / 31.0, 1.0);
}
