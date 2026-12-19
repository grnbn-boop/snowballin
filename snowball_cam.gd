extends Camera2D
@onready var snowball: Node2D = $"../snowball"

var half_box_width: float = 200.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var ball_pos_x = snowball.global_position.x
	#var ball_pos_y = snowball.global_position.y
	var right_edge = self.global_position.x + half_box_width
	var left_edge = self.global_position.x - half_box_width
	
	if ball_pos_x > right_edge:
		self.global_position.x += (ball_pos_x - right_edge)
	#if ball_pos_x < left_edge:
		#self.global_position.x -= (ball_pos_x + left_edge)
