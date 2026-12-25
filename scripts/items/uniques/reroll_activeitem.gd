class_name RerollActiveItem

extends BasicItem

var list : ItemPoolData

func _ready() -> void:
	super._ready()
	list = ResourceLoader.load("res://assets/items/pools/valid_passives_pool.tres")

func _try_perform_active() -> void:
	var num = 0
	for i in handler.passives.size():
		if handler.passives[i] != null:
			num += 1
	
	if num <= 0:
		handler._trigger_label("No passive items to reroll!")
		_fail_activation()
		return
	
	super._try_perform_active()

func _perform_active() -> void:
	var items = []
	for i in handler.passives.size():
		if handler.passives[i] != null:
			items.append(i)
	
	if items.size() <= 0:
		return
	
	var slot = items[randi_range(0, items.size() - 1)]
	var itemid = handler.passives[slot].data.id
	
	if !list or !list.base_pool or list.base_pool.size() <= 0:
		return
	
	var new_item = list.base_pool[randi_range(0, list.base_pool.size() - 1)]
	if new_item.id == itemid:
		_perform_active()
		return
	
	handler._break_item()
	handler._set_item(slot, new_item)
