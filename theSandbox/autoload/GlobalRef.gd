extends Node

########### GAME INFO #################
var version :float = 3.2

############# REFERENCE ###############

var immortalTiles :Array[int]= [5,63,34,128,113,147]
#######################################

var player : Player = null
var camera = null
var system  = null
var lightmap = null
var hotbar = null
var lightRenderVP :SubViewport= null
var dropShadowRenderVP:SubViewport = null

var currentPlanet = null

var gravityConstant : float = 2000

var fastTick : float = 0.0
var globalTick : int = 0

var playerSide = 0 # 0 : facing left, 1 : facing right

var chatIsOpen = false
var playerCanUseItem = true

var playerSpawn = null
var playerSpawnPlanet = null
var savedHealth = 100

# day cycle
var dayLength :int= 9000 #### better not touch that -B
var currentTime :float= 0 # 0.0 - 1.0
var daylightMult :float = 1.0

var moonPhase :int = 0 # 0 - 10, 0 = full moon -B

var dayCount :int = 0

# game info
var conveyorspeed :float= 30.0

var cheatsEnabled :bool= false

## prevents mimic spawns until player has opened a chest
var playerHasInteractedWithChest :bool= false

var playerHC :HealthComponent

var claimedPraffinBossPrize :bool = false
var claimedWormBossPrize :bool = false
var claimedFinalBossPrize :bool = false

signal newDay

var playerGravityOverride :int = -1
var bossEvil :bool = false
signal changeEvilState

var commandLineAvailable :bool = false

var steamInitialized:bool=false

func _ready():
	pass
	
func clearEverything():
	player = null
	camera = null
	system  = null
	lightmap = null
	hotbar = null
	lightRenderVP = null
	dropShadowRenderVP = null
	currentPlanet = null
	gravityConstant = 2000
	fastTick = 0.0
	globalTick = 0
	playerSide = 0
	chatIsOpen = false
	playerCanUseItem = true
	playerSpawn = null
	playerSpawnPlanet = null
	dayLength = 9000
	currentTime = 0
	daylightMult = 1.0
	claimedPraffinBossPrize = false
	claimedWormBossPrize = false
	claimedFinalBossPrize = false

func _process(delta):
	
	##################### to improve using match because I cant figure this shit out rn
	moonPhase = (GlobalRef.dayCount % 10) + 1
	
	
	#if moon % 9 == 0: 
		#moonPhase = 9
	#elif moon % 8 == 0: 
		#moonPhase = 8
	#elif moon % 7 == 0: 
		#moonPhase = 7
	#elif moon % 6 == 0: 
		#moonPhase = 6
	#elif moon % 5 == 0: 
		#moonPhase = 5
	#elif moon % 4 == 0: 
		#moonPhase = 4
	#elif moon % 3 == 0: 
		#moonPhase = 3
	#elif moon % 2 == 0: 
		#moonPhase = 2
	#elif moon % 1 == 0: 
		#moonPhase = 1
	#else: 
		#moonPhase = 10
	
	dayCount = GlobalRef.globalTick / GlobalRef.dayLength
	
	var isNight :bool= isNight()
	
	currentTime = (globalTick % dayLength) / float(dayLength)
	
	var wave = sin( ( currentTime * PI ) / 0.5 ) + 0.5
	daylightMult = clamp( wave,0.0,1.0 )
	
	## double-check night is over
	if isNight() != isNight and !isNight():
		emit_signal("newDay")
		print("Day: ", dayCount, " Moon Phase: ", moonPhase)
		#print(moon)	
func isNight():
	return currentTime > 0.55

func _physics_process(delta):
	fastTick += 1
	if fastTick >= 4:
		globalTick += 1
		fastTick = 0

func sendChat(text:String,color:Color=Color.WHITE):
	if is_instance_valid(hotbar):
		hotbar.printIntoChat(text,color)

func sendError(text:String):
	if is_instance_valid(hotbar):
		hotbar.printIntoChat(text,Color.RED)
