class_name MaxClipConditionItem

extends BasicItem

func _pass(parameter : String, input : Variant, args : Variant, caller : Node2D) -> Variant:
	
	if parameter == "MaxClip" and args is WeaponData:
		if args.damage_amt <= 1:
			input *= 1.25
	
	return super._pass(parameter, input, args, caller)
