extends Node

signal room_created(room_id: String)
signal room_joined(room_id: String)
signal room_failed(message: String)
signal members_changed(names: PackedStringArray)

const APP_ID := 480  # テスト用のアプリID
const GAME_TAG := "4sight1wolf"
const MAX_PLAYERS := 4

var is_steam_ready := false
var is_hosting := false
var lobby_id := 0
var room_id := ""

func _ready() -> void:
	var result: Dictionary = Steam.steamInitEx(APP_ID, true)
	is_steam_ready = result["status"] == 0
	if not is_steam_ready:
		print("Steam接続失敗: ", result["verbal"])
		return
	print("Steam接続成功: ", Steam.getPersonaName())
	Steam.lobby_match_list.connect(_on_lobby_match_list)
	Steam.lobby_created.connect(_on_lobby_created)
	Steam.lobby_joined.connect(_on_lobby_joined)
	Steam.lobby_chat_update.connect(_on_lobby_chat_update)

	# Steamから名前などの情報が届いたら、_on_persona_state_change を呼ぶ
	Steam.persona_state_change.connect(_on_persona_state_change)

func host_room() -> void:
	is_hosting = true
	room_id = "%05d" % randi_range(0, 99999)
	_search_room()

func join_room(id: String) -> void:
	is_hosting = false
	room_id = id
	_search_room()

func _search_room() -> void:
	if not is_steam_ready:
		room_failed.emit("Steamに接続していません")
		return
	Steam.addRequestLobbyListStringFilter("game", GAME_TAG, Steam.LOBBY_COMPARISON_EQUAL)
	Steam.addRequestLobbyListStringFilter("room_id", room_id, Steam.LOBBY_COMPARISON_EQUAL)
	Steam.addRequestLobbyListDistanceFilter(Steam.LOBBY_DISTANCE_FILTER_WORLDWIDE)
	Steam.requestLobbyList()

func _on_lobby_match_list(lobbies: Array) -> void:
	if is_hosting:
		if lobbies.is_empty():
			Steam.createLobby(Steam.LOBBY_TYPE_PUBLIC, MAX_PLAYERS)
		else:
			host_room()  # 番号が重複したので作り直す
	elif lobbies.is_empty():
		room_failed.emit("部屋が見つからないか、満員です")
	else:
		Steam.joinLobby(lobbies[0])

func _on_lobby_created(result: int, new_lobby_id: int) -> void:
	if result != 1:
		room_failed.emit("部屋を作成できませんでした")
		return
	lobby_id = new_lobby_id
	Steam.setLobbyData(lobby_id, "game", GAME_TAG)
	Steam.setLobbyData(lobby_id, "room_id", room_id)
	room_created.emit(room_id)
	_update_members()

func _on_lobby_joined(new_lobby_id: int, _permissions: int, _locked: bool, response: int) -> void:
	if is_hosting:
		return
	if response != 1:
		room_failed.emit("部屋に参加できませんでした")
		return
	lobby_id = new_lobby_id
	room_joined.emit(room_id)
	_update_members()

func _on_lobby_chat_update(changed_lobby_id: int, _changed_id: int, _making_change_id: int, _state: int) -> void:
	if changed_lobby_id == lobby_id:
		_update_members()
		
# ユーザー情報が届いたときに呼ばれる
func _on_persona_state_change(_steam_id: int, _flags: int) -> void:
	# 部屋にいる間だけ、参加者一覧を作り直す
	if lobby_id != 0:
		_update_members()

# 参加者の名前を集めて、画面側（members_changed）に知らせる
func _update_members() -> void:
	var names := PackedStringArray()
	# 部屋にいる人数分だけ繰り返す
	for i in Steam.getNumLobbyMembers(lobby_id):
		var member_id: int = Steam.getLobbyMemberByIndex(lobby_id, i)
		var member_name: String = Steam.getFriendPersonaName(member_id)
		# 名前がまだ届いていない場合
		if member_name == "" or member_name == "[unknown]":
			# Steamに名前を問い合わせる（届くと persona_state_change が出る）
			Steam.requestUserInformation(member_id, true)
			member_name = "読み込み中..."
		names.append(member_name)
	members_changed.emit(names)
	
func leave_room() -> void:
	if lobby_id != 0:
		Steam.leaveLobby(lobby_id)
	lobby_id = 0
	room_id = ""
	is_hosting = false
