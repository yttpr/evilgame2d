class_name AutoReloaderItem

extends BasicItem


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	super._process(delta)
	var working = 0.0
	var amt = float(Manager.Player.weapon_handler.reload_lefts.size())
	var mod = delta / (1.5 + sqrt(amt - 1) * 0.5)
	for i in amt:
		if i == Manager.current_gun_index:
			continue
		if Manager.Player.weapon_handler.remaining_clips[i] < ceili(Manager.Player.items._check_items("MaxClip", Manager.Player.weapon_handler.weapons[i].clip_size, Manager.Player.weapon_handler.weapons[i], handler.Player.weapon_handler)):
			if Manager.Player.weapon_handler.reload_lefts[i] <= 0.0:
				Manager.Player.weapon_handler.reload_lefts[i] = handler.Player.items._check_items("ReloadTime", handler.Player.weapon_handler.weapons[i].reload_time, i, handler.Player.weapon_handler)
		if Manager.Player.weapon_handler.reload_lefts[i] > 0:
			Manager.Player.weapon_handler.reload_lefts[i] -= mod
			working = 0.5
			if Manager.Player.weapon_handler.reload_lefts[i] <= 0:
				Manager.Player.weapon_handler.remaining_clips[i] = ceili(Manager.Player.items._check_items("MaxClip", Manager.Player.weapon_handler.weapons[i].clip_size, Manager.Player.weapon_handler.weapons[i], handler.Player.weapon_handler))
	handler._display_passive(slot_index, working, false)
