extends Node2D
@onready var hill: Node2D = $hill
@onready var snowball: Node2D = $snowball
@onready var camera_2d: Camera2D = $Camera2D

@onready var bod: Label = $CanvasLayer/Bod
@onready var mid: Label = $CanvasLayer/Mid
@onready var head: Label = $CanvasLayer/Head

@onready var score_ar_labels: Array[Label] = [head, mid, bod]

const F_SCENE: PackedScene = preload("res://fairy.tscn")

var saved_balls: Array[float] = []
var targets: Array[float] = [RADI_HEAD, RADI_MID, RADI_BASE]
var score_name: Array[String] = ['Head: ', 'Mid: ', 'Base: ']
var scores: Array[float] = []
var debug_lines = 0

const RADI_BASE = 15.0               # desired score values for each part of the snowman in radius
const RADI_MID = 10.0                # pretty sure we'll need to tweak these
const RADI_HEAD = 5.0

const F_SPACE = 10                   # number of pixels apart the fairies are when picking up the snowball

var index = 0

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
	scores.append(score_calc(rad, targets[index]))
	index += 1
	
	await fairy_pickup()
	
	if saved_balls.size() < 3:
		bang_clear()
		fairy_clear()
		hill.hill_build()
		snowball.ball_reset()
		camera_2d.cam_reset()
	#if saved_balls.size() == 3:
		##score_calc
		#var err := get_tree().reload_current_scene()
		#if err != OK:
			#push_error("Failed to reload scene: %s" % err)

func score_calc(rad: float, target: float) -> float:
	var diff = abs(rad - target)
	var score_one = 1 - diff / target
	print ("Score: ", clampf(score_one, 0, 1))
	return clampf(score_one, 0, 1)

func fairy_pickup() -> void:
	var n = roundi(2.0 * snowball.radius * hill.column_width / F_SPACE)
	n = clampi(n, 2, 15)
	
	var tween = create_tween().set_parallel(true)
	var fairy = F_SCENE
	
	for i in range(n):
		fairy = F_SCENE.instantiate()
		add_child(fairy)
		fairy.position = Vector2(snowball.position.x + (500 + randf_range(-100, 100)), snowball.position.y + (500 + randf_range(-100, 100)))
		var frac: float = (i + 0.5) / n
		frac = lerp(0.0, -PI, frac)
		
		var snow_get = Vector2.from_angle(frac) * Vector2(snowball.radius * hill.column_width, 0)
		var target = snowball.position + snow_get
		
		if target.x > snowball.position.x:
			fairy.flip_h = true
		tween = fairy.create_tween()
		tween.tween_property(fairy, "position", target, 1.0)
	
	await tween.finished
	bang()

	for child in get_children():
		if child is AnimatedSprite2D:
			child.reparent(snowball)
	
	var hang = max((snowball.radius * hill.column_width), 16)
	var target_y = Vector2(camera_2d.position.x, (hang+hang * -2.5))
	tween = snowball.create_tween()
	tween.tween_property(snowball, "position", target_y, 5.0)
	await tween.finished

func fairy_clear() -> void:
	for child in snowball.get_children():
		if child is AnimatedSprite2D:
			child.queue_free()

func bang() -> void:
	for i in range(scores.size()):
		score_ar_labels[i].text = "%s%d%%" % [score_name[i], scores[i] * 100]
		score_ar_labels[i].show()
		await get_tree().create_timer(0.5).timeout

func bang_clear() -> void:
	for i in range(scores.size()):
		score_ar_labels[i].hide()
