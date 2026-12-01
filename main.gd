extends Node3D
class_name Main

@onready var city_manager: CityManager = $CityManager
@onready var road_manager: RoadManager = $RoadManager
@onready var network: Network = $network

const MAP_SCALE := Vector2(200, 170)

const CITY = preload("uid://cjxxvr2jbidvq")
const ROAD = preload("uid://darqwm76he5cd")

func _ready() -> void:
	InterfaceManager.user_profile = %UserProfile
	
	Steam.user_stats_received.connect(write_stats)
	Steam.leaderboard_score_uploaded.connect(
		func(success: bool, _this_handle: int, _this_score: Dictionary):
			print(success)
	)
	
	city_manager.ran_out_of_armies.connect(announce_loss.rpc)
	city_manager.announce_winner.connect(func(team): announce_winner.rpc(team))
	
	%MainMenu.create_lobby.connect(_host_game)
	%MainMenu.join_lobby.connect(
		func(lobby_id: int):
			if !ProjectSettings.get_setting("steam/initialization/initialize_on_startup"):
				print("join lobby")
				network.join()
				%MainMenu.hide()
				%GameMenu.show()
				%Loading.show()
			else:
				print(lobby_id)
				network.steam_join(lobby_id)
				%MainMenu.hide()
				%GameMenu.show()
				%Loading.show()
	)
	%MainMenu.rebuild_clicked.connect(
		func(game_settings: Dictionary):
			Variables.game.map = MapGenerator.generate_map(game_settings["map_size"], game_settings["road_connections"], game_settings["city_amount"])
			build_map()
	)
	%GameOver.close_menu.connect(restart_game)
	
	Variables.game.map = MapGenerator.generate_map(MapGenerator.SIZE.small, MapGenerator.CONNECTIONS.min, MapGenerator.AMOUNT.min)
	build_map()

func restart_game() -> void:
	#refresh leaderboards
	Steam.findLeaderboard("Wins Leaderboard")
	
	city_manager.cleanup()
	road_manager.cleanup()
	%GameMenu.cleanup()
	%MainMenu.show_and_reset()
	Variables.game.map = MapGenerator.generate_map(MapGenerator.SIZE.small, MapGenerator.CONNECTIONS.min, MapGenerator.AMOUNT.min)
	build_map()
	
	Steam.leaveLobby(network.lobby_id)

func build_map() -> void:
	city_manager.build_map()

func _host_game() -> void:
	print("host game")
	%MainMenu.hide()
	%GameMenu.show()
	
	if ProjectSettings.get_setting("steam/initialization/initialize_on_startup"):
		network.steam_host()
	else:
		network.host()

@rpc("any_peer", "call_local", "reliable")
func announce_loss(loser_id: int = -1) -> void:
	if loser_id == -1:
		loser_id = multiplayer.get_remote_sender_id()
	
	if multiplayer.get_unique_id() == loser_id:
		Variables.my_team = ""
		
		%GameMenu.transition_to_spectator()
	
	Variables.game.players[Variables.game.find_players_team(loser_id)] = []
	Variables.game.spectators.append([loser_id, Steam.getSteamID()])
	
	if multiplayer.is_server():
		if Variables.game.get_player_count() == 1:
			var last_player := Variables.game.get_last_remaining_player()
			network._end_game_notification.rpc(last_player[0][1])
	
	city_manager.organize_cities_by_team()

@rpc("authority", "call_local", "reliable")
func announce_winner(winning_team: String) -> void:
	network._end_game_notification.rpc(Variables.game.players[winning_team][0][1])

var updating_stats: bool = false
var last_game_win: bool = false
func update_stats(winner_id: int) -> void:
	updating_stats = true
	
	if Steam.getSteamID() == winner_id:
		last_game_win = true
	else:
		last_game_win = false
	
	Steam.requestUserStats(Steam.getSteamID())

func write_stats(_game_id: int, _result: int, user_id: int) -> void:
	if !updating_stats:
		return
	
	updating_stats = false
	
	var curr_wins := Steam.getUserStatInt(user_id, "wins")
	var curr_losses := Steam.getUserStatInt(user_id, "loss")
	
	if last_game_win:
		Steam.setStatInt("wins", curr_wins + 1)
		
		Steam.uploadLeaderboardScore(curr_wins + 1, false, PackedInt32Array(), Variables.wins_leaderboard_handle)
	else:
		Steam.setStatInt("loss", curr_losses + 1)
	
	%StatsUpdated.notify()
	Steam.storeStats()
