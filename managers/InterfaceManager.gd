extends Node

var user_profile: UserProfile

#region Delicious Flavors
var invert_shader: ColorRect
var is_inverted: bool = false

func invert() -> void:
	var tween := create_tween()
	
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_SINE)
	
	if is_inverted:
		tween.tween_method(func(value): invert_shader.material.set_shader_parameter("alpha_decay", value), 1.0, 0.0, 1)
		is_inverted = false
	else:
		tween.tween_method(func(value): invert_shader.material.set_shader_parameter("alpha_decay", value), 0.0, 1.0, 1)
		is_inverted = true

var sunlight: TextureRect
var current_sun_corner: int = 0
const sun_corners: Array = [
	Vector2(0.0, 0.0),
	Vector2(0.0, 1.0),
	Vector2(1.0, 1.0),
	Vector2(1.0, 0.0)
]
func move_sunlight() -> void:
	var tween := create_tween()
	
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	
	var gradient: GradientTexture2D = sunlight.texture
	
	tween.tween_property(gradient, "fill_from", sun_corners[current_sun_corner], 2)
	if current_sun_corner == sun_corners.size() - 1:
		current_sun_corner = 0
	else:
		current_sun_corner += 1

var time: float
func _process(delta: float) -> void:
	time += delta
	
	if !sunlight:
		return
	
	var gradient: GradientTexture2D = sunlight.texture
	gradient.fill_to.x = sin(time * 0.5) + 2
	gradient.fill_to.y = cos(time * 0.5) + 2
	sunlight.modulate = Color(1.0, 1.0, 1.0, sin(time * 0.05) - 0.8)
#endregion

#region Crunchy Animations
func shake_a_little(control: Control, magnitude: float = 1.0) -> void:
	var tween = control.create_tween()
	
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(control, "offset_transform_rotation", deg_to_rad(magnitude * -10), 0.1)
	tween.tween_property(control, "offset_transform_rotation", deg_to_rad(magnitude * 10), 0.1)
	tween.tween_property(control, "offset_transform_rotation", deg_to_rad(0), 0.1)

func bounce_a_little(control: Control, magnitude: float = 1.0) -> void:
	var tween = control.create_tween()
	
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(control, "offset_transform_position_ratio:y", magnitude * 0.2, 0.05)
	tween.tween_property(control, "offset_transform_position_ratio:y", 0.0, 0.1)

func shake_a_little_node3D(node3d: Node3D, magnitude: float = 1.0) -> void:
	var tween = node3d.create_tween()
	
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(node3d, "rotation:x", deg_to_rad(magnitude * -10), 0.1)
	tween.tween_property(node3d, "rotation:x", deg_to_rad(magnitude * 10), 0.1)
	tween.tween_property(node3d, "rotation:x", deg_to_rad(0), 0.1)

func bounce_a_little_node3D(node3d: Node3D, magnitude: float = 1.0) -> void:
	var tween = node3d.create_tween()
	
	var og_position: float = node3d.position.y
	
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(node3d, "position:y", og_position + (magnitude * 5), 0.10)
	tween.tween_property(node3d, "position:y", og_position, 0.1)

var quad_ease_out: Tween
func tween_quad_ease_out(object: Object, property: String, to: Variant, duration: float) -> Signal:
	if quad_ease_out:
		quad_ease_out.kill()
	quad_ease_out = create_tween()
	
	quad_ease_out.set_trans(Tween.TRANS_QUAD)
	quad_ease_out.set_ease(Tween.EASE_OUT)
	
	quad_ease_out.tween_property(object, property, to, duration)
	return quad_ease_out.finished

var quad_ease_in_out: Tween
func tween_quad_ease_in_out(object: Object, property: String, to: Variant, duration: float) -> Signal:
	if quad_ease_in_out:
		quad_ease_in_out.kill()
	quad_ease_in_out = create_tween()
	
	quad_ease_in_out.set_trans(Tween.TRANS_QUAD)
	quad_ease_in_out.set_ease(Tween.EASE_IN_OUT)
	
	quad_ease_in_out.tween_property(object, property, to, duration)
	return quad_ease_in_out.finished
#endregion
