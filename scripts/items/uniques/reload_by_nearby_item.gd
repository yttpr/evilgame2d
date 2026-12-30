class_name ReloadByNearby_Item

extends BasicItem

var bullet : PackedScene
var tracker : Area2D

func _ready() -> void:
	super._ready()
	targets = []
	tracker = preload("res://assets/projectile/tracks_enemies_small.tscn").instantiate()
	handler.Player.add_child(tracker)
	tracker.position = Vector2.ZERO
	tracker.body_entered.connect(_on_body_entered)
	tracker.body_exited.connect(_on_body_exited)
func _on_destroy() -> void:
	if tracker:
		handler.Player.remove_child(tracker)
		tracker.queue_free()

var targets : Array[BaseBody]

func _on_body_entered(body : Node2D) -> void:
	if !targets:
		targets = []
	if body is BaseBody:
		var unit : BaseBody = body
		targets.append(unit)
func _on_body_exited(body : Node2D) -> void:
	if targets and body is BaseBody:
		var unit : BaseBody = body
		targets.erase(unit)

func _process(delta: float) -> void:
	super._process(delta)
	
	var rate = delta * min(2.0, 0.4 * targets.size())
	
	var working = 0.0
	if Manager.Player.weapon_handler.is_reloading and rate > 0.0:
		Manager.Player.weapon_handler.reload_tick -= rate
		Manager.Player.weapon_handler.reload_icon.rotate(rate * 6)
		Manager.Player.ui.Weapons.reload.rotate(6 * rate)
		working = 0.5
	
	handler._display_passive(slot_index, working, false)
