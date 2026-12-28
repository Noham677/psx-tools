# ps1_sky.gd: put it on a WorldEnvironment node and drop your panorama in the inspector.
extends WorldEnvironment

@export var panorama: Texture2D
## In degrees. 180 brings the middle of the image in front of a camera that looks towards -Z.
@export var turn := 180.0
@export var fog_color := Color("6f5a72")
@export_range(0.0, 0.2, 0.001) var fog_density := 0.03

func _ready() -> void:
	var mat := PanoramaSkyMaterial.new()
	mat.panorama = panorama
	mat.filter = false  # hard pixels

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = mat
	env.sky_rotation.y = deg_to_rad(turn)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.6
	env.fog_enabled = true
	env.fog_light_color = fog_color
	env.fog_density = fog_density
	env.fog_sky_affect = 0.0  # the default (1.0) paints the fog over the sky
	environment = env
