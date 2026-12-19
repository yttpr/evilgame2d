extends CanvasModulate

@export var color1 : Color
@export var color2 : Color

@export var transition_time : float
@export var wait_time : float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await get_tree().create_timer(randf_range(0, wait_time)).timeout
	_to_two()

func _to_two() -> void:
	await get_tree().create_timer(wait_time).timeout
	var tween = get_tree().create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_SINE)
	tween.tween_property(self, "color", color2, transition_time)
	tween.tween_callback(_to_one)

func _to_one() -> void:
	await get_tree().create_timer(wait_time).timeout
	var tween = get_tree().create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_SINE)
	tween.tween_property(self, "color", color1, transition_time)
	tween.tween_callback(_to_two)
