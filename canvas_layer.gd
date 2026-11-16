extends CanvasLayer

@onready var version_label: Label = $VersionLabel

func _ready() -> void:
	InterfaceManager.invert_shader = %Invert
	InterfaceManager.sunlight = %Sunlight
	%SettingsButton.pressed.connect(
		func():
			%SettingsMenu.show()
			#InterfaceManager.invert()
			#InterfaceManager.move_sunlight()
	)
	
	#(%Flair.material as ShaderMaterial).set_shader_parameter("tex_size", Vector2(get_window().size))
	#get_viewport().size_changed.connect(
		#func():
			#(%Flair.material as ShaderMaterial).set_shader_parameter("tex_size", Vector2(get_window().size)) 
	#)
	
	var version: String = ProjectSettings.get_setting("application/config/version", "unavailable")
	version_label.text = "POP OUT! Alpha version " + version + " Copyright © 2026 Twenty Quadrillion Ants."
