extends Resource
class_name MapButtonDefinition

@export var title: String
@export_multiline() var tooltip: String
@export var parent_title: String
@export var show_on_start: bool = true
@export var destroy_on_click: bool = false
@export var is_back_button: bool = false
@export var no_drag: bool = false
@export var no_push: bool = false
@export var spawn_offset_position: Vector2

@export var texture: Texture2D
