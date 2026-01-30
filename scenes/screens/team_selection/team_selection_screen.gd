class_name TeamSelectionScreen
extends Screen

const FLAG_SELECTOR = preload("uid://bk2qirxc64sla")
const FLAG_ANCHOR_POINT := Vector2(35, 80)
const NB_COLS := 4
const NB_ROWS := 2

@onready var flags_container: Control = %FlagsContainer

var selection: Array[Vector2i] = [Vector2i.ZERO, Vector2i.ZERO]
var selectors : Array[FlagSelector] = []
var selection_rect: Rect2i = Rect2i(0, 0, NB_COLS, NB_ROWS)
var move_dirs: Dictionary[KeyUtils.Action, Vector2i] = {
	KeyUtils.Action.LEFT: Vector2i.LEFT,
	KeyUtils.Action.RIGHT: Vector2i.RIGHT,
	KeyUtils.Action.UP: Vector2i.UP,
	KeyUtils.Action.DOWN: Vector2i.DOWN
}
func _ready() -> void:
	place_flags()
	place_selectors()
	
func _process(_delta: float) -> void:
	for i in range(selectors.size()):
		var selector := selectors[i]
		if not selector.is_selected:
			for action: KeyUtils.Action in move_dirs:
				if KeyUtils.is_action_just_pressed(selector.control_scheme, action):
					try_navigate(i, move_dirs[action])
	if not selectors[0].is_selected and KeyUtils.is_action_just_pressed(selectors[0].control_scheme, KeyUtils.Action.PASS):
		SoundPlayer.play(SoundPlayer.Sound.UI_NAVIGATE)
		screen_transition(SoccerGame.ScreenType.MAIN_MENU)
					
func place_flags() -> void:
	for j in range(NB_ROWS):
		for i in range(NB_COLS):
			var flag_texture := TextureRect.new()
			flag_texture.position = FLAG_ANCHOR_POINT + Vector2(55 * i, 50 * j)
			var country_index := 1 + i + NB_COLS * j
			var country := DataLoader.get_countries()[country_index]
			flag_texture.texture = FlagHelper.get_texture(country)
			flag_texture.scale = Vector2(2, 2)
			flag_texture.z_index = 1
			flags_container.add_child(flag_texture)
			
func place_selectors() -> void:
	add_selector(Player.ControlScheme.P1)
	if not GameManager.is_single_player():
		add_selector(Player.ControlScheme.P2)
		
func add_selector(scheme: Player.ControlScheme) -> void:
	var selector := FLAG_SELECTOR.instantiate() as FlagSelector
	selector.position = flags_container.get_child(0).position
	selector.control_scheme = scheme
	selector.selected_request.connect(on_selector_selected.bind())
	selectors.append(selector)
	flags_container.add_child(selector)
	
func try_navigate(selector_index: int, direction: Vector2i) -> void:
	if selection_rect.has_point(selection[selector_index] + direction):
		selection[selector_index] += direction
		var flag_index := selection[selector_index].x + selection[selector_index].y * NB_COLS
		GameManager.player_setup[selector_index] = DataLoader.get_countries()[1 + flag_index]
		selectors[selector_index].position = flags_container.get_child(flag_index).position
		SoundPlayer.play(SoundPlayer.Sound.UI_NAVIGATE)
		
func on_selector_selected() -> void:
	for selector in selectors:
		if not selector.is_selected:
			return
	var country_p1 := GameManager.player_setup[0]
	var country_p2 := GameManager.player_setup[1]
	if not country_p2.is_empty() and country_p1 != country_p2:
		GameManager.current_match = Match.new(country_p2, country_p1)
		screen_transition(SoccerGame.ScreenType.IN_GAME)
	else:
		screen_transition(SoccerGame.ScreenType.TOURNAMENT, ScreenData.build().set_tournament(Tournament.new()))
