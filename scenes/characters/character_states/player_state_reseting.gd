class_name PlayerStateReseting
extends PlayerState

var has_arrived := false

func _enter_tree() -> void:
	GameEvent.kickoff_started_request.connect(on_kickoff_started.bind())

func _process(_delta: float) -> void:
	if not has_arrived:
		if player.position.distance_squared_to(state_data.reset_position) < 2:
			player.velocity = Vector2.ZERO
			has_arrived = true
			player.face_towards_target_goal()
		else:
			var direction := player.position.direction_to(state_data.reset_position)
			player.velocity = direction * player.speed
		player.set_movement_animation()
		player.set_heading()
		
func is_ready_for_kickoff() -> bool:
	return has_arrived
	
func on_kickoff_started() -> void:
	state_transition(Player.State.MOVING)
