class_name DecayEnemyBody

extends BaseBody

@export var enemydata : PackedScene
@export var on_self : bool = true
func _spawn() -> void:
	if !enemydata:
		return
	var enemy : BaseBody = enemydata.instantiate()
	Manager._get_world().add_child(enemy)
	enemy.universal_i_frames = 0.15
	if on_self:
		enemy.global_position = self.global_position
	else:
		enemy.global_position = _get_spawn_pos()
	if spawn_amt > 1:
		enemy.inertia += Vector2.from_angle(randf_range(0.0, 2*PI)) * randf_range(0, spawn_inertia)

func _get_spawn_pos() -> Vector2:
	if Manager._get_world().EnemySpawnLocs.size() > 0:
		var locs = []
		for spawn_pos in Manager._get_world().EnemySpawnLocs:
			if spawn_pos._check_range():
				locs.append(spawn_pos)
		if locs.size() > 0:
			return locs[randi_range(0, locs.size() - 1)].global_position
		return Manager._get_world().EnemySpawnLocs[randi_range(0, Manager._get_world().EnemySpawnLocs.size() - 1)].global_position
	return self.global_position
@export var spawn_amt : int
@export var spawn_inertia : float

func _on_die() -> void:
	for i in spawn_amt:
		self.call_deferred("_spawn")
	super._on_die()
