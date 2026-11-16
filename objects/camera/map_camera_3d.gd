extends Camera3D
class_name MapCamera3D

@onready var max_zoom = position.z + 10
@onready var min_zoom = position.z - 20

const ZOOM_SENS = 3
const ZOOM_PAN_SENS = 1
const PAN_SENS = 0.05

var target_position: Vector3 = position
var is_panning: bool = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("zoom_in"):
		zoom(-1)
	elif event.is_action_pressed("zoom_out"):
		zoom(1)
	elif event.is_action_pressed("pan_camera"):
		is_panning = true
	elif event.is_action_released("pan_camera"):
		is_panning = false
	
	if event is InputEventMouseMotion and is_panning:
		pan(event.relative)

func zoom(factor: int) -> void:
	var mouse := get_window().get_mouse_position()
	var point := project_position(mouse, position.z)
	var direction: Vector3 = position.direction_to(point)
	
	if target_position.z != min_zoom and target_position.z != max_zoom:
		target_position.x += direction.x * ZOOM_PAN_SENS
		target_position.y += direction.y * ZOOM_PAN_SENS
	target_position.z = clampf(target_position.z + ZOOM_SENS * factor, min_zoom, max_zoom)

func pan(pan_relative: Vector2) -> void:
	target_position.x -= pan_relative.x * PAN_SENS * (target_position.z / max_zoom)
	target_position.y += pan_relative.y * PAN_SENS * (target_position.z / max_zoom)

func _process(_delta: float) -> void:
	position = lerp(position, target_position, 0.2)
