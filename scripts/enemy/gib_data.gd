class_name GibData

extends Resource

@export var coins : int
@export var has_many_coins : bool

@export var blood_amt : int
@export var blood_color_1 : Color
@export var blood_color_2 : Color

@export var floor_blood_amt : int

@export var images : Array[Texture2D]
@export var img_amts : Array[int]
@export var weights : Array[float]
@export var does_rotate : Array[bool]

@export var gib_offset : float = 0.0

@export var many_gibs : bool
@export var ignore_gravity : Array[bool]
@export var height_multi : float = 1.0

@export var unshaded : bool
