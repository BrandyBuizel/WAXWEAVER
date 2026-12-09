extends Node2D

func _ready():
	GlobalRef.connect("changeEvilState",brap)

func _process(delta):
	$sunMoon/moon.play(str(GlobalRef.moonPhase))
	$sunMoon/moon.modulate.a = 0.9 + sin(GlobalRef.globalTick*0.1)*0.1
	
	if GlobalRef.isNight() && GlobalRef.isFireflyNight:
		$fireflies.emitting = true
	else:
		$fireflies.emitting = false
	
	if GlobalRef.bossEvil:
		$backgroundLayer.scroll(Vector2(1000*delta,0))
		$sunMoon.hide()
	else:
		$backgroundLayer.scroll(Vector2(30*delta,0))
		$sunMoon.show()
		
	# cool ass shitfuck that allows the celestials to celestial -B
	$sunMoon.rotation = GlobalRef.currentTime * (PI*2) - (PI*0.5) 
	#$sunMoon/sun.offset.y + =
	#$sunMoon/moon
func brap():
	if GlobalRef.bossEvil:
		$backgroundLayer.modulate = Color.BLACK
		$backgroundLayer.modulate.a = 0.5
	else:
		$backgroundLayer.modulate = Color(0.369,0.812,1.0,0.082)
