extends CharacterBody2D

@export var speed: float = 400.0             # 横移動の最高速度
@export var acceleration: float = 2200.0     # 加速の強さ（1秒あたりの速度変化）
@export var deceleration: float = 2000.0     # キーを離したときの減速の強さ
@export var jump_velocity: float = -600.0    # ジャンプの初速（上方向はマイナス）
@export var coyote_time: float = 0.1         # 足場を離れてもジャンプできる時間（秒）
@export var jump_buffer_time: float = 0.1    # 着地前のジャンプ入力を覚えておく時間（秒）
@export var jump_cut_multiplier: float = 0.65 # 早く離したとき、上昇速度に掛ける値

var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var is_jumping: bool = false                 # ジャンプで上昇中かどうか
var start_position: Vector2                  # 戻る場所

var has_key: bool = false
var in_jump_motion: bool = false             # ジャンプしてから着地するまで true

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	start_position = global_position
	sprite.play("idle")


func respawn() -> void:
	global_position = start_position
	velocity = Vector2.ZERO
	coyote_timer = 0.0
	jump_buffer_timer = 0.0
	is_jumping = false
	in_jump_motion = false
	sprite.flip_h = false
	sprite.play("idle")


func goal() -> void:
	#playerを見えなくする
	hide()
	#移動処理を無効化
	set_physics_process(false)
	#当たり判定を無効化
	$CollisionShape2D.set_deferred("disabled", true)


func get_key() -> void:
	has_key = true


func _physics_process(delta: float) -> void:
	# コヨーテタイム：地面にいる間は満タン、離れたら減らす
	if is_on_floor():
		coyote_timer = coyote_time
	else:
		coyote_timer -= delta
		velocity += get_gravity() * delta

	# 先行入力：Wを押したら満タン、それ以外は減らす
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = jump_buffer_time
	else:
		jump_buffer_timer -= delta

	# 両方の時間が残っていればジャンプ
	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		velocity.y = jump_velocity
		# 使い切って、二重ジャンプを防ぐ
		jump_buffer_timer = 0.0
		coyote_timer = 0.0
		is_jumping = true
		in_jump_motion = true

	# 上昇中にWを離していたら、上昇を弱める（1回だけ）
	if is_jumping:
		if velocity.y >= 0.0:
			is_jumping = false
		elif not Input.is_action_pressed("jump"):
			velocity.y *= jump_cut_multiplier
			is_jumping = false

	# Aで左、Dで右
	var direction := Input.get_axis("move_left", "move_right")
	if direction != 0.0:
		# 入力方向に画像を向ける（左なら反転）
		sprite.flip_h = direction < 0.0
		# 目標の速度へ少しずつ近づける
		velocity.x = move_toward(velocity.x, direction * speed, acceleration * delta)
	else:
		# 入力がなければ少しずつ止まる
		velocity.x = move_toward(velocity.x, 0.0, deceleration * delta)

	move_and_slide()

	if is_on_floor():
		in_jump_motion = false

	var next_animation := "idle"
	if in_jump_motion:
		next_animation = "jump"
	elif direction != 0.0:
		next_animation = "walk"

	# 変わるときだけ再生する（jumpが毎回最初に戻らないように）
	if sprite.animation != next_animation:
		sprite.play(next_animation)
