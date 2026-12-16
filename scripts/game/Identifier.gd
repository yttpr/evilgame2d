class_name Identifier_UI

extends Area2D

@export var collider : CollisionShape2D

@export var ui_holder : WeaponPortrait
@export var active_c : Color
@export var inactive_c : Color

@export var icon : Sprite2D
@export var text_holder : IdentifierTextHandler
@export var text_holder_scene : PackedScene

@export var text_rate : float = 1.0

@export var active_sound : AudioStream
@export var active_mod : float = 0.0
@export var active_pitch : float = 1.0

@export var deactive_sound : AudioStream
@export var deactive_mod : float = 0.0
@export var deactive_pitch : float = 1.0

@export var top_right : Node2D
@export var bottom_left : Node2D

@export var identify_active : bool



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Manager.in_identify = false
	
	objects_game = []
	objects_ui = []
	
	text_holder.modulate.a = 0.0

var clicked : bool
var hotkey : bool
func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode == Manager.identifier_key:
		hotkey = event.pressed
		if (!hotkey):
			clicked = false
	
	if event is InputEventMouseButton and event.button_index == 1 and event.pressed:
		if (!over_button):
			clicked = false
		else:
			clicked = !clicked

func _physics_process(delta: float) -> void:
	collider.global_position = to_global(get_local_mouse_position())

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	_update_text_holder()
	
	if Manager.hide_identifier_button == ui_holder.visible:
		ui_holder.visible = !Manager.hide_identifier_button
	
	if Manager.is_paused or Manager.lock_input or !Manager.Player or Manager.Player.is_dead: 
		return
	
	var trigger = clicked or hotkey
	if trigger != identify_active:
		identify_active = trigger
		if trigger: 
			GlobalNoise._play_sound(active_sound, active_mod, active_pitch)
		else: 
			GlobalNoise._play_sound(deactive_sound, deactive_mod, deactive_pitch)

	
	if over_button or identify_active:
		ui_holder.modulate = active_c
	else:
		ui_holder.modulate = inactive_c
	
	icon.visible = identify_active
	
	if (identify_active):
		icon.global_position = to_global(get_local_mouse_position()) + Vector2(0, -20)
		
		if objects_game.size() > 0 || objects_ui.size() > 0:
			
			if _get_priority_object() and current_priority_object != _get_priority_object():
				text_holder.global_position = icon.global_position
				_set_to_world(!_is_ui_identify())
				text_holder._update_text_position()
				current_priority_object = _get_priority_object()
				#print(current_priority_object)
			
			if "_is_identified" in _get_priority_object():
				_get_priority_object()._is_identified()
			
			text_holder.modulate.a = minf(1.0, text_holder.modulate.a + text_rate * delta)
			
			var line1 = "???"
			var line2 = ""
			var line3 = ""
			
			var lines = _get_priority_text()
			if lines.size() >= 1:
				if (lines[0] != ""): line1 = lines[0]
			if lines.size() >= 2:
				line2 = lines[1]
			if lines.size() >= 3:
				line3 = lines[2]
			
			text_holder.main_label.text = line1
			if line2 != "":
				text_holder.main_label.text += "\n" + line2
			if line3 != "":
				text_holder.main_label.text += "\n" + line3
		else:
			text_holder.modulate.a = maxf(0.0, text_holder.modulate.a - text_rate * delta)
	else:
		text_holder.modulate.a = maxf(0.0, text_holder.modulate.a - text_rate * delta)

var objects_game : Array
var objects_ui : Array

var over_button : bool

func _on_body_entered(body) -> void:
	if "IdentifyUI" in body and body.IdentifyUI and body.IdentifyUI.size() > 0:
		objects_ui.append(body)
	elif "Identify" in body and body.Identify and body.Identify.size() > 0:
		if "_is_destroyed" in _get_object_base(body) and _get_object_base(body)._is_destroyed():
				return
		objects_game.append(body)

func _on_body_exited(body: Node2D) -> void:
	if body.get("IdentifyUI") and body.IdentifyUI and body.IdentifyUI.size() > 0:
		objects_ui.erase(body)
	elif body.get("Identify") and body.Identify and body.Identify.size() > 0:
		objects_game.erase(body)

func _icon_mouse_enter() -> void:
	if Manager.hide_identifier_button:
		return
	over_button = true
	Manager.in_identify = true
func _icon_mouse_exit() -> void:
	if Manager.hide_identifier_button:
		return
	over_button = false
	Manager.in_identify = false

func _get_priority_text() -> Array[String]:
	if objects_ui.size() > 0:
		return _get_priority_object().IdentifyUI
	elif objects_game.size() > 0:
		return _get_priority_object().Identify
	return []

var current_priority_object : Node2D
func _get_true_priority_object() -> Node2D:
	if objects_ui.size() > 0:
		var ret = objects_ui[0]
		var y_level = _get_object_base(objects_ui[0]).global_position.y
		for i in objects_ui.size():
			if _get_object_base(objects_ui[i]).global_position.y <= y_level:
				y_level = _get_object_base(objects_ui[i]).global_position.y
				ret = objects_ui[i]
		return ret
	elif objects_game.size() > 0:
		var ret = objects_game[0]
		var y_level = _get_object_base(objects_game[0]).global_position.y
		for i in objects_game.size():
			if _get_object_base(objects_game[i]).global_position.y > y_level:
				y_level = _get_object_base(objects_game[i]).global_position.y
				ret = objects_game[i]
		return ret
	return null
func _get_priority_object() -> Node2D:
	var ret = _get_true_priority_object()
	if ret and "Identified_Body" in ret : if ret.Identified_Body : return ret.Identified_Body
	return ret
func _get_object_base(obj : Node2D) -> Node2D:
	if obj and "Identified_Body" in obj : if obj.Identified_Body : return obj.Identified_Body
	return obj

func _is_ui_identify() -> bool:
	return objects_ui.size() > 0

func _set_to_world(world : bool) -> void:
	if !world:
		text_holder.reparent(self)
	elif _get_priority_object():
		text_holder.reparent(_get_priority_object())
	else:
		text_holder.reparent(Manager._get_world())

func _update_text_holder() -> void:
	if !text_holder or text_holder.is_queued_for_deletion():
		text_holder = text_holder_scene.instantiate()
		text_holder.modulate.a = 0.0
		self.add_child(text_holder)
	text_holder.top_right = self.top_right
	text_holder.bottom_left = self.bottom_left
