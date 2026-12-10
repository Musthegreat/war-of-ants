extends Control
class_name MainMenu

@onready var button_map: ButtonMap = $ButtonMap

@onready var game_menu: GameMenu = $Screens/GameMenu
@onready var game_over: GameOver = $Screens/GameOver
@onready var user_profile: UserProfile = $Screens/UserProfile
@onready var settings_menu: SettingsMenu = $Screens/SettingsMenu

@onready var city_manager: CityManager = $"../../CityManager"

signal rebuild_clicked(game_settings: Dictionary)
signal create_lobby()
signal join_lobby(lobby_id: int)
signal game_restarted()
signal left_lobby()

var curr_lobbies: Array

var curr_game_settings: Dictionary = {
	"map_size": 0,
	"city_amount": 0,
	"road_connections": 0
}

func show_start() -> void:
	%Screens.current_tab = 0
	
	var panel: StyleBoxFlat = %Screens.get_theme_stylebox("panel")
	InterfaceManager.tween_quad_ease_in_out(panel, "skew:x", 9, 0.3)
	
	show()

func _ready() -> void:
	%Screens.current_tab = 0
	
	if !OS.has_feature("editor"):
		%QuickPlayB.hide()
	
	game_menu.city_manager = city_manager
	
	var panel: StyleBoxFlat = %Screens.get_theme_stylebox("panel")
	InterfaceManager.tween_quad_ease_in_out(panel, "skew:x", 9, 0.3)
	
	Steam.getNumberOfCurrentPlayers()
	Steam.requestLobbyList()
	
	Steam.number_of_current_players.connect(_set_basic_info)
	Steam.lobby_match_list.connect(_load_lobbies)
	
	button_map.pressed.connect(_button_map_pressed)
	%Screens.tab_changed.connect(_tab_change_effect)
	%MapSize.tab_changed.connect(_change_lobby_setting.bind("map_size"))
	%CityAmount.tab_changed.connect(_change_lobby_setting.bind("city_amount"))
	%RoadConnections.tab_changed.connect(_change_lobby_setting.bind("road_connections"))
	%QuickPlayB.pressed.connect(func(): join_lobby.emit(1))
	%Pause.pressed.connect(_pause_button_pressed)
	
	Variables.game_state_changed.connect(_game_state_changed)
	
	game_over.recreate_map.connect(func(): %Screens.current_tab = 2; button_map.force_press("Create Game", ""))

func _button_map_pressed(title: String, parent_title: String) -> void:
	if parent_title == "":
		var style_box: StyleBoxFlat = %Screens.get_theme_stylebox("panel")
		InterfaceManager.tween_quad_ease_out(style_box, "skew:x", 0, 0.3)
	elif title == "Back":
		var style_box: StyleBoxFlat = %Screens.get_theme_stylebox("panel")
		InterfaceManager.tween_quad_ease_out(style_box, "skew:x", 9, 0.3)
	
	match title:
		"Create Game":
			if Variables.curr_game_state == Variables.GAME_STATES.GAME_OVER:
				city_manager.reset_map()
			
			%Screens.current_tab = 2
			AudioManager.engage_track("dynamic_track_2", 5.0)
		"Join Game":
			Steam.requestLobbyList()
			%Screens.current_tab = 1
		"Leave Game":
			left_lobby.emit()
		"Leaderboard":
			%Screens.current_tab = 3
			AudioManager.engage_track("dynamic_track_3", 5.0)
		"Start":
			if Variables.curr_game_state == Variables.GAME_STATES.GAME_OVER:
				if multiplayer.is_server():
					game_restarted.emit()
				else:
					pass # do leave lobby stuff here
			elif Variables.curr_game_state == Variables.GAME_STATES.NOT_IN_LOBBY:
				create_lobby.emit()
		"Rebuild":
			rebuild_clicked.emit(curr_game_settings)
		"Refresh":
			Steam.requestLobbyList()
		"Profile":
			user_profile.show_user(Steam.getSteamID())
		"Settings":
			%Screens.current_tab = 6
		"Return To Game":
			%Screens.current_tab = 5
		"Back":
			%Screens.current_tab = 0
			if parent_title == "Join Game":
				AudioManager.disengage_track("dynamic_track_2", 40.0)
		"Are You Sure?":
			get_tree().quit()

func _pause_button_pressed() -> void:
	%Screens.current_tab = 0
	var style_box: StyleBoxFlat = %Screens.get_theme_stylebox("panel")
	InterfaceManager.tween_quad_ease_out(style_box, "skew:x", 9, 0.3)

func _game_state_changed(new_state: Variables.GAME_STATES) -> void:
	var s := Variables.GAME_STATES
	match new_state:
		s.NOT_IN_LOBBY:
			button_map.show_button("Create Game", "")
			button_map.hide_button("Leave Game", "")
			button_map.hide_button("Return To Game", "", true)
		s.IN_LOBBY:
			button_map.hide_button("Create Game", "")
			button_map.show_button("Leave Game", "")
			button_map.show_button("Return To Game", "", true)
		s.GAME_STARTED:
			pass
		s.GAME_OVER:
			if multiplayer.is_server():
				button_map.show_button("Create Game", "", true)

func _tab_change_effect(tab: int) -> void:
	match tab:
		5:
			%Screens.material.set_shader_parameter("enabled", false)
			button_map.hide()
		_:
			%Screens.material.set_shader_parameter("enabled", true)
			button_map.show()

func _load_lobbies(lobbies: Array) -> void:
	curr_lobbies = lobbies
	
	for lobby in %ServerContainer.get_children():
		lobby.queue_free()
	
	for lobby in lobbies:
		var curr_player_count: int = Steam.getNumLobbyMembers(lobby)
		var max_player_count: int = Steam.getLobbyMemberLimit(lobby)
		var status: String = Steam.getLobbyData(lobby, "status")
		
		var button := Button.new()
		button.text = "Normal | " + str(curr_player_count) + "|" + str(max_player_count) + " | " + status 
		button.pressed.connect(func(): join_lobby.emit(lobby))
		%ServerContainer.add_child(button)

func _set_basic_info(_success: int, players: int) -> void:
	%PlayersOnline.text = str(players) + " Players Playing"

func _change_lobby_setting(value: int, setting: String) -> void:
	curr_game_settings[setting] = value
	
	rebuild_clicked.emit(curr_game_settings)
