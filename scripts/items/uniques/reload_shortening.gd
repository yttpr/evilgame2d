class_name ReloadShortenerItem

extends BasicItem


func _pass(parameter : String, input : Variant, args : Variant, caller : Node2D) -> Variant:
	
	if parameter == "ReloadTime" or parameter == "GetReloadTime":
		var max = ceili(handler.Player.items._check_items("MaxClip", handler.Player.weapon_handler.weapons[int(args)].clip_size, handler.Player.weapon_handler.weapons[int(args)], handler.Player.weapon_handler))
		var current = handler.Player.weapon_handler.remaining_clips[int(args)]
		if current > 0.0:
			input -= input * (float(current) / float(max))
		if parameter == "ReloadTime":
			handler._display_passive(slot_index, 0.75)
	
	return super._pass(parameter, input, args, caller)
