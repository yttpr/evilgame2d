class_name WeaponManager

extends Node2D

@export var Player : PlayerBody
@export var weilder_name : String
@export var weapon : WeaponAnimator
@export var secondary : Sprite2D
@export var pointer : Node2D
@export var audio_player : BasicAudio
@export var charge_audio : BasicAudio

var gun_index = 0
@export var weapons : Array[WeaponData]
var remaining_clips : Array[int]
var reload_lefts : Array[float]
var delay_ticking : Array[float]

@export var bullet : PackedScene
@export var source_name : String

@export var aim_color : Color
@export var aim_width : float
@export var does_bounce : bool
@export var line_length : float

@export var max_clip : int
@export var shot_delay : float
@export var reload_icon : Sprite2D
@export var reload_time : float
@export var skip_auto_reload : bool

#for bullet info
@export var knockback : float
@export var damage_type : String
@export var dmg_amt : int
@export var pierce_amt : int

#chargeup
@export var do_charge : bool
@export var chargeup_time : float
var charge_tick : float
@export var charge_line_length : float
@export var charge_line_width : float

#chargeup audio
@export var chargeup_sound : AudioStream
@export var charge_sound_mod : float
@export var charge_sound_min_pitch : float
@export var charge_sound_max_pitch : float

var current_clip : int
var alt_clip : int

var mouse_loc : Vector2

var delay_tick : float

var is_reloading : bool
var reload_tick : float

@export var melee_collider : DamageCollider
@export var melee_line : CollisionShape2D
@export var melee_draw : FrameCopy
func _set_melee(enabled : bool, length : float) -> void:
	melee_line.set_deferred("disabled", !enabled)
	melee_line.shape.b.x = length
	melee_draw.scale.x = (length + 59.0) / 32.0
	melee_collider.visible = enabled
	if !enabled:
		return
	Player.items._check_items("ResetMelee", null, weapons[gun_index], self)
	melee_collider.damage_amt = ceili(Player.items._check_items("SetDmgAmt", weapons[gun_index].damage_amt, weapons[gun_index], self))
	melee_collider.damage_type = Player.items._check_items("SetDmgType", weapons[gun_index].damage_type, weapons[gun_index], self)
	melee_collider.inertia = Vector2(Player.items._check_items("SetDmgKnockback", weapons[gun_index].knockback, weapons[gun_index], self), 0)
	melee_collider.damage_source = "Player_Melee" + str(Player.items._check_items("SetSourceMod", "", weapons[gun_index], self))

func _set_data(data : WeaponData) -> void:
	weapon.texture = data.weapon_img
	bullet = data.bullet
	source_name = weilder_name + "_" + data.bullet_type
	dmg_amt = data.damage_amt
	damage_type = data.damage_type
	knockback = data.knockback
	pierce_amt = data.pierce_amt
	do_charge = data.has_chargeup
	chargeup_time = data.charge_time
	charge_line_length = data.charge_line_length
	charge_line_width = data.charge_line_width
	chargeup_sound = data.chargeup_sound
	charge_sound_mod = data.charge_sound_mod
	charge_sound_min_pitch = data.charge_sound_min_pitch
	charge_sound_max_pitch = data.charge_sound_max_pitch
	run_full_auto = data.full_auto
	max_clip = ceili(Player.items._check_items("MaxClip", data.clip_size, data, self))
	if data.inert:
		max_clip = 0
	shot_delay = data.shot_delay
	reload_time = data.reload_time
	skip_auto_reload= data.skip_auto_reload
	does_bounce = data.aim_bounces
	line_length = data.aim_length
	_update_color()
	Player.ui.Ammo._set_clip_size(max_clip)
	Player.ui.Ammo._set_damage_type(damage_type)
	Player.ui.Ammo._set_weapon_type(data.weapon_type)
	_set_melee(data.melee, data.melee_range)
	if secondary:
		secondary.texture = weapons[_alt_weapon(gun_index)].weapon_img
	Player.items._check_items("UpdatedHeldWeapon", gun_index, data, self)
