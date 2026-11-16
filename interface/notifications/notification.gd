extends Control
class_name Notification

@onready var progress_bar: ProgressBar = %ProgressBar
@onready var title: Label = %Title
@onready var content: Label = %Content

const POPUP_TIME: float = 1

@export_range(0, 20, 1, "or_greater", "suffix:sec") var display_time: int = 3
@export var title_text: String = ""
@export_multiline() var content_text: String = ""

func _ready() -> void:
	%ContentContainer.offset_transform_position_ratio.x = 1

func notify() -> void:
	show()
	
	title.text = title_text
	content.text = content_text
	
	%ContentContainer.offset_transform_position_ratio.x = 1
	
	var tween = create_tween()
	
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_QUAD)
	
	tween.tween_property(%ContentContainer, "offset_transform_position_ratio:x", 0, POPUP_TIME)
	tween.tween_callback(start_countdown)

func start_countdown() -> void:
	var tween = create_tween()
	
	tween.tween_property(progress_bar, "value", 100, display_time)
	tween.tween_callback(close)

func close() -> void:
	var tween = create_tween()
	
	tween.set_ease(Tween.EASE_IN)
	tween.set_trans(Tween.TRANS_QUAD)
	
	tween.tween_property(%ContentContainer, "offset_transform_position_ratio:x", 1, POPUP_TIME)
	tween.tween_callback(
		func():
			hide()
	)
