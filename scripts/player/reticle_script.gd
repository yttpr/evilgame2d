class_name AimReticle

extends Sprite2D

@export var rotate_rate : float
@export var identifier : Identifier_UI

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	self.visible = !Manager.hide_reticle
	if Manager.hide_reticle:
		return
	
	rotate(rotate_rate * delta)
	if Manager.is_paused:
		rotate(rotate_rate * (1.0/60.0))
	
	if identifier and identifier.identify_active:
		self.visible = false

func _physics_process(delta: float) -> void:
	global_position = to_global(get_local_mouse_position())
