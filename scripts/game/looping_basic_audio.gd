class_name LoopingBasicAudio

extends BasicAudio

func _process(delta: float) -> void:
	super._process(delta)
	
	if !Manager.is_paused and !is_paused and !playing:
		play()