func _alt_weapon(current : int) -> int:
	var ret = current + 1
	if ret >= weapons.size():
		ret = 0
	return ret
func _change_weapon(amt : int) -> int:
	remaining_clips[gun_index] = current_clip
	reload_lefts[gun_index] = reload_tick
	delay_ticking[gun_index] = delay_tick
	gun_index = amt
	if gun_index < 0:
		gun_index = weapons.size() - 1
	if gun_index >= weapons.size():
		gun_index = 0
	Manager.current_gun_index = gun_index
	_set_data(weapons[gun_index])
	reload_tick = reload_lefts[gun_index]
	var remain = remaining_clips[gun_index]
	_set_reload(reload_lefts[gun_index] > 0, false)
	current_clip = remain
	remaining_clips[gun_index] = remain
	delay_tick = delay_ticking[gun_index]
	Player.ui.Ammo._set_loaded_amt(current_clip)
	Player.ui.Weapons._set_active_weapon(gun_index)
	return gun_index
func _reset_alt_clip() -> void:
	alt_clip = weapons[_alt_weapon(gun_index)].clip_size

var run_full_auto : bool
var mouse_down : bool

func _input(event: InputEvent) -> void:
	if Manager.is_paused or Manager.lock_input:
		mouse_down = false
		return
	if Player.is_dead:
		return
	if event is InputEventKey and event.pressed:
		if event.keycode == Manager.reload_key and !is_reloading:
			_set_reload(current_clip < max_clip)
		if event.keycode == KEY_TAB:
			_change_weapon(gun_index + 1)
		#get numkeys
		if event.keycode == KEY_1:
			if weapons.size() > 0:
				_change_weapon(0)
		if event.keycode == KEY_2:
			if weapons.size() > 1:
				_change_weapon(1)
		if event.keycode == KEY_3:
			if weapons.size() > 2:
				_change_weapon(2)
		if event.keycode == KEY_4:
			if weapons.size() > 3:
				_change_weapon(3)
		if event.keycode == KEY_5:
			if weapons.size() > 4:
				_change_weapon(4)
		if event.keycode == KEY_6:
			if weapons.size() > 5:
				_change_weapon(5)
		if event.keycode == KEY_7:
			if weapons.size() > 6:
				_change_weapon(6)
		if event.keycode == KEY_8:
			if weapons.size() > 7:
				_change_weapon(7)
		if event.keycode == KEY_9:
			if weapons.size() > 8:
				_change_weapon(8)
		if event.keycode == KEY_0:
			if weapons.size() > 9:
				_change_weapon(9)
		
	if event is InputEventMouseButton:
		#weapon change
		if event.is_pressed():
			#zoom in
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				_change_weapon(gun_index - 1)
			# zoom out
			if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_change_weapon(gun_index + 1)
		
		if event.button_index == 1:
			mouse_down = event.pressed
		
		#shooting
		if delay_tick > 0:
			return
		if event.button_index != 1 or !event.pressed:
			return
		if weapons[gun_index].inert:
			return
		if is_reloading:
			if current_clip > 0:
				is_reloading = false
				reload_icon.visible = false
				reload_tick = 0
				audio_player.stop()
				Player.ui.Weapons._set_reloading(false)
			else:
				return
		if !Manager.world:
			return
		if !Manager.lock_shooting:
			_shoot()

@export var source_mod : String = "abcdefghijklmnopqrstuvwxyz"
var source_index : int = 0

