class_name PlayerStateCelebrating
extends PlayerState

const AIR_FRICTION := 60
const CELEBATING_HEIGHT := 2.0

var initial_delay := randi_range(200, 500)
var time_since_celebrating := 0

func _enter_tree() -> void:
	GameEvent.team_reset_request.connect(on_team_reset.bind())
	time_since_celebrating = Time.get_ticks_msec()
	
func on_team_reset() -> void:
	state_transition(Player.State.RESETING, PlayerStateData.build().set_reset_position(player.spawn_position))	

func _process(delta: float) -> void:
	if player.height == 0.0 and Time.get_ticks_msec() - time_since_celebrating > initial_delay:
		celebrate()
	player.velocity = player.velocity.move_toward(Vector2.ZERO, delta * AIR_FRICTION)
	
func celebrate() -> void:
	animation_player.play("celebrate")
	player.height = 0.1
	player.height_velocity = CELEBATING_HEIGHT
