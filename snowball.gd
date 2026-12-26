extends Node2D
@onready var hill: Node2D = $"../hill"

var start_pos := Vector2(32,200)
var radius: float
var velocity: Vector2
var force: float = 0
var angle: float = 0
var launch_scale = 6
var white: Color = Color.WHITE
var test_speed = 50
var slope_check = 2
var aim_toggle: float = 50

@export var friction: float = 45.0
const gravity = 980
@export var snow_grow: float = 0.0016666666667
@export var hill_speed = 5

var launched: bool
var grounded: bool
var resting: bool

signal run_done(final_radius: float)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	radius = 1
	position = start_pos


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	print("col ", hill.hill_under(), " | slope ", hill.slope_under(slope_check), " | grounded ", grounded, " | vx ", velocity.x)
	if Input.is_action_just_pressed("reset"):
		var err := get_tree().reload_current_scene()
		await ScreenWipe.screen_wipe()
		if err != OK:
			push_error("Failed to reload scene: %s" % err)
	
	if launched == false and resting == false:
		if Input.is_action_pressed("ui_right"):
			position.x += test_speed * delta
	
		if Input.is_action_pressed("ui_left"):
			position.x -= test_speed * delta
	
		position.x = clampf(position.x, hill.x_offset, (hill.x_offset + (hill.plateau + 1) * hill.column_width))
	
		if Input.is_action_pressed("ui_up"):
			force += aim_toggle * delta
			print("Force: ", force)
	
		if Input.is_action_pressed("ui_down"):
			force -= aim_toggle * delta
			print("Force: ", force)
		
		if Input.is_action_pressed("angle_up"):
			angle += aim_toggle * delta
			print("Angle: ", angle)
			
		if Input.is_action_pressed("angle_down"):
			angle -= aim_toggle * delta
			print("Angle: ", angle)
		
		if Input.is_action_just_pressed("launch"):
			launched = true
			grounded = false
			ball_launch()
			print("Ball launched: ", velocity)
			
		queue_redraw()
		position.y = ball_movin()
		
	force = clamp(force, 1, 100)
	angle = clamp(angle, 0, 85)
		
	if launched == true:
		grounded = false
		velocity.y += gravity * delta
		position += velocity * delta
		var surface_y = ball_movin()
		#var gap = surface_y - position.y     #positive = floating, negative = sunk
		#var tolerance = hill.column_width
		
		if position.y >= surface_y and velocity.y > 0:
			grounded = true
			position.y = surface_y
			velocity.y = surface_slope() * velocity.x
			
			velocity.x += hill.slope_under(slope_check) * hill_speed * delta
			var effective_friction = friction / sqrt(radius)
			velocity.x = move_toward(velocity.x, 0, effective_friction * delta)
			ball_grow(delta)
			
		if velocity.x == 0 and not resting:
			resting = true
			launched = false
			run_done.emit(radius)
		
	
	#velocity.x = clamp(velocity.x, 0.0, 600.0)     #bring this back if long hills get to wild


func ball_movin() -> float:
	var xc = (position.x - hill.x_offset) / hill.column_width
	return hill.base_y - hill.resting_at(xc, radius) * hill.column_width


func surface_slope() -> float:
	var xc = (position.x - hill.x_offset) / hill.column_width
	return (hill.resting_at(xc - 0.25, radius) - hill.resting_at(xc + 0.25, radius)) / 0.5


func _draw() -> void:
	var distance = hill.column_width*radius
	var direction = -deg_to_rad(angle)
	
	draw_circle(Vector2.ZERO, (hill.column_width*radius), Color.WHITE, true, -1.0, false)
	if not launched:
		draw_circle(Vector2.from_angle(direction) * (force + distance), 1.5, Color.RED, true, -1.0, true)
	pass

func ball_launch() -> void:
	var rad = deg_to_rad(angle)
	var conv = Vector2.from_angle(rad * -1)
	velocity = conv * force * launch_scale

func ball_grow(d) -> void:
	if velocity.x > 0:
		radius += (snow_grow * d * velocity.x) / max(radius, 1.0)
		queue_redraw()
		print(radius)

func ball_reset() -> void:
	launched = false
	resting = false
	radius = 1.0
	velocity = Vector2.ZERO
	position = start_pos
	position.y = ball_movin()  
	force = 0
	angle = 0
	queue_redraw()