func _shoot() -> void:
	if current_clip <= 0:
		return
	if do_charge and charge_tick > 0:
		#print("charging")
		return
	
	charge_tick = chargeup_time
	if do_charge and chargeup_sound:
		charge_audio.stop()
	
	if Player.items._check_items("ShootFail", false, weapons[gun_index], self):
		delay_tick += Player.items._check_items("FireRateDelay", shot_delay, weapons[gun_index], self)
		mouse_down = false
		return
	
	Player.items._check_items("BeforeShoot", null, weapons[gun_index], self)
	
	var proj : BasicProjectile = bullet.instantiate()
	Manager._get_world().add_child(proj)
	var damage = ceili(Player.items._check_items("GetDmgAmt", dmg_amt, weapons[gun_index], self))
	var use_type = Player.items._check_items("GetDmgType", damage_type, weapons[gun_index], self)
	var knock = Player.items._check_items("GetDmgKnockback", knockback, weapons[gun_index], self)
	proj._set_basic_data(damage, use_type, knock)
	var mouse = to_global(get_local_mouse_position())
	var dir = pointer.global_position.direction_to(mouse)
	if weapon.global_position.distance_to(mouse) < weapon.global_position.distance_to(pointer.global_position):
		dir = weapon.global_position.direction_to(mouse)
	var source_modified = source_name + str(Player.items._check_items("GetSourceMod", "", weapons[gun_index], self))
	proj._set_collision(source_modified, Manager.collision_walls, Player.Hitbox)
	proj.pierce_amt = pierce_amt
	proj.y_change = _get_offset()
	var loc = pointer.global_position
	if Manager._check_in_wall(loc - _get_offset_vector()):
		loc = weapon.global_position
	proj.source += "_" + source_mod[source_index]
	proj._shoot(dir, loc)
	
	source_index += 1
	if source_index >= source_mod.length():
		source_index = 0
	
	current_clip -= 1
	remaining_clips[gun_index] = current_clip
	Player.ui.Ammo._spend_loaded(1)
	delay_tick += Player.items._check_items("FireRateDelay", shot_delay, weapons[gun_index], self)
	
	Player.items._check_items("AfterShoot", null, weapons[gun_index], self)
	
	if current_clip <= 0 and !skip_auto_reload:
		_set_reload(true)
	
	Manager._get_world()._post_alert("PlayerShoot", self, damage_type)


func _get_offset() -> float:
	return weapon.position.y
func _get_offset_vector() -> Vector2:
	return Vector2(0, _get_offset())
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	mouse_down = false
	if Manager.current_gun_index >= 0:
		gun_index = Manager.current_gun_index
	else:
		Manager.current_gun_index = gun_index
	if Manager.current_weapons.size() > 0:
		weapons.assign(Manager.current_weapons)
	Player.ui.Weapons._set_weapons_data(weapons)
	_reset_arrays()
	_set_reload(false)
	_set_data(weapons[gun_index])
	Player.ui.Weapons._set_active_weapon(gun_index)
	_reset_alt_clip()
func _setup() -> void:
	Player.ui.Weapons._set_weapons_data(weapons)
	_reset_arrays()
	if gun_index >= weapons.size():
		gun_index = weapons.size() - 1
	_set_data(weapons[gun_index])
	Player.ui.Weapons._set_active_weapon(gun_index)
	_set_reload(false)
	_reset_alt_clip()
func _reset_arrays() -> void:
	reload_lefts = []
	remaining_clips = []
	delay_ticking = []
	for weapon in weapons:
		reload_lefts.append(0)
		var amt = ceili(Player.items._check_items("MaxClip", weapon.clip_size, weapon, self))
		if weapon.inert:
			amt = 0
		remaining_clips.append(amt)
		delay_ticking.append(0)
func _update_arrays() -> void:
	for i in remaining_clips.size():
		var amt = min(remaining_clips[i], ceili(Player.items._check_items("MaxClip", weapons[i].clip_size, weapons[i], self)))
		remaining_clips[i] = amt

func _add_weapon(data : WeaponData) -> void:
	if weapons.size() >= 10:
		return
	weapons.append(data)
	Player.ui.Weapons._set_weapons_data(weapons)
	reload_lefts.append(0)
	var amt = ceili(Player.items._check_items("MaxClip", data.clip_size, data, self))
	if data.inert:
		amt = 0
	remaining_clips.append(amt)
	delay_ticking.append(0)
	Manager.current_weapons.assign(weapons)
	_change_weapon(weapons.size() - 1)
