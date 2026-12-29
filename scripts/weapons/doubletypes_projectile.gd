class_name BothTypesProjectile


extends MovingProjectile

@export var isPlayer : bool
@export var is_origin : bool = true

@export var bullet_offset : float = 3.0

func _shoot(direction : Vector2, origin : Vector2) -> void:
	img.rotation = direction.angle()
	if is_origin:
		is_origin = false
		var copy : BothTypesProjectile = self.duplicate()
		copy.visible = true
		var cos = "Cos"
		if isPlayer and Manager.Player:
			cos = str(Manager.Player.items._check_items("GetDmgType", cos, Manager.Player.weapon_handler.weapons[Manager.current_gun_index], Manager.Player.weapon_handler))
		copy._set_basic_data(dmg, cos, knockback_mod)
		copy.source += "_Cos"
		copy.img.flip_v = true
		self.get_parent().add_child(copy)
		copy._shoot(direction, origin + Vector2.from_angle(direction.angle() - (PI/2)) * bullet_offset)
		var sin = "Sin"
		if isPlayer and Manager.Player:
			sin = str(Manager.Player.items._check_items("GetDmgType", sin, Manager.Player.weapon_handler.weapons[Manager.current_gun_index], Manager.Player.weapon_handler))
		self._set_basic_data(dmg, sin, knockback_mod)
		self.source += "_Sin"
		super._shoot(direction, origin + Vector2.from_angle(direction.angle() + (PI/2)) * bullet_offset)
	else:
		super._shoot(direction, origin)
