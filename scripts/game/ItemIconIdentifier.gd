class_name ItemIconIdentifier

extends Area2D

var IdentifyUI : Array[String]:
	get:
		if itemdata:
			return itemdata._get_identify()
		return default_identify
@export var default_identify : Array[String]
@export var icon : Node2D
@export var identified : Node2D

var itemdata : BasicItem

func _process(delta: float) -> void:
	if icon:
		self.monitorable = icon.visible
		if icon.modulate.a <= 0.0:
			self.monitorable = false

func _is_identified() -> void:
	if identified and "_is_identified" in identified:
		identified._is_identified()
