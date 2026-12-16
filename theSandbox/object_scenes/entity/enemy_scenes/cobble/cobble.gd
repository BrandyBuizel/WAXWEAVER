extends Enemy

@export var HC : HealthComponent
@export var rotationOrigin : Node2D
@export var wallWay :RayCast2D
@export var floorRay :RayCast2D


var state = 1 # 0 = passive, 1 = hunting, 2 = stunned

var wanderDir := 0
var animTick :int= 0
var animSin :int= 0
var sinAm :float= randf_range(0.05,0.2)
var floatamount :float= 25.0
var dashCD :int= 10
var randomMultiplier :int= 30+randi()%51
var randVar :int= randi()%4


@export var walkSpeed :float= 30.0

func _ready():
	walkSpeed += (randomMultiplier*0.3)-15
	HC.connect("smacked",smack)
	$axis/spr.frame = randVar

func _physics_process(delta):
	match state:
		1:
			hunt(delta)
		2:
			stunned(delta)
		#3: 
			#chill

func hunt(delta):
	$Hitbox/CollisionShape2D.disabled=false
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
		if getPlayerDistance() < 150:
			#print(str(getPlayerDistance()))
			vel.x = dir * randi_range(10,40)
			vel.y = -120-randi()%101
			playJumpSound(2)
		else:
			vel.x = (randi()%3-1) * randi_range(10,40)
			vel.y = -90-randi()%101
			playJumpSound(5)
	
	if getPlayerDistance() < 32 and floorRay.is_colliding():
		if dashCD == randomMultiplier:
			dashCD = 0
			vel.y = -30-randomMultiplier
			vel.x = dir * (10+randomMultiplier)
			playJumpSound()
			#$Hitbox/CollisionShape2D.disabled=false
		dashCD +=1
	
	if randi() % 250 == 0 and floorRay.is_colliding(): # random jump
		vel.y = -15
		vel.x = dir * 60
		playJumpSound(2)
	if getWater() > 0.5:
		vel.y -= floatamount * 60 * delta
	
	setVelocity(vel)
	
	move_and_slide()
	
	animation(dir,delta)

func playJumpSound(chance:int=1):
	if randi()%chance==0:
		SoundManager.playVariatedSound("enemy/cobble/jump",global_position,4,0.6,0.2)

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
		BlockData.spawnItemRaw(getPos().x,getPos().y, randItemDrop,planet, randi()%3+1)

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
	$axis/spr.offset.y = -5.5 + sin(animSin*sinAm) * min(getVelocity().x*0.1,6)
	$axis/spr.offset.x = cos(animSin *0.1) * min(getVelocity().x*0.1,6)
	var speedSc:float=(getVelocity().x*0.03)*dir
	$axis/legBack.speed_scale=speedSc
	$axis/legFront.speed_scale=speedSc
	if dir != 0:
		$axis/legBack.flip_h = dir == -1
		$axis/spr.flip_h = dir == -1
		$axis/legFront.flip_h = dir == -1
		if animTick == 48: animTick = 0
		animTick += 1
	if floorRay.is_colliding():
		legsPlay(true)
	else:
		legsPlay(false)
		return

func legsPlay(boolean:bool):
	if boolean==true:
		$axis/legFront.play()
		$axis/legBack.play()
	else:
		$axis/legFront.stop()
		$axis/legBack.stop()