func _swap_weapon(data : WeaponData, id : int) -> void:
	if weapons.size() <= id:
		return
	weapons[id] = data
	Player.ui.Weapons._set_weapons_data(weapons)
	reload_lefts[id] = 0
	remaining_clips[id] = ceili(Player.items._check_items("MaxClip", data.clip_size, data, self))
	if data.inert:
		remaining_clips[id] = 0
	delay_ticking[id] = 0
	reload_tick = 0
	if id == gun_index:
		_change_weapon(id)
		_set_reload(false)
	Manager.current_weapons.assign(weapons)

func _set_reload(reloading : bool, reset_alt : bool = true) -> void:
	charge_audio.stop()
	charge_tick = chargeup_time
	if Player.ui.Ammo.clip != max_clip:
		Player.ui.Ammo._set_clip_size(max_clip)
	if reloading:
		reload_icon.visible = true
		audio_player._play_sound(Manager.reload_loop, 5.0)
		is_reloading = true
		if reload_tick <= 0:
			reload_tick = Player.items._check_items("ReloadTime", reload_time, gun_index, self)
		else:
			reload_tick = min(reload_tick, Player.items._check_items("ReloadTime", reload_time, gun_index, self))
	else:
		reload_icon.visible = false
		audio_player.stop()
		if weapons[gun_index].ready_audio:
			audio_player._play_sound(weapons[gun_index].ready_audio, weapons[gun_index].audio_mod)
		is_reloading = false
		current_clip = max_clip
		remaining_clips[gun_index] = current_clip
		if reset_alt:
			_reset_alt_clip()
		Player.ui.Ammo._set_loaded_amt(current_clip)
		delay_tick = 0.0
	Player.ui.Weapons._set_reloading(reloading)
func _silent_end_reload() -> void:
	reload_icon.visible = false
	if audio_player.stream == Manager.reload_loop:
		audio_player.stop()
	is_reloading = false
	reload_tick = 0.0
	Player.ui.Ammo._set_loaded_amt(current_clip)
	Player.ui.Weapons._set_reloading(false)
func _update_color() -> void:
	var type = Player.items._check_items("SetWeaponType", damage_type, weapons[gun_index], Player)
	
	if type == "Sin":
		aim_color = Manager.sin_color
	elif type == "Cos":
		aim_color = Manager.cos_color
	else:
		aim_color = Color.YELLOW

##UNFINISHED
func _update_loading_status() -> void:
	if Player.ui.Ammo.clip != max_clip:
		Player.ui.Ammo._set_clip_size(max_clip)
	pass
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Player.is_dead:
		audio_player.stop()
		charge_audio.stop()
		return
	if current_clip >= max_clip:
		_silent_end_reload()
	if !mouse_down and do_charge:
		if charge_tick <= 0 and !Manager.lock_shooting and !Manager.lock_input:
			_shoot()
		charge_tick += delta
		if charge_tick > chargeup_time:
			charge_tick = chargeup_time
			if charge_audio.playing:
				charge_audio.stop()
	elif do_charge and charge_tick > 0:
		charge_tick -= delta
		if charge_tick <= 0:
			charge_tick = 0
	if run_full_auto and mouse_down and delay_tick <= 0 and !is_reloading and !weapons[gun_index].inert and Manager.world:
		_shoot()
	
	if delay_tick > 0:
		delay_tick -= delta
	if is_reloading:
		reload_icon.rotate(delta * 6)
		reload_tick -= delta
		if reload_tick <= 0:
			_set_reload(false)
	
	if delta <= 0:
		return
	melee_collider.global_position = Player.global_position
	if current_clip <= 0 and !is_reloading and !mouse_down and !weapons[gun_index].inert:
		_set_reload(true)
	
	var mouse = to_global(get_local_mouse_position())
	
	#reset melee
	if last_mouse_pos.distance_to(mouse) <= 10:
		if ready_reset:
			_reset_melee()
			ready_reset = false
	else:
		ready_reset = true
	last_mouse_pos = mouse
	
	#var ori = Vector2.ZERO
	#if weapon.global_position.distance_to(mouse) < weapon.global_position.distance_to(pointer.global_position):
		#ori = pointer.global_position - weapon.global_position
	
	if do_charge and charge_tick < chargeup_time and charge_line_length > 0.0 and !is_reloading:
		_next_line(true, charge_line_length, charge_line_width * (1.0 - charge_tick / chargeup_time), delta, pointer.global_position - _get_offset_vector(), _sub_mouse_loc(mouse) - _get_offset_vector(), [])
		if !charge_audio.playing and chargeup_sound:
			charge_audio._play_sound(chargeup_sound, charge_sound_mod, charge_sound_min_pitch)
		elif chargeup_sound:
			charge_audio.pitch_scale = charge_sound_min_pitch + (1.0 - charge_tick / chargeup_time) * (charge_sound_max_pitch - charge_sound_min_pitch)
		#_next_line(true, line_length, aim_width, delta, pointer.global_position - _get_offset_vector(), _process_mouse_loc(mouse) - _get_offset_vector(), [])
	
	if weapon.global_position.distance_to(mouse) < weapon.global_position.distance_to(pointer.global_position):
		return
	
	if !is_reloading and !Player.is_dead and line_length > 0.0:
		_next_line(true, line_length, aim_width, delta, pointer.global_position - _get_offset_vector(), _process_mouse_loc(mouse) - _get_offset_vector(), [])



