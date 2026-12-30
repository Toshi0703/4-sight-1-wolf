extends Control

@export_file("*.tscn") var next_scene: String

func _ready() -> void:
	$StartButton.pressed.connect(_on_start_pressed)


func _on_start_pressed() -> void:
	get_tree().change_scene_to_file(next_scene)
