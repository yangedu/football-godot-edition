class_name GameStateScored
extends GameState

const DURATION_CELEBRATION := 3000

var time_since_celebration := 0

func _enter_tree() -> void:
	time_since_celebration = Time.get_ticks_msec()
	manager.increase_score(state_data.country_scored_on)
	
func _process(_delta: float) -> void:
	if Time.get_ticks_msec() - time_since_celebration > DURATION_CELEBRATION:
		state_transition(GameManager.State.RESET, state_data)
