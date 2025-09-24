extends Node2D

# Właściwości związane z główną pętlą gry
var rocket_asset = preload("res://rocket.tscn")
var explosion_asset = preload("res://explosion.tscn")

var realDeltaTime = 0.0
var lastUpdateTime = Time.get_ticks_msec()
var gameTimeFactor = 1.0
var targetFrameTime = 33.3 #Czyli 30k/s
var accumulator = 0.0
var gameDeltaTime

var thread = Thread.new()
var running = true

# Właściwości związane ze statkiem
var ship_speed = 100
var ship_acceleration = 0
@export var max_ship_acceleration = 30
@export var ship_acceleration_per_second = 2
var rocket_array : Array
var rocket_speed = 300
var reload_time = 1
var reload = 0
var explosion_array: Array


func _ready():
	game_loop()
	pass 
	
func start_game_loop():
	thread.start(Callable(self, "game_loop"))

func game_loop():
	# Główna pętla gry
	while running:
		realDeltaTime = Time.get_ticks_msec() - lastUpdateTime
		lastUpdateTime+=realDeltaTime
		accumulator+=realDeltaTime
		gameDeltaTime = realDeltaTime*gameTimeFactor

		while accumulator > targetFrameTime: 
			game_update()
			accumulator-=targetFrameTime
			
		if Input.is_action_just_pressed("ui_cancel"):
			running = false
		
		# Aktualizacja animacji
		$PlayerShip/Silnik.UpdateAnim(realDeltaTime)
		explosion_array = explosion_array.filter(func(e): return is_instance_valid(e)) # Sprawdzenie czy w tablicy są węzły które już nie istnieją w grze
		for explosion in explosion_array:
			explosion.UpdateAnim(realDeltaTime)
		
		await get_tree().create_timer(0).timeout
	get_tree().quit()

func game_update():
	var frames_per_second = round(1000/targetFrameTime)
	var direction = Vector2.ZERO
	
	# Poruszanie się statku
	if Input.is_action_pressed("move_down") \
	or Input.is_action_pressed("move_up") \
	or Input.is_action_pressed("move_right") \
	or Input.is_action_pressed("move_left"):
		ship_acceleration += ship_acceleration_per_second / frames_per_second
		if ship_acceleration > max_ship_acceleration:
			ship_acceleration = max_ship_acceleration
	else:
		ship_acceleration = 0
	
	var real_ship_speed = ship_speed / frames_per_second
	if Input.is_action_pressed("move_left"):
		direction.x -= real_ship_speed + ship_acceleration
	if Input.is_action_pressed("move_right"):
		direction.x += real_ship_speed + ship_acceleration
	if Input.is_action_pressed("move_up"):
		direction.y -= real_ship_speed + ship_acceleration
	if Input.is_action_pressed("move_down"):
		direction.y += real_ship_speed + ship_acceleration
	
	$PlayerShip.position += direction
	
	# Ograniczamy pozycję statku do obszaru ekranu
	var screen_size = get_viewport_rect().size # Pobieramy rozmiar ekranu
	$PlayerShip.position.x = clamp($PlayerShip.position.x, 0, screen_size.x)
	$PlayerShip.position.y = clamp($PlayerShip.position.y, 0, screen_size.y)
	
	# Tworzenie nowych rakiet
	if Input.is_action_pressed("fire") and (reload == 0
	or Input.is_action_pressed("ifninite_poweeeeeer")) :
		var new_rocket = rocket_asset.instantiate()
		new_rocket.position = $PlayerShip.position
		new_rocket.position.x += 20
		rocket_array.push_back(new_rocket)
		add_child(new_rocket)
		reload = 1/frames_per_second
	elif reload != 0:
		reload += 1/frames_per_second
		if reload >= reload_time:
			reload = 0
		
	# Ruch rakiet
	for rocket in rocket_array:
		rocket.position.x += rocket_speed / frames_per_second
		if rocket.position.x >= screen_size.x:
			rocket_array.erase(rocket)
			remove_child(rocket)
			rocket.queue_free()
			
			#Dodanie eksplozji
			var new_explosion = explosion_asset.instantiate()
			new_explosion.position = rocket.position - Vector2(15,0)
			explosion_array.push_back(new_explosion)
			add_child(new_explosion)
			
	# Animowanie tła
	$SpaceBackground1.position.x-= 100/frames_per_second
	$SpaceBackground2.position.x-= 100/frames_per_second
	if $SpaceBackground1.position.x <= -600:
		$SpaceBackground1.position.x = 1768
	if $SpaceBackground2.position.x <= -600:
		$SpaceBackground2.position.x = 1768
	pass
