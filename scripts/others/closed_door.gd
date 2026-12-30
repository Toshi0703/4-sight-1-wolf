extends Area2D
@export var opened_door: PackedScene

func _ready() -> void:
	body_entered.connect(unlock_door)

func unlock_door(body):
	#opened_doorが存在するか確認
	if opened_door:
		#bodyがget_key関数を持っているか確認
		if body.has_method("get_key"):
			if body.has_key:
				#new_objとしてopened_doorを作る
				var new_obj = opened_door.instantiate()
				#現在のオブジェクトの位置、回転をコピー
				new_obj.global_transform = global_transform
				#mainに追加
				get_parent().call_deferred("add_child", new_obj)
				#閉じ扉は削除
				queue_free()
				#鍵を使ったので消す
				body.has_key = false
			
