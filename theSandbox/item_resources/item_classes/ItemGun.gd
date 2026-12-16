extends Item
class_name ItemGun

@export var damage :int= 4 #that+bullet dmg = ranged dmg
@export var fireRate :float= 0.0 #2000= roughly 1s
@export var fireSpread :float= 0.0 
@export var shotCount :int= 1 #wont shoot if 0
@export var chanceToSaveAmmo :float= 0.0 
@export var shootSound :String= "null"
@export var reloadSound :String= "null"

@export var statusInflictors :Array[StatusInflictor] = []
