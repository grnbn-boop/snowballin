extends Node2D
@onready var hill: Node2D = $hill
@onready var snowball: Node2D = $snowball
@onready var camera_2d: Camera2D = $Camera2D

const F_SCENE: PackedScene = preload("res://fairy.tscn")

var saved_balls: Array[float] = []
var debug_lines = 0

const RADI_BASE = 15.0               # desired score values for each part of the snowman in radius
const RADI_MID = 10.0                # pretty sure we'll need to tweak these
const RADI_HEAD = 5.0

const F_SPACE = 10                   # number of pixels apart the fairies are when picking up the snowball

var score

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	snowball.run_done.connect(snow_score_build)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func snow_score_build(rad):
	saved_balls.append(rad)
	print("Snowball Saved: ", saved_balls[debug_lines])
	debug_lines += 1
	fairy_pickup()
	#if saved_balls.size() < 3:
		#hill.hill_build()
		#snowball.ball_reset()
		#camera_2d.cam_reset()
	#if saved_balls.size() == 3:
		##score_calc
		#var err := get_tree().reload_current_scene()
		#if err != OK:
			#push_error("Failed to reload scene: %s" % err)

#func score_calc(sb: Array) -> void:
	#sb[]

func fairy_pickup() -> void:
	var n = roundi(2.0 * snowball.radius * hill.column_width / F_SPACE)
	n = clampi(n, 2, 15)
	for i in range(n):
		var fairy = F_SCENE.instantiate()
		add_child(fairy)
		fairy.position = Vector2(snowball.position.x + (500 + randf_range(-100, 100)), snowball.position.y + (500 + randf_range(-100, 100)))
		var frac: float = (i + 0.5) / n
		frac = lerp(0.0, -PI, frac)
		
		var snow_get = Vector2.from_angle(frac) * Vector2(snowball.radius * hill.column_width, 0)
		var target = snowball.position + snow_get
		
		if target.x > snowball.position.x:
			fairy.flip_h = true
		var tween = fairy.create_tween()
		tween.tween_property(fairy, "position", target, 1.0)
