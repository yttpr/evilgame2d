class_name DamageBuilderItem

extends BasicItem

var crit_queued : bool = false
var crit_triggered : bool = false
var crit_queued_off : bool = false

var crit_addition : int = 0.0
var add_cooldown : float = 0.0

var hits : Array[Node2D]

func _ready() -> void:
	super._ready()
	hits = []

func _pass(parameter : String, input : Variant, args : Variant, caller : Node2D) -> Variant:
	
	if parameter == "TargetDamaged":
		if (add_cooldown <= 0.0 or !caller in hits) and !args.source.contains("DamageBuilder"):
			_set_boost_val(_get_boost_val() + 1)
			hits.append(caller)
			add_cooldown = 0.1
	
	if parameter == "BeforeShoot" or parameter == "ResetMelee":
		crit_triggered = crit_queued
		if parameter == "BeforeShoot":
			crit_queued = false
		elif parameter == "ResetMelee" and crit_queued_off:
			crit_queued_off = false
			crit_queued = false
		if !crit_triggered:
			crit_addition = 0.0
	if parameter == "MeleeHitMade":
		if args.source.contains("crit"):
			if !args.source.contains("alreadyplayedcritsound"):
				Manager._play_oneshot(handler.Player.global_position, ResourceLoader.load("res://audio/noise/ui/ui_crit.ogg"), 12.0, 0.8)
			args.source += "_alreadyplayedcritsound"
			crit_queued_off = true
	
	if crit_triggered:
		if parameter == "GetDmgAmt" or parameter == "SetDmgAmt":
			input += crit_addition
		elif parameter == "GetSourceMod":
			if !input.contains("crit"):
				Manager._play_oneshot(handler.Player.global_position, ResourceLoader.load("res://audio/noise/ui/ui_crit.ogg"), 12.0, 0.8)
			input += "_crit_DamageBuilder_"
		elif parameter == "SetSourceMod":
			input += "_crit_DamageBuilder_"
	
	return super._pass(parameter, input, args, caller)

func _try_perform_active() -> void:
	if boost_temp <= 0:
		handler._trigger_label("No stored damage!")
		_fail_activation()
		return
	super._try_perform_active()

func _perform_active() -> void:
	crit_queued = true
	crit_addition = _get_boost_val()
	_set_boost_val(0)
	Manager._play_oneshot(handler.Player.global_position, ResourceLoader.load("res://audio/noise/ui/ui_switch.wav"), 20, 1.0)
	handler.Player.weapon_handler._reset_melee()

var audio : BasicAudio
func _process(delta: float) -> void:
	super._process(delta)
	
	if add_cooldown > 0.0:
		add_cooldown -= delta
		if add_cooldown <= 0.0:
			hits = []
	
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

var save_id : String

func _initialize() -> void:
	super._initialize()
	save_id = "DamageBuilder_"

func _set_boost_val(amt : int) -> void:
	if amt > 7:
		amt = 7
	boost_temp = amt
	Manager._set_run_arg(save_id + str(special_data), amt)
func _get_boost_val() -> int:
	boost_temp = Manager._get_run_arg(save_id + str(special_data), 0)
	return boost_temp

var boost_temp : int

func _get_identify() -> Array[String]:
	var ret : Array[String] = []
	var orig = super._get_identify()
	ret.resize(orig.size())
	
	for i in orig.size():
		ret[i] = "" + orig[i]
	
	var num = 0
	if crit_queued:
		num = crit_addition
	
	ret[2] += "Stored damage: " + str(max(_get_boost_val(), num))
	
	return ret
