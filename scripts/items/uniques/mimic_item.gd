class_name MimicItem

extends BasicItem

var kin : BasicItem

func _initialize() -> void:
	super._initialize()
	_set_mimic_target()

func _get_left_index() -> int:
	if slot_index == 0:
		return handler.max_passives - 1
	return slot_index - 1

func _set_mimic_target() -> void:
	if !handler.passives[_get_left_index()] or (kin and kin.data != handler.passives[_get_left_index()].data):
		if kin: 
			kin._on_destroy()
			kin.queue_free()
			if kin.data.reset_player:
				kin = null
				handler._reset_player()
		kin = null
	
	if handler.passives[_get_left_index()] and handler.passives[_get_left_index()].data != data:
		var script = handler.passives[_get_left_index()].data
		#print(script.id)
		var obj
		if script.logic:
			obj = (script.logic as GDScript).new()
		else:
			obj = BasicItem.new()
		kin = obj
		handler.Player.call_deferred("add_child", kin)
		kin.handler = self.handler
		kin.data = script
		kin.slot_index = self.slot_index
		kin.addition_mod = script.addition_mod
		kin.multi_mod = script.multi_mod
		kin.floori_mod = script.floori_mod
		kin.trigger_displays = script.trigger_displays
		kin.inert = script.inert
		kin.do_destroy = !script.transform_destroys
		kin._initialize()
	
	if kin:
		inert = kin.inert
	else:
		inert = data.inert
	call_deferred("_update_special_data")

func _update_special_data() -> void:
	if kin:
		kin.special_data = special_data
func _get_slight_faster() -> bool:
	if kin and kin.data.transform_destroys:
		return false
	return super._get_slight_faster()
func _get_slight_slower() -> bool:
	if kin and kin.data.transform_destroys:
		return true
	return super._get_slight_slower()


func _pass(parameter : String, input : Variant, args : Variant, caller : Node2D) -> Variant:
	if parameter == "ItemsUpdated" and input == _get_left_index():
		_set_mimic_target()
	
	if kin:
		return kin._pass(parameter, input, args, caller)
	return input

func _try_perform_active() -> void:
	if kin:
		kin._try_perform_active()
	else:
		super._try_perform_active()

func _on_destroy() -> void:
	if kin:
		kin._on_destroy()
	super._on_destroy()



func _physics_process(delta: float) -> void:
	if kin:
		self.cooldown_tick = kin.cooldown_tick
	else:
		self.cooldown_tick = 0.0

func _get_pass_speed() -> int:
	if kin:
		return kin._get_pass_speed()
	return super._get_pass_speed()

func _get_identify() -> Array[String]:
	if !kin:
		return super._get_identify()
	var ret : Array[String] = []
	var orig = kin._get_identify()
	ret.resize(orig.size())
	
	for i in orig.size():
		ret[i] = "" + orig[i]
	
	ret[0] = data.identify[0]
	if ret[1].length() <= 0 or ret[1][0] == '"':
		ret[1] = data.identify[1]
	return ret


func _get_cost_type() -> String:
	if kin:
		return kin._get_cost_type()
	return super._get_cost_type()

func _get_cost_amt() -> float:
	if kin:
		return kin._get_cost_amt()
	return super._get_cost_amt()
