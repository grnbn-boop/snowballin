extends Node2D
@onready var hill: Node2D = $hill
@onready var snowball: Node2D = $snowball

var saved_balls: Array[float] = []
var debug_lines = 0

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
	if saved_balls.size() < 3:
		hill.hill_build()
		snowball.ball_reset()
	#if saved_balls.size() == 3:
		#this is where snowman stuff goes
