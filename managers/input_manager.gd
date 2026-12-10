extends Node3D
class_name SelectionManager

@onready var city_manager: CityManager = $"../CityManager"
@onready var main_menu: MainMenu = %MainMenu
@onready var collision: CollisionShape3D = $HoverSelect/CollisionShape3D
@onready var hover_select: Area3D = $HoverSelect

var multi_select_mode: bool = false

var selected_cities: Array

func change_hovered_city(city: City) -> void:
	if !Variables.game.is_game_running:
		%HoverVisual.hide()
		return
	
	if !city.is_neighbor and !city.is_owned:
		%HoverVisual.hide()
		return
	
	if %HoverVisual.visible:
		%HoverVisual.show()
	
	%HoverVisual.global_position = city.global_position

func hide_hovered_city() -> void:
	%HoverVisual.hide()

func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	var mouse := camera.project_position(get_viewport().get_mouse_position(), camera.position.z)
	
	if multi_select_mode:
		_change_circle_select_radius(hover_select.global_position.distance_to(mouse) + 0.01)

func _unhandled_input(event: InputEvent) -> void:
	if !Variables.game.is_game_running:
		return
	
	if event.is_action_pressed("select_city"):
		multi_select_mode = true
		_position_shape_cast()
		
	elif event.is_action_released("select_city") and multi_select_mode:
		multi_select_mode = false
		
		%UpgradePopup.hide()
		
		var cities := await _check_for_cities(false)
		
		if cities.is_empty():
			city_manager.clear_selection()
			_change_circle_select_radius(0.3)
		
		for city: City in cities:
			if (collision.shape as SphereShape3D).radius >= 0.3:
				city.handle_input(event, true)
			else:
				city.handle_input(event, false)
		
		_change_circle_select_radius(0.3)
	
	elif event.is_action_pressed("upgrade_city"):
		var cities := await _check_for_cities()
		
		if cities.size() != 1:
			return
		
		if cities[0].data.ownership != Variables.my_team:
			return
		
		city_manager.clear_selection()
		city_manager._additional_selection(cities[0])
		
		%UpgradePopup.show()
		%UpgradePopup.selected_city = cities[0]
	
	elif event is InputEventKey:
		for module in Variables.settings.control_modules:
			if event.keycode == module.key and !event.is_echo() and event.pressed:
				if Variables.move_counter >= Variables.game.max_order_amount:
					return
				
				var cities := await _check_for_cities()
				
				if cities.size() != 1:
					return
				
				Variables.move_counter += 1
				main_menu.game_menu.update_move_count_bar()
				
				for city: City in cities:
					if city.is_owned or city.is_neighbor:
						city_manager.send_troops_by_selection(module.amount, module.percent, city)

func _check_for_cities(change_position: bool = true) -> Array:
	var cities: Array
	
	if change_position:
		_position_shape_cast()
	
	await get_tree().create_timer(0.05).timeout
	
	for body in hover_select.get_overlapping_areas():
		var collider = body.get_parent()
		if collider is City:
			if collider.is_owned or collider.is_neighbor:
				cities.append(collider)
	return cities

func _position_shape_cast() -> void:
	var mouse := get_viewport().get_mouse_position()
	var camera := get_viewport().get_camera_3d()
	var projected_position := camera.project_position(mouse, camera.position.z)
	hover_select.global_position = projected_position
	%CircleSelectVisual.global_position = projected_position
	hover_select.force_update_transform()

func _change_circle_select_radius(radius: float) -> void:
	collision.shape.radius = radius
	(%CircleSelectVisual.mesh as SphereMesh).radius = radius
	(%CircleSelectVisual.mesh as SphereMesh).height = radius * 2
