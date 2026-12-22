class_name SprintActiveItem

extends BasicItem

var sprint_effects : PackedScene

var spd_addition : float = 0
var direction : Vector2 = Vector2.ZERO

func _ready() -> void:
	super._ready()
	sprint_effects = preload("res://assets/ui/Sprint_Effects.tscn")

func _pass(parameter : String, input : Variant, args : Variant, caller : Node2D) -> Variant:
	
	if parameter == "AdditionalVelocity":
		input += spd_addition * direction
	
	return super._pass(parameter, input, args, caller)

func _try_perform_active() -> void:
	if handler.Player.input_direction.length() <= 0.0 or handler.Player.velocity.length() <= 0.0:
		handler._trigger_label("Must be moving in a direction!")
		_fail_activation()
		return
	super._try_perform_active()

func _perform_active() -> void:
	if handler.Player.velocity.length() > 0.0:
		var effect = sprint_effects.instantiate()
		Manager._get_world().add_child(effect)
		effect.global_position = handler.Player.global_position
	Manager._play_oneshot(handler.Player.global_position, ResourceLoader.load("res://audio/noise/ui/dash_sound.wav"), 24.0, 1.0).reparent(handler.Player)
	direction = handler.Player.input_direction.normalized()
	spd_addition += 2500
	#handler.Player._play_i_frame_noise()
	handler.Player.global_i_frame += 0.5

var basic_dir : Vector2
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	super._process(delta)
	
	if handler.Player.velocity.length() <= 0.0:
		spd_addition = 0.0
		return
	
	spd_addition -= spd_addition * 10 * delta
	if spd_addition <= 10:
		spd_addition = 0.0
