class_name JumpscareGuyPathfinding

extends HomingPathfinding

@export var look_degrees : float
@export var near_multiplier : float = 1.0

func _shortest_rotation(ang : float) -> float:
	var new_ang = fmod(ang, 360)
	if abs(new_ang) > 180:
		if new_ang > 0:
			new_ang -= 360
		else:
			new_ang += 360
	return new_ang

@export var require_LOS : bool = false
func _check_look_at() -> bool:
	if require_LOS and !_can_target(Manager.Player):
		return false
	
	var mouse_rot = rad_to_deg(Manager.Player.global_position.direction_to(to_global(get_local_mouse_position())).angle())
	var self_rot = rad_to_deg(Manager.Player.global_position.direction_to(self.global_position).angle())
	
	var target_deg = float(look_degrees)
	if Manager.Player.global_position.distance_to(Movable.global_position) < 300:
		target_deg *= near_multiplier
	
	return abs(_shortest_rotation(mouse_rot - self_rot)) < target_deg

var on_screen : bool

func _screen_entered() -> void:
	on_screen = true
func _screen_exited() -> void:
	on_screen = false

@export var scare_time : float
var scare_tick : float
var stop : bool

@export var sprite : Sprite2D
@export var afterimage_time : float
var afterimage_tick : float

func _process(delta : float) -> void:
	super._process(delta)
	if on_screen and _check_look_at():
		_set_moving(false)
		stop = true
		scare_tick -= delta
		#print("cant move ", scare_tick)
		if scare_tick <= 0:
			_teleport()
			scare_tick = scare_time * randf_range(0.8, 1.2)
	else:
		#_set_moving(true)
		#print("movin")
		stop = false
		scare_tick = scare_time
	
	if stop:
		Weapon.is_agro = false
		afterimage_tick = 0
	elif afterimage_time > 0:
		afterimage_tick -= delta
		if afterimage_tick <= 0:
			afterimage_tick = afterimage_time
			Manager._make_afterimage(sprite)

@export var teleport_length : float

func _teleport() -> void:
	if explode_on_teleport:
		_explode()
	Manager._play_oneshot(Movable.global_position, Movable.hit_sound, Movable.hit_mod, 1.5)
	var locs = []
	for loc in Manager._get_world().entries:
		if loc.distance_to(Manager.Player.global_position) > teleport_length:
			locs.append(loc)
	
	for spawner in Manager._get_world().EnemySpawnLocs:
		if spawner and spawner.global_position.distance_to(Manager.Player.global_position) > teleport_length:
			locs.append(spawner.global_position)
	
	if locs.size() <= 0:
		for loc in Manager._get_world().entries:
			locs.append(loc)
		for spawner in Manager._get_world().EnemySpawnLocs:
			if spawner:
				locs.append(spawner.global_position)
	
	if locs.size() > 0:
		Movable.global_position = locs[randi_range(0, locs.size() - 1)]
		return
	
	Movable.global_position = Manager._get_world().entries[randi_range(0, Manager._get_world().entries.size() - 1)]

@export var only_fast : bool = true
func _get_speed() -> float:
	if only_fast:
		return speed
	return super._get_speed()

# explode !
@export var explode_on_teleport : bool = false

@export var bullet : PackedScene
@export var source_name : String
@export var shoot_from : Node2D
@export var amount : int
@export var sub_damage : int = 1

@export var dmg_amt : int
@export var damage_type : String
@export var knockback : float

@export var explosion_sound : AudioStream
@export var volume_mod : float

func _explode() -> void:
	if explosion_sound:
		Manager._play_oneshot(self.global_position, explosion_sound, volume_mod)
	for i in amount:
		_shoot(Vector2.from_angle(((2*PI) / amount) * i))

@export var source_mod : String = "abcdefghijklmnopqrstuvwxyz"
var source_index : int = 0
func _shoot(dir : Vector2, pierce_amt : int = 0) -> void:
	var proj : BasicProjectile = bullet.instantiate()
	Manager._get_world().add_child(proj)
	proj.source = source_name
	proj.source += "_" + source_mod[source_index]
	source_index += 1
	if source_index >= source_mod.length():
		source_index = 0
	proj.visible = true
	proj._set_basic_data(sub_damage, damage_type, knockback)
	proj._set_collision(proj.source, Manager.collision_walls, Manager.collision_forEnemy)
	proj.pierce_amt = pierce_amt
	proj.y_change = shoot_from.position.y
	proj._shoot(dir, shoot_from.global_position)
