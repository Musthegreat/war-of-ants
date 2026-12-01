extends BoxContainer
class_name MarqueeLabel

@export var scroll_speed: float = 100
@export var label_settings: LabelSettings
@export var minimum_size: Vector2
@export_multiline() var message: String: set = _update_marquee

var num_chars: int

func _update_marquee(value: String) -> void:
	message = value
	
	var split := value.split("")
	num_chars = split.size()
	
	for character in split:
		var new_label := Label.new()
		new_label.text = character
		new_label.label_settings = label_settings
		new_label.custom_minimum_size = minimum_size
		new_label.custom_maximum_size = minimum_size
		add_child(new_label)

func _process(delta: float) -> void:
	for child in get_children():
		if child is Control:
			if !vertical:
				child.position.x -= scroll_speed * delta
				if child.position.x + child.size.x <= position.x:
					child.position.x = size.x + (num_chars * minimum_size.x)
			else:
				child.position.y -= scroll_speed
				if child.position.y <= position.y:
					child.position.y = -position.y
