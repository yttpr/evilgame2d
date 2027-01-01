class_name PreventDeathItem

extends BasicItem


func _pass(parameter : String, input : Variant, args : Variant, caller : Node2D) -> Variant:
	
	if parameter == "ModifyHit" and input > 1.0:
		input -= 1.0
		Manager._play_oneshot(Manager.Player.global_position, ResourceLoader.load("res://audio/noise/ui/ui_block.wav"), 6.0)
		_make_shield()
		handler._display_passive(slot_index, 0.5)
	
	if parameter == "OnHit" and handler.Player.HP <= 0:
		handler._display_passive(slot_index, 0.5)
		_destroy_item()
		Manager.current_hp += 1
		Manager.Player.HP = Manager.current_hp
		Manager.Player.ui.Health._set_current_health(Manager.current_hp)
		Manager._play_oneshot(Manager.Player.global_position, ResourceLoader.load("res://audio/noise/ui/ui_heal.mp3"), 20.0)
		Manager._make_heal_popup(1, Manager.Player.global_position, Manager.Player.healthtype == "Sin")
		handler.Player.global_i_frame += 0.5
	
	return super._pass(parameter, input, args, caller)


func _make_shield() -> void:
	var icon : DamageIcon = preload("res://assets/ui/shield_icon.tscn").instantiate()
	Manager._get_world().add_child(icon)
	icon.global_position = Manager.Player.global_position
	icon._begin()
	icon._set_color(Manager.Player.healthtype == "Sin")
	icon._animate()
