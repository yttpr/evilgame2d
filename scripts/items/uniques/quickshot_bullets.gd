class_name QuickshotsItem

extends BasicItem

var attacks : Array[float]
var audio : BasicAudio
func _ready() -> void:
	super._ready()
	attacks = []
	cooloff_rate = 0.035
	_slow_down_tick = 1.0

func _pass(parameter : String, input : Variant, args : Variant, caller : Node2D) -> Variant:
	
	if parameter == "TargetDamaged":
		attacks.append(0.8)
		if attacks.size() >= 3:
			if handler.Player.weapon_handler.current_clip < handler.Player.weapon_handler.max_clip:
				handler.Player.weapon_handler.current_clip += 1
				handler.Player.ui.Ammo._set_loaded_amt(handler.Player.weapon_handler.current_clip)
				if audio:
					audio.stop()
					audio.queue_free()
				audio = Manager._play_oneshot(handler.Player.global_position, ResourceLoader.load("res://audio/noise/ui/ui_jingle.wav"), 10.0, randf_range(0.8, 1.0))
			handler._display_passive(slot_index, 0.5)
	
	if parameter == "ReloadTime":
		handler.Player.weapon_handler.current_clip = 0
		handler.Player.ui.Ammo._set_loaded_amt(0)
		handler._display_passive(slot_index, 0.5)
	
	return super._pass(parameter, input, args, caller)

var _slow_down_tick : float
var cooloff_rate : float
func _process(delta: float) -> void:
	super._process(delta)
	
	
	var amt = attacks.size()
	var num = attacks.size() - 1
	
	for i in amt:
		if num >= attacks.size() or num < 0:
			num -= 1
			continue
		attacks[num] -= delta
		if attacks[num] <= 0.0:
			attacks.remove_at(i)
		num -= 1
