extends Node

var lock_input : bool :
	get:
		return in_console or in_terminal
var in_console : bool
var in_terminal : bool

var lock_shooting : bool :
	get:
		return lock_input or (in_identify and !hide_identifier_button)
var in_identify : bool

var lock_zoom : bool :
	get:
		return lock_zoom_sources > 0
var lock_zoom_sources : int

var run_bools : Dictionary = {}
##deprecated
var save_bools : Dictionary = {}

var achievements : AchievementHandler

var origin_scene : String = "res://assets/levels/spawn.tscn"
var spawn_loc : int

var current_scene : String = ""
var use_warp_enter : bool = false
var did_just_warp : bool = false

var current_hp : int
var current_gun_index : int = -1
var current_chara : CharacterData
var current_weapons : Array[WeaponData]
var current_item_index : int = 0
var current_active : ItemData
var current_passives : Array[ItemData]
var current_item_active_id : int
var current_item_passive_ids : Array[int]

var current_zoom : float = -1

var points : int
var Player : PlayerBody
var Camera : PlayerCamera

var coins : int
var wip_coins : int

var allow_starter_items : bool :
	get:
		if Manager.Player:
			return Manager.Player.items._check_items("allow_starter_items", 0, null, Manager.Player) > 0
		elif current_passives:
			for i in current_passives.size():
				if current_passives[i].allow_starter_items:
					return true
		return false

var allow_duplicate_items : bool :
	get:
		if Manager.Player:
			return Manager.Player.items._check_items("allow_duplicate_items", 0, null, Manager.Player) > 0
		elif current_passives:
			for i in current_passives.size():
				if current_passives[i].allow_duplicate_items:
					return true
		return false

##deprecated
var noise_vol : float = 1.0
##deprecated
var death_vol_mod : float = 0.0

var world : LevelManager

var base_damage_icon : PackedScene
var base_weak_icon : PackedScene
var base_crit_icon : PackedScene

var base_heal_icon : PackedScene

var base_hit_sound : AudioStream
var reload_loop : AudioStream

var sin_color : Color
var cos_color : Color

var gibs : GibHandler

var bullet_gib : PackedScene

var collision_walls : Area2D
var collision_destructibles : Area2D
var collision_enemyline : Area2D
var collision_sight : Area2D
var collision_all : Area2D
var collision_pierceless : Area2D
var collision_forEnemy : Area2D
var collision_onlyPlayer : Area2D
var collision_onlyEnemies : Area2D
var collision_pit : Area2D
var collision_pit_top : Area2D
var collision_unwalkables : Area2D
var collision_nothing : Area2D

func _prep_collision_base() -> void:
	collision_walls = Area2D.new()
	collision_walls.set_collision_mask_value(1, false)
	collision_walls.set_collision_mask_value(4, true)
	self.add_child(collision_walls)
	
	collision_destructibles = Area2D.new()
	collision_destructibles.set_collision_mask_value(1, false)
	collision_destructibles.set_collision_mask_value(9, true)
	self.add_child(collision_destructibles)
	
	collision_enemyline = Area2D.new()
	collision_enemyline.set_collision_mask_value(1, false)
	collision_enemyline.set_collision_mask_value(4, true)
	collision_enemyline.set_collision_mask_value(3, true)
	self.add_child(collision_enemyline)
	
	collision_sight = Area2D.new()
	collision_sight.set_collision_mask_value(1, false)
	collision_sight.set_collision_mask_value(5, true)
	self.add_child(collision_sight)
	
	collision_all = Area2D.new()
	collision_all.set_collision_mask_value(1, false)
	collision_all.set_collision_mask_value(3, true)
	collision_all.set_collision_mask_value(6, true)
	collision_all.set_collision_mask_value(9, true)
	self.add_child(collision_all)
	
	collision_pierceless = Area2D.new()
	collision_pierceless.set_collision_mask_value(1, false)
	collision_pierceless.set_collision_mask_value(4, true)
	collision_pierceless.set_collision_mask_value(6, true)
	collision_pierceless.set_collision_mask_value(9, true)
	self.add_child(collision_pierceless)
	
	collision_forEnemy = Area2D.new()
	collision_forEnemy.set_collision_mask_value(1, false)
	collision_forEnemy.set_collision_mask_value(3, true)
	collision_forEnemy.set_collision_mask_value(9, true)
	self.add_child(collision_forEnemy)
	
	collision_onlyPlayer = Area2D.new()
	collision_onlyPlayer.set_collision_mask_value(1, false)
	collision_onlyPlayer.set_collision_mask_value(3, true)
	self.add_child(collision_onlyPlayer)
	
	collision_onlyEnemies = Area2D.new()
	collision_onlyEnemies.set_collision_mask_value(1, false)
	collision_onlyEnemies.set_collision_mask_value(6, true)
	collision_onlyEnemies.set_collision_mask_value(9, true)
	self.add_child(collision_onlyEnemies)
	
	collision_pit = Area2D.new()
	collision_pit.set_collision_mask_value(1, false)
	collision_pit.set_collision_mask_value(8, true)
	self.add_child(collision_pit)
	
	collision_pit_top = Area2D.new()
	collision_pit_top.set_collision_mask_value(1, false)
	collision_pit_top.set_collision_mask_value(13, true)
	self.add_child(collision_pit_top)
	
	collision_unwalkables = Area2D.new()
	collision_unwalkables.set_collision_mask_value(1, false)
	collision_unwalkables.set_collision_mask_value(4, true)
	collision_unwalkables.set_collision_mask_value(8, true)
	collision_unwalkables.set_collision_mask_value(13, true)
	self.add_child(collision_unwalkables)
	
	collision_nothing = Area2D.new()
	collision_nothing.set_collision_mask_value(1, false)
	self.add_child(collision_nothing)

