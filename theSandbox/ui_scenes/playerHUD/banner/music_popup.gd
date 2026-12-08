extends Node2D
var tick: int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	position.y -= 20
	#pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	tick += 1
	if tick<50:
		position.y += 0.5
	if tick>30:
		position.y -= 0.1
	
