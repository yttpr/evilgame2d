class_name BloodBulletsItem

extends BasicItem

var audio : BasicAudio

func _pass(parameter : String, input : Variant, args : Variant, caller : Node2D) -> Variant:
	if parameter == "EnemyDie":
		if handler.Player.weapon_handler.current_clip < handler.Player.weapon_handler.max_clip:
			handler.Player.weapon_handler.current_clip += 1
			handler.Player.ui.Ammo._set_loaded_amt(handler.Player.weapon_handler.current_clip)
			if audio:
				audio.stop()
				audio.queue_free()
			audio = Manager._play_oneshot(handler.Player.global_position, ResourceLoader.load("res://audio/noise/ui/ui_jingle.wav"), 10.0, randf_range(0.8, 1.0))
		handler._display_passive(slot_index, 0.5)
	return super._pass(parameter, input, args, caller)
