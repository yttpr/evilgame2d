class_name Enemy_WithBulletsBody

extends BaseBody

@export var bullets : Array[BasicProjectile]

func _die() -> void:
	for i in bullets.size():
		if bullets[i]:
			#bullets[i]._cleanup()
			bullets[i].survive = false
			bullets[i].reparent(Manager._get_world())
			bullets[i]._set_collision(bullets[i].source, Manager.collision_walls, Manager.collision_forEnemy)
			bullets[i].by_lifetime = true
			bullets[i].lifetime = randf_range(0.8, 5)
			bullets[i].bounces = true
			bullets[i].body.velocity = Vector2.from_angle(randf_range(0.0, 2*PI)) * randf_range(30.0, 50.0)
	
	super._die()
