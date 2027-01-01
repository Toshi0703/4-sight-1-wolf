extends CharacterBody2D

const SPEED = 100.0
const GRAVITY = 980.0

var direction = 1

@onready var floor_check: RayCast2D = $FloorCheck
@onready var hit_box: Area2D = $HitBox
@onready var sprite: Sprite2D = $Sprite2D

func _ready():
	hit_box.body_entered.connect(_on_hit_box_body_entered)


func _on_hit_box_body_entered(body):
	# respawn を持つもの（操作キャラクター）だけ戻す
	#if body.has_method("respawn"):
		#body.respawn()
	GameManager.finish_stage(false)


func _physics_process(delta):
	# 進行方向の足元に床がなければ反転（地面にいるときだけ）
	if is_on_floor():
		floor_check.position.x = absf(floor_check.position.x) * direction
		floor_check.force_raycast_update() # 位置を変えた直後の状態で判定する
		if not floor_check.is_colliding():
			direction *= -1

	velocity.x = SPEED * direction
	velocity.y += GRAVITY * delta

	move_and_slide()

	# 進行方向に壁があれば反転
	if is_on_wall() and get_wall_normal().x * direction < 0:
		direction *= -1
		
	sprite.flip_h = direction < 0.0
