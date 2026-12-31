# On your player. "interact" is an action of your Input Map.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		for npc: NPC in get_tree().get_nodes_in_group("npc"):
			if npc.global_position.distance_to(global_position) < 1.8:
				npc.greet(self, "talk", 4.0)
				break
