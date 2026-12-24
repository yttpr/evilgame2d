class_name NoRespawnDestructible

extends BaseDestructible

@export var killed_id : String



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if killed_id.contains("@"):
		killed_id += self.name + "_ConstellationJarTempName"
	if killed_id == "":
		killed_id = Manager.current_scene + self.name + "_ConstellationJarTempName";
		#print(killed_id)
	super._ready()
	if Manager._check_run_bool(killed_id):
		skip_gibs = true
		_destroy()

@export var cull_node : Node2D

func _clean() -> void:
	super._clean()
	if cull_node:
		cull_node.queue_free()
	Manager._set_run_bool(killed_id, true)
