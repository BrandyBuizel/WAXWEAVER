@tool
extends Button
var tick: int = 0
var posSin = randf_range(1,3)*0.05

@export var buttonText :String = "text" :
	get:
		return buttonText
	set(value):
		buttonText = value
		$shadow.text = buttonText
		$Node2D/text.text = buttonText

var focused :bool= false

func _ready():
	if OS.has_feature("macos"):
		action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	$shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$Node2D/text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$shadow.text = buttonText
	$Node2D/text.text = buttonText
	size = $shadow.size
	focus_entered.connect(_on_focus_entered)
	focus_exited.connect(_on_focus_exited)

func _physics_process(delta):
	tick += 1

	if Engine.is_editor_hint():
		return
		$Node2D.position.y = sin(tick* posSin)*0.5
		size = $shadow.size
	$shadow.scale = $Node2D.scale
	if focused:
		$Node2D.position = lerp($Node2D.position,Vector2(2,-2),0.2)
		$Node2D.modulate = lerp( $Node2D.modulate, Color(1,0.784,0.333), 0.2 )
		#$Node2D.rotation = cos(tick*0.1)*0.05
		#var scaleMod = cos(tick*0.1)*0.05
		$Node2D.scale = Vector2(1+cos(tick*0.1)*0.05,1+sin(tick*0.1)*0.05)
	else:
		$Node2D.position = lerp($Node2D.position,Vector2(0,0),0.2)
		$Node2D.modulate = lerp( $Node2D.modulate, Color.WHITE, 0.2 )
		#$Node2D.rotation = 0
		$Node2D.scale = Vector2(1,1)

func _on_mouse_entered():
	focused = true
	grab_focus()
	$buttonUp.play()
	

func _on_mouse_exited():
	focused = has_focus()
	if $buttonSelect.playing:
		$buttonDown.play()

func _on_focus_entered():
	focused = true

func _on_focus_exited():
	focused = false

func _on_button_down():
	$Node2D.position = Vector2(-2,2)
	$Node2D.modulate = Color(1,0.463,0.333)
	$buttonSelect.play()

func forceChangeText(buttonText:String):
	$shadow.text = buttonText
	$Node2D/text.text = buttonText
