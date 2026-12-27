class_name SaveChanceDoor_Interactible

extends DoorInteractible

@export var normal_path : String
@export var normal_exit : int

@export var special_path : String
@export var special_exit : int

@export var save_id : String
@export var toggle_state_on_use : bool = false

@export var others : Array[SaveChanceDoor_Interactible]

func _run() -> void:
	room = normal_path
	spawn_pos = normal_exit
	
	if !Manager.run_data.has(save_id):
		Manager._set_run_arg(save_id, randf_range(0.0, 1.0) < 0.5)
	
	if Manager._get_run_arg(save_id, false):
		#print("true")
		room = special_path
		spawn_pos = special_exit
	else:
		#print("false")
		pass
	
	super._run()
	
	if toggle_state_on_use:
		Manager._set_run_arg(save_id, !Manager._get_run_arg(save_id, false))
		
		if others:
			for door in others:
				door._try_swap()


func _try_swap() -> void:
	if !Manager.run_data.has(save_id):
		return
	if toggle_state_on_use:
		Manager._set_run_arg(save_id, !Manager._get_run_arg(save_id, false))
