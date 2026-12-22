class_name BreakOnDamageItem

extends BasicItem

func _pass(parameter : String, input : Variant, args : Variant, caller : Node2D) -> Variant:
	if parameter == "OnHit":
		self._destroy_item()
		handler._display_passive(slot_index, 0.5)
	return super._pass(parameter, input, args, caller)
