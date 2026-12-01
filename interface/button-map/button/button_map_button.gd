extends RapierRigidBody2D
class_name ButtonMapButton

signal pressed(curr: ButtonMapButton)
signal destroyed()

@onready var button: TweenedButton = $Button
@onready var label: Label = $LabelHighlight/Label
@onready var label_highlight: PanelContainer = $LabelHighlight
@onready var texture_rect: TextureRect = $TextureRect

var curr_definition: MapButtonDefinition
var is_dragging: bool = false

func setup(definition: MapButtonDefinition) -> void:
	curr_definition = definition
	
	if definition.spawn_offset_position:
		position = definition.spawn_offset_position
	button.tooltip_text = definition.tooltip
	
	if !definition.texture:
		label.text = definition.title
	else:
		label_highlight.queue_free()
		
		texture_rect.texture = definition.texture
		button.size = definition.texture.get_size()
		button.set_anchors_preset(Control.PRESET_CENTER)
		button.set_position(Vector2(definition.texture.get_size() * -0.5))
		button.flat = true
	
	if definition.no_push:
		freeze = true
	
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
	if curr_definition.no_drag:
		return
	
	if is_dragging:
		var mouse := get_viewport().get_mouse_position()
		var dist: float = global_position.distance_to(mouse)
		var dir := global_position.direction_to(mouse)
		
		linear_velocity = dir * (dist * 1.5)
