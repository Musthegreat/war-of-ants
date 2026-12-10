extends Node2D
class_name ButtonMap

signal pressed(title: String, parent_title: String)

@export var start_setup_on_ready: bool = true
@export_flags_2d_physics var physics_layer: int = 1

@export var buttons: Array[MapButtonDefinition]
@export var connections: Array[Vector2i]

@onready var camera: Camera2D = $Camera2D

const BUTTON_MAP_BUTTON = preload("uid://vldbocfxqb1n")

var created_buttons: Dictionary[MapButtonDefinition, ButtonMapButton]

func force_press(title: String, parent_title: String) -> void:
	for button in get_children():
		if button is ButtonMapButton:
			if button.curr_definition.title == title and button.curr_definition.parent_title == parent_title:
				for child in get_children():
					if child is Camera2D:
						continue
					
					if child == button:
						continue
					
					child.cull(button.curr_definition.parent_title, button.curr_definition.is_back_button)
				_create_children(button)

func hide_button(title: String, parent_title: String, refresh: bool = false) -> void:
	for button in buttons:
		if button.title == title and button.parent_title == parent_title:
			button.show_on_start = false
			
			if refresh:
				_setup_buttons()
			return

func show_button(title: String, parent_title: String, refresh: bool = false) -> void:
	for button in buttons:
		if button.title == title and button.parent_title == parent_title:
			button.show_on_start = true
			
			if refresh:
				_setup_buttons()
			return

func _ready() -> void:
	_setup_buttons()

func _setup_buttons() -> void:
	created_buttons.clear()
	
	for child in get_children():
		if child is Camera2D:
			continue
		
		child.queue_free()
	
	for button in buttons:
		if !button.show_on_start:
			continue
		
		var new_button: ButtonMapButton = BUTTON_MAP_BUTTON.instantiate()
		
		add_child(new_button)
		created_buttons[button] = new_button
		new_button.collision_layer = physics_layer
		new_button.collision_mask = physics_layer
		new_button.setup(button)
		new_button.pressed.connect(_button_pressed)
		new_button.destroyed.connect(func(): created_buttons.erase(button))

func _create_children(pressed_button: ButtonMapButton) -> void:
	for button in buttons:
		if button.parent_title == pressed_button.curr_definition.title:
			var new_button: ButtonMapButton = BUTTON_MAP_BUTTON.instantiate()
			add_child(new_button)
			new_button.position = pressed_button.position
			
			created_buttons[button] = new_button
			new_button.setup(button)
			
			new_button.pressed.connect(_button_pressed)
			new_button.destroyed.connect(func(): created_buttons.erase(button))

func _button_pressed(button: ButtonMapButton):
	for child in get_children():
		if child is Camera2D:
			continue
		
		if child == button:
			continue
		
		child.cull(button.curr_definition.parent_title, button.curr_definition.is_back_button)
	pressed.emit(button.curr_definition.title, button.curr_definition.parent_title)
	_create_children(button)

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	for connection in connections:
		if !created_buttons.has(buttons[connection.x]):
			continue
		
		if !created_buttons.has(buttons[connection.y]):
			continue
		
		draw_line(
			created_buttons[buttons[connection.x]].position,
			created_buttons[buttons[connection.y]].position,
			Color.BLACK, 5, true
		)
