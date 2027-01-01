class_name HealPointsItem

extends BasicItem

func _process_cost() -> void:
	super._process_cost()
	if !do_destroy:
		return
	if data.cost_amt == -1.0:
		handler._set_item(slot_index, _load_item("letter_d"))
	elif data.cost_amt == -2.0:
		handler._set_item(slot_index, _load_item("letter_c"))
	elif data.cost_amt == -3.0:
		handler._set_item(slot_index, _load_item("letter_b"))
	elif data.cost_amt == -4.0:
		handler._set_item(slot_index, _load_item("letter_a"))

func _load_item(name : String) -> ItemData:
	return ResourceLoader.load("res://assets/items/" + name + ".tres")

func _perform_active() -> void:
	Manager.current_hp += 1
	Manager.Player.HP = Manager.current_hp
	Manager.Player.ui.Health._set_current_health(Manager.current_hp)
	Manager._play_oneshot(Manager.Player.global_position, ResourceLoader.load("res://audio/noise/ui/ui_heal.mp3"), 10.0)
	Manager._make_heal_popup(1, Manager.Player.global_position, Manager.Player.healthtype == "Sin")
