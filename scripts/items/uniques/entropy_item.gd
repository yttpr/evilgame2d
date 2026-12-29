class_name EntropyItem

extends BasicItem

var rate : float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	cooldown_tick = data.cost_amt
	rate = 1.0

func _pass(parameter : String, input : Variant, args : Variant, caller : Node2D) -> Variant:
	
	if parameter == "ShootFail" and !input:
		if randf_range(0.0, 1.0) < 0.18:
			handler._display_passive(slot_index, 0.3)
			Manager._play_oneshot(handler.Player.global_position, ResourceLoader.load("res://audio/noise/ui/Weapon_Jam.wav"), 15, 1.0)
			return true
	
	return super._pass(parameter, input, args, caller)

var audio : BasicAudio
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	super._process(delta)
	if handler.Player.velocity.length() > 0.0:
		rate = min(rate + delta * 0.5, 8.0)
	else:
		rate = max(rate - delta * 2, 1.0)

func _physics_process(delta: float) -> void:
	if handler.Player.is_dead:
		return
	cooldown_tick -= delta * rate
	
	if cooldown_tick <= 0.0:
		cooldown_tick = data.cost_amt
		
		if audio:
			audio.stop()
			audio.queue_free()
		audio = Manager._play_oneshot(handler.Player.global_position, ResourceLoader.load("res://audio/noise/ui/clock_tick.wav"), 15.0, randf_range(0.7, 1.3))
		
		if randf_range(0.0, 1.0) < 0.5:
			if handler.Player.weapon_handler.current_clip < handler.Player.weapon_handler.max_clip:
				handler.Player.weapon_handler.current_clip += 1
				handler.Player.ui.Ammo._set_loaded_amt(handler.Player.weapon_handler.current_clip)
		else:
			if handler.Player.weapon_handler.current_clip > 0:
				handler.Player.weapon_handler.current_clip -= 1
				handler.Player.ui.Ammo._set_loaded_amt(handler.Player.weapon_handler.current_clip)
		
		handler._display_passive(slot_index, 0.3)
