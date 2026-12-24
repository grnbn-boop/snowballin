extends Node2D
@onready var hill: Node2D = $hill
@onready var snowball: Node2D = $snowball
@onready var camera_2d: Camera2D = $Camera2D

@onready var bod: Label = $CanvasLayer/Bod
@onready var mid: Label = $CanvasLayer/Mid
@onready var head: Label = $CanvasLayer/Head
@onready var end_screen: CanvasLayer = $end_screen
@onready var f_score: Label = $end_screen/final_score
@onready var d_score: Label = $end_screen/deep_score
@onready var final_score_01: Sprite2D = $end_screen/FinalScore01
@onready var final_score_02: Sprite2D = $end_screen/FinalScore02

@onready var background: Node2D = $background

@onready var score_ar_labels: Array[Label] = [head, mid, bod]

const F_SCENE: PackedScene = preload("res://fairy.tscn")

var saved_balls: Array[float] = []
var targets: Array[float] = [RADI_HEAD, RADI_MID, RADI_BASE]
var score_name: Array[String] = ['Head: ', 'Mid: ', 'Bod: ']
var scores: Array[float] = []
var grades: Array[String] = ["S","A+", "A", "B+", "B", "C+", "C", "D+", "D"]
var debug_lines = 0

const RADI_BASE = 15.0               # desired score values for each part of the snowman in radius
const RADI_MID = 10.0                # pretty sure we'll need to tweak these
const RADI_HEAD = 5.0

const F_SPACE = 10                   # number of pixels apart the fairies are when picking up the snowball

var index = 0
var time_index = 1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	snowball.run_done.connect(snow_score_build)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("ui_home"):    #debug final snowman build testing
		saved_balls = [3, 6, 9]
		scores = [0.8, 0.85, 0.9]
		snowball.radius = 9
		snowball.queue_redraw()
		snowball.position = Vector2(1200, 569.124)
		snowball.position.y = snowball.ball_movin()
		snowball.resting = true
		
		await get_tree().process_frame  # let the camera see the ball
		
		while absf(camera_2d.get_screen_center_position().x - camera_2d.global_position.x) > 1.0:
			await get_tree().process_frame  # still gliding
		
		await snowman_build()
		await drum_roll()
		
		while not Input.is_anything_pressed(): 
			await get_tree().process_frame
		
		var err := get_tree().reload_current_scene()
		if err != OK:
			push_error("Failed to reload scene: %s" % err)
			
	if Input.is_action_just_pressed("ui_end"):
		background.time_skip(time_index)
		time_index = (time_index + 1) % 3

func snow_score_build(rad):
	saved_balls.append(rad)
	print("Snowball Saved: ", saved_balls[debug_lines])
	debug_lines += 1
	scores.append(score_calc(rad, targets[index]))
	index += 1
	
	if saved_balls.size() <= 2:
		await fairy_pickup()
		bang()
		await fairy_carry()
	else:
		await bang()
	
	while not Input.is_anything_pressed(): 
		await get_tree().process_frame
	
	if saved_balls.size() < 3:
		bang_clear()
		fairy_clear()
		hill.hill_build()
		snowball.ball_reset()
		background.time_skip(index)
		camera_2d.cam_reset()
	if saved_balls.size() == 3:
		bang_clear()
		await snowman_build()
		await drum_roll()
		
		while not Input.is_anything_pressed(): 
			await get_tree().process_frame
		
		var err := get_tree().reload_current_scene()
		if err != OK:
			push_error("Failed to reload scene: %s" % err)

func score_calc(rad: float, target: float) -> float:
	var diff = abs(rad - target)
	var score_one = 1 - diff / target
	print ("Score: ", clampf(score_one, 0, 1))
	return clampf(score_one, 0, 1)

func cam_zoom(amount: float, time: float) -> void:
	var tween = camera_2d.create_tween()
	tween.tween_property(camera_2d, "zoom", Vector2(amount, amount), time)\
	.set_trans(Tween.TRANS_ELASTIC)\
	.set_ease(Tween.EASE_OUT_IN)
	
	await tween.finished

func sum(accum, number):
	return accum + number

func final_score() -> float:
	var final: float = scores.reduce(sum, 0)
	final = final / scores.size()
	return final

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

func fairy_carry() -> void:
	for child in get_children():  #add the fairies as children for ez animation
		if child is AnimatedSprite2D:
			child.reparent(snowball)
	
	var hang = max((snowball.radius * hill.column_width), 16)
	var target_y = Vector2(camera_2d.position.x, (hang+hang * -2.5))
	var tween = snowball.create_tween()
	tween.tween_property(snowball, "position", target_y, 5.0)
	await tween.finished

func fairy_clear() -> void:
	for child in snowball.get_children():
		if child is AnimatedSprite2D:
			child.queue_free()

