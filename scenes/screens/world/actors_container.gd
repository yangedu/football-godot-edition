extends Node2D

const SPARK_PREFAB = preload("uid://d1pts7afds781")
const PLAYER_PREFAB := preload("res://scenes/characters/player.tscn")
const DURATION_WEIGHT_CACHE := 200

@export var ball: Ball
@export var goal_home: Goal
@export var goal_away: Goal

@onready var spawns: Node2D = %Spawns
@onready var kickoffs: Node2D = %Kickoffs


var squad_home: Array[Player] = []
var squad_away: Array[Player] = []
var time_since_last_cache_refresh := 0
var is_checking_for_kickoff_readiness := false

func _init() -> void:
	GameEvent.team_reset_request.connect(on_team_reset.bind())
	GameEvent.impact_received_request.connect(on_impact_received.bind())
	
func _ready() -> void:
	var team_home := GameManager.current_match.country_home
	var team_away := GameManager.current_match.country_away
	squad_home = spawn_players(team_home, goal_home)
	goal_home.initialize(team_home)
	
	spawns.scale.x = -1
	kickoffs.scale.x = -1
	squad_away = spawn_players(team_away, goal_away)
	goal_away.initialize(team_away)
	
	setup_control_schemes()
	time_since_last_cache_refresh = Time.get_ticks_msec()
	
func _process(_delta: float) -> void:
	if Time.get_ticks_msec() - time_since_last_cache_refresh > DURATION_WEIGHT_CACHE:
		time_since_last_cache_refresh = Time.get_ticks_msec()
		set_on_duty_weight()
		
	if is_checking_for_kickoff_readiness:
		checking_for_kickoff_readiness()
	
func spawn_players(country: String, own_goal: Goal) -> Array[Player]:
	var player_nodes : Array[Player] = []
	var players : Array = DataLoader.get_squad(country)
	var target_goal := goal_home if own_goal == goal_away else goal_away
	for i in players.size():
		var player_position := spawns.get_child(i).global_position as Vector2
		var player_data := players[i] as PlayerResource
		var kickoff_position := player_position
		
		if i > 3 :
			kickoff_position = kickoffs.get_child(i - 4).global_position as Vector2
		var player := spawn_player(player_position, kickoff_position, own_goal, target_goal, player_data, country)
		player_nodes.append(player)
		add_child(player)
	return player_nodes
		
		
func spawn_player(player_position: Vector2, kickoff_position: Vector2 ,own_goal: Goal, target_goal: Goal, player_data: PlayerResource, country: String) -> Player:
	var player :Player = PLAYER_PREFAB.instantiate()
	player.initialize(player_position, kickoff_position, ball, own_goal, target_goal, player_data, country)
	player.swap_player_request.connect(on_player_swap.bind())
	return player

func set_on_duty_weight() -> void:
	for squad in [squad_home, squad_away]:
		var cpu_players : Array[Player] = squad.filter(
			func(p: Player): return p.is_cpu() and p.role != Player.Role.GOALIE
		)
		cpu_players.sort_custom(func(p1: Player, p2: Player):
			return p1.spawn_position.distance_squared_to(ball.position) < p2.spawn_position.distance_squared_to(ball.position)
		)
		for i in range(cpu_players.size()):
			cpu_players[i].weight_on_duty_steering = 1 - ease(float(i)/10.0, 0.1)
			
func on_player_swap(requester: Player) -> void:
	var squad = squad_home if requester.country == squad_home[0].country else squad_away
	var cpu_players : Array[Player] = squad.filter(
		func(p: Player): return p.is_cpu() and p.role != Player.Role.GOALIE
	)
	cpu_players.sort_custom(func(p1: Player, p2: Player):
		return p1.position.distance_squared_to(ball.position) < p2.position.distance_squared_to(ball.position)
	)
	var closest_player := cpu_players[0]
	if closest_player.position.distance_squared_to(ball.position) < requester.position.distance_squared_to(ball.position):
		var player_control_scheme := requester.control_scheme
		requester.set_control_scheme(Player.ControlScheme.CPU)
		closest_player.set_control_scheme(player_control_scheme)
		
func on_team_reset() -> void:
	is_checking_for_kickoff_readiness = true
	
func checking_for_kickoff_readiness() -> void:
	for squad in [squad_home, squad_away]:
		for player: Player in squad:
			if not player.is_ready_for_kickoff():
				return
	is_checking_for_kickoff_readiness = false
	setup_control_schemes()
	GameEvent.kickoff_ready()
	
func setup_control_schemes() -> void:
	var p1_country := GameManager.player_setup[0]
	if GameManager.is_coop():
		var player_squad := squad_home if squad_home[0].country == p1_country else squad_away
		player_squad[4].set_control_scheme(Player.ControlScheme.P1)
		player_squad[5].set_control_scheme(Player.ControlScheme.P2)
	elif GameManager.is_single_player():
		var player_squad := squad_home if squad_home[0].country == p1_country else squad_away
		player_squad[5].set_control_scheme(Player.ControlScheme.P1)
	else:
		var p1_squad := squad_home if squad_home[0].country == p1_country else squad_away
		var p2_squad := squad_home if p1_squad == squad_away else squad_away
		p1_squad[5].set_control_scheme(Player.ControlScheme.P1)
		p2_squad[5].set_control_scheme(Player.ControlScheme.P2)
		
func on_impact_received(impact_position: Vector2, _is_high_impact: bool) -> void:
	var spark := SPARK_PREFAB.instantiate()
	spark.position = impact_position
	add_child(spark)
