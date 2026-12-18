class_name FasterReloaderItem

extends BasicItem


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	super._process(delta)
	
	if Manager.Player.weapon_handler.is_reloading:
		Manager.Player.weapon_handler.reload_tick -= delta
		Manager.Player.weapon_handler.reload_icon.rotate(delta * 6)
		Manager.Player.ui.Weapons.reload.rotate(6 * delta)
