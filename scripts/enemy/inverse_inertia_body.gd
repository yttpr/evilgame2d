class_name InverseInertia_Body

extends BaseBody

func _add_inertia(dir : Vector2) -> void:
	super._add_inertia(dir * -1.0)
