extends Control
class_name main_menu

@onready var button_map: ButtonMap = $ButtonMap

signal rebuild_clicked(game_settings: Dictionary)
signal create_lobby
signal join_lobby(lobby_id: int)

var curr_lobbies: Array

var curr_game_settings: Dictionary = {
	"map_size": 0,
	"city_amount": 0,
	"road_connections": 0
}

func _ready() -> void:
	if !OS.has_feature("editor"):
		%QuickPlayB.hide()
	
	Steam.getNumberOfCurrentPlayers()
	Steam.number_of_current_players.connect(_set_basic_info)
	
	var panel: StyleBoxFlat = %Screens.get_theme_stylebox("panel")
	InterfaceManager.tween_quad_ease_in_out(panel, "skew:x", 9, 0.3)
	
	button_map.pressed.connect(_button_map_pressed)
	
	%MapSize.tab_changed.connect(_change_lobby_setting.bind("map_size"))
	%CityAmount.tab_changed.connect(_change_lobby_setting.bind("city_amount"))
	%RoadConnections.tab_changed.connect(_change_lobby_setting.bind("road_connections"))
	%QuickPlayB.pressed.connect(func(): join_lobby.emit(1))
	
	Steam.requestLobbyList()
	
	Steam.lobby_match_list.connect(_load_lobbies)

func show_and_reset() -> void:
	%StatsList.update_stats()
	show()
	%Screens.current_tab = 0

func _button_map_pressed(title: String, parent_title: String) -> void:
	if parent_title == "":
		var style_box: StyleBoxFlat = %Screens.get_theme_stylebox("panel")
		InterfaceManager.tween_quad_ease_out(style_box, "skew:x", 0, 0.3)
	elif title == "Back":
		var style_box: StyleBoxFlat = %Screens.get_theme_stylebox("panel")
		InterfaceManager.tween_quad_ease_out(style_box, "skew:x", 9, 0.3)
	
	match title:
		"Create Game":
			%Screens.current_tab = 2
			AudioManager.engage_track("dynamic_track_2", 5.0)
		"Join Game":
			%Screens.current_tab = 1
		"Leaderboard":
			%Screens.current_tab = 3
			AudioManager.engage_track("dynamic_track_3", 5.0)
		"Start":
			create_lobby.emit()
		"Rebuild":
			rebuild_clicked.emit(curr_game_settings)
		"Refresh":
			Steam.requestLobbyList()
		"Back":
			%Screens.current_tab = 0
			if parent_title == "Join Game":
				AudioManager.disengage_track("dynamic_track_2", 40.0)
		"Profile":
			InterfaceManager.user_profile.show_user(Steam.getSteamID())
			%Screens.current_tab = 0
			var style_box: StyleBoxFlat = %Screens.get_theme_stylebox("panel")
			InterfaceManager.tween_quad_ease_out(style_box, "skew:x", 9, 0.3)

func _load_lobbies(lobbies: Array) -> void:
	curr_lobbies = lobbies
	
	for lobby in %ServerContainer.get_children():
		lobby.queue_free()
	
	for lobby in lobbies:
		var owner_name: String# = Steam.getPlayerNickname(Steam.getLobbyOwner(lobby))
		var curr_player_count: int = Steam.getNumLobbyMembers(lobby)
		var max_player_count: int = Steam.getLobbyMemberLimit(lobby)
		var status: String = Steam.getLobbyData(lobby, "status")
		
		var button := Button.new()
		button.text = owner_name + "Normal | " + str(curr_player_count) + "|" + str(max_player_count) + " | " + status 
		button.pressed.connect(func():join_lobby.emit(lobby))
		%ServerContainer.add_child(button)

func _set_basic_info(_success: int, players: int) -> void:
	%PlayersOnline.text = str(players) + " Players Playing"
	%StatsList.update_stats()
	
	var player_name = Steam.getPersonaName()
	if player_name == null:
		%Welcome.text = "Welcome Back Player"
	else:
		%Welcome.text = "Welcome Back " + player_name

func _change_lobby_setting(value: int, setting: String) -> void:
	curr_game_settings[setting] = value
	
	rebuild_clicked.emit(curr_game_settings)