func bang() -> void:             # text popping in
	for i in range(scores.size()):
		score_ar_labels[i].text = "%s%d%%" % [score_name[i], scores[i] * 100]
		score_ar_labels[i].show()
		score_ar_labels[i].pivot_offset = score_ar_labels[i].size * 0.5
		score_ar_labels[i].scale = Vector2(1.5, 1.5)
		var tween = score_ar_labels[i].create_tween()
		tween.tween_property(score_ar_labels[i], "scale", Vector2(1.0, 1.0), 1.0)\
			.set_trans(Tween.TRANS_BACK)\
			.set_ease(Tween.EASE_OUT)
		await get_tree().create_timer(0.5).timeout

func bang_clear() -> void:
	for i in range(scores.size()):
		score_ar_labels[i].hide()

func snowman_build() -> void:            # build the snowman up from the bottom (base, mid, head)
	#variables for the snowman radius per ball
	var base_r = saved_balls[2] * hill.column_width
	var mid_r = saved_balls[1] * hill.column_width
	var head_r = saved_balls[0] * hill.column_width
	
	var mid_y = snowball.position.y - base_r - mid_r
	var head_y = mid_y - mid_r - head_r
	
	# camera variables for zooming in per snowball
	var top = head_y - head_r
	var bottom = snowball.position.y + base_r
	var height = bottom -top
	var middle = Vector2(snowball.position.x, ((top+bottom) / 2))
	var z = clampf(648.0 * 0.8 / height, 0.5, 1.5)
	
	var move = camera_2d.create_tween()
	move.tween_property(camera_2d, "position", middle, 1.0)
	await cam_zoom(z * 0.8, 1.0)
	
	await drop_ball(mid_r, mid_y)
	cam_zoom(z * 0.9, 0.35)
	
	await drop_ball(head_r, head_y)
	await cam_zoom(z, 0.35)

func drop_ball(r: float, land_y: float) -> void:
	var n = roundi(2.0 * r / F_SPACE)
	n = clampi(n, 2, 8)
	
	var ball = snowbuild.new()
	ball.radius = r
	ball.position = Vector2(snowball.position.x, land_y - 500)
	add_child(ball)
	
	for i in range(n):    # add the fairies to bring the ball down
		var fairy = F_SCENE.instantiate()
		ball.add_child(fairy)
		var frac: float = (i + 0.5) / n
		frac = lerp(0.0, -PI, frac)
		
		var snow_get = Vector2.from_angle(frac) * Vector2(r, 0)
		fairy.position = snow_get
		
		if snow_get.x > 0:
			fairy.flip_h = true
	
	var tween = ball.create_tween()
	tween.tween_property(ball, "position", Vector2(snowball.position.x, land_y), 1.0)
	await tween.finished
	
	for child in ball.get_children():    # fairies let go, swoop under, then fly up and out
			if child is AnimatedSprite2D:
				var delay = randf_range(0.0, 0.15)
				var down_time = randf_range(0.25, 0.35)
				var up_time = randf_range(0.7, 1.0)
				var depth = randf_range(40, 90)
				
				var y_tween = child.create_tween()
				y_tween.tween_property(child, "position:y", child.position.y + depth, down_time).set_delay(0)\
					.set_trans(Tween.TRANS_SINE)\
					.set_ease(Tween.EASE_OUT)
				y_tween.tween_property(child, "position:y", child.position.y - 700, up_time)\
					.set_trans(Tween.TRANS_SINE)\
					.set_ease(Tween.EASE_IN)
				y_tween.tween_callback(child.queue_free)
				
				var x_tween = child.create_tween()
				x_tween.tween_property(child, "position:x", child.position.x * 4, down_time + up_time).set_delay(delay)

func drum_roll() -> void:
	end_screen.show()
	var f_tween = final_score_01.create_tween()
	var b_tween = final_score_02.create_tween()
	
	f_tween.set_loops()
	f_tween.tween_property(final_score_01, "rotation", TAU, 6.0).as_relative()
	b_tween.set_loops()
	b_tween.tween_property(final_score_02, "rotation", -TAU, 6.0).as_relative()
	
	for i in range(40):
		f_score.text = grades.pick_random()
		await get_tree().create_timer(0.05).timeout
	f_score.text = score_to_grade(final_score() * 100)
	
	d_score.visible_ratio = 0.0
	d_score.show()
	d_score.text = ""
	for i in scores.size():
		d_score.text += "%s%d%%\n" % [score_name[i], scores[i] * 100]
		
	var tween = d_score.create_tween()
	tween.tween_property(d_score, "visible_ratio", 1.0, 1.5)\
		.set_trans(Tween.TRANS_QUAD)\
		.set_ease(Tween.EASE_IN)


func score_to_grade(s) -> String:
	if s >= 100: return "S"
	if s >= 95: return "A+"
	if s >= 90: return "A"
	if s >= 80: return "B+"
	if s >= 70: return "B"
	if s >= 60: return "C+"
	if s >= 50: return "C"
	if s >= 40: return "D+"
	else: return "D"
