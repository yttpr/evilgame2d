class_name FasterReloaderItem

extends BasicItem


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	super._process(delta)
	
	var rate = delta * 0.7
	
	var working = 0.0
	if Manager.Player.weapon_handler.is_reloading:
		Manager.Player.weapon_handler.reload_tick -= rate
		Manager.Player.weapon_handler.reload_icon.rotate(rate * 6)
		Manager.Player.ui.Weapons.reload.rotate(6 * rate)
		working = 0.5
	
	handler._display_passive(slot_index, working, false)
