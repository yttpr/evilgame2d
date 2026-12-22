class_name FlameWalkItem

extends BasicItem

var fire : PackedScene
var ticks : float = 0.0
var last_pos : Vector2 = Vector2.ZERO
var add_pos : Vector2 = Vector2.ZERO

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()
	fire = preload("res://assets/projectile/HarmlessFloorFire.tscn")
	last_pos = handler.Player.global_position
	add_pos = last_pos

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	super._process(delta)
	ticks += delta
	if ticks > 0.1:
		ticks = 0.0
		if handler.Player.velocity.length() > 0.0 and last_pos.distance_to(handler.Player.global_position) > 8.0:
			_shoot_buddy(Vector2.ZERO)
		add_pos = last_pos
		last_pos = handler.Player.global_position
	var amt = 0.0
	if handler.Player.velocity.length() > 0.0:
		amt = 0.5
	handler._display_passive(slot_index, amt, false)

var source_mod : String = "abcdefghijklmnopqrstuvwxyz"
var source_index : int = 0

func _shoot_buddy(dir : Vector2) -> void:
	var proj : BasicProjectile = fire.instantiate()
	Manager._get_world().call_deferred("add_child", proj)
	#proj.death_quote.assign(death_quote)
	proj.source = "Player_AOE_" + source_mod[source_index]
	source_index += 1
	if source_index >= source_mod.length():
		source_index = 0
	proj.visible = true
	var sin = str(handler.Player.items._check_items("GetDmgType", "Sin", handler.Player.weapon_handler.weapons[handler.Player.weapon_handler.gun_index], handler.Player.weapon_handler))
	proj._set_basic_data(1, sin, 0.0)
	proj._set_collision(proj.source, Manager.collision_walls, handler.Player.Hitbox)
	proj.y_change = 0.0
	proj.call_deferred("_shoot", dir, last_pos)
