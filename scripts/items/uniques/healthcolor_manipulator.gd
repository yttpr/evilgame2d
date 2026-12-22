class_name HealthColorManipulator_Item

extends BasicItem

func _is_activated() -> bool:
	return Manager._check_run_bool("PlayerHealthColorSwappedItem")
func _set_activated(value : bool) -> void:
	return Manager._set_run_bool("PlayerHealthColorSwappedItem", value)

func _pass(parameter : String, input : Variant, args : Variant, caller : Node2D) -> Variant:
	
	if parameter == "GetDmgType" or parameter == "SetDmgType" or parameter == "SetWeaponType":
		input = handler.Player.healthtype
	
	if parameter == "SetHealthType" and _is_activated():
		if input == "Sin":
			input = "Cos"
		elif input == "Cos":
			input = "Sin"
	
	return super._pass(parameter, input, args, caller)

func _perform_active() -> void:
	_set_activated(!_is_activated())
	handler.Player._update_healthtype()
	Manager._play_oneshot(handler.Player.global_position, ResourceLoader.load("res://audio/noise/ui/ui_switch.wav"), 20, 1.0)
	handler.Player.ui.Weapons._set_weapons_data(handler.Player.weapon_handler.weapons)
	handler.Player.ui.Ammo._set_damage_type(handler.Player.weapon_handler.damage_type)
	handler.Player.weapon_handler._update_color()
