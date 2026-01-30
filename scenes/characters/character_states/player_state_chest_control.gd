class_name PlayerStateChestControl
extends PlayerState

const DURATION_CONTROL := 500
var time_since_control := 0

func _enter_tree() -> void:
	animation_player.play("chest_control")
	player.velocity = Vector2.ZERO
	time_since_control = Time.get_ticks_msec()

func _process(_delta: float) -> void:
	if Time.get_ticks_msec() - time_since_control > DURATION_CONTROL:
		state_transition(Player.State.MOVING)
		
func can_pass_ball() -> bool:
	return true
