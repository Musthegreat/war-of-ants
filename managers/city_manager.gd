extends Node3D
class_name CityManager

signal ran_out_of_armies()
signal announce_winner(winning_team: String)

@onready var main_menu: MainMenu = %MainMenu
@onready var input_manager: SelectionManager = $"../InputManager"
@onready var road_manager: RoadManager = $"../RoadManager"
@onready var pathfinding := CustomAStar2D.new()

const ROAD = preload("uid://darqwm76he5cd")
const CITY = preload("uid://cjxxvr2jbidvq")
const MAP_SCALE := Vector2(160, 126)
const MAX_ARMY_COUNT: int = 20

var army_count: int = 1
var cities_by_team: Dictionary = {
	"red": [],
	"blue": [],
	"green": [],
	"yellow": [],
	"orange": []
}
var spawn_points: Dictionary
var city_selections: Array
var neighboring_cities: Array

func cleanup() -> void:
	cities_by_team = {
	"red": [],
	"blue": [],
	"green": [],
	"yellow": [],
	"orange": []
	}
	
	spawn_points.clear()
	city_selections.clear()
	neighboring_cities.clear()
	army_count = 1

func update_neighbors_type(city: City) -> void:
	for neighbor_uid in city.data.connections_from + city.data.connections_to:
		var neighbor: City = find_city(neighbor_uid)
		if city.data.ownership != neighbor.data.ownership:
			continue
		
		neighbor.set_type(neighbor.data.type)

func send_troops_by_selection(amount: int, percent: bool, target_city: City) -> void:
	for city: City in city_selections:
		if city == target_city:
			continue
		
		if city.data.ownership == Variables.my_team:
			var travel_path: PackedInt64Array
			if Array(city.data.connections_to + city.data.connections_from).has(target_city.data.uid):
				travel_path = [city.data.uid, target_city.data.uid]
				city.req_send_troops.rpc_id(1, amount, travel_path, percent)
			else:
				travel_path = pathfinding.get_id_path(city.data.uid, target_city.data.uid)
				city.req_send_troops.rpc_id(1, amount, travel_path, percent)

@rpc("any_peer", "call_local", "unreliable_ordered")
func req_send_troops_by_selection() -> void:
	pass

func troops_arrived_at_city(team: String, amount: int, city_uid: int) -> void:
	if multiplayer.is_server():
		var city: City = find_city(city_uid)
		
		if city.data.ownership == team:
			city.receieve_troops.rpc(amount)
		else:
			city.begin_combat.rpc(team, amount)

func _new_selection(selected_city: City) -> void:
	city_selections.clear()
	for city: City in get_children():
		city.clear_selection()
	
	city_selections.append(selected_city)
	selected_city.set_selection()

func _additional_selection(selected_city: City) -> void:
	city_selections.append(selected_city)
	selected_city.set_selection()

func clear_selection() -> void:
	city_selections.clear()
	for city: City in get_children():
		city.clear_selection()

func _remove_selection(city: City) -> void:
	city_selections.erase(city)
	city.clear_selection()

func find_city(uid: int) -> City:
	for city: City in get_children():
		if city.data.uid == uid:
			return city
	return null

func find_empty_city() -> int:
	var found_city: bool = false
	var search_retry_limit: int = 12
	var city_uid: int
	while found_city == false:
		var candidate_city: City = get_child(randi_range(0, get_child_count() - 1))
		if search_retry_limit < 0:
			printerr("uh oh stinky... cant find room to pick a spawn point")
			return -1
		
		if candidate_city.data.ownership != "":
			search_retry_limit -= 1
			continue
		
		city_uid = candidate_city.data.uid
		found_city = true
	return city_uid

func set_spawn_points() -> void:
	if !multiplayer.is_server():
		return
	
	for team in Variables.game.players.keys():
		if Variables.game.players[team].is_empty():
			continue
		else:
			if !spawn_points.has(team):
				spawn_points[team] = find_empty_city()
	
	# sync up all spawnpoints and transfer auth
	for team in spawn_points.keys():
		if spawn_points[team] == -1:
			continue
		
		print("spawn point found")
		find_city(spawn_points[team]).sync_city.rpc(team, City.TYPE.capital)
	
	organize_cities_by_team.rpc()

@rpc("authority", "call_local", "reliable")
func recount_troops() -> void:
	await get_tree().create_timer(0.01).timeout
	
	var my_team: String = Variables.my_team
	
	var curr_army_count: int = 0
	for city: City in get_children():
		if city.data.ownership == my_team:
			curr_army_count += 1
			continue
		
		for troops in city.troops_against_city.keys():
			if troops == my_team and city.troops_against_city[troops] > 0:
				curr_army_count += 1
	
	for troops: Troops in get_tree().get_nodes_in_group("troops"):
		if troops.team == my_team:
			curr_army_count += 1
	
	if curr_army_count == 0:
		print("i lost oopsie")
		ran_out_of_armies.emit()
	
	army_count = curr_army_count

