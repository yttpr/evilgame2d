class_name ItemData

extends Resource

@export var id : String
@export var identify : Array[String]
@export var image : Texture2D
@export var active : bool
@export var logic : Script

# basic data
##string : float
@export var addition_mod : Dictionary[String, float]
##string : float
@export var multi_mod : Dictionary[String, float]
##string : float
@export var floori_mod : Dictionary[String, float]
##trigger calls to pop up on
@export var trigger_displays : Array[String]
##0-3 (check max item speed)
@export var speed : int = 1

#costs
@export var inert : bool
##Cooldown, Coin, Heart, Item, Danger, None
@export var cost_type : String
@export var cost_amt : float
@export var check_player_health : bool
@export var transform_destroys : bool

@export var continuous : bool = false

# extra
@export var reset_player : bool
@export var allow_starter_items : bool
@export var allow_duplicate_items : bool
@export var really_no_duplicates : bool
@export var special_runlast : bool
@export var special_runfirst : bool

# terminal info
@export var description : String
