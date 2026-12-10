extends Resource
class_name Settings

@export var update_reseter: bool = true

#region Sounds
@export var music_volume: float = 80
@export var sfx_volume: float = 80
@export var bass_volume: float = 100
#endregion

@export var control_modules: Array = [
	{"key": Key.KEY_Q, "amount": 50, "percent": false},
	{"key": Key.KEY_E, "amount": 100, "percent": false},
	{"key": Key.KEY_R, "amount": 500, "percent": false},
	{"key": Key.KEY_F, "amount": 50, "percent": true},
	{"key": Key.KEY_G, "amount": 100, "percent": true}
]

const SETTINGS_PATH: String = "user://settings.tres"
const CONTROL_MODULE: Dictionary = {
	"key": Key.KEY_0,
	"amount": 50,
	"percent": false
}

static func obtain() -> Settings:
	var settings: Settings = ResourceLoader.load(SETTINGS_PATH)
	if settings:
		if settings.update_reseter:
			settings = Settings.new()
			settings.resource_path = SETTINGS_PATH
			settings.update_reseter = false
			ResourceSaver.save(settings)
		return settings
	else:
		var new_settings := Settings.new()
		new_settings.resource_path = SETTINGS_PATH
		new_settings.update_reseter = false
		ResourceSaver.save(new_settings)
		return new_settings
