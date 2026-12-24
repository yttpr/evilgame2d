class_name BaseBody

extends CharacterBody2D

@export var ID : String = "None"
@export var Identify : Array[String]
@export var sprites : Sprite2D

@export var HP : int = 1
@export var healthtype : String
@export var points : int = 1
@export var gibs : GibData
@export var hit_sound : AudioStream
@export var hit_mod : float
@export var hit_pitch : float = 1.5

var audio : BasicAudio

@export var marker : Sprite2D

@export var i_frame_time : float = 0.05
var i_frames : Dictionary

@export var mov_spd : int = 250
@export var inertia_decay : float = 0.6
var inertia : Vector2

@export var flies : bool

var is_dead : bool
var is_falling : bool

@export var despawn_time : float = 60.0
@export var despawn_length : float = 9999.0

var despawn_tick : float
var time_to_die : float

var is_player : bool

@export var water_scaling : float = 1.0

func _ready() -> void:
	time_to_die = 2.0
	inertia = Vector2(0, 0)
	is_dead = false
	despawn_tick = despawn_time
	
	if water_scaling <= 0.0:
		return
	await get_tree().process_frame
	if Manager._get_world() and Manager._get_world().water_floor:
		var splash = WaterSplashHandler.new()
		splash.body = self
		Manager._get_world().add_child(splash)
		splash.texture = Manager.water_animation
		splash.hframes = 3
		splash.delay = 0.25
		splash.offset = Vector2(0, -40 - 32)
		splash.scale.x = water_scaling
		#splash.z_index = 1
	
	if boss_track:
		Music.boss_track = boss_track
		Music.boss_vol = boss_vol
		Music.stop()
	
func _update_marker() -> void:
	if marker:
		marker.self_modulate = Color.WHITE
		if healthtype == "Sin":
			marker.modulate = Manager.sin_color
		elif healthtype == "Cos":
			marker.modulate = Manager.cos_color

func _add_inertia(dir : Vector2) -> void:
	inertia += dir

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if is_falling:
		return
	
	_make_movement(delta)
	
	if !flies and (inertia.length() <= 16.0 or velocity.length() <= 16.0):
		_check_pit()
	
	if despawn_length < 0 or despawn_time < 0:
		return
	
	if despawn_tick <= 0:
		if self.global_position.distance_to(Manager.Player.global_position) > despawn_length:
			_cleanup()
		despawn_tick = despawn_time
	
	despawn_tick -= delta

func _make_movement(delta : float = 0.0) -> void:
	if inertia_decay <= 0.5:
		inertia *= 1.0 - (1.0 - inertia_decay) * delta * 60
	velocity += inertia
	inertia *= 1.0 - (1.0 - inertia_decay) * delta * 60
	if inertia.length() < 0.5:
		inertia = Vector2.ZERO
	move_and_slide()
	_update_ambience()

func _die() -> void:
	if is_dead:
		return
	_on_die()
	_cleanup()

func _cleanup() -> void:
	is_dead = true
	Manager.Player.items._check_items("EnemyDie", self.global_position, self)
	Manager._get_world().Enemies.erase(self)
	Manager._get_world().NonEnemies.erase(self)
	if is_boss:
		Manager._get_world().Bosses.erase(self)
	if constant_noise_maker:
		constant_noise_maker.stop()
	if boss_track and Manager._get_world().Bosses.size() <= 0:
		Music.boss_track = null
		Music.stop()
	self.queue_free()

func _on_die() -> void:
	#print(self.name, " is dead")
	Manager._add_points(points)
	if gibs:
		Manager._make_gibs(self.global_position, inertia, gibs)

var universal_i_frames : float
func _get_hit(amt : int, type : String, source : String, mov : Vector2, extra : bool = false) -> bool:
	_before_hit(amt, type, source)
	if amt <= 0:
		return false
	if !_check_i_frame(source):
		return false
	if !_can_hit(amt, type, source):
		return false
	if source.contains("@"):
		amt = 0
	amt = _modify_hit(amt, type, source)
	if amt != 0:
		_add_inertia(mov)
		HP -= amt
		Manager._make_damage_popup(amt, self.global_position, healthtype == "Sin")
		if hit_sound:
			_hit_sound(amt)
		_on_hit(amt, type, source)
		if !is_player:
			Manager._get_world()._post_alert("EnemyHit", self, amt)
			if source.contains("Player") and Manager.Player:
				Manager.Player.items._check_items("TargetDamaged", amt, {"amt" : amt, "type" : type, "source" : source}, self)
	if HP <= 0:
		_die()
	return true

