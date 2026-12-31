extends Node

const STAGES: Array[String] = [
	"res://scenes/stage1.tscn",
	"res://scenes/stage2.tscn",
	"res://scenes/stage3.tscn",
]

const FINAL_SCENE: String = "res://scenes/final.tscn" # 最終決着戦

var stage_index: int = 0   # 0が第1ステージ
var clear_count: int = 0   # クリアした回数
var fail_count: int = 0    # 失敗した回数
var is_changing: bool = false # 二重カウント防止


# タイトル画面から呼ぶ（値をリセットして開始）
func start_game() -> void:
	stage_index = 0
	clear_count = 0
	fail_count = 0
	is_changing = true
	_change_scene.call_deferred()


# クリアなら true、失敗なら false で呼ぶ
func finish_stage(cleared: bool) -> void:
	if is_changing:
		return
	is_changing = true

	if cleared:
		clear_count += 1
	else:
		fail_count += 1
	stage_index += 1

	print("クリア:", clear_count, " 失敗:", fail_count)
	_change_scene.call_deferred()


func _change_scene() -> void:
	var path := FINAL_SCENE
	if stage_index < STAGES.size():
		path = STAGES[stage_index]
	get_tree().change_scene_to_file(path)
	is_changing = false
