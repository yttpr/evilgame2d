class_name BaseDestructible

extends StaticBody2D

@export var Identify : Array[String]

@export var HP : int = 10

@export var image : Sprite2D

@export var gibs : GibData

var destroyed : bool
var ticks : int

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	destroyed = false
	enable_collision(true)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if ticks > 0:
		ticks -= 1
	if ticks <= 0 and image.offset != Vector2.ZERO:
		image.offset = Vector2.ZERO
	_process_i_frames(delta)

@export var hit_sound : AudioStream
@export var hit_mod : float
@export var hit_pitch : float = 1.5


@export var player_only : bool

var inertia : Vector2
func _get_hit(amt : int, type : String, source : String, mov : Vector2, extra : bool = false) -> bool:
		if HP >= 999:
			return false
		if !_can_damage():
			return false
		if player_only and !source.contains("Player"):
			return false
		if source.contains("%"):
			return false
		if source.contains("Power"):
			amt *= 10
		if !_check_i_frame(source):
			return false
		if source.contains("crit"):
			Manager._create_crit(self.global_position, type == "Sin")
		Manager._make_damage_popup(amt, self.global_position, type == "Sin")
		_hit_sound(amt)
		if destroyed:
			return false
		HP -= amt
		if HP > 0:
			image.offset = Vector2.from_angle(randf_range(0.0, -1 * PI)) * 2.5
			ticks = 6
			return true
		inertia = mov
		_destroy()
		return true

func _can_damage() -> bool:
	return true

var audio : BasicAudio
func _hit_sound(amt : int) -> void:
	if !hit_sound:
		return
	if !audio:
		audio = BasicAudio.new()
		Manager._get_world().add_child(audio)
	audio.global_position = self.global_position
	audio._play_sound(hit_sound, hit_mod, hit_pitch - (amt / 10.0))


@export var i_frame_time : float = 0.05
var i_frames : Dictionary
func _check_i_frame(source : String) -> bool:
	if source.contains("0"):
		return true
	if !i_frames:
		i_frames = {}
	
	if !i_frames.has(source):
		i_frames.set(source, i_frame_time)
		if source.contains("9"):
			i_frames.set(source, i_frame_time * 10)
	elif i_frames[source] > 0:
		return false
	
	return true
func _process_i_frames(delta : float) -> void:
	if !i_frames:
		return
	var keys = i_frames.keys()
	for key in keys:
		i_frames[key] = i_frames[key] - delta
		if i_frames[key] <= 0:
			i_frames.erase(key)

func _destroy() -> void:
	destroyed = true
	enable_collision(false)
	var tween = get_tree().create_tween()
	tween.tween_property(image, "scale", Vector2.ONE * 1.01, 0.05)
	tween.tween_callback(_clean)

func _is_destroyed() -> bool:
	return destroyed

var skip_gibs : bool
func _clean() -> void:
	image.visible = false
	if gibs and !skip_gibs:
		Manager._make_gibs(self.global_position, inertia / 10, gibs)

@export var ignore_nav_region : bool = false

func enable_collision(enable : bool):
	$CollisionShape2D.set_deferred("disabled", !enable)
	
	if ignore_nav_region:
		return
	$NavigationRegion2D.enabled = true
	$NavigationRegion2D.set_navigation_layer_value(1, true)
	$NavigationRegion2D.set_navigation_layer_value(2, !enable)
	$NavigationRegion2D.set_navigation_layer_value(3, !enable)
	
	#if !enable:
		#NavigationServer2D.region_set_map($NavigationRegion2D, get_world_2d().get_navigation_map())
		#NavigationServer2D.region_set_enabled($NavigationRegion2D, !enable)
