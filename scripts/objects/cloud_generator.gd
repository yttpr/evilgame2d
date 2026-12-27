extends Node2D

@export var speed_modifier : float = 1.0

@export var texture : Texture2D
@export var texture_scale : Vector2
@export var x_move_rate : float
@export var y_move_rate : float
@export var spawn_interval_time : float
@export var max_amt : int

@export var images : Array[Sprite2D]

var spawn_tick : float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#debug
	spawn_interval_time /= speed_modifier
	x_move_rate *= speed_modifier
	y_move_rate *= speed_modifier
	
	if !images:
		images = []
	spawn_tick = spawn_interval_time


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	spawn_tick -= delta
	if spawn_tick <= 0.0:
		spawn_tick = spawn_interval_time
		var img = Sprite2D.new()
		img.texture = texture
		img.scale = texture_scale
		self.add_child(img)
		img.global_position = self.global_position
		images.append(img)
		if images.size() > max_amt:
			images[0].queue_free()
			images.remove_at(0)
	
	for i in images.size():
		images[i].position += Vector2(x_move_rate, y_move_rate) * delta
