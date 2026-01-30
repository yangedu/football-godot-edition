class_name PlayerStatePrepping
extends PlayerState

const DURATION_MAX_BONUS := 1000.0
const EASE_REWARD_FACTOR := 2.0

var time_start_shoot := 0.0
var shoot_direction := Vector2.ZERO

func _enter_tree() -> void:
	animation_player.play("prep_kick")
	player.velocity = Vector2.ZERO
	time_start_shoot = Time.get_ticks_msec()
	shoot_direction = player.heading
	
func _process(delta: float) -> void:
	shoot_direction += KeyUtils.get_input_vector(player.control_scheme) * delta
	if KeyUtils.is_action_just_released(player.control_scheme, KeyUtils.Action.SHOOT):
		var duration_press := clampf(Time.get_ticks_msec() - time_start_shoot, 0, DURATION_MAX_BONUS)
		var ease_time := duration_press / DURATION_MAX_BONUS
		var bonus := ease(ease_time, EASE_REWARD_FACTOR)
		var shoot_power := player.power * (1 + bonus)
		shoot_direction = shoot_direction.normalized()
		var data = PlayerStateData.build().set_power(shoot_power).set_shoot_direction(shoot_direction)
		state_transition(Player.State.SHOOTING, data)
		
func can_pass_ball() -> bool:
	return true