#aiming stuff
func _next_line(aiming : bool, length : float, width : float, delta : float, origin: Vector2, target_point : Vector2, exclude : Array[RID]) -> Vector2:
	
	#var tarjet = _set_vector_magnitude(target_point, origin, length)
	#make query
	var query = PhysicsRayQueryParameters2D.create(origin, target_point, Manager.collision_walls.collision_mask, exclude)
	query.collide_with_areas = true
	query.collide_with_bodies = true
	query.hit_from_inside = true
	
	var space_state = get_world_2d().direct_space_state
	var result = space_state.intersect_ray(query);
	
	if result:
		
		#result.position -= _get_offset_vector()
		
		if aiming:
			_draw_line(delta, aim_color, width, origin, result.position)
		
		# get bounce vector
		var orig = result.position - origin
		length -= orig.length()
		if length <= 0 or result.normal == Vector2.ZERO or !does_bounce:
			return result.position
		
		var aim = orig.bounce(result.normal)
		var finish = _set_vector_magnitude(aim, Vector2.ZERO, length)
		
		return _next_line(aiming, length, width, delta, result.position + finish.normalized(), result.position + finish, [])
	
	if aiming:
		_draw_line(delta, aim_color, width, origin, target_point)
	
	return target_point

func _draw_line(time: float, color : Color, width : float, orig : Vector2, pos : Vector2) -> void:
	if pos.y > orig.y:
		var temp = pos
		pos = orig
		orig = temp
	
	var line = Line2D.new()
	if Manager.world:
		Manager._get_world().add_child(line)
	line.global_position = orig
	line.global_rotation = 0
	#line.position = self.position
	line.add_point(Vector2.ZERO + _get_offset_vector())
	line.add_point(pos - line.global_position + _get_offset_vector())
	line.width = width
	line.modulate = color
	line.material = Manager._tracer_mat()
	line.y_sort_enabled = true
	line.show_behind_parent = true
	
	get_tree().create_timer(time * 2).timeout.connect(line.queue_free)
	

func _process_mouse_loc(location : Vector2) -> Vector2:
	return pointer.global_position + _set_vector_magnitude(location, pointer.global_position, line_length)
func _sub_mouse_loc(location : Vector2) -> Vector2:
	return pointer.global_position + _set_vector_magnitude(location, weapon.global_position, charge_line_length)

func _set_vector_magnitude(vector : Vector2, origin : Vector2, length : float) -> Vector2:
	return origin.direction_to(vector) * length

#reset melee
func _reset_melee() -> void:
	_set_melee(weapons[gun_index].melee, weapons[gun_index].melee_range)
	ready_reset = false

var ready_reset : bool
var last_mouse_pos : Vector2

func _melee_hit_made(amt : int, args : Variant) -> void:
	Player.items._check_items("MeleeHitMade", amt, args, self)
