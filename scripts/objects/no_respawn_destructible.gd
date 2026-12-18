class_name NoRespawnDestructible

extends BaseDestructible

@export var killed_id : String



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if killed_id == "":
		killed_id = str(randi_range(0, 9999)) + "_random_id_destructible_" + str(randi_range(0, 9999))
	super._ready()
	if Manager._check_run_bool(killed_id):
		skip_gibs = true
		_destroy()

func _clean() -> void:
	super._clean()
	Manager._set_run_bool(killed_id, true)
