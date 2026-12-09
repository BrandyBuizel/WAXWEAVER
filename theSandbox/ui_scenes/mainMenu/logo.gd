extends Sprite2D
var tick: int = 0
var state: int = 0

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	tick += 1
	
	var col = 0.9 + sin(tick*0.05) *0.5
	
	modulate.g = col
	modulate.r = col
	modulate.b = col
	if state == 0:
		rotation = sin(tick*0.01) * 0.1
		scale = Vector2(1+sin(tick*0.02) * 0.05, 1+cos(tick*0.02) * 0.05)
	else:
		rotation = 0
		scale = Vector2(1.5, 1.5)
	
