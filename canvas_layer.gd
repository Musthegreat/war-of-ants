extends CanvasLayer

@onready var version_label: Label = $VersionLabel

func _ready() -> void:
	InterfaceManager.sunlight = %Sunlight
	
	var version: String = ProjectSettings.get_setting("application/config/version", "unavailable")
	version_label.text = "POP OUT! Alpha version " + version + " Copyright © 2026 Twenty Quadrillion Ants."
