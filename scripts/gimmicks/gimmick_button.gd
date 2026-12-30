extends StaticBody2D

@export var target: Node  # 作動させるギミック（インスペクターで指定）
@onready var press_area: Area2D = $PressArea

func _ready() -> void:
	press_area.body_entered.connect(activate_gimmick)


func activate_gimmick(body: Node2D) -> void:
	if body.is_in_group("player"):
		if is_instance_valid(target) and target.has_method("activate"):
			target.activate()
		