var base_menu : PackedScene
var menu : MenuHandler
var is_paused : bool
var in_menu : bool

var bright_mat : Material
var coin_sprite : PackedScene
var coin_noise : AudioStream
var purchase_noise : AudioStream

var door_noise : AudioStream
var door_shake : AudioStream
var warp_noise : AudioStream

func _get_world() -> LevelManager:
	if !world:
		print("FUCK")
		return get_tree().root.find_child("LevelManager")
	return world


func _toggle_pause() -> void:
	if is_paused:
		_unpause()
	else:
		_pause()

func _pause() -> void:
	if Player and Player.is_dead:
		return
	is_paused = true
	Engine.time_scale = 0
	
	_open_menu(true)

func _unpause(onlypause : bool = false) -> void:
	is_paused = false
	Engine.time_scale = 1
	if !onlypause:
		_open_menu(false)

func _open_menu(value : bool) -> void:
	_save_config_data()
	if value:
		if !in_menu:
			if !menu:
				menu = base_menu.instantiate()
				Player.add_child(menu)
				menu.position = Camera.follow_node.position
			menu._enter()
			in_menu = true
	else:
		if in_menu:
			in_menu = false
			if menu:
				menu._exit()

var hide_identifier_button : bool
var hide_reticle : bool
var disable_gibs : bool

var show_hitboxes : bool
func _input(event):
	if lock_input:
		return
	
	if event is InputEventKey and event.pressed:
		#zoom in
		if event.keycode == Manager.pause_key_special or event.keycode == Manager.pause_key_letter:
			_toggle_pause()
		elif event.keycode == hitbox_key:
			show_hitboxes = !show_hitboxes

var ui_fail : AudioStream

