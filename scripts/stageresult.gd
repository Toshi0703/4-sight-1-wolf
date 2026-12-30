extends Control

@export_file("*.tscn") var next_scene: String

func _ready() -> void:
	$NextStageButton.pressed.connect(Go_Next_Stage)


func Go_Next_Stage() -> void:
	get_tree().change_scene_to_file(next_scene)
