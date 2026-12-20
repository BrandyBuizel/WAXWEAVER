@tool
extends Button

const RAINBOW_HOVER_SHADER: Shader = preload("res://ui_scenes/mainMenu/textbutton/rainbow_hover.gdshader")

@export var buttonText :String = "text" :
	get:
		return buttonText
	set(value):
		buttonText = value
		$shadow.text = buttonText
		$Node2D/text.text = buttonText

@export var rainbow_hue_on_hover := false

var focused :bool= false
var _rainbow_material: ShaderMaterial

func _ready():
	if OS.has_feature("macos"):
		action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS

	$shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$Node2D/text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$shadow.text = buttonText
	$Node2D/text.text = buttonText
	
	size = $shadow.size
	if rainbow_hue_on_hover:
		_rainbow_material = ShaderMaterial.new()
		_rainbow_material.shader = RAINBOW_HOVER_SHADER
		_rainbow_material.set_shader_parameter("rainbow_active", false)
		$Node2D/text.material = _rainbow_material
	focus_entered.connect(_on_focus_entered)
	focus_exited.connect(_on_focus_exited)

func _physics_process(delta):
	
	if Engine.is_editor_hint():
		return
	
	size = $shadow.size
	if focused:
		$Node2D.position = lerp($Node2D.position,Vector2(2,-2),0.2)
		$Node2D.modulate = lerp( $Node2D.modulate, Color(1,0.784,0.333), 0.2 )
	else:
		$Node2D.position = lerp($Node2D.position,Vector2(0,0),0.2)
		$Node2D.modulate = lerp( $Node2D.modulate, Color.WHITE, 0.2 )

func _on_mouse_entered():
	focused = true
	if rainbow_hue_on_hover:
		_rainbow_material.set_shader_parameter("rainbow_active", true)
	grab_focus()
	$buttonUp.play()
	

func _on_mouse_exited():
	if rainbow_hue_on_hover:
		focused = false
		_rainbow_material.set_shader_parameter("rainbow_active", false)
	else:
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
