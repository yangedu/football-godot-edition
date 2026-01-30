class_name GameStateReset
extends GameState

func _enter_tree() -> void:
	GameEvent.team_reset()
	GameEvent.kickoff_ready_request.connect(on_kickoff_ready.bind())
	
func on_kickoff_ready() -> void:
	state_transition(GameManager.State.KICKOFF, state_data)
