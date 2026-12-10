extends Node3D
class_name City

signal new_selection(city: City)
signal additional_selection(city: City)
signal remove_selection(city: City)

signal mouse_entered(city: City)
signal mouse_exited()

@onready var type_visual: Node3D = %TypeVisual
@onready var label: RichTextLabel = %Label

const normal_tick: int = 5
const factory_tick_boost: int = 10
const powerplant_tick_boost: int = 10
const capital_tick_boost: int = 15
const fort_defence_boost: float = 15
const artillery_defence_boost: float = 25

const factory_cost: int = 500
const powerplant_cost: int = 1500
const fort_cost: int = 400
const artillery_cost: int = 2000

const TEAM_COLORS: Dictionary = {
	"": Color("ffffffff"),
	"red": Color(0.856, 0.354, 0.242, 1.0),
	"blue": Color("24abe0ff"),
	"green": Color(0.333, 0.546, 0.191, 1.0),
	"yellow": Color.YELLOW,
	"orange": Color.ORANGE
}

enum TYPE {
	default,
	capital,
	factory,
	powerplant,
	fort,
	artillery
}

var city_manager: CityManager
var road_manager: RoadManager

var is_owned: bool = false
var is_neighbor: bool = false
var is_selected: bool = false
var in_combat: bool = false
var troops_per_tick: int = 0
var troops_against_city: Dictionary[String, int]
var defence_boost: float = 1.0

var data: Dictionary:
	set(value):
		data = value

@rpc("any_peer", "call_local", "reliable")
func end_combat() -> void:
	in_combat = false
	troops_against_city.clear()

@rpc("any_peer", "call_local", "unreliable_ordered")
func req_sync_city() -> void:
	pass

@rpc("authority", "call_local", "reliable")
func sync_city(team: String, type: TYPE = TYPE.default, troops: int = -1) -> void:
	data.ownership = team
	data.type = type
	
	clear_selection()
	
	set_type(type)
	
	change_color(TEAM_COLORS[team])
	
	if troops != -1:
		data.troops = troops
		troop_text_visual_goal = troops
	
	if multiplayer.is_server():
		city_manager.organize_cities_by_team.rpc()
		city_manager.recount_troops.rpc()

func set_type(type: TYPE) -> void:
	change_visual(type)
	
	troops_per_tick = normal_tick
	
	if data.type == TYPE.factory:
		troops_per_tick = factory_tick_boost
	elif data.type == TYPE.capital:
		troops_per_tick = capital_tick_boost
		troop_text_visual_goal = data.troops
	
	if data.type == TYPE.fort:
		defence_boost += fort_defence_boost
	
	for neighbor_uid in data.connections_from + data.connections_to:
		var city: City = city_manager.find_city(neighbor_uid)
		if city.data.ownership != data.ownership:
			continue
		
		if city.data.type == TYPE.powerplant and data.type != TYPE.default:
			troops_per_tick += powerplant_tick_boost
		
		if city.data.type == TYPE.artillery:
			defence_boost += artillery_defence_boost

func change_visual(type: TYPE) -> void:
	for visual in %TypeVisual.get_children():
		visual.hide()
	
	match type:
		TYPE.default:
			pass
		TYPE.capital:
			%Capital.show()
		TYPE.factory:
			%Factory.show()
		TYPE.powerplant:
			%Powerplant.show()
		TYPE.fort:
			%Fort.show()
		TYPE.artillery:
			%Artillery.show()

func handle_input(event: InputEvent, radius_select: bool) -> void:
	if data.ownership == "" or data.ownership == "spectator":
		return
	
	%ClickSound.stream = AudioManager.get_next_button_click_sound()
	%ClickSound.play()
	
	if event.is_action_released("select_city", true) and radius_select:
		additional_selection.emit(self)
		
	elif event.is_action_released("select_city", true) and !radius_select:
		if is_selected:
			remove_selection.emit(self)
		else:
			new_selection.emit(self)
		
	elif event.is_action_released("multi_select_city", true) and radius_select:
		additional_selection.emit(self)
		
	elif event.is_action_released("multi_select_city", true) and !radius_select:
		if is_selected:
			remove_selection.emit(self)
		else:
			additional_selection.emit(self)

