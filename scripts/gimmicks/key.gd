extends Area2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	# get_key を持つもの（操作キャラクター）だけ鍵を取得させる
	if body.has_method("get_key"):
		body.get_key()
		queue_free()
