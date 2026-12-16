class_name WeaponIconIdentifier

extends Area2D

@export var IdentifyUI : Array[String]
@export var icon : Node2D
@export var identified : Node2D

@export var health : bool
@export var ammo : bool
@export var coins : bool

func _process(delta: float) -> void:
	if icon:
		self.monitorable = icon.visible
		if icon.modulate.a <= 0.0:
			self.monitorable = false
	if health:
		if !IdentifyUI or IdentifyUI.size() < 3:
			IdentifyUI = ["", "", ""]
		IdentifyUI[0] = str(Manager.Player.HP) + " / " + str(ceili(Manager.Player.items._check_items("MaxHP", Manager.Player.data.HP, Manager.Player.data, Manager.Player)))
		if Manager.Player.healthtype == "Sin":
			IdentifyUI[1] = "You are aligned with the Sin axis."
			IdentifyUI[2] = "Your weakness to pain is of the Cos axis."
		elif Manager.Player.healthtype == "Cos":
			IdentifyUI[1] = "You are aligned with the Cos axis."
			IdentifyUI[2] = "Your weakness to pain is of the Sin axis."
	if coins:
		if !IdentifyUI or IdentifyUI.size() < 3:
			IdentifyUI = ["", "", ""]
		IdentifyUI[0] = str(Manager.coins) + " Coins Held"
	
	if ammo:
		if !IdentifyUI or IdentifyUI.size() < 3:
			IdentifyUI = ["", "", ""]
		IdentifyUI[0] = str(Manager.Player.ui.Ammo.loaded) + " / " + str(Manager.Player.ui.Ammo.clip)
		IdentifyUI[2] = "Your "
		if Manager.Player.ui.Ammo.weapon_type == "Bullet":
			IdentifyUI[2] += "Firearm "
		elif Manager.Player.ui.Ammo.weapon_type == "Magic":
			IdentifyUI[2] += "Magic "
		elif Manager.Player.ui.Ammo.weapon_type == "Melee":
			IdentifyUI[2] += "Melee "
		else:
			IdentifyUI[2] += "Weapon "
		IdentifyUI[2] += "is aligned with "
		if Manager.Player.ui.Ammo.damage_type == "Sin":
			IdentifyUI[2] += "the Sin axis."
		elif Manager.Player.ui.Ammo.damage_type == "Cos":
			IdentifyUI[2] += "the Cos axis."
		else:
			IdentifyUI[2] += "both axes."
		if Manager.Player.ui.Ammo.weapon_type == "None":
			IdentifyUI[2] = "This is not a weapon."
	
func _is_identified() -> void:
	if identified and "_is_identified" in identified:
		identified._is_identified()
