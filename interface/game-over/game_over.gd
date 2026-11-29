extends Control
class_name GameOver

signal close_menu

func _ready() -> void:
	%MainMenu.pressed.connect(
		func():
			hide()
			close_menu.emit()
	)
	#Steam.user_stats_received.connect(write_stats)
	Steam.leaderboard_scores_downloaded.connect(show_leaderboard_improvement)

func show_with_stats(winner_id: int) -> void:
	show()
	%WinnerLabel.text = Steam.getFriendPersonaName(winner_id) + " wins this battle!"
	Steam.requestUserStats(Steam.getSteamID())
	Steam.downloadLeaderboardEntries(10, 10, Steam.LEADERBOARD_DATA_REQUEST_GLOBAL_AROUND_USER, Variables.wins_leaderboard_handle)
	
	var panel: StyleBoxFlat = %Screens.get_theme_stylebox("panel")
	InterfaceManager.tween_quad_ease_out(panel, "skew:x", 0, 0.3)

#func write_stats(_game_id: int, _result: int, user_id: int) -> void:
	#var curr_wins := Steam.getUserStatInt(user_id, "wins")
	#var curr_losses := Steam.getUserStatInt(user_id, "loss")
	#var curr_ratio := Steam.getUserStatFloat(user_id, "wl_ratio")
	
	#%ItemList.add_item("Wins: " + str(curr_wins), null, false)
	#%ItemList.add_item("Losses: " + str(curr_losses), null, false)
	#%ItemList.add_item("W/L Ratio: " + str(curr_ratio), null, false)

func show_leaderboard_improvement(_message: String, _leaderboard_handle: int, leaderboard_entries: Array) -> void:
	%Leaderboard.clear()
	
	for entry in leaderboard_entries:
		%Leaderboard.add_item(
			"#" + str(entry["global_rank"]) + " " + Steam.getFriendPersonaName(entry["steam_id"]) + " - " + str(entry["score"]) + " wins",
			get_avatar(entry["steam_id"]), 
			false
		)

func get_avatar(steam_id: int) -> Texture2D:
	var avatar_id := Steam.getMediumFriendAvatar(steam_id)
	var avatar_size = Steam.getImageSize(avatar_id)
	var image := Image.create_from_data(avatar_size["width"], avatar_size["height"], false, Image.FORMAT_RGBA8, Steam.getImageRGBA(avatar_id)["buffer"])
	var avatar := ImageTexture.create_from_image(image)
	avatar.set_size_override(Vector2i(32, 32))
	return avatar
