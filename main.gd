extends Node3D
class_name Main

@onready var city_manager: CityManager = $CityManager
@onready var road_manager: RoadManager = $RoadManager
@onready var network: Network = $network
@onready var main_menu: MainMenu = %MainMenu

func _ready() -> void:
	Steam.user_stats_received.connect(_write_stats)
	
	city_manager.ran_out_of_armies.connect(_announce_loss.rpc)
	city_manager.announce_winner.connect(func(team): _announce_winner.rpc(team))
	
	main_menu.create_lobby.connect(_host_game)
	main_menu.join_lobby.connect(_join_lobby)
	
	main_menu.game_menu.game_started.connect(_start_game)
	main_menu.game_restarted.connect(_restart_game)
	
	main_menu.game_over.left_lobby.connect(_leave_game)
	main_menu.left_lobby.connect(_leave_game)
	
	multiplayer.server_disconnected.connect(_force_quit_game)
	
	main_menu.game_over.recreate_map.connect(city_manager.reset_map)
	main_menu.rebuild_clicked.connect(
		func(game_settings: Dictionary):
			if !Variables.game.is_game_running:
				Variables.game.map = MapGenerator.generate_map(game_settings["map_size"], game_settings["road_connections"], game_settings["city_amount"])
				city_manager.build_map()
	)
	
	city_manager.reset_map()

func _start_game() -> void:
	network.start_game()

func _restart_game() -> void:
	network.restart_game()

func _leave_game() -> void:
	Variables.curr_game_state = Variables.GAME_STATES.NOT_IN_LOBBY
	Variables.players_in_lobby.clear()
	Variables.game = Game.new()
	Variables.game_time = 0
	
	Steam.findLeaderboard("Wins Leaderboard")
	
	city_manager.cleanup()
	road_manager.cleanup()
	city_manager.reset_map()
	
	main_menu.game_menu.cleanup()
	main_menu.show_start()
	
	network.tick.stop()
	%UpgradePopup.hide()
	
	if multiplayer.multiplayer_peer is SteamMultiplayerPeer:
		Steam.leaveLobby(network.lobby_id)
	
	multiplayer.multiplayer_peer.close()

func _force_quit_game() -> void:
	_leave_game()
	%CantCreate.notify()

func _host_game() -> void:
	print("host game")
	Variables.curr_game_state = Variables.GAME_STATES.IN_LOBBY
	
	main_menu.game_menu.show()
	
	if ProjectSettings.get_setting("steam/initialization/initialize_on_startup"):
		network.steam_host()
	else:
		network.host()

func _join_lobby(lobby_id: int) -> void:
	Variables.curr_game_state = Variables.GAME_STATES.IN_LOBBY
	if !ProjectSettings.get_setting("steam/initialization/initialize_on_startup"):
		print("join lobby")
		network.join()
		main_menu.game_menu.show()
		%Loading.show()
	else:
		print(lobby_id)
		network.steam_join(lobby_id)
		main_menu.game_menu.show()
		%Loading.show()

@rpc("any_peer", "call_local", "reliable")
func _announce_loss(loser_id: int = -1) -> void:
	if loser_id == -1:
		loser_id = multiplayer.get_remote_sender_id()
	
	if multiplayer.get_unique_id() == loser_id:
		Variables.my_team = ""
		
		main_menu.game_menu.transition_to_spectator()
	
	Variables.game.players[Variables.game.find_players_team(loser_id)] = []
	Variables.game.spectators.append([loser_id, Steam.getSteamID()])
	
	if multiplayer.is_server():
		if Variables.game.get_player_count() == 1:
			var last_player := Variables.game.get_last_remaining_player()
			network._end_game_notification.rpc(last_player[0][1])
	
	city_manager.organize_cities_by_team()

@rpc("authority", "call_local", "reliable")
func _announce_winner(winning_team: String) -> void:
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

func _write_stats(_game_id: int, _result: int, user_id: int) -> void:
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
