@tool
class_name DayNightSky
extends WorldEnvironment
## Day/night cycle for skies that come as day, dusk and night (Godot 4).
## 1. Add this script to a WorldEnvironment node.  2. Drop the 3 panoramas of one place in Day, Dusk and Night.  3. Press play.

signal night_started  ## The sky turns dark: switch the lamps on, wake the monsters up.
signal night_ended

@export var day: Texture2D: set = _set_day
@export var dusk: Texture2D: set = _set_dusk
@export var night: Texture2D: set = _set_night
@export_range(0.0, 24.0, 0.01) var hour := 17.0: set = _set_hour
## Real minutes for one full day. 0 stops the clock: set "hour" yourself, for example when the player finds a key.
@export var minutes_per_day := 4.0
## Off: smooth fade. On: old-school pixel dissolve between two skies.
@export var dither_fade := false: set = _set_dither
## Turns the sky around. At 180, the centre of the picture is in front (-Z).
@export_range(0.0, 360.0) var sky_turn := 180.0: set = _set_turn
## Fog and ambient light take the colour of the horizon.
@export var drive_fog_and_ambient := true
@export var ambient_energy := Vector3(1.0, 0.7, 0.45)  ## day, dusk, night
## Optional: a DirectionalLight3D that dims with the sky.
@export var sun: DirectionalLight3D
@export var sun_energy := Vector3(1.0, 0.4, 0.05)      ## day, dusk, night

const NIGHT_ENDS := 5.0
const DAWN := 6.5
const DAY_STARTS := 8.0
const DAY_ENDS := 17.0
const DUSK := 18.5
const NIGHT_STARTS := 20.0

var _material := ShaderMaterial.new()
var _horizon: Array[Color] = [Color.GRAY, Color.GRAY, Color.BLACK]
var _was_night := false


func _ready() -> void:
	_material.shader = load(get_script().resource_path.get_base_dir().path_join("day_night_sky.gdshader"))
	if environment == null:
		environment = Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.fog_sky_affect = 0.0  # the default (1.0) lets the fog hide the sky
	var sky := Sky.new()
	sky.sky_material = _material
	sky.radiance_size = Sky.RADIANCE_SIZE_32
	environment.sky = sky
	_set_turn(sky_turn)
	_set_day(day)
	_set_dusk(dusk)
	_set_night(night)
	_set_dither(dither_fade)
	_was_night = is_night()
	_apply()


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or minutes_per_day <= 0.0:
		return
	hour = fmod(hour + delta * 24.0 / (minutes_per_day * 60.0), 24.0)


## 0 = day, 1 = dusk or dawn, 2 = night.
func phase() -> float:
	if hour < NIGHT_ENDS or hour >= NIGHT_STARTS:
		return 2.0
	if hour < DAWN:
		return 2.0 - smoothstep(NIGHT_ENDS, DAWN, hour)
	if hour < DAY_STARTS:
		return 1.0 - smoothstep(DAWN, DAY_STARTS, hour)
	if hour < DAY_ENDS:
		return 0.0
	if hour < DUSK:
		return smoothstep(DAY_ENDS, DUSK, hour)
	return 1.0 + smoothstep(DUSK, NIGHT_STARTS, hour)


func is_night() -> bool:
	return phase() > 1.5


func _apply() -> void:
	var p := phase()
	_material.set_shader_parameter("phase", p)
	if environment == null:
		return
	if is_node_ready() and is_night() != _was_night:
		_was_night = not _was_night
		(night_started if _was_night else night_ended).emit()
	var i := 0 if p < 1.0 else 1
	var k := p - i
	if drive_fog_and_ambient:
		var c := _horizon[i].lerp(_horizon[i + 1], k)
		environment.fog_light_color = c
		environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		environment.ambient_light_color = c
		environment.ambient_light_energy = lerpf(ambient_energy[i], ambient_energy[i + 1], k)
	if sun:
		sun.light_energy = lerpf(sun_energy[i], sun_energy[i + 1], k)


func _set_sky(i: int, key: String, t: Texture2D) -> void:
	_material.set_shader_parameter(key, t)
	if t:
		_horizon[i] = _horizon_colour(t)
	_apply()


## Average colour just above the horizon.
func _horizon_colour(t: Texture2D) -> Color:
	var img := t.get_image()
	if img == null:
		return Color.GRAY
	if img.is_compressed():
		img.decompress()
	var c := Color(0, 0, 0)
	var y := int(img.get_height() * 0.45)
	for i in 64:
		c += img.get_pixel(i * img.get_width() / 64, y) / 64.0
	c.a = 1.0
	return c


func _set_day(t: Texture2D) -> void:
	day = t
	_set_sky(0, "day_sky", t)


func _set_dusk(t: Texture2D) -> void:
	dusk = t
	_set_sky(1, "dusk_sky", t)


func _set_night(t: Texture2D) -> void:
	night = t
	_set_sky(2, "night_sky", t)


func _set_hour(h: float) -> void:
	hour = h
	_apply()


func _set_turn(degrees: float) -> void:
	sky_turn = degrees
	if environment:
		environment.sky_rotation.y = deg_to_rad(degrees)


func _set_dither(on: bool) -> void:
	dither_fade = on
	_material.set_shader_parameter("dither_fade", on)
