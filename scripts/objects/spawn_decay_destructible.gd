class_name DecayDestructible

extends BaseDestructible

@export var enemydata : PackedScene
@export var on_self : bool = true

@export var only_damage_on_screen : bool


func _spawn() -> void:
	if !enemydata:
		return
	var enemy : BaseBody = enemydata.instantiate()
	Manager._get_world().add_child(enemy)
	enemy.universal_i_frames = 0.15
	if on_self:
		enemy.global_position = self.global_position
	else:
		enemy.global_position = _get_spawn_pos()
	if spawn_amt > 1:
		enemy.inertia += Vector2.from_angle(randf_range(0.0, 2*PI)) * randf_range(0, spawn_inertia)

func _get_spawn_pos() -> Vector2:
	if Manager._get_world().EnemySpawnLocs.size() > 0:
		var locs = []
		for spawn_pos in Manager._get_world().EnemySpawnLocs:
			if spawn_pos._check_range():
				locs.append(spawn_pos)
		if locs.size() > 0:
			return locs[randi_range(0, locs.size() - 1)].global_position
		return Manager._get_world().EnemySpawnLocs[randi_range(0, Manager._get_world().EnemySpawnLocs.size() - 1)].global_position
	return self.global_position
@export var spawn_amt : int
@export var spawn_inertia : float

@export var show_dialogue_on_spawn : bool

func _clean() -> void:
	super._clean()
	if show_dialogue_on_spawn:
		_show_dialogue()
	for i in spawn_amt:
		self.call_deferred("_spawn")

func _ready() -> void:
	super._ready()
	_hide_dialogue()

@export var talker : Label
@export var dialogue : String
@export var talk_time : float

func _hide_dialogue() -> void:
	talker.visible = false

var talk_tween : Tween
func _show_dialogue() -> void:
	if talk_tween:
		talk_tween.kill()
	talker.visible = true
	talker.modulate = Color.WHITE
	talker.text = dialogue
	talk_tween = get_tree().create_tween()
	talk_tween.set_ease(Tween.EASE_IN)
	talk_tween.set_trans(Tween.TRANS_SINE)
	talk_tween.tween_property(talker, "modulate", Color(1, 1, 1, 0), talk_time)
	talk_tween.tween_callback(_hide_dialogue)


var on_screen : bool
func _enter_screen() -> void:
	on_screen = true
func _exit_screen() -> void:
	on_screen = false

func _can_damage() -> bool:
	if only_damage_on_screen and !on_screen:
		return false
	return true
