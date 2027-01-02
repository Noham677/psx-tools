class_name FlickerLight
extends Node
## Makes a light flicker. Add it as a child of an OmniLight3D, a SpotLight3D or a DirectionalLight3D.

enum Kind { PATTERN, FLAME }

@export var kind := Kind.PATTERN
## One letter after the other: a = off, m = normal, z = twice as bright.
@export var pattern := "mmmmmmamamammmmmmmmmamaaammmmaammmmmmmmm"
@export var letters_per_second := 10.0
## Flame only: 0 = steady, 1 = almost goes out.
@export_range(0, 1) var depth := 0.45
## The glowing mesh of the lamp, if there is one. Its emission follows.
@export var lamp: MeshInstance3D
## A looping hum, if there is one. It cuts out with the light.
@export var hum: AudioStreamPlayer3D

@onready var light: Light3D = get_parent()
@onready var energy := light.light_energy
@onready var time := randf() * 100.0        # two lamps never blink together
var glow: BaseMaterial3D
var glow_energy := 1.0


func _ready() -> void:
	if lamp:
		glow = lamp.get_active_material(0).duplicate()      # a copy: the other lamps keep theirs
		lamp.material_override = glow
		glow_energy = glow.emission_energy_multiplier


func _process(delta: float) -> void:
	time += delta
	var k := flame(time, depth) if kind == Kind.FLAME else letter(pattern, time * letters_per_second)
	light.light_energy = energy * k
	if glow:
		glow.emission_energy_multiplier = glow_energy * k
	if hum:
		hum.volume_db = linear_to_db(maxf(k, 0.001))


## The brightness of the letter at this place in the pattern: 0 for a, 1 for m, about 2 for z.
static func letter(text: String, place: float) -> float:
	if text.is_empty():
		return 1.0
	return (text.to_lower().unicode_at(int(place) % text.length()) - 97) / 12.0


## Three waves that never line up look random, and cost nothing.
static func flame(t: float, deep: float) -> float:
	var wave := 0.5 * sin(t * 6.1) + 0.3 * sin(t * 13.7 + 1.0) + 0.2 * sin(t * 29.3 + 2.0)
	return 1.0 - deep * (0.5 + 0.5 * wave)