func set_selection() -> void:
	InterfaceManager.shake_a_little_node3D(self, 1)
	is_selected = true
	%Selection.show()

func clear_selection() -> void:
	is_selected = false
	%Selection.hide()

func tick() -> void:
	if in_combat:
		combat_tick()
	else:
		if data.ownership != "":
			data.troops += troops_per_tick
			notif_send_troops.rpc(data.troops, false)
			
			Variables.game.stats[data.ownership].troops_produced += troops_per_tick

func combat_tick() -> void:
	troops_against_city[data.ownership] = data.troops
	
	for team in troops_against_city.keys():
		var attack_amount: int = 0
		var enemy_team := troops_against_city.duplicate(true)
		for other_team in enemy_team.keys():
			if other_team == team:
				continue
			
			attack_amount += enemy_team[other_team] / (10 + defence_boost)
			troops_against_city[team] -= attack_amount
			
			if other_team != "":
				Variables.game.stats[other_team].damage_delt += enemy_team[other_team] / (10 + defence_boost)
			
			if team != "":
				Variables.game.stats[team].damage_taken += attack_amount
		
		if data.ownership == team:
			data.troops = troops_against_city[team]
	
	var culled_contestants: Dictionary[String, int]
	for team in troops_against_city.keys():
		if troops_against_city[team] <= 0:
			if team == "":
				continue
			
			if team == data.ownership:
				if data.type == TYPE.capital:
					Variables.game.stats[team].capitals_lost += 1
				Variables.game.stats[team].cities_lost += 1
		else:
			culled_contestants[team] = troops_against_city[team]
	
	troops_against_city = culled_contestants
	
	if troops_against_city.size() == 1:
		for winner in troops_against_city.keys():
			if winner != data.ownership:
				if data.type == TYPE.capital:
					Variables.game.stats[winner].capitals_captured += 1
				
				Variables.game.stats[winner].cities_captured += 1
			
			sync_city.rpc(winner, data.type, troops_against_city[winner])
			end_combat.rpc()
	else:
		_resolve_combat_label.rpc(troops_against_city)

@rpc("authority", "call_remote", "unreliable_ordered")
func notif_send_troops(new_amount: int, skip_anim: bool = true) -> void:
	data.troops = new_amount
	if skip_anim:
		troop_text_visual_goal = new_amount

@rpc("any_peer", "call_local", "unreliable_ordered")
func req_send_troops(send_amount: int, path: PackedInt64Array, percent: bool) -> void:
	if multiplayer.is_server():
		send_troops(send_amount, path, percent)

func send_troops(send_amount: int, path: PackedInt64Array, percent: bool) -> void:
	var troops_to_send: int
	var fully_departing: bool = false
	if send_amount >= data.troops and !percent:
		troops_to_send = data.troops
		fully_departing = true
	elif percent:
		troops_to_send = ceil(data.troops * (send_amount / 100.0))
	else:
		troops_to_send = send_amount
	
	data.troops -= troops_to_send
	
	if troops_to_send == 0:
		return
	
	road_manager.notif_begin_travel.rpc_id(1, data.ownership, troops_to_send, Array(path))
	troop_text_visual_goal = data.troops
	
	#city_manager.recount_troops.call_deferred()
	notif_send_troops.rpc(data.troops)
	
	# remove ownership from a city when fully departing it.
	if fully_departing:
		sync_city.rpc("", data.type, 0)

@rpc("any_peer", "call_local", "unreliable_ordered")
func receieve_troops(amount: int) -> void:
	data.troops += amount
	troop_text_visual_goal = data.troops

