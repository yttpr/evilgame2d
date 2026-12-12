class_name IdentifierTextHandler

extends Node2D

@export var main_label : Label
@export var all_labels : Array[Label]

@export var top_right : Node2D
@export var bottom_left : Node2D

func _hide_all() -> void:
	for i in all_labels.size():
		all_labels[i].visible = false

func _update_text_position() -> void:
	_hide_all()
	var too_left = self.global_position.x < bottom_left.global_position.x
	var too_right = self.global_position.x > top_right.global_position.x
	var too_bottom = self.global_position.y > bottom_left.global_position.y
	var too_top = self.global_position.y < top_right.global_position.y
	
	if too_left and too_top:
		all_labels[5].visible = true
	elif too_right and too_top:
		all_labels[3].visible = true
	elif too_top:
		all_labels[4].visible = true
	elif too_left:
		all_labels[2].visible = true
	elif too_right:
		all_labels[0].visible = true
	else:
		all_labels[1].visible = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	for i in all_labels.size():
		all_labels[i].text = main_label.text
