class_name GibBody

extends CharacterBody2D

@export var img : Sprite2D
@export var start_height : float = -15.0
@export var height_mod : float = 0.0

var start_tick : int = -1
var tick_time : int = 5

@export var longer_time : bool
var time : float
var height : float = -35.0
@export var height_multi : float = 1.0

var weight : float = 1.0

var floats : bool = false

func _set_lifetime(delta : float) -> void:
	var up = Manager._get_world().get_tree().create_tween()
	up.set_ease(Tween.EASE_IN)
	up.tween_property(img, "scale", Vector2.ZERO, delta)
	up.tween_callback(self.queue_free)
func _remove(delta : float) -> void:
	var up = Manager._get_world().get_tree().create_tween()
	up.set_ease(Tween.EASE_IN)
	up.tween_property(img, "modulate", Color(1.0, 1.0, 1.0, 0.0), delta)
	up.tween_callback(self.queue_free)

func _randomize_scale() -> void:
	var num = randf_range(1.0, 2.0)
	img.scale = Vector2(num, num)
func _random_rotate() -> void:
	img.rotation = randf_range(0.0, 2 * PI)
func _random_flip() -> void:
	if randf_range(0.0, 1.0) < 0.5:
		img.flip_h = true

var water_time_mod : float = 0.0

var offset : float
func _prep(inertia : Vector2, vertical : bool = false) -> void:
	start_tick = Manager._get_world().ticks
	
	var spd = randf_range(10, 75)
	if inertia.length() > 200:
		spd = randf_range(spd, inertia.length() / 3)
		inertia = inertia.normalized() * randf_range(200, inertia.length())
	
	velocity = Vector2.from_angle(randf_range(0.0, 2 * PI)) * spd + (inertia)
	velocity /= weight
	var cap : float = 0.5
	if longer_time:
		cap = 1.2
	time = randf_range(0.1 * height_multi, cap)
	var moving = Manager._get_world().get_tree().create_tween()
	moving.tween_property(self, "velocity", Vector2(0, 0), time)
	
	if !vertical:
		return
	var i = start_height + randf_range(-8.0, 5.0)
	img.position = Vector2(0.0, i)
	var up = Manager._get_world().get_tree().create_tween()
	up.set_ease(Tween.EASE_OUT)
	up.set_trans(Tween.TRANS_SINE)
	offset = randf_range(0, height) + i * height_multi
	down_time_mod = (height_mod) / (offset - i)
	if Manager._get_world().water_level_mod > 0.0:
		water_time_mod = abs(Manager._get_world().water_level_mod / (offset - i))
	#print(water_time_mod)
	up.tween_property(img, "position", Vector2(0.0, offset), time / 1.8)
	if !floats:
		up.tween_callback(_down)
	else:
		up.tween_callback(_hover_up)

var down_time_mod : float = 0.0

func _down() -> void:
	var down = Manager._get_world().get_tree().create_tween()
	down.set_ease(Tween.EASE_IN)
	down.set_trans(Tween.TRANS_SINE)
	down.tween_property(img, "position", Vector2.ZERO, time / 1.8 + (time / 1.8) * down_time_mod)
	if fall_in_pit:
		down.tween_callback(_check_pit)

@export var disableable : bool = true
func _process(delta : float) -> void:
	if disableable and Manager.disable_gibs:
		self.queue_free()
	if self.velocity.length() > 0:
		move_and_slide()
	if do_check_z:
		if !Manager._check_in_pit(img):
			img.z_index = -5
			do_check_z = false
	if start_tick < 0:
		return
	if Manager._get_world().ticks >= start_tick + tick_time:
		if self.global_position.distance_to(Manager.Player.global_position) < 1000:
			tick_time += 3
		else:
			tick_time += 5
			_remove(8)

var fall_in_pit : bool
func _set_fall_in_pit(value : bool = true) -> void:
	fall_in_pit = value
var do_check_z : bool = false
func _check_pit() -> void:
	#print("FUCK")
	if Manager._check_in_pit(self):
		if !Manager._get_world().water_pits or water_time_mod <= 0.0:
			_fall()
		else:
			do_check_z = true
			var down = Manager._get_world().get_tree().create_tween()
			down.set_ease(Tween.EASE_IN)
			#down.set_trans(Tween.TRANS_SINE)
			down.tween_property(img, "position", Vector2(0, Manager._get_world().water_level_mod), 0.1)
			down.tween_callback(_fall)
	elif Manager._get_world().water_floor:
		_splash()
		return
func _splash() -> void:
	var splash = Manager.water_splash.instantiate()
	Manager._get_world().add_child(splash)
	#splash._set_offset(img.position)
	splash.scale = Vector2.ONE * 0.3
	splash.global_position = self.global_position
	Manager._play_oneshot(self.global_position, Manager.splash_noise, 10)

func _fall() -> void:
	if Manager._get_world().water_pits:
		self.z_index = -3
		var splash = Manager.water_splash.instantiate()
		Manager._get_world().add_child(splash)
		splash.scale = Vector2.ONE * 0.3
		splash.global_position = self.global_position
		#splash._set_offset(img.position)
		if water_time_mod > 0.0:
			splash.sprite.global_position = img.global_position
			if !Manager._check_in_pit(splash.sprite):
				splash.sprite.z_index = -5
		Manager._play_oneshot(self.global_position, Manager.splash_noise, 10)
	var down = Manager._get_world().get_tree().create_tween()
	down.tween_property(img, "scale", Vector2.ZERO, 1.0)
	if Manager._check_in_pit_top(self):
		down.parallel().tween_property(img, "position", img.position + Vector2(0, 32), 1.0)
	down.tween_callback(self.queue_free)



var hovertime : float = 0.0

func _hover_up() -> void:
	if hovertime <= 0:
		hovertime = randf_range(3, 5)
	var tween = get_tree().create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(img, "position", Vector2(0, 12 + offset), hovertime)
	tween.tween_callback(_hover_down)

func _hover_down() -> void:
	var tween = get_tree().create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(img, "position", Vector2(0, offset), hovertime)
	tween.tween_callback(_hover_up)
