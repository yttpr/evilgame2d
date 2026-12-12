class_name EnemyData

extends Resource

@export var ID : String
@export var image : Texture2D
@export var frames : int = 6
@export var use_frame : int = 0
##0-5, none, low, medium, high, very high, boss
@export var health : int
##0-3, none, low, medium, high
@export var danger : int
@export var description : String
@export var special : String
