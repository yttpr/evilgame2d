class_name WarpActiveItem

extends BasicItem

var sprint_effects : PackedScene

var noise : AudioStream

func _ready() -> void:
	super._ready()
	noise = ResourceLoader.load("res://audio/noise/ui/ui_coin_light.wav")
	sprint_effects = preload("res://assets/ui/Sprint_Effects.tscn")


func _try_perform_active() -> void:
	var pos = to_global(get_local_mouse_position()) + Vector2(0, 32)
	if Manager._check_valid_position(pos):
		handler._trigger_label("Invalid position!")
		_fail_activation()
		return
	super._try_perform_active()

func _process_cost() -> void:
	if data.cost_type == "Coin":
		Manager._play_oneshot(self.global_position, noise, 6.0)
		Manager.coins -= floori(data.cost_amt)
	else:
		super._process_cost()

func _perform_active() -> void:
	var effect = sprint_effects.instantiate()
	Manager._get_world().add_child(effect)
	effect.global_position = handler.Player.global_position
	Manager._play_oneshot(handler.Player.global_position, ResourceLoader.load("res://audio/noise/ui/dash_sound.wav"), 24.0, 1.0)
	
	handler.Player.global_position = to_global(get_local_mouse_position()) + Vector2(0, 32)
	
	effect = sprint_effects.instantiate()
	Manager._get_world().add_child(effect)
	effect.global_position = handler.Player.global_position
	Manager._play_oneshot(handler.Player.global_position, ResourceLoader.load("res://audio/noise/ui/dash_sound.wav"), 24.0, 1.0).reparent(handler.Player)
