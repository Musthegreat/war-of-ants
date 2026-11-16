extends Node

@onready var dynamic_track_player_1 := AudioStreamPlayer.new()
@onready var dynamic_track_player_2 := AudioStreamPlayer.new()
@onready var dynamic_track_player_3 := AudioStreamPlayer.new()

const button_click_sounds: Array = [
	"res://sounds/buttons/click/button_sound1.mp3",
	"res://sounds/buttons/click/button_sound2.mp3",
	"res://sounds/buttons/click/button_sound3.mp3",
	"res://sounds/buttons/click/button_sound4.mp3",
	"res://sounds/buttons/click/button_sound5.mp3",
	"res://sounds/buttons/click/button_sound6.mp3"
]

var current_button_click_sound: int = 0

func get_next_button_click_sound() -> AudioStream:
	var sound: AudioStream = load(button_click_sounds[current_button_click_sound])
	current_button_click_sound += 1
	if current_button_click_sound > button_click_sounds.size() - 1:
		current_button_click_sound = 0
	
	return sound

func _ready() -> void:
	#if !OS.has_feature("console"):
		#return
	
	add_child(dynamic_track_player_1)
	add_child(dynamic_track_player_2)
	add_child(dynamic_track_player_3)
	
	dynamic_track_player_1.bus = "dynamic_track_1"
	dynamic_track_player_2.bus = "dynamic_track_2"
	dynamic_track_player_3.bus = "dynamic_track_3"
	
	dynamic_track_player_1.stream = preload("uid://dtc3upukb2wb2")
	dynamic_track_player_2.stream = preload("uid://cbbirq4p3a4aj")
	dynamic_track_player_3.stream = preload("uid://x0woi8a7va8f")
	
	dynamic_track_player_1.play()
	dynamic_track_player_2.play()
	dynamic_track_player_3.play()
	
	engage_track("dynamic_track_1")

func tween_volume(volume: float, bus_id: int) -> void:
	AudioServer.set_bus_volume_db(bus_id, volume)

var dynamic_tween_1: Tween
var dynamic_tween_2: Tween
var dynamic_tween_3: Tween
func engage_track(bus_name: String, speed: float = 5.0) -> void:
	var bus_id: int = AudioServer.get_bus_index(bus_name)
	var tween: Tween
	
	match bus_name:
		"dynamic_track_1":
			if dynamic_tween_1:
				dynamic_tween_1.kill()
			dynamic_tween_1 = create_tween()
			tween = dynamic_tween_1
		"dynamic_track_2":
			if dynamic_tween_2:
				dynamic_tween_2.kill()
			dynamic_tween_2 = create_tween()
			tween = dynamic_tween_2
		"dynamic_track_3":
			if dynamic_tween_3:
				dynamic_tween_3.kill()
			dynamic_tween_3 = create_tween()
			tween = dynamic_tween_3
	
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_method(tween_volume.bind(bus_id), AudioServer.get_bus_volume_db(bus_id), -6, speed)

func disengage_track(bus_name: String, speed: float = 5.0) -> void:
	var bus_id: int = AudioServer.get_bus_index(bus_name)
	var tween: Tween
	
	match bus_name:
		"dynamic_track_1":
			if dynamic_tween_1:
				dynamic_tween_1.kill()
			dynamic_tween_1 = create_tween()
			tween = dynamic_tween_1
		"dynamic_track_2":
			if dynamic_tween_2:
				dynamic_tween_2.kill()
			dynamic_tween_2 = create_tween()
			tween = dynamic_tween_2
		"dynamic_track_3":
			if dynamic_tween_3:
				dynamic_tween_3.kill()
			dynamic_tween_3 = create_tween()
			tween = dynamic_tween_3
	
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_method(tween_volume.bind(bus_id), AudioServer.get_bus_volume_db(bus_id), -50, speed)
