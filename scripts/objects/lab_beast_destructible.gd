class_name LabBeast_Destructible

extends BaseDestructible

@export var exit_state : String
@export var enter_state : String

@export var has_enter_condition : bool

@export var x_move_offset : float = -400

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()
	skip_gibs = true
	if has_enter_condition:
		if !Manager._check_run_bool(enter_state):
			_clean()
			return
	if Manager._check_run_bool(exit_state):
		_clean()
		return


func _destroy() -> void:
	HP = 600

func _hit_sound(amt : int) -> void:
	super._hit_sound(amt)
	_disappear()

func _disappear() -> void:
	if Manager._check_run_bool(exit_state):
		return
	Manager._set_run_bool(exit_state, true)
	var tween = get_tree().create_tween()
	tween.tween_property(image, "modulate", Color(0, 0, 0, 1), 3.0)
	tween.parallel().tween_property(self, "global_position", self.global_position + Vector2(x_move_offset / 2.0, 0.0), 3)
	tween.tween_callback(_disable_collision)
	tween.tween_property(image, "modulate", Color(0, 0, 0, 0), 3.0)
	tween.parallel().tween_property(self, "global_position", self.global_position + Vector2(x_move_offset, 0.0), 3)
	tween.tween_callback(_clean)

func _disable_collision() -> void:
	destroyed = true
	enable_collision(false)

func _clean() -> void:
	destroyed = true
	enable_collision(false)
	super._clean()
