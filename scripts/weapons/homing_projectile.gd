class_name HomingProjectile

extends PointedProjectile

@export var detection : Area2D
@export var turn_spd : float
@export var img_rotate_spd : float
@export var track_mouse_instead : bool

@export var slowdown_when_target : bool
@export var orig_speed : float
@export var basic_slow_cap : float = 100

var in_range : Array[Node2D]

var nearest : Node2D

func _ready() -> void:
	in_range = []

func _shoot(direction : Vector2, origin : Vector2) -> void:
	super._shoot(direction, origin)
	detection.rotation = direction.angle()
	orig_speed = body.velocity.length()

func _process(delta : float) -> void:
	super._process(delta)
	if img_rotate_spd != 0.0:
		img.rotate(img_rotate_spd * delta)
	
	if nearest != null or track_mouse_instead:
		var destination = to_global(get_local_mouse_position())
		if !track_mouse_instead:
			destination = nearest.global_position
		var aim = body.global_position.direction_to(destination).angle()
		aim = _normal_angle(aim)
		var angle = _normal_angle(body.velocity.angle())
		var temp = _shortest_rotation(rad_to_deg(aim - angle))
		var result = temp * ((2*PI)/360)
		if abs(result) <= 0.05 or abs(result) <= turn_spd * delta:
			angle = aim
		elif result > 0:
			#print("turning +, need", temp)
			angle += min(turn_spd * delta, abs(result))
		elif result < 0:
			#print("turning -, need,", temp)
			angle -= max(turn_spd * delta, abs(result))
		detection.rotation = angle
		var m_spd = body.velocity.length()
		var do_img_rotate = true
		var dist_to = body.global_position.distance_to(destination)
		if slowdown_when_target and (dist_to < 30 or m_spd < 50):
			do_img_rotate = false
		
		if slowdown_when_target and dist_to < 50:
			m_spd = max(0.0, m_spd - m_spd * 6 * delta)
		elif slowdown_when_target and dist_to < orig_speed / 10.0:
			m_spd = max(basic_slow_cap, m_spd - m_spd * 6 * delta)
		elif slowdown_when_target:
			m_spd = min(orig_speed, m_spd + orig_speed * 20 * delta)
		if img_rotate_spd == 0.0 and do_img_rotate:
			img.rotation = angle
		body.velocity = Vector2.from_angle(angle) * m_spd
		collider.inertia = Vector2.from_angle(angle) * knockback_mod

func _get_angle(current : float, target : float) -> float:
	var below = current - (target - 2*PI)
	var neutral = current - target
	var above = current - (target + 2*PI)
	
	if abs(below) < abs(neutral):
		return target - 2*PI
	if abs(above) < abs(neutral):
		return target + 2*PI
	return target

func _normal_angle(angle : float) -> float:
	if angle > 2*PI:
		return _normal_angle(angle - 2*PI)
	if angle <= 0.0:
		return _normal_angle(angle + 2*PI)
	return angle

func _shortest_rotation(ang : float) -> float:
	var new_ang = fmod(ang, 360)
	if abs(new_ang) > 180:
		if new_ang > 0:
			new_ang -= 360
		else:
			new_ang += 360
	return new_ang

func _body_entered(node : Node2D) -> void:
	in_range.append(node)
	_set_nearest()
func _body_exited(node : Node2D) -> void:
	in_range.erase(node)
	_set_nearest()

func _set_nearest() -> void:
	if in_range.size() <= 0:
		nearest = null
		return
	var dist = INF
	for node in in_range:
		var len = self.global_position.distance_to(node.global_position)
		if len < dist:
			dist = len
			nearest = node
