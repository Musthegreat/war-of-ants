extends Node3D

func _ready() -> void:
	await get_tree().create_timer(1).timeout
	
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT)
	
	tween.tween_property(%PathFollow3D, "progress_ratio", 1, 4)

func _process(_delta: float) -> void:
	%Camera3D.look_at(%Sketchfab_Scene.global_position)
