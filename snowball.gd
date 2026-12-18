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

const friction = 15
const gravity = 980

var launched: bool
var grounded: bool

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	radius = 1
	position = start_pos


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	print("col ", hill.hill_under(), " | slope ", hill.slope_under(slope_check), " | grounded ", grounded, " | vx ", velocity.x)
	if Input.is_action_just_pressed("reset"):
		var err := get_tree().reload_current_scene()
		if err != OK:
			push_error("Failed to reload scene: %s" % err)
	
	if launched == false:
		if Input.is_action_pressed("ui_right"):
			position.x += test_speed * delta
	
		if Input.is_action_pressed("ui_left"):
			position.x -= test_speed * delta
	
		if Input.is_action_pressed("ui_up"):
			force += 1
			print("Force: ", force)
	
		if Input.is_action_pressed("ui_down"):
			force -= 1
			print("Force: ", force)
		
		if Input.is_action_pressed("angle_up"):
			angle += 1
			print("Angle: ", angle)
			
		if Input.is_action_pressed("angle_down"):
			angle -= 1
			print("Angle: ", angle)
		
		if Input.is_action_just_pressed("launch"):
			launched = true
			grounded = false
			ball_launch()
			print("Ball launched: ", velocity)
		
		position.y = ball_movin()
		
	force = clamp(force, 1, 100)
	angle = clamp(angle, 0, 85)
	
	
	var surface_y = ball_movin()
	
	if launched == true:
		grounded = false
		velocity.y += gravity * delta
		position += velocity * delta
		if surface_y < position.y:
			grounded = true
			position.y = surface_y
			velocity.y = 0
			if grounded == true:
				velocity.x += hill.slope_under(slope_check) * 5 * delta
				velocity.x = move_toward(velocity.x, 0, friction * delta)
				ball_grow(delta)

func ball_movin() -> float:
	var posy_y = hill.resting_height(radius)
	posy_y = hill.base_y - (posy_y * hill.column_width)
	return posy_y

func _draw() -> void:
	draw_circle(Vector2.ZERO, (hill.column_width*radius), Color.WHITE, true, -1.0, false)
	pass

func ball_launch() -> void:
	var rad = deg_to_rad(angle)
	var conv = Vector2.from_angle(rad * -1)
	velocity = conv * force * launch_scale

func ball_grow(d) -> void:
	if velocity.x > 0:
		radius += 1 * d
		queue_redraw()
		print(radius)
