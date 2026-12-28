// flipbook.gdshader: plays a sprite sheet on a mesh, repeated or not.
shader_type spatial;

uniform sampler2D sheet : source_color, filter_nearest, repeat_disable;
uniform ivec2 grid = ivec2(4, 4);        // columns, rows
uniform float fps = 10.0;
uniform int first_frame = 0;             // so two TVs don't play together
uniform vec2 uv_scale = vec2(1.0);       // copies across and down
uniform float glow : hint_range(0.0, 4.0) = 0.0;

void fragment() {
	int frame = (int(TIME * fps) + first_frame) % (grid.x * grid.y);
	vec2 cell = vec2(float(frame % grid.x), float(frame / grid.x));
	vec3 c = texture(sheet, (fract(UV * uv_scale) + cell) / vec2(grid)).rgb;
	ALBEDO = c;
	EMISSION = c * glow;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
