class_name GameStateOvertime
extends GameState

func _enter_tree() -> void:
	GameEvent.team_scored_request.connect(on_team_scored.bind())
	
func on_team_scored(country_scored_on: String) -> void:
	manager.increase_score(country_scored_on)
	state_transition(GameManager.State.GAMEOVER)
