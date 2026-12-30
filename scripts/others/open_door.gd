extends Area2D

@export_file("*.tscn") var next_scene: String

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	

func _on_body_entered(body):
	# goal を持つもの（操作キャラクター）だけゴーさせる
	if body.has_method("goal"):
		body.goal()
		# 衝突処理の後で切り替える
		get_tree().change_scene_to_file.call_deferred(next_scene)
