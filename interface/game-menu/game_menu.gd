extends Control
class_name GameMenu

signal game_started

@onready var city_manager: CityManager = $"../../../CityManager"

const CONTROL_MODULE = preload("uid://co4r53ydv1jt4")

func _ready() -> void:
	%StartGame.pressed.connect(
		func():
			%StartGame.hide()
			game_started.emit()
	)
	%SettingsMenu.menu_closed.connect(
		func():
			if Variables.game.is_game_running:
				populate_control_modules()
	)

func _process(_delta: float) -> void:
	if !Variables.game.is_game_running:
		return
	
	update_troops()

func update_troops() -> void:
	var total_amount: int = 0
	
	for city: City in city_manager.city_selections:
		total_amount += city.data.troops
	
	for module: ControlModule in %ControlModuleContainer.get_children():
		module.change_selection_amount(total_amount)

func populate_control_modules() -> void:
	for module in %ControlModuleContainer.get_children():
		module.queue_free()
	
	for module: Dictionary in Variables.settings.control_modules:
		var new_module: ControlModule = CONTROL_MODULE.instantiate()
		
		%ControlModuleContainer.add_child(new_module)
		
		new_module.setup(module.key, module.amount, module.percent)

func cleanup() -> void:
	%MoveCountBar.hide()
	%MoveCountLabel.hide()
	%Status.show()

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
	#%TeamList.self_modulate = color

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
