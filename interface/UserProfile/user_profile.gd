extends Control
class_name UserProfile

@onready var username: Label = $PanelContainer/MarginContainer/VBoxContainer/HBoxContainer2/Username
@onready var button_map: ButtonMap = $PanelContainer/MarginContainer/VBoxContainer/HBoxContainer/ButtonMap
@onready var close: Button = $PanelContainer/MarginContainer/VBoxContainer/Close

var curr_steam_id: int

func show_user(steam_id: int) -> void:
	curr_steam_id = steam_id
	
	get_avatar_steam_id(steam_id)
	Steam.requestUserStats(steam_id)
	
	username.text = Steam.getFriendPersonaName(steam_id)
	show()

func _ready() -> void:
	close.pressed.connect(hide)
	Steam.user_stats_received.connect(_update_stats)
	
	button_map.pressed.connect(_button_pressed)

func _button_pressed(title: String, _parent_title: String) -> void:
	match title:
		"player":
			Steam.activateGameOverlayToUser("steamid", curr_steam_id)

func _update_stats(_game_id: int, _result: int, user_id: int) -> void:
	var curr_wins := Steam.getUserStatInt(user_id, "wins")
	var curr_losses := Steam.getUserStatInt(user_id, "loss")
	
	var total_games: int = curr_wins + curr_losses
	var win_percentage: float = curr_wins / float(total_games)
	
	button_map.buttons[1].title = "wins " + str(curr_wins)
	button_map.buttons[2].title = "losses " + str(curr_losses)
	button_map.buttons[3].title = "total " + str(total_games)
	if curr_losses == 0:
		button_map.buttons[4].title = "undefeated"
	else:
		button_map.buttons[4].title = str(win_percentage * 100.0 ) + "% wins"
	button_map._setup_buttons()

func get_avatar_steam_id(steam_id: int) -> void:
	var avatar_id := Steam.getLargeFriendAvatar(steam_id)
	var avatar_size = Steam.getImageSize(avatar_id)
	var image := Image.create_from_data(avatar_size["width"], avatar_size["height"], false, Image.FORMAT_RGBA8, Steam.getImageRGBA(avatar_id)["buffer"])
	var avatar := ImageTexture.create_from_image(image)
	avatar.set_size_override(Vector2i(100, 100))
	button_map.buttons[0].texture = avatar
