extends "res://anim_sprite.gd"

func _ready():
	super._ready()

# Funkcja rozszerzająca funckję ze skrytpu anim_sprite
func UpdateAnim(deltaTime):
	if self.frame >= animFrames[len(animFrames)-1]:
		self.queue_free()
	super.UpdateAnim(deltaTime)
	
	
