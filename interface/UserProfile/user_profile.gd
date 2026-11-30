extends Control
class_name UserProfile

@onready var texture_rect: TextureRect = $PanelContainer/MarginContainer/VBoxContainer/HBoxContainer/TextureRect

func show_user(steam_id: int) -> void:
	texture_rect.texture = get_avatar(steam_id)

func _ready() -> void:
	pass

func get_avatar(steam_id: int) -> Texture2D:
	var avatar_id := Steam.getMediumFriendAvatar(steam_id)
	var avatar_size = Steam.getImageSize(avatar_id)
	var image := Image.create_from_data(avatar_size["width"], avatar_size["height"], false, Image.FORMAT_RGBA8, Steam.getImageRGBA(avatar_id)["buffer"])
	var avatar := ImageTexture.create_from_image(image)
	avatar.set_size_override(Vector2i(32, 32))
	return avatar
