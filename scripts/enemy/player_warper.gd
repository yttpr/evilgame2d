class_name PlayerWarper

extends Node2D

@export var movable : Node2D
@export var delay : float = 1.0
@export var distance : float = 100.0

@export var room : String
@export var spawn_locs : Array[int]

@export var do_lock_zoom : bool = true
@export var zoom_rate : float = 0.3

var tick : float
var added_source : bool
var in_control : bool

func _ready() -> void:
	tick = 0.0
	added_source = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if !Manager.Player:
		tick = 0.0
		return
	if queued_reset:
		self.call_deferred("_do_reset_zoom")
		queued_reset = false
	
	if Manager.Player.global_position.distance_to(movable.global_position) < distance:
		tick += delta
		if do_lock_zoom:
			if !added_source and !Manager.lock_zoom:
				in_control = true
				added_source = true
				Manager.lock_zoom_sources += 1
			if in_control:
				Manager.Player.camera._adjust_zoom(zoom_rate * delta)
		
		if tick >= delay and !did_warp:
			_warp()
	else:
		if added_source:
			added_source = false
			in_control = false
			Manager.lock_zoom_sources -= 1
		if tick != 0.0 and !Manager.lock_zoom:
			if Manager.Player and Manager.Player.camera:
				Manager.Player.camera.queued_reset_zoom = true
		tick = 0.0

var queued_reset : bool = false
func _do_reset_zoom() -> void:
	if !Manager.lock_zoom:
		Manager.Player.camera._reset_zoom()

var did_warp : bool = false
func _warp() -> void:
	did_warp = true
	Manager.current_weapons.assign(Manager.Player.weapon_handler.weapons)
	Manager.spawn_loc = 0
	if spawn_locs and spawn_locs.size() > 0:
		Manager.spawn_loc = spawn_locs[randi_range(0, spawn_locs.size() - 1)]
	#Music.noise._play_sound(Manager.door_noise, 15)
	Manager.current_scene = room
	Manager.use_warp_enter = true
	get_tree().change_scene_to_file(room)

func _resolve_zoom() -> void:
	if added_source:
		added_source = false
		in_control = false
		Manager.lock_zoom_sources -= 1
	if !Manager.lock_zoom:
		if Manager.Player and Manager.Player.camera:
			Manager.Player.camera.queued_reset_zoom = true
