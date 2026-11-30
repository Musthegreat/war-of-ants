extends RapierRigidBody2D
class_name ButtonMapButton

signal pressed(curr: ButtonMapButton)
signal destroyed()

@onready var button: TweenedButton = $Button
@onready var label: Label = $PanelContainer/Label

var curr_definition: MapButtonDefinition
var is_dragging: bool = false

func setup(definition: MapButtonDefinition) -> void:
	curr_definition = definition
	
	position = position + definition.spawn_offset_position
	
	label.text = definition.title
	button.tooltip_text = definition.tooltip
	
	button.fully_pressed.connect(
		func():
			pressed.emit(self)
			if definition.destroy_on_click:
				destroyed.emit()
				queue_free()
	)
	
	button.button_down.connect(func(): is_dragging = true)
	button.button_up.connect(func(): is_dragging = false)

func cull(parent_title: String, back_button: bool) -> void:
	if curr_definition.parent_title == "":
		return
	
	if curr_definition.parent_title != parent_title:
		destroyed.emit()
		queue_free()
	
	if back_button:
		destroyed.emit()
		queue_free()

func _physics_process(_delta: float) -> void:
	if is_dragging:
		var mouse := get_viewport().get_mouse_position()
		var dist: float = global_position.distance_to(mouse)
		var dir := global_position.direction_to(mouse)
		
		linear_velocity = dir * (dist * 1.5)
