class_name RecyclerItem

extends BasicItem

var tick : int = 0

func _pass(parameter : String, input : Variant, args : Variant, caller : Node2D) -> Variant:
	
	if parameter == "AfterShoot":
		tick += 1
		if tick >= 3:
			tick = 0
			var num = 0
			for i in Manager.Player.weapon_handler.reload_lefts.size():
				if i == Manager.current_gun_index:
					continue
				var clip = ceili(Manager.Player.items._check_items("MaxClip", Manager.Player.weapon_handler.weapons[i].clip_size, Manager.Player.weapon_handler.weapons[i], handler.Player.weapon_handler))
				if Manager.Player.weapon_handler.remaining_clips[i] < clip:
					Manager.Player.weapon_handler.remaining_clips[i] += 1
					num += 1
					if Manager.Player.weapon_handler.remaining_clips[i] >= clip:
						Manager.Player.weapon_handler.reload_lefts[i] = 0.0
			if num > 0:
				handler._display_passive(slot_index, 0.5)
	
	return super._pass(parameter, input, args, caller)
