class_name RandomCritsItem

extends BasicItem

var crit_triggered : bool = false

func _pass(parameter : String, input : Variant, args : Variant, caller : Node2D) -> Variant:
	
	if parameter == "BeforeShoot" or parameter == "ResetMelee":
		crit_triggered = randf_range(0.0, 1.0) < 0.30
		if crit_triggered and parameter == "BeforeShoot":
			handler._display_passive(slot_index, 0.5)
	if parameter == "MeleeHitMade":
		if args.source.contains("crit"):
			handler._display_passive(slot_index, 0.5)
			if !args.source.contains("alreadyplayedcritsound"):
				Manager._play_oneshot(handler.Player.global_position, ResourceLoader.load("res://audio/noise/ui/ui_crit.ogg"), 12.0, 0.8)
			args.source += "_alreadyplayedcritsound"
	
	if crit_triggered:
		if parameter == "GetDmgAmt" or parameter == "SetDmgAmt":
			input *= 2
		elif parameter == "GetSourceMod":
			if !input.contains("crit"):
				Manager._play_oneshot(handler.Player.global_position, ResourceLoader.load("res://audio/noise/ui/ui_crit.ogg"), 12.0, 0.8)
			input += "_crit_"
		elif parameter == "SetSourceMod":
			input += "_crit_"
	
	return super._pass(parameter, input, args, caller)
