class_name RefillItem

extends BasicItem

var save_id : String

func _initialize() -> void:
	super._initialize()
	save_id = "NosferatuGlass_"

func _pass(parameter : String, input : Variant, args : Variant, caller : Node2D) -> Variant:
	
	if parameter == "OnHit":
		if _get_boost_val() > 0.0:
			handler._break_item()
		_set_boost_val(0.0)
		handler._display_passive(slot_index, 0.5)
	if parameter == "EnemyDie":
		print("KILL")
		_set_boost_val(_get_boost_val() + 5)
		handler._display_passive(slot_index, 0.5)
	
	if parameter == "ReloadTime" or parameter == "FireRateDelay":
		if _get_boost_val() > 0.0:
			input *= (100 - _get_boost_val()) / 100.0
			handler._display_passive(slot_index, 0.50)
	elif parameter == "GetReloadTime":
		if _get_boost_val() > 0.0:
			input *= (100 - _get_boost_val()) / 100.0
	
	return super._pass(parameter, input, args, caller)

func _set_boost_val(amt : int) -> void:
	if amt > 80:
		amt = 80
	Manager._set_run_arg(save_id + str(special_data), amt)
func _get_boost_val() -> int:
	return Manager._get_run_arg(save_id + str(special_data), 0)

func _get_identify() -> Array[String]:
	var ret : Array[String] = []
	var orig = super._get_identify()
	ret.resize(orig.size())
	
	for i in orig.size():
		ret[i] = "" + orig[i]
	
	ret[2] += "Current boost: " + str(_get_boost_val()) + "%"
	
	return ret
