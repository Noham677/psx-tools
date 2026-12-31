class_name NPC
extends CharacterBody3D
## Walks to a random place, stops for a while, and goes on.
## With a NavigationAgent3D as a child it walks around the walls. Without one it goes straight.

## Width and depth of its area in metres, around the place where it starts.
@export var area := Vector2(16, 8)
## Ground speed of the walk clip, in metres per second. Any other value makes the feet slide.
@export var walk_speed := 0.95
@export var turn_speed := 4.0
## Shortest and longest stop, in seconds.
@export var stop := Vector2(2, 7)
@export var stop_clips: Array[String] = ["idle", "look_around", "arms_crossed"]

var home := Vector3.ZERO
var target := Vector3.ZERO
var wait := 0.0
var stuck := 0.0
var friend: Node3D        # someone to look at while it stands still

@onready var anim: AnimationPlayer = find_child("AnimationPlayer", true, false)
@onready var agent: NavigationAgent3D = get_node_or_null("NavigationAgent3D")


func _ready() -> void:
	add_to_group("npc")
	home = global_position
	stay()
	wait = randf_range(0.1, 3.0)      # they don't all leave at once


func go() -> void:
	friend = null
	stuck = 0.0
	target = home + Vector3(randf_range(-0.5, 0.5) * area.x, 0, randf_range(-0.5, 0.5) * area.y)
	if agent:
		target = NavigationServer3D.map_get_closest_point(agent.get_navigation_map(), target)
		agent.target_position = target
	anim.play("walk", 0.2)


func stay() -> void:
	wait = randf_range(stop.x, stop.y)
	anim.play(stop_clips.pick_random(), 0.2)


## Stops, turns to someone and plays a clip: npc.greet(player), npc.greet(player, "talk", 4.0)
func greet(who: Node3D, clip := "wave", seconds := 2.0) -> void:
	friend = who
	wait = seconds
	anim.play(clip, 0.2)


func _physics_process(delta: float) -> void:
	var way := Vector3.ZERO
	if wait > 0.0:
		wait -= delta
		if friend:
			turn(friend.global_position - global_position, delta)
		if wait <= 0.0:
			go()
	else:
		way = next_step()
		if way == Vector3.ZERO or stuck > 1.0:
			stay()
	var pace := 0.0
	if way != Vector3.ZERO:
		way = step_aside(way)
		turn(way, delta)
		pace = walk_speed * maxf(0.0, global_basis.z.dot(way))      # turn first, then walk
		stuck = stuck + delta if get_real_velocity().length() < pace * 0.3 else 0.0
	velocity.x = global_basis.z.x * pace
	velocity.z = global_basis.z.z * pace
	velocity.y = 0.0 if is_on_floor() else velocity.y - 9.8 * delta
	move_and_slide()


## The direction of the next corner, or zero when it has arrived.
func next_step() -> Vector3:
	var to := target - global_position
	to.y = 0
	if to.length() < 0.3 or (agent and agent.is_navigation_finished()):
		return Vector3.ZERO
	if agent:
		to = agent.get_next_path_position() - global_position
		to.y = 0
	return to.normalized()


## Two people who meet both turn to the same side, like in the street.
func step_aside(way: Vector3) -> Vector3:
	for other: Node3D in get_tree().get_nodes_in_group("npc"):
		var away := global_position - other.global_position
		away.y = 0
		var far := away.length()
		if other == self or far > 1.3 or far < 0.001:
			continue
		away /= far
		if way.dot(-away) > 0.0 or far < 0.6:
			way += (away * 0.9 + Vector3.UP.cross(away) * 0.8) * (1.3 - far) * 1.6
	return way.normalized()


func turn(way: Vector3, delta: float) -> void:
	rotation.y = rotate_toward(rotation.y, rotation.y + angle_difference(rotation.y, atan2(way.x, way.z)), turn_speed * delta)
