class_name NonsolidDestructible

extends BaseDestructible

@export var nonsolid : bool = true
@export var set_frames : bool = false

func _ready() -> void:
	super._ready()
	self.set_collision_layer_value(4, !nonsolid)
	if set_frames:
		_set_frame()


@export var frame_id : int
@export var flip : bool
##in degrees
@export var img_rot : float = 0.0

func _set_frame() -> void:
	image.frame = frame_id
	if flip:
		image.flip_h = true
	image.rotation = deg_to_rad(img_rot)
