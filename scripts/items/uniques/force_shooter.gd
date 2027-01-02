class_name ForceShooterActiveItem

extends BasicItem

var audio : BasicAudio

func _pass(parameter : String, input : Variant, args : Variant, caller : Node2D) -> Variant:
	
	if parameter == "TargetDamaged":
		if !args.source.contains("ForcedShot"):
			if cooldown_tick > 0.0:
				if audio:
					audio.stop()
					audio.queue_free()
				audio = Manager._play_oneshot(handler.Player.global_position, ResourceLoader.load("res://audio/noise/ui/ui_jingle.wav"), 7.5, randf_range(0.8, 1.0))
			cooldown_tick = 0.0
	
	return super._pass(parameter, input, args, caller)

func _perform_active() -> void:
	handler.Player.items._check_items("BeforeShoot", null, handler.Player.weapon_handler.weapons[handler.Player.weapon_handler.gun_index], handler.Player.weapon_handler)
	
	var proj : BasicProjectile = handler.Player.weapon_handler.bullet.instantiate()
	Manager._get_world().add_child(proj)
	var damage = ceili(handler.Player.items._check_items("GetDmgAmt", handler.Player.weapon_handler.dmg_amt, handler.Player.weapon_handler.weapons[handler.Player.weapon_handler.gun_index], handler.Player.weapon_handler))
	var use_type = handler.Player.items._check_items("GetDmgType", handler.Player.weapon_handler.damage_type, handler.Player.weapon_handler.weapons[handler.Player.weapon_handler.gun_index], handler.Player.weapon_handler)
	var knock = handler.Player.items._check_items("GetDmgKnockback", handler.Player.weapon_handler.knockback, handler.Player.weapon_handler.weapons[handler.Player.weapon_handler.gun_index], handler.Player.weapon_handler)
	proj._set_basic_data(damage, use_type, knock)
	var mouse = to_global(get_local_mouse_position())
	var dir = handler.Player.weapon_handler.pointer.global_position.direction_to(mouse)
	if handler.Player.weapon_handler.weapon.global_position.distance_to(mouse) < handler.Player.weapon_handler.weapon.global_position.distance_to(handler.Player.weapon_handler.pointer.global_position):
		dir = handler.Player.weapon_handler.weapon.global_position.direction_to(mouse)
	var source_modified = handler.Player.weapon_handler.source_name + str(handler.Player.items._check_items("GetSourceMod", "ForcedShot_", handler.Player.weapon_handler.weapons[handler.Player.weapon_handler.gun_index], handler.Player.weapon_handler))
	proj._set_collision(source_modified, Manager.collision_walls, handler.Player.Hitbox)
	proj.pierce_amt = handler.Player.weapon_handler.pierce_amt
	proj.y_change = handler.Player.weapon_handler._get_offset()
	var loc = handler.Player.weapon_handler.pointer.global_position
	if Manager._check_in_wall(loc - handler.Player.weapon_handler._get_offset_vector()):
		loc = handler.Player.weapon_handler.weapon.global_position
	proj.source += "_" + handler.Player.weapon_handler.source_mod[handler.Player.weapon_handler.source_index]
	proj._shoot(dir, loc)
	
	handler.Player.weapon_handler.source_index += 1
	if handler.Player.weapon_handler.source_index >= handler.Player.weapon_handler.source_mod.length():
		handler.Player.weapon_handler.source_index = 0
	
	handler.Player.items._check_items("AfterShoot", null, handler.Player.weapon_handler.weapons[handler.Player.weapon_handler.gun_index], handler.Player.weapon_handler)
	
	Manager._get_world()._post_alert("PlayerShoot", self, handler.Player.weapon_handler.damage_type)