func _before_hit(amt : int, type : String, source : String) -> void:
	pass

func _on_hit(amt : int, type : String, source : String) -> void:
	pass
func _can_hit(amt : int, type : String, source : String) -> bool:
	return true
func _modify_hit(amt : int, type : String, source : String) -> int:
	if type == "NULL":
		return amt
	if type != healthtype:
		amt *= 2
		Manager._create_weak(self.global_position, healthtype == "Sin")
	if source.contains("crit"):
		Manager._create_crit(self.global_position, healthtype == "Sin")
	return amt

var i_frame_mod : int = 0

func _check_i_frame(source : String) -> bool:
	if universal_i_frames > 0:
		return false
	if source.contains("0"):
		return true
	if !i_frames:
		i_frames = {}
	
	if !i_frames.has(source):
		if source.contains("9"):
			i_frames.set(source, i_frame_time * 10)
		elif source.contains("*"):
			i_frames.set(source, i_frame_time / 10.0)
		else:
			i_frames.set(source, i_frame_time)
	elif i_frames[source] > 0:
		return false
	
	return true

func _process(delta: float) -> void:
	if universal_i_frames > 0:
		universal_i_frames -= delta
	
	if is_dead:
		time_to_die -= delta
		if time_to_die <= 0:
			self._cleanup()
	
	#i frame logic
	
	if !i_frames:
		return
	var keys = i_frames.keys()
	for key in keys:
		i_frames[key] = i_frames[key] - delta
		if i_frames[key] <= 0:
			i_frames.erase(key)

@export var hit_pitch_mod : float = 10.0

func _hit_sound(amt : int) -> void:
	if !audio:
		audio = BasicAudio.new()
		Manager._get_world().add_child(audio)
	audio.global_position = self.global_position
	audio._play_sound(hit_sound, hit_mod, hit_pitch - (amt / hit_pitch_mod))



func _check_pit() -> void:
	if is_dead: 
		return
	if Manager._check_in_pit(self):
		_fall()

func _fall() -> void:
	if Manager._get_world().water_pits:
		self.z_index = -3
		var splash = Manager.water_splash.instantiate()
		Manager._get_world().add_child(splash)
		splash.global_position = self.global_position
		Manager._play_oneshot(self.global_position, Manager.splash_noise, 20)
	is_falling = true
	is_dead = true
	if !sprites:
		self._pit_finish()
		return
	var down = get_tree().create_tween()
	down.tween_property(sprites, "scale", Vector2.ZERO, 1.0)
	if Manager._check_in_pit_top(self):
		down.parallel().tween_property(sprites, "position", sprites.position + Vector2(0, 32), 1.0)
	down.tween_callback(self._pit_finish)

func _pit_finish() -> void:
	if self.global_position.distance_to(Manager.Player.global_position) > 1300:
		return
	Manager._add_points(points)
	if gibs:
		Manager.coins += gibs.coins
		Manager._play_oneshot(Manager.Player.global_position, Manager.coin_noise, 0)
	self._cleanup()

@export var cause_darkening : bool
@export var darkening_range : float = 400



func _listen_alert(alert_name : String, sender : Node2D, args : Variant) -> void:
	pass

func _update_ambience() -> void:
	if is_dead or Manager.is_paused:
		return
	if constant_noise_maker and !constant_noise_maker.playing:
		constant_noise_maker._play_sound(constant_ambience, ambience_volume, ambience_pitch)

@export var constant_noise_maker : BasicAudio
@export var constant_ambience : AudioStream
@export var ambience_volume : float
@export var ambience_pitch : float = 1.0


@export var boss_track : AudioStream
@export var boss_vol : float
@export var is_boss : bool = false
