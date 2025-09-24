extends Sprite2D

#Część potrzebnych danych w strukturze Sprite część w skrypcie
@export var animFrames: Array = []
@export var animTime: float  = 0

var frameNum: int
var animFPS: float
var frameTime: float

func _ready():
	animFPS = float(len(animFrames)) / animTime  
	frameTime = 0
	
func ChangeAnim(num):
	pass

func UpdateAnim(deltaTime):
	frameTime += float(deltaTime)/1000
	if self.frame == 26:
		print(animFrames)
		print(animTime)
		print(animFPS)
	if frameTime > 1/animFPS:
		frameNum = int(frameTime/(1/animFPS))
		if self.frame >= animFrames[len(animFrames)-1]:
			self.frame = animFrames[0]
		else:
			self.frame = self.frame + 1
		frameTime = fmod(frameNum, 1/animFPS)