var water_splash : PackedScene
var splash_noise : AudioStream
var water_animation : Texture2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var load_amt : float = 25.0
	var load_cur : float = 0.0
	
	var loading : LoadingMenu = preload("res://assets/ui/loading_menu.tscn").instantiate()
	loading._update_bar(load_cur / load_amt)
	
	Engine.time_scale = 0.0
	
	load_cur += 1
	loading._update_bar(load_cur / load_amt)
	
	_load_config_data()
	_get_default_config_data()
	
	load_cur += 1
	loading._update_bar(load_cur / load_amt)
	
	_setup_default_hotkeys()
	
	load_cur += 1
	loading._update_bar(load_cur / load_amt)
	
	_load_save_data()
	_save_save_data()
	
	load_cur += 1
	loading._update_bar(load_cur / load_amt)
	
	RenderingServer.set_default_clear_color(Color.BLACK)
	
	load_cur += 1
	loading._update_bar(load_cur / load_amt)
	
	AudioServer.set_bus_layout(ResourceLoader.load("res://audio/control/noise_bus.tres"))
	_get_config_audio_data()
	
	load_cur += 1
	loading._update_bar(load_cur / load_amt)
	
	_load_scores_data()
	
	load_cur += 1
	loading._update_bar(load_cur / load_amt)
	
	run_bools = {}
	
	load_cur += 1
	loading._update_bar(load_cur / load_amt)
	
	points = 0
	coins = 0
	base_menu = preload("res://assets/ui/menu.tscn")
	
	load_cur += 1
	loading._update_bar(load_cur / load_amt)
	
	is_paused = false
	in_menu = false
	
	load_cur += 1
	loading._update_bar(load_cur / load_amt)
	
	achievements = AchievementHandler.new()
	self.add_child(achievements)
	
	load_cur += 1
	loading._update_bar(load_cur / load_amt)
	
	gibs = GibHandler.new()
	self.add_child(gibs)
	
	load_cur += 1
	loading._update_bar(load_cur / load_amt)
	
	base_damage_icon = preload("res://assets/ui/damage_icon.tscn")
	base_weak_icon = preload("res://assets/ui/weak_icon.tscn")
	base_crit_icon = preload("res://assets/ui/crit_icon.tscn")
	
	load_cur += 1
	loading._update_bar(load_cur / load_amt)
	
	base_hit_sound = ResourceLoader.load("res://audio/noise/ui/damage_generic.wav")
	
	load_cur += 1
	loading._update_bar(load_cur / load_amt)
	
	reload_loop = ResourceLoader.load("res://audio/noise/weapon/reload_loop.wav")
	
	load_cur += 1
	loading._update_bar(load_cur / load_amt)
	
	sin_color = Color.from_rgba8(255, 0, 0)
	cos_color = Color.from_rgba8(255, 0, 255)
	
	load_cur += 1
	loading._update_bar(load_cur / load_amt)
	
	_prep_collision_base()
	
	load_cur += 1
	loading._update_bar(load_cur / load_amt)
	
	bullet_gib = preload("res://assets/projectile/BulletGib.tscn")
	
	load_cur += 1
	loading._update_bar(load_cur / load_amt)
	
	bright_mat = ResourceLoader.load("res://sprites/objects/shader/unshaded_material.tres")
	
	load_cur += 1
	loading._update_bar(load_cur / load_amt)
	
	coin_sprite = preload("res://assets/ui/coin_gib.tscn")
	coin_noise = ResourceLoader.load("res://audio/noise/ui/coin.wav")
	purchase_noise = ResourceLoader.load("res://audio/noise/ui/ui_purchase.wav")
	
	load_cur += 1
	loading._update_bar(load_cur / load_amt)
	
	Music._set_ambience(true)
	
	load_cur += 1
	loading._update_bar(load_cur / load_amt)
	
	door_noise = ResourceLoader.load("res://audio/noise/ui/door_close.ogg")
	door_shake = ResourceLoader.load("res://audio/noise/ui/door_shake.ogg")
	warp_noise = ResourceLoader.load("res://audio/noise/ui/ui_teleport.wav")
	
	load_cur += 1
	loading._update_bar(load_cur / load_amt)
	
	ui_fail = ResourceLoader.load("res://audio/noise/ui/ui_fail.ogg")
	
	load_cur += 1
	loading._update_bar(load_cur / load_amt)
	
	water_splash = ResourceLoader.load("res://assets/ui/water_splash.tscn")
	splash_noise = ResourceLoader.load("res://audio/noise/ui/water_splash.ogg")
	water_animation = ResourceLoader.load("res://sprites/ui/water_sheet.png")
	
	load_cur += 1
	loading._update_bar(load_cur / load_amt)
	
	base_heal_icon = preload("res://assets/ui/healing_icon.tscn")
	
	load_cur += 1
	loading._update_bar(load_cur / load_amt)
	
	if !is_paused:
		Engine.time_scale = 1.0
	loading.queue_free()
	print("all loaded!")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Player and Player.is_dead:
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Dying"), AudioServer.get_bus_volume_db(1) - delta * 2)
	else:
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Dying"), 1)
	amt_played_hurt = 0

func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_pause()

func _tracer_mat() -> Material:
	return bright_mat

func _create_dmg_collider(amt : int, type : String, source : String, inertia : Vector2) -> DamageCollider:
	var collider = DamageCollider.new()
	collider._detail(amt, type, source, inertia)
	return collider

var amt_played_hurt : int
func _make_damage_popup(amt : int, loc : Vector2, is_sin : bool) -> void:
	if amt_played_hurt < 10:
		_play_oneshot(loc, base_hit_sound, min(25.0 + amt * 2, 35), max(1.5 - (amt / 10.0), -2))
		amt_played_hurt+= 1
	
	for i in amt:
		_create_damage(loc, is_sin)

func _create_damage(loc : Vector2, is_sin : bool, is_tan : bool = false, setzero : bool = false) -> void:
	var icon : DamageIcon = base_damage_icon.instantiate()
	if setzero:
		icon.start_height = 15
	_get_world().add_child(icon)
	icon.global_position = loc
	icon._begin()
	if !is_tan:
		icon._set_color(is_sin)
	icon._animate()

func _create_weak(loc : Vector2, is_sin : bool) -> void:
	var icon : DamageIcon = base_weak_icon.instantiate()
	_get_world().add_child(icon)
	icon.global_position = loc
	icon._begin()
	icon._set_color(is_sin)
	icon._animate()
