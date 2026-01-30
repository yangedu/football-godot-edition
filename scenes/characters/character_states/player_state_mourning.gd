class_name PlayerStateMourning
extends PlayerState

func _enter_tree() -> void:
	animation_player.play("mourn")
	player.velocity = Vector2.ZERO
	GameEvent.team_reset_request.connect(on_team_reset.bind())
	
func on_team_reset() -> void:
	state_transition(Player.State.RESETING, PlayerStateData.build().set_reset_position(player.kickoff_position))
