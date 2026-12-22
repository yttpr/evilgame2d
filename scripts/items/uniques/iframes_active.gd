class_name AddIFramesActive

extends BasicItem

var triggered : bool = false

func _perform_active() -> void:
	handler.Player.global_i_frame += 5.0
	handler.Player._play_i_frame_noise()
	triggered = true

func _process(delta: float) -> void:
	super._process(delta)
	if handler.Player.global_i_frame > 0.0 and triggered:
		handler._display_active(true)
	else:
		handler._display_active(false)
		triggered = false
