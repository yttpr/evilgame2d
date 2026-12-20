class_name ReactiveBody

extends BaseBody

@export var brain : ScreenMonitoringPathfinding
@export var bullet : PackedScene
@export var amount : int = 8
@export var weapon : EnemyWeapon

@export var only_if_alive : bool = false

var toggle : bool

func _on_hit(amt : int, type : String, source : String) -> void:
	if HP <= 0 and warper:
		warper._resolve_zoom()
	
	if cooldown_tick > 0:
		return
	cooldown_tick = cooldown_time
	
	if source.contains("Player"):
		if only_if_alive and HP <= 0:
			return
		
		if brain:
			brain.on_screen = false
			brain._set_moving(true)
			brain._set_follow(Manager.Player, !brain.always)
		#brain.follow_seen = Manager.Player.global_position
		#brain.did_see = true
		
		call_deferred("_burst")
		
		if warp_on_trigger and HP > 0:
			call_deferred("_try_teleport")

@export var dmg_amt : int
@export var damage_type : String
@export var knockback : float
@export var source_name : String
@export var cooldown_time : float
var cooldown_tick : float

func _shoot(direction : Vector2) -> void:
	var proj : BasicProjectile = bullet.instantiate()
	Manager._get_world().call_deferred("add_child", proj)
	proj._set_basic_data(dmg_amt, damage_type, knockback)
	proj._set_collision(source_name, Manager.collision_walls, Manager.collision_forEnemy)
	proj.pierce_amt = 0
	proj.y_change = weapon._get_offset()
	proj._shoot(direction, self.global_position + weapon._get_offset_vector())

func _burst() -> void:
	if only_if_alive and HP <= 0:
		return
	for i in amount:
		_shoot(Vector2.from_angle(((2*PI) / amount) * i))

func _process(delta : float) -> void:
	super._process(delta)
	if cooldown_tick > 0:
		cooldown_tick -= delta

func _ready() -> void:
	super._ready()
	toggle = true


@export var warp_on_trigger : bool = false
@export var teleport_length : float = 1000.0

func _try_teleport() -> void:
	if HP > 0:
		_teleport()

func _teleport() -> void:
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
		self.global_position = locs[randi_range(0, locs.size() - 1)]
		return
	
	self.global_position = Manager._get_world().entries[randi_range(0, Manager._get_world().entries.size() - 1)]

@export var warper : PlayerWarper
