extends MarginContainer
class_name GameMenu

signal game_started

@onready var control_module_container: HBoxContainer = %ControlModuleContainer

const CONTROL_MODULE = preload("uid://co4r53ydv1jt4")

var city_manager: CityManager

func _ready() -> void:
	%StartGame.pressed.connect(
		func():
			%StartGame.hide()
			game_started.emit()
	)
	#%SettingsMenu.menu_closed.connect(
		#func():
			#if Variables.game.is_game_running:
				#populate_control_modules()
	#)

func populate_control_modules() -> void:
	for module in control_module_container.get_children():
		module.queue_free()
	
	for module: Dictionary in Variables.settings.control_modules:
		var new_module: ControlModule = CONTROL_MODULE.instantiate()
		
		control_module_container.add_child(new_module)
		
		new_module.setup(module.key, module.amount, module.percent)

func cleanup() -> void:
	%MoveCountBar.hide()
	%MoveCountLabel.hide()
	%StartGame.hide()
	%Status.show()
	%MoveCountLabel.show()
	%MoveAmountContainer.show()
	for child in %ControlModuleContainer.get_children():
		child.queue_free()
	change_team_color("")

func start_game() -> void:
	populate_control_modules()
	update_move_count_bar()
	%MoveCountBar.show()
	%MoveCountLabel.show()

func show_start_game_button() -> void:
	%Status.hide()
	%StartGame.show()

func update_status_to_ready() -> void:
	%Status.text = "Waiting for host to start the game..."

func update_player_board() -> void:
	%Status.hide()
	%TeamList.clear()
	
	%TeamList.add_item("First to 80% control wins", null, false)
	for team in Variables.game.players.keys():
		if Variables.game.players[team].is_empty():
			continue
		var control_percentage: int = (city_manager.cities_by_team[team].size() / float(city_manager.get_children().size())) * 100
		%TeamList.add_item(team + ": " + str(control_percentage) + "%", null, false)

func change_team_color(team: String) -> void:
	if team == "spectator":
		return
	
	var color: Color = City.TEAM_COLORS[team]
	
	%MoveCountBar.self_modulate = color
	%MoveCountLabel.self_modulate = color
	%MoveAmountContainer.modulate = color

func update_move_count_bar() -> void:
	var moves_available: int = Variables.game.max_order_amount - Variables.move_counter
	
	%MoveCountBar.max_value = Variables.game.max_order_amount
	%MoveCountBar.value = moves_available
	%MoveCountLabel.text = str(moves_available) + "/" + str(Variables.game.max_order_amount) + " Moves Available"

func transition_to_spectator() -> void:
	%Status.hide()
	%MoveCountBar.hide()
	%MoveCountLabel.hide()
	%MoveAmountContainer.hide()
