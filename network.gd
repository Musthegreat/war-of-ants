extends Node
class_name Network

@onready var main: Main = $".."
@onready var main_menu: MainMenu = %MainMenu
@onready var tick: Timer = $tick
@onready var city_manager: CityManager = $"../CityManager"
@onready var road_manager: RoadManager = $"../RoadManager"

var peer: MultiplayerPeer

const testing_ip: String = "127.0.0.1" # good to go!
const testing_port: int = 62334

var max_peers: int = 9
var lobby_id: int

func _ready() -> void:
	Steam.lobby_joined.connect(_on_lobby_joined)
	Steam.lobby_created.connect(_on_lobby_created)
	Steam.join_requested.connect(
		func(new_lobby_id: int, _steam_id: int):
			print("join requested")
			main_menu.game_menu.show()
			steam_join(new_lobby_id)
			%Loading.show()
	)
	
	var args := OS.get_cmdline_args()
	for arg in args.size():
		if args[arg] == "+connect_lobby":
			print("from close join request!")
			main_menu.game_menu.show()
			steam_join(str_to_var(args[arg + 1]))
			%Loading.show()
	
	multiplayer.peer_connected.connect(_joined_game)
	multiplayer.peer_disconnected.connect(main._announce_loss.rpc)
	
	tick.timeout.connect(
		func():
			if multiplayer.is_server():
				main.city_manager.city_tick()
			if Variables.move_counter > 0:
				Variables.move_counter -= 1
				main_menu.game_menu.update_move_count_bar()
			Variables.game_time += 1
	)

func _joined_game(peer_id: int) -> void:
	if multiplayer.is_server():
		print(peer_id)
		# send new player the map
		_sync_map_template.rpc_id(peer_id, Variables.game.map.cities)
		
		# resolve and send all players new teams
		if !Variables.game.is_game_running:
			print("assigning new player to team")
			if peer is SteamMultiplayerPeer:
				if !Variables.game.assign_player_to_team(peer_id, peer.get_steam_id_for_peer_id(peer_id)):
					_add_spectator(peer_id)
			else:
				if !Variables.game.assign_player_to_team(peer_id, 0):
					_add_spectator(peer_id)
		else:
			print("adding spectator")
			_add_spectator(peer_id)
		
		if peer is SteamMultiplayerPeer:
			Variables.players_in_lobby.append([peer_id, peer.get_steam_id_for_peer_id(peer_id)])
		else:
			Variables.players_in_lobby.append([peer_id, 0])
		
		Variables.my_team = Variables.game.find_players_team(multiplayer.get_unique_id())
		_sync_teams.rpc(Variables.game.players, Variables.game.spectators)
		
		print("synced teams")
		
		# check if the game can start
		if Variables.game.check_for_players_required():
			print("required players reached")
			city_manager.set_spawn_points()
			main_menu.game_menu.update_player_board()
			main_menu.game_menu.show_start_game_button()

func _add_spectator(peer_id: int) -> void:
	if peer is SteamMultiplayerPeer:
		Variables.game.spectators.append([peer_id, peer.get_steam_id_for_peer_id(peer_id)])
	else:
		Variables.game.spectators.append([peer_id, 0])

func restart_game() -> void:
	Steam.setLobbyData(lobby_id, "status", "Ongoing Match")
	
	city_manager.cleanup()
	road_manager.cleanup()
	
	# resend the newest map
	_sync_map_template.rpc(Variables.game.map.cities)
	
	# mix up teams
	for player in Variables.players_in_lobby:
		if !Variables.game.assign_player_to_team(player[0], player[1]):
			Variables.game.spectators.append(player)
	
	# send teams
	Variables.my_team = Variables.game.find_players_team(multiplayer.get_unique_id())
	_sync_teams.rpc(Variables.game.players, Variables.game.spectators)
	
	# check if the game can start
	if Variables.game.check_for_players_required():
		print("required players reached")
		city_manager.set_spawn_points()
		main_menu.game_menu.update_player_board()
		main_menu.game_menu.show_start_game_button()
	
	_restart_game_notification.rpc()

func start_game() -> void:
	Steam.setLobbyData(lobby_id, "status", "Ongoing Match")
	_start_game_notification.rpc()

@rpc("authority", "call_local", "reliable")
func _restart_game_notification() -> void:
	main_menu.game_menu.show()

@rpc("authority", "call_local", "reliable")
func _start_game_notification() -> void:
	Variables.curr_game_state = Variables.GAME_STATES.GAME_STARTED
	tick.start()
	
	Variables.game.is_game_running = true
	
	main_menu.game_menu.change_team_color(Variables.my_team)
	main_menu.game_menu.start_game()