@rpc("any_peer", "call_local", "unreliable_ordered")
func begin_combat(team: String, amount: int) -> void:
	if troops_against_city.has(team):
		troops_against_city[team] += amount
		
	else:
		troops_against_city[team] = amount
	in_combat = true

@rpc("any_peer", "call_local", "unreliable_ordered")
func req_attempt_upgrade(type: TYPE) -> void:
	res_attempt_upgrade.rpc(type)

@rpc("authority", "call_local", "unreliable_ordered")
func res_attempt_upgrade(type: TYPE) -> void:
	if data.type == TYPE.capital:
		return
	
	match type:
		TYPE.factory:
			if data.troops >= factory_cost:
				data.troops -= factory_cost
				data.type = type
				set_type(type)
		TYPE.powerplant:
			if data.troops >= powerplant_cost:
				data.troops -= powerplant_cost
				data.type = type
				set_type(type)
				city_manager.update_neighbors_type(self)
		TYPE.fort:
			if data.troops >= fort_cost:
				data.troops -= fort_cost
				data.type = type
				set_type(type)
		TYPE.artillery:
			if data.troops >= artillery_cost:
				data.troops -= artillery_cost
				data.type = type
				set_type(type)
		_:
			return
	
	troop_text_visual_goal = data.troops

func _ready() -> void:
	%Area2D.mouse_entered.connect(
		func():
			InterfaceManager.shake_a_little_node3D(self, 0.5)
			mouse_entered.emit(self)
	)
	%Area2D.mouse_exited.connect(
		func():
			mouse_exited.emit()
	)

var troop_text_visual_goal: float = 0
func _process(_delta: float) -> void:
	troop_text_visual_goal = move_toward(troop_text_visual_goal, data.troops, 0.2)
	if !in_combat:
		%Label.clear()
		%Label.push_outline_color(Color.BLACK)
		%Label.push_outline_size(17)
		%Label.push_color(TEAM_COLORS[data.ownership])
		%Label.append_text(_num_to_string(round(int(troop_text_visual_goal))))
		%Label.pop_all()

@rpc("authority", "call_local", "reliable")
func _resolve_combat_label(culled_contestants: Dictionary) -> void:
	%Label.clear()
	%Label.push_outline_color(Color.BLACK)
	%Label.push_outline_size(17)
	
	culled_contestants.sort()
	var culled_contestants_keys: Array = culled_contestants.keys()
	culled_contestants_keys.reverse()
	
	for contestants in culled_contestants_keys:
		%Label.push_color(TEAM_COLORS[contestants])
		if %Label.get_parsed_text() == "":
			if contestants == "":
				%Label.append_text("neutral" + ": " + str(_num_to_string(culled_contestants[contestants])))
			else:
				%Label.append_text(contestants + ": " + str(_num_to_string(culled_contestants[contestants])))
		else:
			if contestants == "":
				%Label.newline()
				%Label.append_text("neutral" + ": " + str(_num_to_string(culled_contestants[contestants])))
			else:
				%Label.newline()
				%Label.append_text(contestants + ": " + str(_num_to_string(culled_contestants[contestants])))
	
	%Label.pop_all()

func change_color(color: Color) -> void:
	for child in %TypeVisual.get_children():
		if child is Node3D:
			var shader: StandardMaterial3D = (child.get_child(0) as MeshInstance3D).material_override
			shader.albedo_color = color
	
	%Planet.get_surface_override_material(0).albedo_color = color

func _num_to_string(num: int) -> String:
	if num >= 1000000000000:
		return str(snapped(num / 1000000000000.0, 0.1)) + "T"
	
	if num >= 1000000000:
		return str(snapped(num / 1000000000.0, 0.1)) + "B"
	
	if num >= 1000000:
		return str(snapped(num / 1000000.0, 0.1)) + "M"
	
	if num >= 1000:
		return str(snapped(num / 1000.0, 0.1)) + "K"
	
	return str(num)
