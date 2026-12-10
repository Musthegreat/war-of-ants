extends Control
class_name SettingsMenu

@onready var settings := Variables.settings
@onready var control_module_container: VBoxContainer = $VBoxContainer/TabContainer/MarginContainer/VBoxContainer/ScrollContainer/MarginContainer/VBoxContainer/ControlModuleContainer

const CONTROL_MODULE_SETTING = preload("uid://bdpev15lpejlw")

func _ready() -> void:
	load_settings()
	%MusicVolume.value_changed.connect(apply_volume_setting.bind("music"))
	%SFXVolume.value_changed.connect(apply_volume_setting.bind("sfx"))
	%BassVolume.value_changed.connect(apply_volume_setting.bind("bass"))

func load_settings() -> void:
	%MusicVolume.value = settings.music_volume
	%MusicVolumeNum.text = str(int(settings.music_volume)) + "%"
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("music"), settings.music_volume / 100)
	
	%SFXVolume.value = settings.sfx_volume
	%SFXVolumeNum.text = str(int(settings.sfx_volume)) + "%"
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("button_sounds"), settings.sfx_volume / 100)
	
	%BassVolume.value = settings.bass_volume
	%BassVolumeNum.text = str(settings.bass_volume) + "%"
	var low_shelf: AudioEffectLowShelfFilter = AudioServer.get_bus_effect(AudioServer.get_bus_index("Master"), 0)
	low_shelf.gain = settings.bass_volume / 100
	
	for module in settings.control_modules.size():
		var new_module_setting: ControlModuleSetting = CONTROL_MODULE_SETTING.instantiate()
		control_module_container.add_child(new_module_setting)
		new_module_setting.setup(settings.control_modules[module], module)
		
		new_module_setting.editing_keybind.connect(
			func(editing_module):
				for module_setting in control_module_container.get_children():
					if module_setting != editing_module:
						module_setting.stop_changing_keybind()
		)
		new_module_setting.keybind_changed.connect(
			func(editing_module, new_key: Key, old_key: Key):
				for module_setting: ControlModuleSetting in control_module_container.get_children():
					if module_setting != editing_module:
						if module_setting.curr_module.key == new_key:
							module_setting.force_change_keybind(old_key)
		)

func apply_volume_setting(value: float, type: String) -> void:
	match type:
		"music":
			AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("music"), value / 100)
			settings.music_volume = value
			%MusicVolumeNum.text = str(int(value)) + "%"
		"sfx":
			AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("button_sounds"), value / 100)
			settings.sfx_volume = value
			%SFXVolumeNum.text = str(int(value)) + "%"
		"bass":
			var low_shelf: AudioEffectLowShelfFilter = AudioServer.get_bus_effect(AudioServer.get_bus_index("Master"), 0)
			low_shelf.gain = value / 100
			%BassVolumeNum.text = str(value) + "%"
			settings.bass_volume = value
	
	ResourceSaver.save(settings)
