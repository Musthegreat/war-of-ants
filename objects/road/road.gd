extends Node3D
class_name Road

@onready var curve: Curve3D = %Path3D.curve
@onready var mesh: CylinderMesh = %Line.mesh

const TROOPS = preload("uid://bmfkv4grbay3w")

enum DIRECTION {
	FORWARD,
	REVERSE
}

var road_manager: RoadManager

var city_1: Dictionary
var city_2: Dictionary
var travelers: Array

func connect_road(city: Dictionary, connection: Dictionary, map_scale: Vector2) -> void:
	city_1 = city
	city_2 = connection
	
	var pos1: Vector2 = ((city_1.position + city_1.jitter) * map_scale) / 50
	var pos2: Vector2 = ((city_2.position + city_2.jitter) * map_scale) / 50
	#var pos1: Vector2 = ((city_1.position) * map_scale) / 50
	#var pos2: Vector2 = ((city_2.position) * map_scale) / 50
	curve.add_point(Vector3(pos1.x, pos1.y, city_1.jitter.x * 5))
	curve.add_point(Vector3(pos2.x, pos2.y, city_2.jitter.x * 5))
	
	update(Vector3(pos1.x, pos1.y, city_1.jitter.x * 5), Vector3(pos2.x, pos2.y, city_2.jitter.x * 5))

func move_troops(team: String, amount: int, order_id: int, starting_point_uid: int) -> void:
	var new_troops: Troops = TROOPS.instantiate()
	%Path3D.add_child(new_troops)
	
	var troop_hidden: bool
	if city_1.ownership != Variables.my_team and !road_manager.city_manager.neighboring_cities.has(city_1.uid):
		if city_2.ownership != Variables.my_team and !road_manager.city_manager.neighboring_cities.has(city_2.uid):
			troop_hidden = true
	else:
		troop_hidden = false
	
	if starting_point_uid == city_1.uid:
		new_troops.display_and_move_along_path(team, amount, order_id, 0, troop_hidden, road_manager)
	else:
		new_troops.display_and_move_along_path(team, amount, order_id, 1, troop_hidden, road_manager)

func update(target1: Vector3, target2: Vector3) -> void:
	# Adjust positions
	var start: Vector3 = target1
	var end: Vector3 = target2
	
	# Calculate line
	var trail: Vector3 = end - start
	var direction: Vector3 = trail.normalized()
	var distance: float = trail.length()
	
	mesh.height = distance
	global_position = start + direction * (distance * 0.5)
	look_at(end)
