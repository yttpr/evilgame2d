class_name MaxClipConditionItem

extends BasicItem

func _pass(parameter : String, input : Variant, args : Variant, caller : Node2D) -> Variant:
	
	if parameter == "MaxClip" and args is WeaponData:
		if args.damage_amt <= 1:
			input *= 1.5
	
	return super._pass(parameter, input, args, caller)


func _process(delta: float) -> void:
	super._process(delta)
	if handler.Player.weapon_handler.weapons[handler.Player.weapon_handler.gun_index].damage_amt <= 1:
		handler._display_passive(slot_index, 0.5, false)
	else:
		handler._display_passive(slot_index, 0.0, false)