func _create_crit(loc : Vector2, is_sin : bool) -> void:
	var icon : DamageIcon = base_crit_icon.instantiate()
	_get_world().add_child(icon)
	icon.global_position = loc
	icon._begin()
	icon._set_color(is_sin)
	icon._animate()

func _make_heal_popup(amt : int, loc : Vector2, is_sin : bool) -> void:
	for i in amt:
		_create_heal(loc, is_sin)

func _create_heal(loc : Vector2, is_sin : bool, is_tan : bool = false, setzero : bool = false) -> void:
	var icon : DamageIcon = base_heal_icon.instantiate()
	if setzero:
		icon.start_height = 15
	_get_world().add_child(icon)
	icon.global_position = loc
	icon._begin()
	if !is_tan:
		icon._set_color(is_sin)
	icon._animate()


func _play_oneshot(loc : Vector2, audio : AudioStream, mod : float = 0.0, pitch : float= 1.0, ignorepause : bool = false) -> BasicAudio:
	if !audio or !world:
		return null
	
	var player = BasicAudio.new()
	player.ignore_pause = ignorepause
	_get_world().add_child(player)
	player.global_position = loc
	player._play_sound(audio, mod, pitch)
	player._set_oneshot(true)
	
	return player

func _make_gibs(loc : Vector2, inertia : Vector2, data : GibData) -> void:
	gibs._make_gibs(loc, inertia, data)


func _make_bullet_gib(loc : Vector2, offset : Vector2, color : Color) -> BulletGibAnimator:
	var gib : BulletGibAnimator = bullet_gib.instantiate()
	_get_world().add_child(gib)
	gib.global_position = loc
	gib._set_offset(offset)
	gib._set_color(color)
	return gib

func _get_health_color(type : String) -> Color:
	if type == "Sin":
		return sin_color
	elif type == "Cos":
		return cos_color
	return Color.WHITE

func _check_in_pit(targetNode : Node2D) -> bool:
	var query = PhysicsRayQueryParameters2D.create(targetNode.global_position, targetNode.global_position + Vector2(0, 500), Manager.collision_pit.collision_mask)
	query.collide_with_areas = true
	query.collide_with_bodies = true
	query.hit_from_inside = true
	
	var space_state = Manager._get_world().get_world_2d().direct_space_state
	var result = space_state.intersect_ray(query);
	
	if result:
		return result.position == targetNode.global_position or result.normal == Vector2.ZERO
	return false
func _check_in_pit_top(targetNode : Node2D) -> bool:
	var query = PhysicsRayQueryParameters2D.create(targetNode.global_position, targetNode.global_position + Vector2(0, 500), Manager.collision_pit_top.collision_mask)
	query.collide_with_areas = true
	query.collide_with_bodies = true
	query.hit_from_inside = true
	
	var space_state = targetNode.get_world_2d().direct_space_state
	var result = space_state.intersect_ray(query);
	
	if result:
		return result.position == targetNode.global_position or result.normal == Vector2.ZERO
	return false
func _check_in_wall(pos : Vector2) -> bool:
	var query = PhysicsRayQueryParameters2D.create(pos, pos + Vector2(0, 500), Manager.collision_walls.collision_mask)
	query.collide_with_areas = true
	query.collide_with_bodies = true
	query.hit_from_inside = true
	
	var space_state = world.get_world_2d().direct_space_state
	var result = space_state.intersect_ray(query);
	
	if result:
		return result.position == pos or result.normal == Vector2.ZERO
	return false
func _check_valid_position(pos : Vector2) -> bool:
	var query = PhysicsRayQueryParameters2D.create(pos, pos + Vector2(0, 500), Manager.collision_unwalkables.collision_mask)
	query.collide_with_areas = true
	query.collide_with_bodies = true
	query.hit_from_inside = true
	
	var space_state = world.get_world_2d().direct_space_state
	var result = space_state.intersect_ray(query);
	
	if result:
		return result.position == pos or result.normal == Vector2.ZERO
	return false

func _reset_points() -> void:
	points = 0
func _add_points(amt : int) -> void:
	if Player and Player.is_dead:
		return
	points += amt



func _reset_run_data() -> void:
	run_bools = {}
	run_data = {}
func _set_run_bool(arg : String, value : bool) -> void:
	run_bools[arg] = value
func _check_run_bool(arg : String) -> bool:
	if !run_bools:
		return false
	if run_bools.has(arg):
		return run_bools[arg]
	return false


var save_config : ConfigFile
func _get_save_path() -> String:
	if OS.get_name() == "Web":
		return "user://save.ini"
	return "res://save.ini"
