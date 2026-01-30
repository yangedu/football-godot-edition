class_name TournamentScreen
extends Screen

const STAGE_TEXTURE := {
	Tournament.Stage.QUARTER_FINALS:preload("uid://dr800arln1m1k"),
	Tournament.Stage.SEMI_FINALS:preload("uid://dsbyyogwqmynj"),
	Tournament.Stage.FINAL:preload("uid://det2o7083bys7"),
	Tournament.Stage.COMPLETE:preload("uid://byesn8vthp2g4")
}

@onready var flag_containers : Dictionary[Tournament.Stage, Array] = {
	Tournament.Stage.QUARTER_FINALS : [%QFLeftContainer, %QFRightContainer],
	Tournament.Stage.SEMI_FINALS : [%SFLeftContainer, %SFRightContainer],
	Tournament.Stage.FINAL : [%FLeftContainer, %FRightContainer],
	Tournament.Stage.COMPLETE : [%WinnerContainer],
}
@onready var stage_texture: TextureRect = $Background/StageTexture

var tournament : Tournament = null
var player_country := GameManager.player_setup[0]

func _ready() -> void:
	tournament = screen_data.tournament
	if tournament.current_stage == Tournament.Stage.COMPLETE:
		MusicPlayer.play_music(MusicPlayer.Music.WIN)
	refresh_brackets()
	
func _process(_delta: float) -> void:
	if KeyUtils.is_action_just_pressed(Player.ControlScheme.P1, KeyUtils.Action.SHOOT):
		if tournament.current_stage != Tournament.Stage.COMPLETE:
			screen_transition(SoccerGame.ScreenType.IN_GAME, screen_data)
		else:
			screen_transition(SoccerGame.ScreenType.MAIN_MENU)
		SoundPlayer.play(SoundPlayer.Sound.UI_SELECT)
	
func refresh_brackets() -> void:
	for stage in range(tournament.current_stage + 1):
		refresh_brackets_stage(stage)
		
		
func refresh_brackets_stage(stage: Tournament.Stage) -> void:
	var flag_nodes := get_flag_nodes_for_stage(stage)
	stage_texture.texture = STAGE_TEXTURE.get(stage)
	if stage < Tournament.Stage.COMPLETE:
		var matches := tournament.matches[stage]
		assert(flag_nodes.size() == 2 * matches.size(), "node size doesn't equal match size")
		for i in range(matches.size()):
			var current_match : Match = matches[i]
			var flag_home := flag_nodes[i * 2]
			var flag_away := flag_nodes[i * 2 + 1]
			flag_home.texture = FlagHelper.get_texture(current_match.country_home)
			flag_away.texture = FlagHelper.get_texture(current_match.country_away)
			if not current_match.winner.is_empty():
				var flag_winner := flag_home if current_match.winner == current_match.country_home else flag_away
				var flag_loser := flag_home if flag_winner == flag_away else flag_away
				flag_winner.set_as_winner(current_match.final_score)
				flag_loser.set_as_loser()
			elif [current_match.country_home, current_match.country_away].has(player_country) and stage == tournament.current_stage:
				var flag_player := flag_home if player_country == current_match.country_home else flag_away
				flag_player.set_as_current_team()
				GameManager.current_match = current_match
	else:
		flag_nodes[0].texture = FlagHelper.get_texture(tournament.winner)
			
func get_flag_nodes_for_stage(stage: Tournament.Stage) -> Array[BracketFlag]:
	var flag_nodes : Array[BracketFlag] = []
	for container in flag_containers.get(stage):
		for node in (container as Node).get_children():
			if node is BracketFlag:
				flag_nodes.append(node)
	return flag_nodes
