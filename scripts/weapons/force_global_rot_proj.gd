class_name ForceGlobalRotationProjectile

extends MovingProjectile

@export var this_amt : int
@export var out_radius : float

func _ready() -> void:
	y_change = img.position.y
	self.position = Vector2.from_angle(this_amt * (2*PI)/6) * out_radius
	_set_basic_data(1, "Cos", 0.0)
	img.modulate = tracer_color
	_set_collision(source, Manager.collision_nothing, Manager.collision_forEnemy)
	_make_the_collider()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	super._process(delta)
	if !Manager.is_paused:
		self.global_rotation = 0.0

func _hit_made(position : Vector2 = Vector2.ZERO) -> bool:
	return false
