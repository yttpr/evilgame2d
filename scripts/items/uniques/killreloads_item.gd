class_name KillReloadsItem

extends BasicItem

func _pass(parameter : String, input : Variant, args : Variant, caller : Node2D) -> Variant:
	if parameter == "EnemyDie":
		var amt = 0
		if handler.Player.weapon_handler.is_reloading:
			handler.Player.weapon_handler.reload_tick = max(0.0, handler.Player.weapon_handler.reload_tick - 3.0)
			amt += 1
		for i in handler.Player.weapon_handler.reload_lefts.size():
			if handler.Player.weapon_handler.reload_lefts[i] > 0.0:
				amt += 1
				handler.Player.weapon_handler.reload_lefts[i] = max(0.0, handler.Player.weapon_handler.reload_lefts[i] - 3.0)
				if Manager.Player.weapon_handler.reload_lefts[i] <= 0:
					Manager.Player.weapon_handler.remaining_clips[i] = ceili(Manager.Player.items._check_items("MaxClip", Manager.Player.weapon_handler.weapons[i].clip_size, Manager.Player.weapon_handler.weapons[i], handler.Player.weapon_handler))
		if amt > 0:
			handler._display_passive(slot_index, 0.5)
	return super._pass(parameter, input, args, caller)
