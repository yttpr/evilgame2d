class_name PulseChargeActiveItem

extends BasicItem

var bullet : PackedScene
var source_name : String

func _ready() -> void:
	super._ready()
	source_name = "Player_Projectile_Burst"
	bullet = preload("res://assets/projectile/PulseBurst.tscn")

var save_id : String

func _initialize() -> void:
	super._initialize()
	save_id = "ChargePulse_"
	_get_boost_val()

func _set_boost_val(amt : int) -> void:
	if amt > 20:
		amt = 20
	boost_temp = amt
	Manager._set_run_arg(save_id + str(special_data), amt)
func _get_boost_val() -> int:
	boost_temp = Manager._get_run_arg(save_id + str(special_data), 0)
	return boost_temp

var boost_temp : int

func _pass(parameter : String, input : Variant, args : Variant, caller : Node2D) -> Variant:
	if parameter == "EnemyDie":
		_set_boost_val(_get_boost_val() + 1)
	return super._pass(parameter, input, args, caller)

func _perform_active() -> void:
	_explode()

var sin : String
var hit : int
var knock : float
var n_mod : String
func _explode() -> void:
	handler.Player.items._check_items("BeforeShoot", null, data, handler)
	sin = str(handler.Player.items._check_items("GetDmgType", "Cos", data, handler))
	hit = ceili(handler.Player.items._check_items("GetDmgAmt", _get_boost_val(), data, handler))
	knock = handler.Player.items._check_items("GetDmgKnockback", 500.0, data, handler)
	n_mod = handler.Player.items._check_items("GetSourceMod", "", data, handler)
	_set_boost_val(0)
	for i in 32:
		_shoot(Vector2.from_angle(((2*PI) / 32) * i))

func _shoot(dir : Vector2, pierce_amt : int = 0) -> void:
	var proj : BasicProjectile = bullet.instantiate()
	Manager._get_world().add_child(proj)
	proj.source = source_name + n_mod
	proj.pierce_amt = 0
	proj.visible = true
	proj._set_basic_data(hit, sin, knock)
	proj._set_collision(proj.source, Manager.collision_walls, handler.Player.Hitbox)
	proj.pierce_amt = pierce_amt
	proj.y_change = Manager.Player.weapon_handler.weapon.position.y
	proj._shoot(dir, Manager.Player.weapon_handler.weapon.global_position)

func _try_perform_active() -> void:
	if boost_temp <= 0:
		handler._trigger_label("No stored damage!")
		_fail_activation()
		return
	super._try_perform_active()

func _process(delta: float) -> void:
	super._process(delta)
	
	if boost_temp > 0.0:
		cooldown_tick = 0.0
	else:
		cooldown_tick = data.cost_amt

func _get_identify() -> Array[String]:
	var ret : Array[String] = []
	var orig = super._get_identify()
	ret.resize(orig.size())
	
	for i in orig.size():
		ret[i] = "" + orig[i]
	
	ret[2] += "Current damage: " + str(_get_boost_val())
	
	return ret
