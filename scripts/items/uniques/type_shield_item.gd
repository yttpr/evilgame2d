class_name TypeShieldItem

extends BasicItem

var type : String
var other : String

func _ready() -> void:
	super._ready()
	if data.cost_amt == -1.0:
		type = "Sin"
		other = "violet_envelope"
	elif data.cost_amt == -2.0:
		type = "Cos"
		other = "red_envelope"

func _pass(parameter : String, input : Variant, args : Variant, caller : Node2D) -> Variant:
	if parameter == "CanHit" and input and (args.type == type or iframes > 0.0):
		Manager._play_oneshot(Manager.Player.global_position, ResourceLoader.load("res://audio/noise/ui/ui_block.wav"), 6.0)
		for i in args.amt:
			_make_shield(args.type)
		handler._display_passive(slot_index, 0.5)
		if args.type == type:
			_process_cost()
			if do_destroy:
				handler._set_item(slot_index, _load_item(other))
			handler.passives[slot_index].iframes += 0.05
		return false
	
	return super._pass(parameter, input, args, caller)

var iframes : float = 0.0
func _process(delta: float) -> void:
	super._process(delta)
	if iframes > 0.0:
		iframes -= delta
func _make_shield(axis : String) -> void:
	var icon : DamageIcon = preload("res://assets/ui/shield_icon.tscn").instantiate()
	Manager._get_world().add_child(icon)
	icon.global_position = Manager.Player.global_position
	icon._begin()
	icon._set_color(axis == "Sin")
	icon._animate()

func _load_item(name : String) -> ItemData:
	return ResourceLoader.load("res://assets/items/" + name + ".tres")
