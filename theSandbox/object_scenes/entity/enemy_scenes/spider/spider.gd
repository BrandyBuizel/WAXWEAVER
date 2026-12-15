extends Enemy

var state = 0 #  0 = attacking, 1 = falling, 2 = smacked

@export var sprite :Sprite2D

var smackTick = 0
var step :float= 0
#var skin:int=0
var skin:int=randi()%5
var animationTick:int=0
var randR:float=0
var randG:float=0
var randB:float=0
var randC:int
func _ready():
	if skin==0:#making sure colorful spider is extra rare
		skin=randi()%3
	if skin==3 and randi()%2==0:
		skin=randi()%5
	#print("enemy spider "+ str(skin))
	sprite.frame_coords.y=skin
	if skin!=0:
		return
	$Sprite.modulate.r=0.3
	$Sprite.modulate.g=0.3
	$Sprite.modulate.b=0.3
	if randi()%3==0: #GREEN
		$Sprite/Sprite2D.visible=true
		randC=randi()%3-1
		randG=randf()
		randG*=randC
	if randi()%5==0: #BLUE
		$Sprite/Sprite2D.visible=true
		randC=randi()%3-1
		randB=randf()
		randB*=randC
	if randi()%7==0: #RED
		$Sprite/Sprite2D.visible=true
		randC=randi()%3-1
		randR=randf()
		randR*=randC

func _process(delta):
	$Sprite/Sprite2D.frame=$Sprite.frame
	match state:
		0:
			hunt(delta)
		1:
			fall(delta)
		2:
			smacked(delta)
	if skin==3:
		animationTick+=1
		$Sprite.modulate.a = 0.8+(sin(animationTick*0.01)*0.65)
	if skin!=0 or randR==0 && randG==0 && randB==0:
		return
	animationTick+=1
	if randR!=0:
		var r:float= 0.5 -(sin(animationTick*0.5*(randR*0.5))*randR)-randR
		$Sprite.modulate.r = r
		$Sprite/Sprite2D.modulate.r = r
	if randG!=0:
		var g:float= 0.5 -(sin(animationTick*0.5*(randG*0.5))*randG)-randG
		$Sprite.modulate.g = g
		$Sprite/Sprite2D.modulate.g = g
	if randB!=0:
		var b:float= 0.5 -(sin(animationTick*0.5*(randB*0.5))*randB)-randB
		$Sprite.modulate.b = b
		$Sprite/Sprite2D.modulate.b = b

func hunt(delta):
	var vel = getVelocity()
	
	var targetX = getDirectionTowardsPlayer()
	var targetY = getVERTICALDirectionTowardsPlayer()
	
	var t = Vector2( targetX,targetY ).normalized() * 120.0
	
	var l = 1-pow(2, (-delta/1.0) )
	vel = lerp( vel, t, l )
	
	if $Sprite/wallcast.is_colliding():
		vel = vel.rotated( (PI/2) + randf_range(-1.0,1.0) )
		vel = vel.normalized() * 100
	
	setVelocity(vel)
	move_and_slide() 
	
	sprite.rotation = velocity.angle()
	
	if getWall() < 2:
		state = 1
	
	step += delta
	if step > 0.1:
		step -= 0.1
		if sprite.frame_coords.x < 2:
			sprite.frame_coords.x += 1
		else:
			sprite.frame_coords.x = 0

func fall(delta):
	var vel = getVelocity()
	
	vel.y += 1000 * delta
	
	setVelocity(vel)
	move_and_slide()
	
	sprite.rotate(delta)
	sprite.frame_coords.x = 3
	
	if getWall() > 1:
		state = 0

func smacked(delta):
	smackTick -= 60*delta
	var vel = getVelocity()
	
	vel.y += 1000 * delta
	
	setVelocity(vel)
	move_and_slide()
	
	sprite.rotate(delta*6.0)
	sprite.frame_coords.x = 3
	
	if smackTick <= 0:
		sprite.frame_coords.x = 0
		if getWall() > 1:
			state = 0
		else:
			state = 1

func _on_health_component_smacked():
	smackTick = 20
	state = 2
