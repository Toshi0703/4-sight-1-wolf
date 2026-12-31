extends Node2D

var player_start_position: Vector2

func _ready():
	player_start_position = $Player.global_position

func _on_fall_detector_body_entered(body):
	#if body == $Player:
		#$Player.global_position = player_start_position
		#$Player.velocity = Vector2.ZERO
	GameManager.finish_stage(false)
