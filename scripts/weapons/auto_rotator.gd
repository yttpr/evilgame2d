class_name AutoRotator

extends Node2D

@export var rotation_rate : float


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	self.rotate(rotation_rate * delta)
