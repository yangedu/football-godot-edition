class_name  GameStateGameOver
extends GameState

func _enter_tree() -> void:
	var country_winner := manager.get_winner_country()
	GameEvent.game_over(country_winner)
