class_name RandomizationProjectile

extends BasicProjectile

@export var sources : Array[WeaponData]

@export var isPlayer : bool

func _shoot(direction : Vector2, origin : Vector2) -> void:
	var weapon = sources[randi_range(0, sources.size() - 1)]
	var proj : BasicProjectile = weapon.bullet.instantiate()
	Manager._get_world().add_child(proj)
	proj.death_quote.assign(death_quote)
	var amt = weapon.damage_amt
	var d_type = weapon.damage_type
	var knock = weapon.knockback
	if isPlayer and Manager.Player:
		amt = ceili(Manager.Player.items._check_items("GetDmgAmt", amt, Manager.Player.weapon_handler.weapons[Manager.current_gun_index], Manager.Player.weapon_handler))
		d_type = str(Manager.Player.items._check_items("GetDmgType", d_type, Manager.Player.weapon_handler.weapons[Manager.current_gun_index], Manager.Player.weapon_handler))
		knock = Manager.Player.items._check_items("GetDmgKnockback", knock, Manager.Player.weapon_handler.weapons[Manager.current_gun_index], Manager.Player.weapon_handler)
	proj._set_basic_data(amt, d_type, knock)
	proj._set_collision(source, bouncer, damager)
	proj.pierce_amt = weapon.pierce_amt
	proj.y_change = y_change
	proj._shoot(direction, origin)
	self.queue_free()
