extends Node2D

var velocity :Vector2 = Vector2.ZERO
var tick = 0

var text :String= ""

var money :int = -1

var maxLife :float = 3

var randRot :float = randi_range(1, 5)*0.1

var curTick: int = 0
var modulation: float = 0
var modulation2: float = 0.25



#var rarity :int = 0

func _ready():
	
	rotation = GlobalRef.camera.rotation + randRot
	
	$Label.text = text
	
	if money > 0:
		$Label.text = "+$" + str(money)
		modulate = Color.DARK_TURQUOISE
		modulate.a = 0.5
	
	velocity = Vector2(1,0).rotated(randf_range(-PI,PI))
	position += Vector2(0,-26).rotated(rotation)
	velocity.y = abs(velocity.y) * -2.5
	velocity = velocity.rotated(rotation)
	
	await get_tree().create_timer(maxLife).timeout
	queue_free()

func _process(delta):
	tick += 60 * delta
	position += velocity * 60 * delta
	curTick += 1
	
	if rotation > GlobalRef.camera.rotation:
		rotation -= randRot*0.1
	
	if curTick>40:
		modulation += 0.01
		modulation2 -= 0.005
	
	var l = 1 - pow(2, ( -delta/0.03803 ) )
	velocity = lerp(velocity,Vector2.ZERO,l)
	
	modulate.a = 0.5 - modulation + (sin(tick * 0.2) * modulation2)
	
	
	
	#if rarity == 0 :
		#modulate.r = 0.5 + (cos(tick * 0.3) * 0.25)
	
	
	
	#modulate.r = (sin(tick * flashSpeed) * 0.25)
