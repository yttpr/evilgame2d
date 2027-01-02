class_name ManualCritItem

extends BasicItem

var crit_queued : bool = false
var crit_triggered : bool = false
var crit_queued_off : bool = false

var crit_multi : float = 1.0

func _pass(parameter : String, input : Variant, args : Variant, caller : Node2D) -> Variant:
	
	if parameter == "BeforeShoot" or parameter == "ResetMelee":
		crit_triggered = crit_queued
		if parameter == "BeforeShoot":
			crit_queued = false
		elif parameter == "ResetMelee" and crit_queued_off:
			crit_queued_off = false
			crit_queued = false
		if !crit_triggered:
			crit_multi = 1.0
	if parameter == "MeleeHitMade":
		if args.source.contains("crit"):
			if !args.source.contains("alreadyplayedcritsound"):
				Manager._play_oneshot(handler.Player.global_position, ResourceLoader.load("res://audio/noise/ui/ui_crit.ogg"), 12.0, 0.8)
			args.source += "_alreadyplayedcritsound"
			crit_queued_off = true
	
	if crit_triggered:
		if parameter == "GetDmgAmt" or parameter == "SetDmgAmt":
			input *= crit_multi
		elif parameter == "GetSourceMod":
			if !input.contains("crit"):
				Manager._play_oneshot(handler.Player.global_position, ResourceLoader.load("res://audio/noise/ui/ui_crit.ogg"), 12.0, 0.8)
			input += "_crit_"
		elif parameter == "SetSourceMod":
			input += "_crit_"
	
	return super._pass(parameter, input, args, caller)

func _perform_active() -> void:
	crit_queued = true
	crit_multi *= 2.0
	Manager._play_oneshot(handler.Player.global_position, ResourceLoader.load("res://audio/noise/ui/ui_switch.wav"), 20, 1.0)
	handler.Player.weapon_handler._reset_melee()

var audio : BasicAudio
func _process(delta: float) -> void:
	super._process(delta)
	
	if crit_queued:
		if !Manager.is_paused and (!audio or !audio.playing):
			audio = Manager._play_oneshot(handler.Player.global_position, ResourceLoader.load("res://audio/noise/weapon/long_charge.wav"), 6, 1.7)
			audio.reparent(handler.Player)
			audio.global_position = handler.Player.global_position
		handler._display_active(true)
	else:
		if audio:
			audio.stop()
			audio.queue_free()
		handler._display_active(false)
