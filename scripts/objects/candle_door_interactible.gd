class_name CandleDoor_Interactible

extends DoorInteractible

@export var normal_path : String
@export var normal_exit : int

@export var special_path : String
@export var special_exit : int

@export var objects : Array[BreakInteractible]

func _run() -> void:
	room = normal_path
	spawn_pos = normal_exit
	
	if objects:
		var do_swap = true
		for i in objects.size():
			if objects[i].can_interact:
				do_swap = false
				break
		if do_swap:
			room = special_path
			spawn_pos = special_exit
	
	super._run()
