extends Control
class_name GameOver

signal recreate_map()
signal left_lobby()

@onready var winner_label: Label = $PanelContainer/VBoxContainer/HBoxContainer/WinnerLabel
@onready var winner_pfp: TextureRect = $PanelContainer/VBoxContainer/HBoxContainer/WinnerPfp

@onready var info_label: Label = $PanelContainer/VBoxContainer/VBoxContainer/InfoLabel
@onready var leave_lobby: Button = $PanelContainer/VBoxContainer/VBoxContainer/LeaveLobby
@onready var host_start: Button = $PanelContainer/VBoxContainer/VBoxContainer/HostStart

func _ready() -> void:
	host_start.pressed.connect(_restart_match.rpc)
	leave_lobby.pressed.connect(_leave_lobby)

func show_with_stats(winner_id: int) -> void:
	var style_box: StyleBoxFlat = %Screens.get_theme_stylebox("panel")
	InterfaceManager.tween_quad_ease_out(style_box, "skew:x", 0, 0.3)
	
	if !OS.has_feature("local"):
		winner_pfp.texture = _get_avatar(winner_id)
		winner_label.text = Steam.getFriendPersonaName(winner_id) + " is victor."
	
	if multiplayer.is_server():
		host_start.show()
	else:
		info_label.show()
	
	show()

func _get_avatar(steam_id: int) -> Texture2D:
	var avatar_id := Steam.getMediumFriendAvatar(steam_id)
	var avatar_size = Steam.getImageSize(avatar_id)
	var image := Image.create_from_data(avatar_size["width"], avatar_size["height"], false, Image.FORMAT_RGBA8, Steam.getImageRGBA(avatar_id)["buffer"])
	var avatar := ImageTexture.create_from_image(image)
	return avatar

@rpc("authority", "call_local", "reliable")
func _restart_match() -> void:
	if multiplayer.is_server():
		host_start.hide()
		recreate_map.emit()
	else:
		info_label.hide()

func _leave_lobby() -> void:
	left_lobby.emit()
	
	host_start.hide()
	info_label.hide()
