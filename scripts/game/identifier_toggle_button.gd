class_name IdentifierToggleButton

extends TextureButton

@export var normal_enabled : Texture2D
@export var hover_enabled : Texture2D

@export var normal_disabled : Texture2D
@export var hover_disabled : Texture2D

@export var is_disabled : bool

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _botton_pressed() -> void:
	Manager.hide_identifier_button = !Manager.hide_identifier_button

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if is_disabled != Manager.hide_identifier_button:
		is_disabled = Manager.hide_identifier_button
		if is_disabled:
			texture_normal = normal_disabled
			texture_hover = hover_disabled
		else:
			texture_normal = normal_enabled
			texture_hover = hover_enabled
