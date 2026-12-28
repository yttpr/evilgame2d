class_name AutoAttack_Item

extends BasicItem

var bullet : PackedScene
var tracker : Area2D

func _ready() -> void:
	tick = randf_range(0.0, handler._check_items("FireRateDelay", 1.0, data, handler.Player.weapon_handler))
	super._ready()
	targets = []
	tracker = preload("res://assets/projectile/tracks_enemies_area.tscn").instantiate()
	handler.Player.add_child(tracker)
	tracker.position = Vector2.ZERO
	tracker.body_entered.connect(_on_body_entered)
	tracker.body_exited.connect(_on_body_exited)
	bullet = preload("res://assets/projectile/AutoItemBullet.tscn")
func _on_destroy() -> void:
	if tracker:
		handler.Player.remove_child(tracker)
		tracker.queue_free()

var targets : Array[BaseBody]

func _on_body_entered(body : Node2D) -> void:
	if !targets:
		targets = []
	if body is BaseBody:
		var unit : BaseBody = body
		targets.append(unit)
func _on_body_exited(body : Node2D) -> void:
	if targets and body is BaseBody:
		var unit : BaseBody = body
		targets.erase(unit)

func _can_target(targetNode : Node2D) -> bool:
	var query = PhysicsRayQueryParameters2D.create(tracker.global_position, targetNode.global_position, Manager.collision_walls.collision_mask)
	query.collide_with_areas = true
	query.collide_with_bodies = true
	query.hit_from_inside = true
	
	var space_state = get_world_2d().direct_space_state
	var result = space_state.intersect_ray(query);
	
	if result:
		return result.collider == targetNode
	return true

func _get_target() -> Node2D:
	var valids = []
	for body in targets:
		if _can_target(body):
			valids.append(body)
	if valids.size() > 0:
		return valids[randi_range(0, valids.size() -1)]
	return null

var tick : float = 0.0
func _process(delta: float) -> void:
	super._process(delta)
	if handler.Player.is_dead:
		return
	tick -= delta
	if tick <= 0.0:
		var target = _get_target()
		if target:
			_shoot_buddy(tracker.global_position.direction_to(target.global_position))
			handler._display_passive(slot_index, 0.5)
			tick = handler._check_items("FireRateDelay", 2.5, data, handler.Player.weapon_handler)
		else:
			tick = handler._check_items("FireRateDelay", 1.5, data, handler.Player.weapon_handler)

var source_mod : String = "abcdefghijklmnopqrstuvwxyz"
var source_index : int = 0

var flip_axis : bool
func _shoot_buddy(dir : Vector2) -> void:
	handler.Player.items._check_items("BeforeShoot", null, data, handler)
	var proj : BasicProjectile = bullet.instantiate()
	Manager._get_world().call_deferred("add_child", proj)
	#proj.death_quote.assign(death_quote)
	proj.source = "Player_Item_Projectile_" + handler.Player.items._check_items("GetSourceMod", "", data, handler) + source_mod[source_index]
	source_index += 1
	if source_index >= source_mod.length():
		source_index = 0
	proj.visible = true
	var sin = handler.Player.healthtype
	if flip_axis:
		if sin == "Sin":
			sin = "Cos"
		elif sin == "Cos":
			sin = "Sin"
	flip_axis = !flip_axis
	sin = str(handler.Player.items._check_items("GetDmgType", sin, data, handler))
	var hit = ceili(handler.Player.items._check_items("GetDmgAmt", 1, data, handler))
	var knock = handler.Player.items._check_items("GetDmgKnockback", 350, data, handler)
	proj._set_basic_data(hit, sin, knock)
	proj._set_collision(proj.source, Manager.collision_walls, handler.Player.Hitbox)
	proj.y_change = handler.Player.weapon_handler.weapon.position.y
	proj.call_deferred("_shoot", dir, handler.Player.weapon_handler.weapon.global_position)
