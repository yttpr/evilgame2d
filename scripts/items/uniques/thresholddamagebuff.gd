class_name ThresholdDamageBuffItem

extends BasicItem


func _pass(parameter : String, input : Variant, args : Variant, caller : Node2D) -> Variant:
	
	if parameter == "GetDmgAmt" or parameter == "SetDmgAmt":
		if input > 2.0:
			input += 2.0
			handler._display_passive(slot_index, 0.5)
	
	return super._pass(parameter, input, args, caller)
