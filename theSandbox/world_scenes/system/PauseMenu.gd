extends CanvasLayer

@onready var parent = get_parent()
@onready var mouseIcon: Sprite2D = $MouseIcon

var _system_cursor_fallback_active := false

func _ready():
	Steam.lobby_created.connect(_on_lobby_created) 
	
	if Network.isMultiplayerGame:
		# this means we've joined the lobby, rather than creating it. still wanna do the thing
		$lobbyID/Label2.text = "lobby id: " + str(Network.lobby_id)
		$lobbyID.show()

# cobbled bullshit to get the mouse icon to work on macOS
func _process(delta):
	if not visible:
		return

	var secsSinceSave = int( Time.get_unix_time_from_system() ) - int(parent.lastSave)
	$lastsave.text = "last saved: " + str(secsSinceSave) + "s ago"
	if _has_cursor_texture(mouseIcon):
		mouseIcon.position = get_viewport().get_mouse_position()
	else:
		_use_system_cursor_fallback(mouseIcon)

func _has_cursor_texture(cursor: Sprite2D) -> bool:
	return is_instance_valid(cursor) and cursor.is_visible_in_tree() and cursor.texture != null and cursor.texture.get_width() > 0 and cursor.texture.get_height() > 0

func _use_system_cursor_fallback(cursor: Sprite2D) -> void:
	if is_instance_valid(cursor):
		cursor.hide()
	if not _system_cursor_fallback_active:
		Input.set_custom_mouse_cursor(null)
		_system_cursor_fallback_active = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

# save game
func _on_savegame_pressed():
	parent.saveGameToFile()

# unpause
func _on_unpause_pressed():
	get_tree().paused = false
	hide()
	$optionsMenu.hide()
	$PlayerList.show()
	$achievementsMenu.hide()

# save and quit
func _on_saveandquit_pressed():
	parent.saveGameToFile()
	get_tree().paused = false
	SoundManager.deleteAllSounds()
	
	if Network.isMultiplayerGame:
		
		Network.send_p2p_packet(Network.lobby_host,{"packetType":"inventory","data":PlayerData.inventory},2)
		await get_tree().create_timer(2.0).timeout
		Network.leave_lobby()
	
	get_tree().change_scene_to_file("res://ui_scenes/mainMenu/main_menu.tscn")

# options menu
func _on_options_pressed():
	$optionsMenu.visible = !$optionsMenu.visible
	$PlayerList.visible = !$optionsMenu.visible

# medals list
func _on_medals_pressed():
	$achievementsMenu.clear()
	$achievementsMenu.initializeAchievements()
	$achievementsMenu.show()


func _on_options_menu_menu_closed():
	$PlayerList.visible = true

# multiplayer lobby code
func _on_create_lobby_menu_pressed():
	if Network.isMultiplayerGame:
		return
	
	$lobbyCreation.visible = !$lobbyCreation.visible

var lobbyType = Steam.LOBBY_TYPE_PUBLIC
var playersMax :int = 10
func _on_create_lobby_pressed():
	if Network.isMultiplayerGame:
		return
	Network.create_lobby(lobbyType,playersMax)
	$lobbyCreation.hide()
	_on_unpause_pressed()
	GlobalRef.sendChat("Lobby opened!")

func _on_visibility_pressed():
	if lobbyType == Steam.LOBBY_TYPE_FRIENDS_ONLY:
		lobbyType = Steam.LOBBY_TYPE_PUBLIC
		$lobbyCreation/visibility.forceChangeText("visibility: PUBLIC")
	else:
		lobbyType = Steam.LOBBY_TYPE_FRIENDS_ONLY
		$lobbyCreation/visibility.forceChangeText("visibility: FRIENDS ONLY")


func _on_player_slider_value_changed(value):
	playersMax = roundi(value)
	$"lobbyCreation/player count".text = str(playersMax)


func _on_copy_lobby_id_pressed():
	DisplayServer.clipboard_set(str(Network.lobby_id))
	GlobalRef.sendChat("Copied Lobby ID to clipboard!")

func _on_lobby_created(connect:int, this_lobby_id:int):
	if connect != 1:
		return
	
	$lobbyID/Label2.text = "lobby id: " + str(this_lobby_id)
	$lobbyID.show()