@rpc("authority", "call_local", "unreliable_ordered")
func organize_cities_by_team() -> void:
	for team in cities_by_team.keys():
		cities_by_team[team].clear()
	
	for city: City in get_children():
		if city.data.ownership != "":
			cities_by_team[city.data.ownership].append(city)
	
	main_menu.game_menu.update_player_board()
	
	if multiplayer.is_server():
		var city_count: float = get_child_count()
		var percentages: Dictionary[String, int]
		for team in cities_by_team.keys():
			percentages[team] = (cities_by_team[team].size() / city_count) * 100
		
		for team in percentages.keys():
			if percentages[team] >= 80:
				announce_winner.emit(team)
	
	update_pathfinding()
	update_fog_of_war()

func update_pathfinding() -> void:
	if Variables.my_team == "":
		return
	
	# set all cities to 99
	for city: City in get_children():
		pathfinding.set_point_weight_scale(city.data.uid, 99)
	
	for city: City in cities_by_team[Variables.my_team]:
		pathfinding.set_point_weight_scale(city.data.uid, 1)
		
		for connection_uid in city.data.connections_from + city.data.connections_to:
			var connected_city: City = find_city(connection_uid)
			
			if connected_city.data.ownership != Variables.my_team:
				pathfinding.set_point_weight_scale(city.data.uid, 1.1)

func update_fog_of_war() -> void:
	for city: City in get_children():
		city.change_color(City.TEAM_COLORS[""])
		city.label.hide()
		city.change_visual(City.TYPE.default)
		city.is_neighbor = false
		city.is_owned = false
	
	var team: String = Variables.my_team
	if team == "":
		for spectator in Variables.game.spectators:
			print(spectator)
			if multiplayer.get_unique_id() == spectator[0]:
				for city: City in get_children():
					city.change_color(City.TEAM_COLORS[city.data.ownership])
					city.label.show()
					city.change_visual(city.data.type)
		return
	
	for city: City in cities_by_team[team]:
		city.change_color(City.TEAM_COLORS[team])
		city.label.show()
		city.change_visual(city.data.type)
		city.is_neighbor = false
		city.is_owned = true
		
		for neighbor_uid in city.data.connections_to + city.data.connections_from:
			var neighbor: City = find_city(neighbor_uid)
			neighbor.change_color(City.TEAM_COLORS[neighbor.data.ownership])
			neighbor.label.show()
			neighbor.change_visual(neighbor.data.type)
			neighbor.is_neighbor = true
			neighbor.is_owned = false
			neighboring_cities.append(neighbor_uid)

func city_tick() -> void:
	for city: City in get_children():
		city.tick()

func reset_map() -> void:
	Variables.game.map = MapGenerator.generate_map(MapGenerator.SIZE.small, MapGenerator.CONNECTIONS.min, MapGenerator.AMOUNT.min)
	build_map()

func build_map() -> void:
	for city in get_children():
		city.queue_free()
	
	for road in road_manager.get_children():
		road.queue_free()
	
	for row: Array in Variables.game.map.cities:
		for city in row:
			if city == null:
				continue
			
			var new_city: City = CITY.instantiate()
			new_city.name = str(city.uid)
			add_child(new_city)
			
			new_city.city_manager = self
			new_city.road_manager = road_manager
			new_city.data = city
			var pos: Vector2 = (city.position + city.jitter) * MAP_SCALE
			#var pos: Vector2 = city.position * MAP_SCALE
			pos /= 50
			new_city.global_position = Vector3(pos.x, pos.y, city.jitter.x * 5)
			
			new_city.new_selection.connect(_new_selection)
			new_city.additional_selection.connect(_additional_selection)
			new_city.remove_selection.connect(_remove_selection)
			new_city.mouse_entered.connect(input_manager.change_hovered_city)
			new_city.mouse_exited.connect(input_manager.hide_hovered_city)
			
			pathfinding.add_point(city.uid, (city.position) * MAP_SCALE, 1.0)
			
			for UID in city.connections_to:
				var connection: Dictionary = Variables.game.map.find_city_template(UID)
				
				if connection == null or connection.is_empty():
					continue
				
				var new_road: Road = ROAD.instantiate()
				road_manager.add_child(new_road)
				
				new_road.road_manager = road_manager
				new_road.connect_road(city, connection, MAP_SCALE)
	
	for city: City in get_children():
		for connection_uid: int in city.data.connections_to:
			pathfinding.connect_points(city.data.uid, connection_uid)
