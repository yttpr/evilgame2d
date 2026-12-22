class_name OnDamagedBurstItem

extends BasicItem

var bullet : PackedScene
var source_name : String

func _ready() -> void:
	super._ready()
	source_name = "Player_Projectile_Burst_0"
	bullet = preload("res://assets/projectile/NevermindBurst.tscn")

func _pass(parameter : String, input : Variant, args : Variant, caller : Node2D) -> Variant:
	if parameter == "CanHit":
		_explode()
		handler._display_passive(slot_index, 0.5)
	return super._pass(parameter, input, args, caller)

var sin : String
var hit : int
var knock : float
var n_mod : String
func _explode() -> void:
	handler.Player.items._check_items("BeforeShoot", null, data, handler)
	sin = str(handler.Player.items._check_items("GetDmgType", handler.Player.healthtype, data, handler))
	hit = ceili(handler.Player.items._check_items("GetDmgAmt", 1, data, handler))
	knock = handler.Player.items._check_items("GetDmgKnockback", 500.0, data, handler)
	n_mod = handler.Player.items._check_items("GetSourceMod", "", data, handler)
	for i in 32:
		_shoot(Vector2.from_angle(((2*PI) / 32) * i))

func _shoot(dir : Vector2, pierce_amt : int = 0) -> void:
	var proj : BasicProjectile = bullet.instantiate()
	Manager._get_world().add_child(proj)
	proj.source = source_name + n_mod
	proj.pierce_amt = -1
	proj.visible = true
	proj._set_basic_data(hit, sin, knock)
	proj._set_collision(proj.source, Manager.collision_walls, handler.Player.Hitbox)
	proj.pierce_amt = pierce_amt
	proj.y_change = Manager.Player.weapon_handler.weapon.position.y
	proj._shoot(dir, Manager.Player.weapon_handler.weapon.global_position)
