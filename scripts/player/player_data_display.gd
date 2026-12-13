class_name PlayerStatsDisplay

extends Node2D

@export var Health : HealthDisplay
@export var Ammo : AmmoDisplay
@export var Weapons : WeaponDisplay
@export var Coins : Node2D
@export var Items : ItemDisplay

@export var identifier : Identifier_UI
@export var topright : Node2D
@export var bottomleft : Node2D

var corner : Vector2

var id_pos : Vector2
var topright_bound : Vector2
var bottomleft_bound : Vector2

func _ready() -> void:
	corner = Coins.position
	id_pos = identifier.position
	topright_bound = topright.position
	bottomleft_bound = bottomleft.position
	get_tree().root.size_changed.connect(_update_offset)
	
	await get_tree().process_frame
	_update_offset()

func _process(delta: float) -> void:
	pass

func _update_offset() -> void:
	Manager.Camera.ui_offset = Vector2(get_tree().root.content_scale_size.x / -2.0, get_tree().root.content_scale_size.y / -2.0)
	
	var xratio = float(get_viewport().size.x) / get_tree().root.content_scale_size.x
	var yratio = float(get_viewport().size.y) / get_tree().root.content_scale_size.y
	
	if xratio < yratio:
		Manager.Camera.ui_offset.y *= yratio / xratio
		Coins.position.y = corner.y * yratio / xratio
		identifier.position.y = id_pos.y * yratio / xratio
		topright.position.y = topright_bound.y  * yratio / xratio
		bottomleft.position.y = bottomleft_bound.y * yratio / xratio
	if yratio < xratio:
		Manager.Camera.ui_offset.x *= xratio / yratio
		Coins.position.x = corner.x * xratio / yratio
		identifier.position.x = id_pos.x * xratio / yratio
		topright.position.x = topright_bound.x * xratio / yratio
		bottomleft.position.x = bottomleft_bound.x * xratio / yratio
	else:
		Coins.position = Vector2(corner)
		identifier.position = Vector2(id_pos)
		topright.position = Vector2(topright_bound)
		bottomleft.position = Vector2(bottomleft_bound)
	
	Manager.Camera._update_ui()
