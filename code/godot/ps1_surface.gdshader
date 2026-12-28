// ps1_surface.gdshader: vertex snapping, texture warp and hard pixels.
shader_type spatial;
render_mode vertex_lighting, specular_disabled;

uniform sampler2D albedo_texture : source_color, filter_nearest, repeat_enable;
uniform vec2 snap_grid = vec2(160.0, 120.0); // half of 320 x 240
varying vec3 warped_uv;

void vertex() {
	vec4 clip = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
	clip.xy = floor(clip.xy / clip.w * snap_grid + 0.5) / snap_grid * clip.w; // snapping
	POSITION = clip;
	warped_uv = vec3(UV * clip.w, clip.w); // cancels the perspective correction
}

void fragment() {
	ALBEDO = texture(albedo_texture, warped_uv.xy / warped_uv.z).rgb;
}
