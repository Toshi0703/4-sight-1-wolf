extends Node

const APP_ID := 480  # テスト用のアプリID

var is_steam_ready := false

func _ready() -> void:
	var result: Dictionary = Steam.steamInitEx(APP_ID, true)
	is_steam_ready = result["status"] == 0
	if is_steam_ready:
		print("Steam接続成功: ", Steam.getPersonaName())
	else:
		print("Steam接続失敗: ", result["verbal"])
