extends MarginContainer

@onready var back: Button = $VBoxContainer/Back

var current_handle: int = 0
var leaderboard_handles: Dictionary[StringName, int] = {
	"leaderboard1_api_name": 0,
	"leaderboard2_api_name": 0,
	"leaderboard3_api_name": 0,
}

func _ready() -> void:
	Steam.findLeaderboard("Wins Leaderboard")
	
	back.pressed.connect(
		func():
			%Screens.current_tab = 0
	)
	
	Steam.leaderboard_find_result.connect(_on_leaderboard_find_result)
	Steam.leaderboard_scores_downloaded.connect(_on_leaderboard_scores_downloaded)
	
	%ScoreList.item_clicked.connect(
		func(index: int, _at_position: Vector2, _mouse_button_index: int):
			Steam.activateGameOverlayToUser("stats", leaderboard_wins_last[index]["steam_id"])
	)

func _on_leaderboard_find_result(leaderboard_handle: int, found: int) -> void:
	if found != 1:
		print("Leaderboard handle could not be found: ", found)
		return
	
	Variables.wins_leaderboard_handle = leaderboard_handle
	
	Steam.downloadLeaderboardEntries(0, 100, 0, leaderboard_handle)

var leaderboard_wins_last: Array
func _on_leaderboard_scores_downloaded(_message: String, _leaderboard_handle: int, leaderboard_entries: Array) -> void:
	%ScoreList.clear()
	
	leaderboard_entries.sort_custom(sort_by_rank)
	
	leaderboard_wins_last = leaderboard_entries
	
	for entry in leaderboard_entries:
		%ScoreList.add_item(
			"#" + str(entry["global_rank"]) + " " + Steam.getFriendPersonaName(entry["steam_id"]) + " - " + str(entry["score"]) + " wins",
			get_avatar(entry["steam_id"]), 
			false
		)

func sort_by_rank(a, b) -> bool:
	if a["global_rank"] < b["global_rank"]:
		return true
	return false

func get_avatar(steam_id: int) -> Texture2D:
	var avatar_id := Steam.getMediumFriendAvatar(steam_id)
	var avatar_size = Steam.getImageSize(avatar_id)
	var image := Image.create_from_data(avatar_size["width"], avatar_size["height"], false, Image.FORMAT_RGBA8, Steam.getImageRGBA(avatar_id)["buffer"])
	var avatar := ImageTexture.create_from_image(image)
	avatar.set_size_override(Vector2i(32, 32))
	return avatar

#public static Texture2D GetAvatar(CSteamID id)
#{
	 #// See docs for when this is valid. Also for other sizes.
	 #int avatar_id = SteamFriends.GetMediumFriendAvatar(id);
	 #Texture2D avatar = null;
	 #if (!SteamUtils.GetImageSize(avatar_id, out uint width, out uint height)
				#&& width > 0
				#&& height > 0)
	 #{
		  #var image = new byte[width * height * 4];
		  #SteamUtils.GetImageRGBA(avatar_id, image, (int)(width * height * 4));
		  #avatar = new Texture2D((int)width, (int)height, TextureFormat.RGBA32, false, true);
		  #avatar.LoadRawTextureData(image);
		  #// Unity expects texture data to start from "bottom", so avatar
		  #// will be upside down. You could change the pixels here to fix it.
#
		  #avatar.Apply();
	 #}
	 #return avatar;
#}
