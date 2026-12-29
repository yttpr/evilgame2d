class_name NapItem

extends BasicItem

func _ready() -> void:
	super._ready()
	cooldown_tick = data.cost_amt

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	super._process(delta)
	if handler.Player.velocity.length() > 0.0:
		cooldown_tick = data.cost_amt
	
	if cooldown_tick <= 0.0:
		cooldown_tick = data.cost_amt
		handler._display_passive(slot_index, 0.5)
		handler.Player.weapon_handler.reload_tick = 0.0
		handler.Player.weapon_handler._set_reload(false)
		handler.Player.weapon_handler._reset_arrays()
