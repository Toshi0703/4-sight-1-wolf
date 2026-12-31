extends Control

@export_file("*.tscn") var next_scene: String

@onready var timer: Timer = $Timer
@onready var time_label: Label = $Label

@export var time_limit: float = 60.0 #残り時間

func _ready() -> void:
	timer.one_shot = true
	timer.timeout.connect(time_up)
	timer.start(time_limit)

func _process(_delta: float) -> void:
	if not timer.is_stopped():
		var remaining := ceili(timer.time_left)
		time_label.text = "ステージ%d　残り時間: %d" % [GameManager.stage_index + 1, remaining]

func time_up() -> void:
	time_label.text = "残り時間: 0"
	GameManager.finish_stage(false)
