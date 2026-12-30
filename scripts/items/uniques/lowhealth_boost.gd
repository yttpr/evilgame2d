class_name LowHealthBoost_Item

extends BasicItem

func _pass(parameter : String, input : Variant, args : Variant, caller : Node2D) -> Variant:
	
	if parameter == "ReloadTime" or parameter == "GetReloadTime":
		var max = handler.Player.ui.Health.max_hp
		var missing = max - handler.Player.HP
		if missing > 0:
			input *= pow(0.92, missing)
			if parameter == "ReloadTime":
				handler._display_passive(slot_index, 0.50)
	
	return super._pass(parameter, input, args, caller)
