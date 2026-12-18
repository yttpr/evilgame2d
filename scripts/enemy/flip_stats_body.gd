class_name FlipStatsBody

extends BaseBody

@export var cooldown_time : float
var cooldown_tick : float = 0.0

func _on_hit(amt : int, type : String, source : String) -> void:
	if cooldown_tick > 0:
		return
	if HP <= 0:
		return
	cooldown_tick = cooldown_time
	self.call_deferred("_flip_stats")

@export var animator : CharacterAnimator
@export var advanced_brain : ScreenMonitoringPathfinding
@export var brain : HomingPathfinding

@export var alt_id : String
@export var alt_identify : Array[String]
@export var alt_health : String
@export var alt_images : Texture2D
@export var alt_footstep : AudioStream
@export var alt_gibs : GibData

@export var alt_weapon : EnemyWeapon

@export var alt_screen : float
@export var alt_vision : float
@export var alt_min_vis : float
@export var alt_max_vis : float

func _flip_stats() -> void:
	#name
	var temp = ID
	ID = alt_id
	alt_id = temp
	temp = Identify
	Identify = alt_identify
	alt_identify = temp
	
	#health
	temp = healthtype
	healthtype = alt_health
	alt_health = temp
	_update_marker()
	
	#sprites
	temp = sprites.texture
	sprites.texture = alt_images
	alt_images = temp
	temp = animator.footstep
	animator.footstep = alt_footstep
	alt_footstep = temp
	temp = gibs
	gibs = alt_gibs
	alt_gibs = temp
	
	#weapon
	temp = brain.Weapon
	temp.is_agro = false
	temp.process_mode = Node.PROCESS_MODE_DISABLED
	brain.Weapon = alt_weapon
	brain.Weapon.is_agro = false
	brain.Weapon.process_mode = Node.PROCESS_MODE_INHERIT
	alt_weapon = temp
	
	#vision
	if advanced_brain:
		temp = advanced_brain.screen_min_dist
		advanced_brain.screen_min_dist = alt_screen
		alt_screen = temp
	temp = brain.vision_range
	brain.vision_range = alt_vision
	alt_vision = temp
	temp = brain.limit_range
	brain.limit_range = alt_min_vis
	alt_min_vis = temp
	temp = brain.max_range
	brain.max_range = alt_max_vis
	alt_max_vis = temp

func _process(delta : float) -> void:
	super._process(delta)
	if cooldown_tick > 0:
		cooldown_tick -= delta
