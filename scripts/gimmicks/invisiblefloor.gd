extends StaticBody2D

func _ready() -> void:
	$CollisionShape2D.set_deferred("disabled", true)
	visible = false

func activate() -> void:
	$CollisionShape2D.set_deferred("disabled", false)
	visible = true
