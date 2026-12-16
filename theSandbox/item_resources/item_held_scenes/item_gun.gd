extends itemHeldClass

@onready var origin = $origin

@onready var bulletScene = preload("res://items/weapons/bullets/bullet_entity.tscn")

var tick :float= -1.0
var directionRight

func onEquip():
	if not itemData.reloadSound=="null" and tick <= 0.0:
		SoundManager.playSound("items/"+itemData.reloadSound,global_position,0.5,0.1)

func onFirstUse():
	pass

#func setVisibility(state:bool):#the reasom im using this is because I wanted to add particles 
	#sprite.visible = state
	#handSprite.visible = state#nvm the hand is bugged

func onUsing(delta):
	visible=true
	scale.x = get_parent().get_parent().scale.x
	
	var dir = global_position.direction_to(get_global_mouse_position())
	origin.rotation = dir.angle() - get_parent().get_parent().rotation
	directionRight = abs(dir.rotated( GlobalRef.player.rotated * -(PI/2) ).angle()) > PI/2
	
	if directionRight:
		sprite.flip_v = true
		sprite.rotation_degrees = -45
		sprite.position.y = -2
		handSprite.position.y = -2.5
	else:
		sprite.flip_v = false
		sprite.rotation_degrees = 45
		sprite.position.y = 2
		handSprite.position.y = 2.5
	
	
	if tick <= 0.0:
		if not itemData.reloadSound=="null":
			SoundManager.playSound("items/"+itemData.reloadSound,global_position,0.5,0.1)
		fire(delta)
		tick += itemData.fireRate * delta
	else:
		tick -= 60.0*delta * Stats.getAttackSpeedMult()

func onNotUsing(delta):
	visible=false
	if tick > 0.0:
		tick -= 60.0*delta

func fire(delta):
	#GlobalRef.player.planetOn.DATAC.setLightData(GlobalRef.player.position.x,GlobalRef.player.position.y,-1.0)
	var i = PlayerData.scanForBullet()
	if i == null:
		return#won't shoot if no bullets
	if randf()>=itemData.chanceToSaveAmmo:
		PlayerData.consumeFromSlots([i[1]],itemData.shotCount)
	PlayerData.emit_signal("updateInventory")
	var hahapeepee = 0
	while hahapeepee != itemData.shotCount:
		hahapeepee += 1
		var ins = bulletScene.instantiate()
		ins.textureGrad = i[0].bulletGradient
		ins.damage = Stats.getRangedDamage(itemData.damage + i[0].damage)
		ins.statusInflictors = itemData.statusInflictors + i[0].statusInflictors
	#ins.planet = GlobalRef.currentPlanet
		ins.dir = Vector2(1,0).rotated(origin.global_rotation - get_parent().get_parent().rotation+ GlobalRef.camera.rotation + randf_range(-itemData.fireSpread,itemData.fireSpread))
		ins.position = GlobalRef.player.position
		GlobalRef.player.get_parent().add_child(ins)
	if !itemData.shootSound == "null":
		SoundManager.playSound("items/"+itemData.shootSound,global_position,0.5,0.1)
	
	GlobalRef.camera.shake(1)
	if directionRight:
		sprite.rotation_degrees = -45 +20
		sprite.position.x = 13 -2
	else:
		sprite.rotation_degrees = 45 -20
		sprite.position.x = 13 +2
	await get_tree().create_timer(0.1).timeout
	if directionRight:
		sprite.rotation_degrees = -45
	else:
		sprite.rotation_degrees = 45
	sprite.position.x = 13
	GlobalRef.camera.resetShake()
