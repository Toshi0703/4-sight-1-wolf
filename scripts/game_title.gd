extends Control

@onready var host_button: Button = $Host_Room_Button
@onready var join_button: Button = $Join_Room_Button
@onready var join_panel: VBoxContainer = $JoinPanel
@onready var room_id_input: LineEdit = $JoinPanel/RoomIdInput
@onready var confirm_button: Button = $JoinPanel/ConfirmButton
@onready var status_label: Label = $StatusLabel
@onready var leave_button: Button = $LeaveButton

var room_text := ""

func _ready() -> void:
	room_id_input.max_length = 5
	host_button.pressed.connect(_on_host_pressed)
	join_button.pressed.connect(_on_join_pressed)
	confirm_button.pressed.connect(_on_confirm_pressed)
	NetworkManager.room_created.connect(_on_room_entered)
	NetworkManager.room_joined.connect(_on_room_entered)
	NetworkManager.room_failed.connect(_on_room_failed)
	NetworkManager.members_changed.connect(_on_members_changed)
	leave_button.pressed.connect(_on_leave_pressed)

func _on_host_pressed() -> void:
	join_panel.hide()
	_set_buttons_disabled(true)
	status_label.text = "部屋を作成しています..."
	NetworkManager.host_room()

func _on_join_pressed() -> void:
	join_panel.show()
	status_label.text = "ルームIDを入力してください"

func _on_confirm_pressed() -> void:
	var id := room_id_input.text
	if id.length() != 5 or not id.is_valid_int() or id[0] in ["-", "+"]:
		status_label.text = "5桁の数字を入力してください"
		return
	_set_buttons_disabled(true)
	status_label.text = "部屋を探しています..."
	NetworkManager.join_room(id)

func _on_room_entered(id: String) -> void:
	join_panel.hide()
	room_text = "ルームID: %s" % id
	status_label.text = room_text
	leave_button.show()

func _on_room_failed(message: String) -> void:
	_set_buttons_disabled(false)
	status_label.text = message

func _on_members_changed(names: PackedStringArray) -> void:
	status_label.text = room_text + "\n参加者:\n" + "\n".join(names)

func _on_leave_pressed() -> void:
	NetworkManager.leave_room()
	leave_button.hide()
	room_text = ""
	_set_buttons_disabled(false)
	status_label.text = "部屋を退出しました"

func _set_buttons_disabled(disabled: bool) -> void:
	host_button.disabled = disabled
	join_button.disabled = disabled
	confirm_button.disabled = disabled
	
