class_name HighestDamageBuffItem

extends BasicItem

var highest_dmg_amt : int = 0.0


func _pass(parameter : String, input : Variant, args : Variant, caller : Node2D) -> Variant:
	
	if parameter == "UpdatedHeldWeapon":
		highest_dmg_amt = 0.0
		for i in handler.Player.weapon_handler.weapons.size():
			var num = handler.Player.weapon_handler.weapons[i].damage_amt
			if num > highest_dmg_amt:
				highest_dmg_amt = num
	
	if parameter == "GetDmgAmt" or parameter == "SetDmgAmt":
		if args is WeaponData and args.damage_amt >= highest_dmg_amt:
			input += 2.0
		elif input >= highest_dmg_amt:
			input += 2.0
	
	return super._pass(parameter, input, args, caller)

func _process(delta: float) -> void:
	super._process(delta)
	
	var t = 0.0
	if handler.Player.weapon_handler.weapons[handler.Player.weapon_handler.gun_index].damage_amt >= highest_dmg_amt:
		t = 0.5
	handler._display_passive(slot_index, t, false)
