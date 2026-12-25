class_name MaxHealPotItem

extends BasicItem


func _perform_active() -> void:
	Manager._set_run_arg("PlayerPermenantStat_MaxHP", Manager._get_run_arg("PlayerPermenantStat_MaxHP", 0) + 1)
	Manager.current_hp += 3
	handler.Player.HP = Manager.current_hp
	handler.Player._update_healthtype()
	Manager._play_oneshot(handler.Player.global_position, ResourceLoader.load("res://audio/noise/ui/ui_heal.mp3"), 10.0)
	Manager._make_heal_popup(3, handler.Player.global_position, handler.Player.healthtype == "Sin")
