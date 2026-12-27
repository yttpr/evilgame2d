extends Node2D

@export var marker : Sprite2D
@export var max : float
@export var time : float

@export var run_first_offset : bool
var first : bool

var activated : bool = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if run_first_offset:
		first = true
	if get_tree():
		activated = true
		_go_up()

func _process(delta: float) -> void:
	if activated:
		return
	if get_tree():
		activated = true
		_go_up()

func _go_up() -> void:
	var tick = time
	if first: 
		tick = randf_range(0, time)
	var tween = get_tree().create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_SINE)
	tween.tween_property(marker, "position", Vector2(0, max), tick)
	tween.tween_callback(_go_down)

func _go_down() -> void:
	var tick = time
	if first: 
		tick = randf_range(0, time)
		first = false
	var tween = get_tree().create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_SINE)
	tween.tween_property(marker, "position", Vector2.ZERO, time)
	tween.tween_callback(_go_up)
