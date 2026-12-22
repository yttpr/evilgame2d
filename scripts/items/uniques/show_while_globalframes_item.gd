class_name ShowWhileGlobalIFramesItem

extends BasicItem

var triggered = false

func _pass(parameter : String, input : Variant, args : Variant, caller : Node2D) -> Variant:
	if parameter in trigger_displays:
		triggered = true
	return super._pass(parameter, input, args, caller)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	super._process(delta)
	var working = 0.0
	if handler.Player.global_i_frame > 0.0 and triggered:
		working = 0.5
	else:
		triggered = false
	handler._display_passive(slot_index, working, false)