@rpc("authority", "call_local", "reliable")
func _end_game_notification(winner_id: int) -> void:
	Variables.curr_game_state = Variables.GAME_STATES.GAME_OVER
	tick.stop()
	
	main.update_stats(winner_id)
	
	main_menu.game_menu.cleanup()
	main_menu.game_over.show_with_stats(winner_id)
	
	%UpgradePopup.hide()
	
	Variables.game = Game.new()
	Variables.game_time = 0
	
	Steam.setLobbyData(lobby_id, "status", "Waiting to start")

@rpc("authority", "call_remote", "reliable")
func _sync_teams(players: Dictionary, spectators: Array) -> void:
	Variables.game.players = players
	Variables.game.spectators = spectators
	
	Variables.my_team = Variables.game.find_players_team(multiplayer.get_unique_id())
	
	if Variables.game.check_for_players_required():
		main_menu.game_menu.update_status_to_ready()
		main_menu.game_menu.update_player_board()

@rpc("authority", "call_remote", "reliable")
func _sync_map_template(cities: Array) -> void:
	var new_map := Map.new()
	new_map.cities = cities
	Variables.game.map = new_map
	
	city_manager.cleanup()
	road_manager.cleanup()
	
	city_manager.build_map()
	
	%Loading.hide()

#region Boilerplate
func host() -> void:
	peer = ENetMultiplayerPeer.new()
	var err: Error = peer.create_server(testing_port)
	print(error_string(err))
	
	multiplayer.multiplayer_peer = peer
	Variables.game.assign_player_to_team(1, 0)
	Variables.players_in_lobby.append([1, 0])

func join() -> void:
	peer = ENetMultiplayerPeer.new()
	var err: Error = peer.create_client(testing_ip, testing_port)
	print(error_string(err))
	
	multiplayer.multiplayer_peer = peer

func steam_host() -> void:
	Steam.createLobby(Steam.LOBBY_TYPE_PUBLIC, max_peers)

func steam_join(_lobby_id) -> void:
	lobby_id = _lobby_id
	Steam.joinLobby(int(_lobby_id))

func _on_lobby_created(_connect: int, _lobby_id: int):
	print("_on_lobby_created", _connect)
	if _connect == 1:
		lobby_id = _lobby_id
		Steam.setLobbyData(_lobby_id, "status", "Waiting for players")
		create_socket()
		print("Create lobby id:", str(lobby_id))
	else:
		print("Error on create lobby!")
	
	Steam.activateGameOverlayInviteDialog(lobby_id)

func _on_lobby_joined(lobby: int, _permissions: int, _locked: bool, response: int):
	print("_on_lobby_joined")
	if response == 1:
		var id = Steam.getLobbyOwner(lobby)
		if id != Steam.getSteamID():
			connect_socket(id)
	else:
		# Get the failure reason
		var FAIL_REASON: String
		match response:
			2: FAIL_REASON = "This lobby no longer exists."
			3: FAIL_REASON = "You don't have permission to join this lobby."
			4: FAIL_REASON = "The lobby is now full."
			5: FAIL_REASON = "Uh... something unexpected happened!"
			6: FAIL_REASON = "You are banned from this lobby. What did you do?"
			7: FAIL_REASON = "You cannot join due to having a limited account."
			8: FAIL_REASON = "This lobby is locked or disabled."
			9: FAIL_REASON = "This lobby is community locked."
			10: FAIL_REASON = "A user in the lobby has blocked you from joining."
			11: FAIL_REASON = "A user you have blocked is in the lobby."
		print(FAIL_REASON)

func create_socket():
	print("create_socket")
	
	peer = SteamMultiplayerPeer.new()
	# Example of peer config
	#peer.set_config(SteamPeerConfig.NETWORKING_CONFIG_SEND_BUFFER_SIZE, 524288)
	peer.create_host(0)
	multiplayer.set_multiplayer_peer(peer)
	Variables.game.assign_player_to_team(1, Steam.getSteamID())
	Variables.players_in_lobby.append([1, Steam.getSteamID()])

func connect_socket(steam_id: int):
	print("connect_socket")
	
	peer = SteamMultiplayerPeer.new()
	# Example of peer config
	# peer.set_config(SteamPeerConfig.NETWORKING_CONFIG_SEND_BUFFER_SIZE, 524288)
	peer.create_client(steam_id, 0)
	multiplayer.set_multiplayer_peer(peer)

func _process(_delta: float) -> void:
	Steam.run_callbacks()
#endregion
