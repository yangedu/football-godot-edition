class_name AIBehaviorGoalie
extends AIBehavior

const PROXIMITY_CONCERN = 10

func process_ai_movement() -> void:
	var total_force := get_goalie_steering_force()
	total_force = total_force.limit_length(1.0)
	player.velocity = total_force * player.speed
	
func process_ai_decision() -> void:
	if ball.is_headed_for_scoring_area(player.own_goal.get_scoring_area()):
		player.switch_states(Player.State.DIVING)
	
	
func get_goalie_steering_force() -> Vector2:
	var top := player.own_goal.get_top_target_position()
	var bottom := player.own_goal.get_bottom_target_position()
	var center := player.spawn_position
	var target_y := clampf(ball.position.y, top.y, bottom.y)
	var destination := Vector2(center.x, target_y)
	var distant := player.position.distance_to(destination)
	var direction := player.position.direction_to(destination)
	var weight := clampf(distant / PROXIMITY_CONCERN, 0, 1)
	return weight * direction
	
