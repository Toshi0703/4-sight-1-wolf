@tool
extends StaticBody2D

@export var floor_size: Vector2 = Vector2(800, 40):
	set(value):
		floor_size = value
		update_floor()

func _ready():
	update_floor()

func update_floor():
	# 子ノードが存在するか確認
	if not has_node("CollisionShape2D"):
		return
	if not has_node("Polygon2D"):
		return

	# CollisionShape2Dを更新
	var collision = $CollisionShape2D
	var rectangle = RectangleShape2D.new()
	rectangle.size = floor_size
	collision.shape = rectangle

	# Polygon2Dを更新
	var polygon = $Polygon2D
	polygon.polygon = PackedVector2Array([
		Vector2(-floor_size.x / 2, -floor_size.y / 2),
		Vector2(floor_size.x / 2, -floor_size.y / 2),
		Vector2(floor_size.x / 2, floor_size.y / 2),
		Vector2(-floor_size.x / 2, floor_size.y / 2)
	])
