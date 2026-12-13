extends Enemy

@export var HC : HealthComponent
@export var rotationOrigin : Node2D
@export var sprite:Sprite2D 
@export var spriteBack:Sprite2D 
@export var wallWay :RayCast2D
@export var floorRay :RayCast2D


var state = 1 # 0 = passive, 1 = hunting, 2 = stunned

var wanderDir := 0
var animTick :int= 0
var animSin :int= 0
var sinAm :float= randf_range(0.1,0.3)
var floatamount :float= 25.0
var dashCD :int= 10
var randVar :int= randi_range(0,3)


@export var walkSpeed :float= 50.0

func _ready():
	HC.connect("smacked",smack)
	sprite = $axis/legBack
	spriteBack = $axis/legFront
	$axis/spr.animation = str(randVar)

func _physics_process(delta):
	
	
	match state:
		1:
			hunt(delta)
		2:
			stunned(delta)
		#3: 
			#chill

func hunt(delta):
	var vel = getVelocity()
	
	var dir = getDirectionTowardsPlayer()
	
	if GlobalRef.player.dead:
		dir *= -1
	
	rotationOrigin.rotation = getQuad(self) * (PI/2)
	
	if floorRay.is_colliding():
		vel.x = lerp(vel.x, dir * walkSpeed, 0.05 )
	else:
		vel.x = vel.x + (dir * 0.5) * 60 * delta
	
	vel.y += 1000 * delta
	
	wallWay.target_position.x = 8 * dir
	wallWay.force_raycast_update()
	if wallWay.is_colliding() and floorRay.is_colliding():
		vel.y = -120
		vel.x = randi_range(-1,1) * randi_range(10,40)
		#if ra
	
	if getPlayerDistance() < 32 and floorRay.is_colliding():
		if dashCD == 50:
			dashCD = 0
			vel.y = -80
			vel.x = dir * 60
		dashCD +=1
	
	if randi() % 250 == 0 and floorRay.is_colliding(): # random jump
		vel.y = -15
		vel.x = dir * 60
		
	if getWater() > 0.5:
		vel.y -= floatamount * 60 * delta
	
	setVelocity(vel)
	
	move_and_slide()
	
	animation(dir,delta)

func smack():
	state = 2
	var randItemDrop :int= 2
	match randVar:
		0: 
			randItemDrop = 2
		1: 
			randItemDrop = 18
		2:
			randItemDrop = 24
		3:
			randItemDrop = 27
	if randi()%6==0:
		BlockData.spawnItemRaw(getPos().x,getPos().y, randItemDrop,planet, randi()%6+1)

#func chill(delta):
	

func stunned(delta):
	var vel = getVelocity()
	vel.y += 1000 * delta
	
	if floorRay.is_colliding():
		vel.x = lerp(vel.x,0.0,0.08)
	
	if getWater() > 0.5:
		vel.y -= floatamount * 60 * delta
	
	setVelocity(vel)
	
	move_and_slide()
	
	animation(0,delta)
	
	rotationOrigin.rotation = getQuad(self) * (PI/2)
	
	if abs(vel.x) < 10:
		state = 1

func animation(dir,delta):
	animSin += 1
	$axis/spr.offset.y = -5.5 + sin(animSin*sinAm) * (getVelocity().x*0.1)
	$axis/spr.offset.x = cos(animSin *0.1) * (getVelocity().x*0.05)
	if dir != 0:
		$axis/legBack.flip_h = dir == -1
		$axis/spr.flip_h = dir == -1
		$axis/legFront.flip_h = dir == -1
		sprite.frame = (animTick/12)
		spriteBack.frame = (animTick/12)
		if animTick == 48: animTick = 0
		animTick += 1
		
	else:
		sprite.frame = 0
		spriteBack.frame = 2
	if !floorRay.is_colliding():
		sprite.frame = 3
		spriteBack.frame = 1
		return
