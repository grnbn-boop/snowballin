extends Node
@onready var white: ColorRect = $ColorRect


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func reload() -> void:
	var err := get_tree().reload_current_scene()
	if err != OK:
		push_error("Failed to reload scene: %s" % err)

func screen_wipe() -> void:
	var snow: CPUParticles2D = $flakes
	snow.emitting = true
	var tween = snow.create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(snow, "scale_amount_min", 3, 1.6)
	tween.tween_property(snow, "scale_amount_max", 4, 1.6)
	tween.tween_property(snow, "speed_scale", 1.5, 1.6)
	
	var fade = white.create_tween()
	fade.tween_property(white, "modulate:a", 1.0, 0.4).set_delay(1.3)
	await fade.finished
	
	reload()

	await get_tree().create_timer(0.4).timeout
	
	snow.emitting = false

	var retween = snow.create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var ffade = white.create_tween()
	ffade.tween_property(white, "modulate:a", 0, 0.3)
	retween.tween_property(snow, "scale_amount_min", 0.5, 1.2)
	retween.tween_property(snow, "scale_amount_max", 1.0, 1.2)
	retween.tween_property(snow, "speed_scale", 0.5, 1.2)
