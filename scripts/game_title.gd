extends Control

@onready var host_button: Button = $Host_Room_Button
@onready var join_button: Button = $Join_Room_Button
@onready var join_panel: VBoxContainer = $JoinPanel
@onready var room_id_input: LineEdit = $JoinPanel/RoomIdInput
@onready var confirm_button: Button = $JoinPanel/ConfirmButton
@onready var status_label: Label = $StatusLabel

func _ready() -> void:
	host_button.pressed.connect(_on_host_pressed)
	join_button.pressed.connect(_on_join_pressed)
	confirm_button.pressed.connect(_on_confirm_pressed)

func _on_host_pressed() -> void:
	join_panel.hide()
	status_label.text = "部屋を作成します（通信は未実装）"

func _on_join_pressed() -> void:
	join_panel.show()
	status_label.text = "ルームIDを入力してください"

func _on_confirm_pressed() -> void:
	var room_id := room_id_input.text
	if room_id.length() != 5 or not room_id.is_valid_int():
		status_label.text = "5桁の数字を入力してください"
		return
	status_label.text = "ルーム %s を探します（通信は未実装）" % room_id
