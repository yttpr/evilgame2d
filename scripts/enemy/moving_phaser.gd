class_name MovingPhaser

extends Node2D

@export var body : BaseBody
@export var max_alpha : float = 1.0
@export var min_alpha : float = 0.0

@export var rate : float = 0.85
@export var dec_rate : float = 0.3


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	body.modulate.a = min_alpha


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if !Manager.Player:
		return
	
	if Manager.Player.velocity.length() > 0.0:
		body.modulate.a = min(max_alpha, body.modulate.a + rate * delta)
	else:
		body.modulate.a = max(min_alpha, body.modulate.a - dec_rate * delta)
	
	#print(body.modulate)
