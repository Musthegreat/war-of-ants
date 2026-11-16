extends MapCamera2D
class_name PopOutCamera

const small_map_offset := Vector2(-972.129, -180.331)
const small_map_zoom := Vector2(0.512, 0.512)

func _ready():
	super()
	
	offset = small_map_offset
	zoom = small_map_zoom

func _unhandled_input(event):
	#if !Variables.game.is_game_running:
	#	return
	
	super(event)
