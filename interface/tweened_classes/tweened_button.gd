extends Button
class_name TweenedButton

signal fully_pressed()

@onready var audio_player := AudioStreamPlayer.new()

func _ready() -> void:
	offset_transform_enabled = true
	mouse_entered.connect(InterfaceManager.bounce_a_little.bind(self, 0.5))
	
	audio_player.bus = "button_sounds"
	add_child(audio_player)
	pressed.connect(
		func():
			audio_player.stream = AudioManager.get_next_button_click_sound()
			audio_player.play()
			fully_pressed.emit()
	)
