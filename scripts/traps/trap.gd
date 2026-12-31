extends Area2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	# respawn を持つもの（操作キャラクター）だけ戻す
	#if body.has_method("respawn"):
		#body.respawn()
	GameManager.finish_stage(false)
