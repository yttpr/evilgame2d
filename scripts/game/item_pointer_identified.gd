class_name ItemPointer

extends Sprite2D

@export var display : ItemDisplay
@export var is_active : bool

func _is_identified() -> void:
	if is_active:
		display.apointer_tick = max(2.0, display.apointer_tick)
	else:
		display.pointer_tick = max(2.0, display.pointer_tick)