func _load_save_data() -> void:
	if !save_config:
		save_config = ConfigFile.new()
	var err = save_config.load(_get_save_path())
func _save_save_data() -> void:
	if !save_config:
		return
	save_config.save(_get_save_path())
func _set_save_bool(arg : String, value : bool, tofile : bool = false) -> void:
	if !save_config:
		_load_save_data()
	save_config._set_value("game", arg, value)
	if tofile:
		_save_save_data()
func _check_save_bool(arg : String) -> bool:
	if !save_config:
		return false
	if save_config.has_section_key("game", arg):
		return save_config.get_value("game", arg, false)
	return false

var run_data : Dictionary = {}
func _set_run_arg(arg : String, value : Variant) -> void:
	run_data[arg] = value
func _get_run_arg(arg : String, default : Variant = null, set_default : bool = false) -> Variant:
	if !run_data:
		return default
	if run_data.has(arg):
		return run_data[arg]
	elif set_default:
		run_data[arg] = default
	return default

func _make_afterimage(img : Sprite2D, lifetime : float = 0.8) -> AfterImage:
	var node = Node2D.new()
	_get_world().add_child(node)
	var a : AfterImage = AfterImage.new()
	node.add_child(a)
	a._copy_info(img)
	node.global_position = img.global_position
	#a.scale = img.scale
	a.flip_h = img.flip_h
	a._set_lifetime(lifetime, node)
	return a

var configuration : ConfigFile
var first_time_playing : bool = true
func _get_config_path() -> String:
	if OS.get_name() == "Web":
		return "user://config.ini"
	return "res://config.ini"

func _load_config_data() -> void:
	if !configuration:
		configuration = ConfigFile.new()
	configuration.load(_get_config_path())
func _save_config_data() -> void:
	if !configuration:
		return
	configuration.set_value("config", "tutorial", first_time_playing)
	configuration.set_value("config", "zoom", current_zoom)
	configuration.set_value("config", "item", current_item_index)
	configuration.set_value("config", "music", AudioServer.get_bus_volume_linear(AudioServer.get_bus_index("Music")))
	configuration.set_value("config", "noise", AudioServer.get_bus_volume_linear(AudioServer.get_bus_index("Noise")))
	configuration.set_value("config", "hide_identifier", hide_identifier_button)
	configuration.set_value("config", "hide_reticle", hide_reticle)
	configuration.set_value("config", "disable_gibs", disable_gibs)
	configuration.set_value("config", "character", current_chara.id.to_lower())
	configuration.save(_get_config_path())
func _get_default_config_data() -> void:
	first_time_playing = configuration.get_value("config", "tutorial", true)
	current_zoom = configuration.get_value("config", "zoom", -1)
	current_item_index = configuration.get_value("config", "item", 0)
	_get_config_audio_data()
	hide_identifier_button = configuration.get_value("config", "hide_identifier", false)
	hide_reticle = configuration.get_value("config", "hide_reticle", false)
	disable_gibs = configuration.get_value("config", "disable_gibs", false)
	var charaName = configuration.get_value("config", "character", "saturn")
	current_chara = ResourceLoader.load("res://assets/characters/" + charaName + "_character.tres")
	current_weapons.assign(current_chara.base_weapons)
func _get_config_audio_data() -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(configuration.get_value("config", "music", 1.0)))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Noise"), linear_to_db(configuration.get_value("config", "noise", 1.0)))



func _on_dead() -> void:
	_save_config_data()
	_save_current_score()





# scores
var score_data : ConfigFile
func _get_score_path() -> String:
	if OS.get_name() == "Web":
		return "user://scores.ini"
	return "res://scores.ini"
func _load_scores_data() -> void:
	if !score_data:
		score_data = ConfigFile.new()
	score_data.load(_get_score_path())
func _save_scores_data() -> void:
	if !score_data:
		return
	score_data.save(_get_score_path())
func _save_current_score() -> void:
	if !score_data:
		_load_scores_data()
	if !score_data.has_section_key("scores", current_chara.id.to_lower()) or score_data.get_value("scores", current_chara.id.to_lower()) < points:
		score_data.set_value("scores", current_chara.id.to_lower(), points)
		_save_scores_data()

# hotkeys
var identifier_key : int
var hitbox_key : int
var pause_key_special : int
var pause_key_letter : int
var reload_key : int

func _setup_default_hotkeys() -> void:
	identifier_key = KEY_CTRL
	hitbox_key = KEY_ALT
	pause_key_special = KEY_ESCAPE
	pause_key_letter = KEY_P
	reload_key = KEY_R
