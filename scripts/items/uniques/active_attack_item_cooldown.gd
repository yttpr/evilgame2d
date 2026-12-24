class_name ActiveAttackCooldownItem

extends BasicItem

var bullet : PackedScene

func _ready() -> void:
	super._ready()
	bullet = preload("res://assets/projectile/ItemHitscanBullet.tscn")

func _pass(parameter : String, input : Variant, args : Variant, caller : Node2D) -> Variant:
	
	if parameter == "TargetDamaged":
		cooldown_tick -= input
	
	return super._pass(parameter, input, args, caller)

func _perform_active() -> void:
	_shoot_buddy(handler.Player.weapon_handler.weapon.global_position.direction_to(to_global(get_local_mouse_position())))

var source_mod : String = "abcdefghijklmnopqrstuvwxyz"
var source_index : int = 0

func _shoot_buddy(dir : Vector2) -> void:
	handler.Player.items._check_items("BeforeShoot", null, data, handler)
	var proj : BasicProjectile = bullet.instantiate()
	Manager._get_world().call_deferred("add_child", proj)
	#proj.death_quote.assign(death_quote)
	proj.source = "Player_Item_Hitscan_" + handler.Player.items._check_items("GetSourceMod", "", data, handler) + source_mod[source_index]
	source_index += 1
	if source_index >= source_mod.length():
		source_index = 0
	proj.visible = true
	var sin = "Cos"
	sin = str(handler.Player.items._check_items("GetDmgType", sin, data, handler))
	var hit = ceili(handler.Player.items._check_items("GetDmgAmt", 5, data, handler))
	var knock = handler.Player.items._check_items("GetDmgKnockback", 800, data, handler)
	proj._set_basic_data(hit, sin, knock)
	proj._set_collision(proj.source, Manager.collision_walls, handler.Player.Hitbox)
	proj.y_change = handler.Player.weapon_handler.weapon.position.y
	proj.call_deferred("_shoot", dir, handler.Player.weapon_handler.weapon.global_position)
