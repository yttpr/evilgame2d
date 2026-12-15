@tool

class_name InEditorLightFlipper

extends Node2D

@export var light : FlickerLight


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if !Engine.is_editor_hint():
		self.process_mode = Node.PROCESS_MODE_DISABLED
	if !light or (light.flip and light.scale.x < 0) or (!light.flip and light.scale.x > 0): 
		return
	if Engine.is_editor_hint():
		if light.flip:
			light.scale.x = -1
		else:
			light.scale.x = 1
